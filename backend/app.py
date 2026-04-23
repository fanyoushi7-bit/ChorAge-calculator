import csv
import hashlib
import json
import math
import os
import subprocess
import tempfile
import uuid
from pathlib import Path
from typing import Dict, Optional

import httpx
from fastapi import FastAPI, UploadFile, File, HTTPException, status
from fastapi.responses import JSONResponse
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel

APP_DIR = Path(__file__).resolve().parent
REPO_ROOT = APP_DIR.parent
DEFAULT_CONFIG_DIR = REPO_ROOT / "config"
PRIVATE_CONFIG_DIR = Path(os.environ.get("BIOAGE_PRIVATE_CONFIG_DIR", DEFAULT_CONFIG_DIR))
PRIVATE_RADIOAGE_ROOT = os.environ.get("BIOAGE_PRIVATE_RADIOAGE_ROOT")


def resolve_config_path(filename: str) -> Path:
    return PRIVATE_CONFIG_DIR / filename


def parse_float(value: Optional[str], default: float) -> float:
    try:
        if value is None or value == "":
            return default
        return float(value)
    except (TypeError, ValueError):
        return default


def normalize_sex(value: Optional[str]) -> str:
    raw = (value or "").strip().lower()
    if raw in {"m", "male", "man", "1"}:
        return "male"
    if raw in {"f", "female", "woman", "0"}:
        return "female"
    return "male"


def parse_demo_patient_fields(radiomics_file: Path) -> Dict[str, str | float]:
    patient_id = "DEMO-0001"
    age = 68.0
    sex = "male"

    try:
        with radiomics_file.open("r", encoding="utf-8-sig", newline="") as f:
            reader = csv.DictReader(f)
            first_row = next(reader, None)
    except Exception:
        first_row = None

    if not first_row:
        return {"id": patient_id, "age": age, "sex": sex}

    lowered = {str(k).strip().lower(): v for k, v in first_row.items()}
    patient_id = str(
        lowered.get("id")
        or lowered.get("patient_id")
        or lowered.get("caseidentifier")
        or patient_id
    ).strip() or patient_id
    age = parse_float(
        lowered.get("age")
        or lowered.get("chrono_age")
        or lowered.get("chronological_age"),
        age,
    )
    sex = normalize_sex(lowered.get("sex") or lowered.get("gender"))
    return {"id": patient_id, "age": age, "sex": sex}


def build_demo_bioage_result(patient_meta: Dict[str, str | float]) -> Dict:
    patient_id = str(patient_meta["id"])
    age = float(patient_meta["age"])
    sex = str(patient_meta["sex"])
    sex_title = "Male" if sex == "male" else "Female"

    seed = int(hashlib.sha256(patient_id.encode("utf-8")).hexdigest()[:8], 16)
    sex_shift = 0.18 if sex == "male" else -0.12
    age_shift = (age - 65.0) / 18.0

    def signal(offset: float, amplitude: float) -> float:
        wave = math.sin((seed % 10000) / 131.0 + offset) * 0.65
        age_wave = math.cos(age / 10.5 + offset) * 0.35
        value = (wave + age_wave + sex_shift + age_shift) * amplitude
        return round(max(-4.5, min(4.5, value)), 2)

    cardio = signal(0.2, 1.9)
    pulmo = signal(1.0, 1.6)
    musk = signal(1.8, 1.7)
    heart = signal(2.2, 1.4)
    vessel = signal(2.8, 1.5)
    bone = signal(3.4, 1.3)
    lung = signal(4.0, 1.4)
    airway = signal(4.6, 1.2)
    muscle = signal(5.2, 1.3)

    chest_baa = round(
        0.28 * cardio
        + 0.22 * pulmo
        + 0.20 * musk
        + 0.12 * heart
        + 0.08 * vessel
        + 0.05 * bone
        + 0.05 * lung,
        2,
    )
    chest_age = round(age + chest_baa, 2)

    return {
        "mode": "demo",
        "message": (
            "Public demo mode is active. Results are synthetic and intended only to "
            "demonstrate the interface and API flow."
        ),
        "id": patient_id,
        "age": age,
        "sex": sex_title,
        "chest": [
            {
                "ChestAge": chest_age,
            }
        ],
        "baa": [
            {
                "ChestAge_imaging_BAA_train": chest_baa,
                "SystemAge_CardioSys_BAA_train": cardio,
                "SystemAge_PulmoSys_BAA_train": pulmo,
                "SystemAge_MuskSys_BAA_train": musk,
                "OrganAge_Heart_BAA_train": heart,
                "OrganAge_Vessel_BAA_train": vessel,
                "OrganAge_Bone_BAA_train": bone,
                "OrganAge_Lung_BAA_train": lung,
                "OrganAge_Airway_BAA_train": airway,
                "OrganAge_Muscle_BAA_train": muscle,
            }
        ],
    }

