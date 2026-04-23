# BioAge Calculator

BioAge Calculator 是一个面向胸部影像生物年龄评估的公开软件框架，包含前端界面、后端 API 骨架、桌面封装和文档资源。公开版仓库默认提供 **可运行的 `demo mode`**，用于展示界面、接口和报告流程；**预训练模型权重与正式参数包不包含在公开仓库中**。

BioAge Calculator is a public software framework for chest imaging-based biological age assessment. It includes the frontend interface, backend API scaffolding, desktop wrapper, and supporting documentation. The public repository ships with a runnable **`demo mode`** for workflow demonstration, while **pretrained model weights and production parameter bundles are not included**.

## Public Release At A Glance | 公开版概览
- 公开代码 / Public code: `frontend/`, `backend/`, `desktop_app/`, 启动脚本、示例输入与文档 / launch scripts, sample inputs, and documentation
- 默认模式 / Default mode: 可直接运行的 `demo mode` / runnable `demo mode`
- 不公开内容 / Not included: 模型权重、正式偏倚校正参数、正式部署配置、训练数据和受限中间结果 / model weights, production bias-correction parameters, deployment configs, training data, and restricted intermediate assets
- 授权模式 / Authorized mode: 仅在获批后通过私有目录挂载真实模型资产 / enabled only after approved access by mounting private assets

## What Is Included | 公开内容
- 胸部 BioAge 报告界面与交互逻辑 / Frontend reporting interface and interaction logic
- `FastAPI` 后端接口骨架 / `FastAPI` backend API scaffolding
- Electron 桌面封装 / Electron desktop wrapper
- 示例 CSV 与调用流程 / Sample CSV files and integration flow
- 访问政策、申请模板与投稿用 `Code availability` 模板 / Access policy, request templates, and publication-ready `Code availability` templates

## What Is Not Included | 未公开内容
- 预训练模型权重，如 `.rds`、`.pt`、`.pkl` / Pretrained model weights such as `.rds`, `.pt`, and `.pkl`
- 内部偏倚校正参数与正式部署配置 / Internal bias-correction parameters and production deployment configs
- 训练数据、受限中间特征表与私有凭证 / Training data, restricted intermediate tables, and private credentials
- 其他受专利、数据许可或合作协议约束的研究资产 / Other research assets restricted by patent, data-license, or collaboration terms

## Run Modes | 运行模式
### Demo Mode | 演示模式
公开默认模式，无需私有模型资产即可运行，用于界面、接口和整体流程展示。

The public default mode runs without private model assets and is intended for interface, API, and workflow demonstration.

- `POST /api/compute_bioage` 返回结构兼容的**合成演示结果** / returns **synthetic but schema-compatible outputs**
- `POST /api/calc_risk` 读取公开版风险展示配置 / reads the public demo risk-display config
- 适合投稿附带代码、产品展示、接口联调和教学演示 / suitable for manuscript companion code, demonstrations, API integration, and teaching

### Authorized Mode | 授权推理模式
仅面向获批的学术验证、合作研究或授权部署。

This mode is intended only for approved academic validation, collaboration, or authorized deployment.

- 设置 `BIOAGE_PRIVATE_RADIOAGE_ROOT` 挂载获批的私有模型资产 / mount approved private model assets
- 设置 `BIOAGE_PRIVATE_CONFIG_DIR` 挂载获批的正式参数包 / mount approved production parameter bundles
- 启用后，后端改为真实推理而非 demo 输出 / activates real inference instead of demo outputs

## Repository Layout | 仓库结构
```text
bioage_calculator/
├─ backend/         FastAPI service and inference scaffolding
├─ frontend/        single-page demo UI
├─ desktop_app/     Electron shell
├─ config/          public-safe config templates and demo configs
├─ docs/            access policy, request template, sample inputs, pages site
├─ start_app.ps1    one-click Windows launcher
└─ README.md
```

