# BioAge Calculator

BioAge Calculator 是一个面向胸部影像生物年龄评估的公开软件框架，包含前端界面、后端 API 骨架、桌面封装和文档资源。公开版仓库默认提供 **可运行的 `demo mode`**，用于展示界面、接口和报告流程；**预训练模型权重与正式参数包不包含在公开仓库中**。

## Public Release At A Glance
- 公开代码：`frontend/`、`backend/`、`desktop_app/`、启动脚本、示例输入和文档
- 默认能力：可直接运行的 `demo mode`
- 不公开内容：模型权重、正式偏倚校正参数、正式部署配置、训练数据和受限中间结果
- 授权模式：仅在获批后通过私有目录挂载真实模型资产

## What Is Included
- 胸部 BioAge 报告界面与交互逻辑
- `FastAPI` 后端接口骨架
- Electron 桌面封装
- 示例 CSV 与调用流程
- 访问政策、申请模板和投稿用 `Code availability` 模板

## What Is Not Included
- 预训练模型权重，如 `.rds`、`.pt`、`.pkl`
- 内部偏倚校正参数与正式部署配置
- 训练数据、受限中间特征表与私有凭证
- 其他受专利、数据许可或合作协议约束的研究资产

## Run Modes
### Demo mode
公开默认模式，无需私有模型资产即可运行。

- `POST /api/compute_bioage` 返回结构兼容的**合成演示结果**
- `POST /api/calc_risk` 读取公开版风险展示配置
- 适合投稿附带代码、产品展示、接口联调和教学演示

### Authorized mode
仅面向获批的学术验证、合作研究或授权部署。

- 设置 `BIOAGE_PRIVATE_RADIOAGE_ROOT` 挂载获批的私有模型资产
- 设置 `BIOAGE_PRIVATE_CONFIG_DIR` 挂载获批的正式参数包
- 启用后，后端改为真实推理而非 demo 输出

## Repository Layout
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

## Quick Start
### 1. Install dependencies
```powershell
cd E:\ctdata\radioagev2\bioage_calculator
pip install -r backend\requirements.txt
```

### 2. Run the public demo locally
```powershell
powershell -ExecutionPolicy Bypass -File .\start_app.ps1
```

默认会启动：
- 后端：`http://127.0.0.1:8000`
- 前端：`http://127.0.0.1:5500/index.html`

未设置 `BIOAGE_PRIVATE_RADIOAGE_ROOT` 时，系统会自动运行在 `demo mode`。

### 3. Run the Electron shell
```powershell
cd E:\ctdata\radioagev2\bioage_calculator\desktop_app
npm install
npm start
```

## Inputs And Outputs
### Public demo inputs
- `docs/radiomics_sample.csv`
- `docs/radiomics_sample_local.csv`
- `docs/radiomics_samples_multi.csv`

### Public demo outputs
- Chest BioAge
- Global Chest BAA
- system / organ BAA profile
- longitudinal disease risk panel
- optional LLM-based interpretation via `/api/explain`

## Access To Model Assets
### For academic validation or non-commercial collaboration
可按访问政策申请受控访问：
- 权重访问政策：`docs/ACCESS_POLICY.md`
- 申请模板：`docs/MODEL_REQUEST_TEMPLATE.md`

### For commercial use
商业用途、产品集成、再分发或收费服务需单独书面授权。

## GitHub Pages
本仓库可直接使用 `docs/index.html` 作为静态项目页。启用 GitHub Pages 时，将发布源指向 `docs/` 即可。

项目页内容可用于：
- 软件介绍
- 开源边界说明
- `demo mode` 说明
- 投稿时的代码可用性展示
- 访问政策与申请入口

## Code Availability
投稿可直接参考：
- `docs/CODE_AVAILABILITY_TEMPLATE.md`

简版示例：

```text
Code availability:
The software code for the BioAge Calculator, including the frontend interface,
backend API framework, and desktop wrapper, is publicly available under the
Apache-2.0 License. The public release provides a runnable demo mode for
interface and workflow demonstration. Pretrained model weights and restricted
deployment parameters are not included in the public repository.
```

## License And IP
- 代码部分采用 `Apache-2.0`
- 模型权重、正式参数包、训练数据和受限部署资源**不在 Apache-2.0 授权范围内**
- 相关方法、实现或应用场景可能受专利或其他知识产权保护

## Related Documents
- `docs/ACCESS_POLICY.md`
- `docs/MODEL_REQUEST_TEMPLATE.md`
- `docs/CODE_AVAILABILITY_TEMPLATE.md`
- `config/README.md`