app = FastAPI(title="BioAge + MR Calculator API")

allowed_origins = [
    "http://127.0.0.1:5500",
    "http://localhost:5500",
    "http://127.0.0.1",
    "http://localhost",
]

app.add_middleware(
    CORSMiddleware,
    allow_origins=allowed_origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


class ExposureInput(BaseModel):
    chrono_age: float
    sex: str
    baa: Dict[str, float]


class MRRiskResult(BaseModel):
    outcome: str
    rr: float
    log_or: float
    evidence_grade: str


class CalcResponse(BaseModel):
    exposures: ExposureInput
    mr_risks: Dict[str, MRRiskResult]


R_SCRIPT = APP_DIR / "r" / "bioage_predict.R"
MR_CONFIG_PATH = resolve_config_path("mr_config.json")

try:
    with MR_CONFIG_PATH.open("r", encoding="utf-8") as f:
        MR_CONFIG = json.load(f)
except FileNotFoundError:
    MR_CONFIG = {"exposures_meta": {}, "outcomes": {}}


def run_r_inference(radiomics_file: Path) -> Dict:
    if not PRIVATE_RADIOAGE_ROOT:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail=(
                "Private model assets are not configured. Set BIOAGE_PRIVATE_RADIOAGE_ROOT "
                "to a local radioagev2 directory after obtaining approved access."
            ),
        )

    radio_root = Path(PRIVATE_RADIOAGE_ROOT)
    if not radio_root.exists():
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail=f"Configured BIOAGE_PRIVATE_RADIOAGE_ROOT does not exist: {radio_root}",
        )

    output_path = radiomics_file.parent / f"bioage_output_{uuid.uuid4().hex}.json"
    cmd = [
        "Rscript",
        str(R_SCRIPT),
        "--radiomics",
        str(radiomics_file),
        "--output",
        str(output_path),
        "--root",
        str(radio_root),
    ]
    result = subprocess.run(cmd, capture_output=True, text=True)
    if result.returncode != 0:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Rscript failed: {result.stderr}",
        )
    try:
        with output_path.open("r", encoding="utf-8") as f:
            data = json.load(f)
    finally:
        output_path.unlink(missing_ok=True)
    return data


@app.post("/api/compute_bioage")
async def compute_bioage(
    radiomics: UploadFile = File(...),
):
    with tempfile.TemporaryDirectory() as tmpdir:
        tmpdir_path = Path(tmpdir)
        rad_path = tmpdir_path / f"radiomics_{uuid.uuid4().hex}.csv"

        rad_path.write_bytes(await radiomics.read())
        patient_meta = parse_demo_patient_fields(rad_path)
        if PRIVATE_RADIOAGE_ROOT:
            data = run_r_inference(rad_path)
            data.setdefault("mode", "authorized")
        else:
            data = build_demo_bioage_result(patient_meta)
    return JSONResponse(data)


# ------------------------------------------------------------------
# 4. Longitudinal Risk Calculation (Cox Model)
# ------------------------------------------------------------------
BASE_DIR = APP_DIR
LONGITUDINAL_CONFIG_PATH = resolve_config_path("longitudinal_risk_config.json")

class BAAInput(BaseModel):
    chrono_age: float = 60.0
    sex: str = "male"
    baa: Dict[str, float]

