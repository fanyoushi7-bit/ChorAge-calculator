library(data.table)
library(survival)
library(jsonlite)
library(dplyr)
library(lubridate)

# Paths
radioage_dir <- "E:/ctdata/radioagev2"
jieju_path <- file.path(radioage_dir, "01data/jieju/unified_jieju_data_2015_2024.csv")
exposure_path <- file.path(radioage_dir, "03_predictions/chest_age_all_versions.csv")
# hg_all_new might contain scan dates
baseline_path <- file.path(radioage_dir, "01data/hg_all_new.csv")
output_json <- "E:/ctdata/bioage_calculator/config/longitudinal_risk_config.json"

# [IMPORTANT NOTE ON IDs]
# While inspecting data, we found ID potential mismatches:
# - Exposure (chest_age): Numeric IDs (e.g. 11073914)
# - Outcome (jieju): Hashed IDs (e.g. bjfbbc...) and some numeric (e.g. 1062804)
# - Baseline (hg_all): Long IDs (e.g. 3003051405742)
# You MUST ensure these files can be linked by a common ID column before running this script.
# Currently, the script attempts to join by 'id' but may yield 0 results if they don't match.

message("Loading data...")

# 1. Load Exposure (ChestAge predictions)
# Columns expected: id, age, sex, ChestAge...
dt_exp <- fread(exposure_path)
message("Exposure loaded: ", nrow(dt_exp), " rows")

# 2. Load Baseline Info (Scan Dates)
# We assume hg_all_new has 'id' and 'admit_date' (Scan Date)
# Need to check header. If no header, we might need to guess or use index.
# From snippet: "2022-05-14 00:00:00","3003051405742" -> Date, ID?
# Let's try flexible reading
dt_base <- fread(baseline_path, fill = TRUE, nrows = 5)
# If header looks garbage, we assume col structure based on snippets
# Ideally headers exist. Let's create a robust loader.

# Re-read full
dt_base <- fread(baseline_path, fill = TRUE)
# Try to identify ID and Date columns heuristically if names don't match
# Look for the long numeric ID like 3003...
id_col <- names(dt_base)[sapply(dt_base, function(x) any(grepl("^300", as.character(x[1:100]))))]
if (length(id_col) == 0) {
    # Fallback: look for column named 'id' or matching exposure IDs
    common_ids <- intersect(dt_base[[ncol(dt_base)]], dt_exp$id) # often ID is last?
    if (length(common_ids) > 100) id_col <- names(dt_base)[ncol(dt_base)]
}
date_col <- names(dt_base)[sapply(dt_base, function(x) any(grepl("^20[12][0-9]-", as.character(x[1:100]))))]

if (length(id_col) > 0) setnames(dt_base, id_col[1], "id")
if (length(date_col) > 0) setnames(dt_base, date_col[1], "scan_date")

if (!"scan_date" %in% names(dt_base)) stop("Could not find Scan Date in baseline file")
dt_base[, scan_date := as.Date(scan_date)]
dt_base <- dt_base[, .(id, scan_date)]
dt_base <- unique(dt_base) # Dedup

# Merge Exposure + Baseline
dt_cohort <- merge(dt_exp, dt_base, by = "id", all.x = TRUE)
message("Cohort merged with dates: ", nrow(dt_cohort))

# 3. Load Outcome (Jieju)
# Header is messy. We assume Col 6 is ID, Col 2 is Admit_Date, Col 5 is ICD
# Reading with header=FALSE to be safe then filtering
dt_out <- fread(jieju_path, header = FALSE, fill = TRUE, quote = "")
# Note: quote="" prevents parsing errors with mixed quotes
# Keep columns: V2 (AdmitDate), V5 (ICD), V6 (ID) based on visual inspection
dt_out <- dt_out[, .(out_date = V2, icd = V5, id = V6)]
# Clean ID (remove non-numeric?)
dt_out[, id := as.numeric(as.character(id))]
dt_out <- dt_out[!is.na(id)]
dt_out[, out_date := as.Date(out_date)]

message("Outcome loaded: ", nrow(dt_out), " records")

# 4. Define Target Diseases
diseases <- list(
    "Hypertension" = c("I10"),
    "Diabetes"     = c("E11"),
    "LungCancer"   = c("C34"),
    "COPD"         = c("J44")
)

results_list <- list()

# Calculate BAA (Biological Age Acceleration)
# Simple BAA = ChestAge - Age (we can refine this to Residual later)
model_age <- lm(ChestAge ~ age, data = dt_cohort)
dt_cohort[, ChestAge_BAA := resid(model_age)]
# Scale BAA
dt_cohort[, BAA_scaled := scale(ChestAge_BAA)]

for (d_name in names(diseases)) {
    icd_codes <- diseases[[d_name]]
    message("Processing: ", d_name)

    # Filter outcomes for this disease
    dt_dz <- dt_out[grepl(paste(icd_codes, collapse = "|"), icd)]
    # Keep first event per ID
    setorder(dt_dz, out_date)
    dt_dz <- unique(dt_dz, by = "id")

    # Merge with cohort
    dt_analysis <- merge(dt_cohort, dt_dz, by = "id", all.x = TRUE)
    message("  Analysis set: ", nrow(dt_analysis), " rows. Events: ", sum(!is.na(dt_analysis$out_date)))

    # Define Time and Status
    # Status: 1 if in outcome file, 0 else
    dt_analysis[, status := ifelse(!is.na(out_date), 1, 0)]

    # Follow-up End Date: max date in outcome file or specific census date (e.g. 2024-01-01)
    census_date <- as.Date("2024-12-31")
    dt_analysis[, end_date := ifelse(status == 1, out_date, census_date)]
    dt_analysis[, end_date := as.Date(end_date, origin = "1970-01-01")]

    # Calculate Time (days)
    dt_analysis[, time_days := as.numeric(end_date - scan_date)]

    # Filter invalid times (e.g. outcome before scan, or no scan date)
    dt_valid <- dt_analysis[!is.na(time_days) & time_days > 0]
    message("  Valid survival rows (time>0): ", nrow(dt_valid), ". Events: ", sum(dt_valid$status))

    if (sum(dt_valid$status) < 1) { # Relaxed from 50 to 1 for debug
        message("  Not enough events/data for ", d_name)
        next
    }

    # Cox Model
    # Adjust for Age, Sex
    fit <- coxph(Surv(time_days, status) ~ BAA_scaled + age + sex, data = dt_valid)

    s <- summary(fit)
    coef_baa <- s$coefficients["BAA_scaled", ]

    res_entry <- list(
        hr       = round(coef_baa["exp(coef)"], 3),
        ci_lower = round(exp(coef_baa["coef"] - 1.96 * coef_baa["se(coef)"]), 3),
        ci_upper = round(exp(coef_baa["coef"] + 1.96 * coef_baa["se(coef)"]), 3),
        p_val    = signif(coef_baa["Pr(>|z|)"], 3),
        n_events = sum(dt_valid$status),
        n_total  = nrow(dt_valid)
    )

    results_list[[d_name]] <- res_entry
    message("  HR: ", res_entry$hr, " (p=", res_entry$p_val, ")")
}

# 5. Save Config
write_json(results_list, output_json, pretty = TRUE, auto_unbox = TRUE)
message("Saved results to ", output_json)