## Quick Start | 快速开始
### 1. Install Dependencies | 安装依赖
```powershell
cd E:\ctdata\radioagev2\bioage_calculator
pip install -r backend\requirements.txt
```

### 2. Run the Public Demo Locally | 本地运行公开演示版
```powershell
powershell -ExecutionPolicy Bypass -File .\start_app.ps1
```

默认启动 / Default endpoints:
- 后端 / Backend: `http://127.0.0.1:8000`
- 前端 / Frontend: `http://127.0.0.1:5500/index.html`

未设置 `BIOAGE_PRIVATE_RADIOAGE_ROOT` 时，系统会自动运行在 `demo mode`。

If `BIOAGE_PRIVATE_RADIOAGE_ROOT` is not configured, the application automatically runs in `demo mode`.

### 3. Run the Electron Shell | 运行桌面壳
```powershell
cd E:\ctdata\radioagev2\bioage_calculator\desktop_app
npm install
npm start
```

## Inputs And Outputs | 输入与输出
### Public Demo Inputs | 公开演示输入
- `docs/radiomics_sample.csv`
- `docs/radiomics_sample_local.csv`
- `docs/radiomics_samples_multi.csv`

### Public Demo Outputs | 公开演示输出
- Chest BioAge
- Global Chest BAA
- system / organ BAA profile
- longitudinal disease risk panel
- optional LLM-based interpretation via `/api/explain`

## Access To Model Assets | 模型资产访问
### For Academic Validation or Non-Commercial Collaboration | 学术验证或非商业合作
可按访问政策申请受控访问 / Controlled access may be requested according to the access policy:
- 权重访问政策 / Weight access policy: `docs/ACCESS_POLICY.md`
- 申请模板 / Request template: `docs/MODEL_REQUEST_TEMPLATE.md`

### For Commercial Use | 商业用途
商业用途、产品集成、再分发或收费服务需单独书面授权。

Commercial use, product integration, redistribution, or fee-based services require separate written authorization.

## GitHub Pages | 项目页面
本仓库可直接使用 `docs/index.html` 作为静态项目页。启用 GitHub Pages 时，将发布源指向 `docs/` 即可。

This repository can publish `docs/index.html` directly as a static project page. When enabling GitHub Pages, point the publishing source to `docs/`.

项目页内容可用于 / The project page can be used for:
- 软件介绍 / software overview
- 开源边界说明 / open-source scope explanation
- `demo mode` 说明 / `demo mode` explanation
- 投稿时的代码可用性展示 / manuscript code-availability presentation
- 访问政策与申请入口 / access-policy and request entry points

## Code Availability | 代码可用性
投稿时建议直接使用英文模板；中文说明可用于内部沟通、项目页或邮件说明。

For manuscript submission, the English template below is the recommended version. The Chinese explanation can be used for internal communication, project pages, or email notes.

示例模板 / Suggested template:

```text
Code availability:
The software code for the BioAge Calculator, including the frontend interface,
backend API framework, and desktop wrapper, is publicly available at
https://github.com/fanyoushi7-bit/ChorAge-calculator under the Apache-2.0
License. The public release provides a runnable demo mode for interface and
workflow demonstration. Pretrained model weights and restricted deployment
parameters are not included in the public repository.
```

## License And IP | 许可证与知识产权
- 代码部分采用 `Apache-2.0` / The public code is released under `Apache-2.0`
- 模型权重、正式参数包、训练数据和受限部署资源**不在 Apache-2.0 授权范围内** / model weights, production parameter bundles, training data, and restricted deployment assets are **not covered by Apache-2.0**
- 相关方法、实现或应用场景可能受专利或其他知识产权保护 / related methods, implementations, or application scenarios may be protected by patents or other intellectual-property rights

## Related Documents | 相关文档
- `docs/ACCESS_POLICY.md`
- `docs/MODEL_REQUEST_TEMPLATE.md`
- `docs/CODE_AVAILABILITY_TEMPLATE.md`
- `config/README.md`