@app.post("/api/calc_risk")
async def calculate_risk(input_data: BAAInput):
    """
    Calculate disease risk based on Longitudinal Hazard Ratios (Cox Model).
    """
    try:
        if not os.path.exists(LONGITUDINAL_CONFIG_PATH):
            return {
                "error": (
                    "Risk config not found. Set BIOAGE_PRIVATE_CONFIG_DIR to an approved private config directory."
                ),
                "data": []
            }

        with open(LONGITUDINAL_CONFIG_PATH, "r", encoding="utf-8") as f:
            risk_config = json.load(f)

        results = []
        BAA_SD = 5.0 

        for disease_id, stats in risk_config.items():
            hr_per_sd = stats.get("hr", 1.0)
            p_val = stats.get("p_val", 1.0)
            best_pred = stats.get("best_predictor", "")
            
            baa_val = input_data.baa.get(best_pred)
            if baa_val is None:
                baa_val = input_data.baa.get("ChestAge_imaging_BAA_train", 0.0)
            
            z_score = baa_val / BAA_SD
            rr = pow(hr_per_sd, z_score)
            
            evidence = "弱 (Low)"
            if p_val < 0.05: evidence = "中 (Medium)"
            if p_val < 0.001: evidence = "强 (High)"
            if p_val < 1e-8: evidence = "极强 (Strong)"

            results.append({
                "outcome_id": disease_id,
                "outcome": stats.get("label_zh", disease_id),
                "rr": round(rr, 2),
                "hr_ref": hr_per_sd,
                "p_val": p_val,
                "evidence": evidence,
                "predictor_used": best_pred,
                "baa_val": round(baa_val, 2)
            })
        
        results.sort(key=lambda x: x["rr"], reverse=True)
        return {"data": results}

    except Exception as e:
        print(f"Calc Risk Error: {e}")
        return {"error": str(e), "data": []}


class ExplainRequest(BaseModel):
    language: str = "zh"
    api_key: str
    base_url: Optional[str] = "https://api.deepseek.com"
    model: Optional[str] = "deepseek-chat"
    calc_result: Dict


def summarize_risk(payload: Dict) -> str:
    risks = payload.get("data", [])
    preferences = payload.get("prompt_preferences") or {}

    risk_lines = []
    for info in risks[:10]:
        outcome = info.get("outcome", "Unknown")
        rr = info.get("rr", 1.0)
        grade = info.get("evidence", "unknown")
        baa_used = info.get("baa_val", 0)
        direction = "higher" if rr > 1 else "lower" if rr < 1 else "neutral"
        risk_lines.append(
            f"{outcome}: RR={rr:.2f} ({direction} risk), evidence={grade}, based on BAA={baa_used:.1f} yr"
        )

    summary = []
    if risk_lines:
        summary.append("Longitudinal Risks:\n" + "\n".join(risk_lines))
    focus_labels = {
        "diet": "diet/nutrition",
        "exercise": "exercise training",
        "lifestyle": "other lifestyle habits",
    }
    chosen = [
        focus_labels.get(opt, opt)
        for opt in preferences.get("options", [])
        if opt
    ]
    custom_q = preferences.get("custom_question")
    if chosen:
        summary.append("User follow-up focus: " + ", ".join(chosen))
    if custom_q:
        summary.append("Custom question: " + custom_q)
    return "\n".join(summary) if summary else "No risk signal."


@app.post("/api/explain")
async def explain_result(req: ExplainRequest):
    headers = {
        "Authorization": f"Bearer {req.api_key}",
        "Content-Type": "application/json",
    }
    payload = {
        "model": req.model,
        "messages": [
            {
                "role": "system",
                "content": (
                    "You are a multilingual clinical assistant. "
                    "Explain the longitudinal disease relative risks (RR) in plain language, "
                    "based on the Cox proportional hazards model from the user's specific BioAge Acceleration (BAA). "
                    "A positive BAA means accelerated aging, leading to higher risk. "
                    "Highlight the most increased risks first, mention evidence strength, "
                    "and end with 1-2 actionable suggestions. Keep it concise."
                ),
            },
            {
                "role": "user",
                "content": f"Language: {req.language}\nSummarize the longitudinal risks:\n{summarize_risk(req.calc_result)}",
            },
        ],
    }
    async with httpx.AsyncClient(base_url=req.base_url, timeout=60) as client:
        response = await client.post("/v1/chat/completions", headers=headers, json=payload)
    if response.status_code != 200:
        raise HTTPException(status_code=response.status_code, detail=response.text)
    data = response.json()
    text = data["choices"][0]["message"]["content"]
    return {"language": req.language, "text": text}
