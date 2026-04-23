# 权重访问政策（ACCESS POLICY）

本项目采用“公开代码 + 申请访问权重”的发布模式。

This project follows a "public code + controlled model access" release strategy.

公开仓库默认提供可运行的 `demo mode`，用于展示界面、接口和工作流；该模式不包含真实模型推理能力，也不代表正式部署输出。

The public repository includes a runnable `demo mode` for interface, API, and workflow demonstration. This mode does not provide real model inference and should not be treated as a production deployment.

## 1. 总体原则 / General Principles

本仓库公开软件代码、接口框架、前端界面、桌面封装、示例输入与文档，用于：
- 展示软件结构与功能边界；
- 支持接口对接与二次开发；
- 支持外部了解输入输出格式与集成方式。

The public repository includes software code, API scaffolding, frontend pages, desktop packaging, sample inputs, and documentation in order to:
- demonstrate the software structure and release boundary;
- support interface integration and downstream development;
- help external users understand the input, output, and integration formats.

以下内容**不直接包含在公开仓库中**：
- 预训练模型权重；
- 内部偏倚校正参数；
- 正式部署配置；
- 训练数据与受限中间结果；
- 私有密钥、访问凭证与其他受限研究资产。

The following assets are **not distributed in the public repository**:
- pretrained model weights;
- internal bias-correction parameters;
- production deployment configurations;
- training data and restricted intermediate results;
- private keys, credentials, and other restricted research assets.

## 2. 可申请访问的对象 / Who May Request Access

在符合下列条件时，我们可酌情提供受控访问：
- 学术研究用途；
- 外部独立验证；
- 非商业合作研究；
- 经双方确认的多中心验证或方法学合作。

Controlled access may be considered for:
- academic research use;
- external independent validation;
- non-commercial collaborative research;
- approved multi-center validation or methodology collaboration.

以下情形通常需要单独评估或书面协议：
- 商业用途；
- 产品集成；
- 向第三方再分发模型文件；
- 将模型或参数用于付费服务；
- 与本项目无关的二次打包或销售。

The following cases usually require separate review or a written agreement:
- commercial use;
- product integration;
- redistribution of model files to third parties;
- use of the model or parameters in paid services;
- repackaging or resale unrelated to this project.

## 3. 申请时需提供的信息 / Information Required for Requests

申请者通常需提供：
- 姓名与职称/身份；
- 单位与部门；
- 联系邮箱；
- 拟使用场景（学术 / 验证 / 合作 / 商业）；
- 拟使用的数据来源；
- 是否涉及人体数据或伦理审批；
- 是否计划发表论文、报告或产品；
- 是否接受本政策与使用限制。

Applicants are generally expected to provide:
- name and role/title;
- institution and department;
- contact email;
- intended use case (academic / validation / collaboration / commercial);
- data source to be used;
- whether human-subject data or ethics approval is involved;
- whether publications, reports, or products are planned;
- confirmation that this policy and the usage restrictions are accepted.

建议申请者直接参考 `MODEL_REQUEST_TEMPLATE.md` 提交信息。

Applicants are encouraged to use `MODEL_REQUEST_TEMPLATE.md` when preparing their request.

## 4. 使用限制 / Usage Restrictions

如获得访问权限，申请者应默认遵守以下限制：

If access is granted, the recipient is expected to follow these restrictions by default:

1. 仅限申请人本人及其申报单位内部、约定范围内使用； / Use is limited to the approved applicant, institution, and agreed scope.
2. 不得将模型权重、参数包或下载链接转交第三方； / Model weights, parameter bundles, or download links must not be shared with third parties.
3. 不得公开上传至 GitHub、网盘、模型社区或其他公共平台； / Authorized assets must not be uploaded to GitHub, cloud drives, model hubs, or other public platforms.
4. 不得在未经许可情况下用于商业产品、商业服务或收费项目； / The assets must not be used in commercial products, services, or fee-based projects without permission.
5. 不得移除版权、来源声明或使用限制说明； / Copyright notices, provenance statements, and usage restrictions must not be removed.
6. 如产生论文、报告或公开展示，应按要求引用相关论文、软件仓库或项目说明； / Publications, reports, or public presentations should cite the relevant papers, software repository, or project documentation as requested.
7. 不得将输出结果直接用作医疗诊断结论或替代专业临床判断。 / Outputs must not be presented as medical diagnoses or substitutes for professional clinical judgment.

## 5. 知识产权与专利 / Intellectual Property and Patents

- 本项目代码采用 Apache-2.0 许可证进行开源，但该许可**仅适用于仓库中明确公开的代码部分**。
- 公开版仓库中的 demo 配置、示例输出和界面展示内容，不等同于正式部署参数授权。
- 预训练模型权重、内部参数、训练数据及其他未公开资产不属于默认开源授权范围。
- 与本项目相关的部分方法、实现或应用场景可能受到已提交专利申请或其他知识产权保护。

- The project code is released under Apache-2.0, but that license **applies only to the code and assets explicitly released in this repository**.
- Demo configs, sample outputs, and interface displays in the public repository do not imply authorization to use production deployment parameters.
- Pretrained weights, internal parameters, training data, and other non-public assets are outside the default open-source license scope.
- Some methods, implementations, or application scenarios related to this project may be protected by patent filings or other intellectual-property rights.

## 6. 免责声明 / Disclaimer

本项目当前主要面向科研、方法学验证与技术展示场景。
模型输出为统计估计与研究性结果，不构成医疗建议、临床诊断或治疗依据。
使用者应自行评估其适用性，并遵守所在机构的数据、伦理与合规要求。

This project is currently intended for research, methodological validation, and technical demonstration.
The model outputs are statistical estimates for research purposes and do not constitute medical advice, clinical diagnosis, or treatment guidance.
Users are responsible for evaluating suitability and for complying with their local data, ethics, and compliance requirements.

## 7. 访问终止 / Termination of Access

若出现以下情况，项目方可终止访问权限：
- 提供虚假申请信息；
- 违反本政策或双方约定；
- 未经许可向第三方传播模型文件；
- 将模型用于未授权的商业用途；
- 出现可能损害项目知识产权、合规性或合作关系的行为。

Access may be terminated if any of the following occurs:
- false application information is provided;
- this policy or a bilateral agreement is violated;
- model files are shared with third parties without permission;
- the model is used for unauthorized commercial purposes;
- conduct arises that may harm the project's intellectual property, compliance, or collaborations.

## 8. 联系方式 / Contact

如需申请访问模型权重、参数包或合作验证，请联系项目维护者，并在邮件中说明：
- 申请单位与用途；
- 预期研究目标；
- 所需资源范围；
- 是否涉及发表、产品化或商业评估。

To request access to model weights, parameter bundles, or collaboration support, please contact the project maintainer and include:
- the requesting institution and intended use;
- the expected research goal;
- the requested resource scope;
- whether publication, productization, or commercial evaluation is involved.
