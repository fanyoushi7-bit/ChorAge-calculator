# 模型访问申请模板（MODEL REQUEST TEMPLATE）

建议申请者将以下信息整理后，通过邮件发送给项目维护者。

Applicants are encouraged to organize the following information and send it to the project maintainer by email.

---

## 1. 申请人基本信息 / Applicant Information

- 姓名 / Name:
- 职位 / 身份 / Position or Role:
- 单位 / Institution:
- 部门 / 实验室 / Department or Lab:
- 联系邮箱 / Contact Email:
- 所在国家 / 地区 / Country or Region:

## 2. 申请类型 / Request Type

请选择其一或多项 / Select one or more:
- [ ] 学术研究 / Academic research
- [ ] 外部独立验证 / External independent validation
- [ ] 多中心合作 / Multi-center collaboration
- [ ] 方法学研究 / Methodology research
- [ ] 商业评估 / Commercial evaluation
- [ ] 产品集成 / Product integration
- [ ] 其他 / Other:

## 3. 拟申请访问的资源 / Requested Resources

请说明需要哪些内容 / Please specify which resources are requested:
- [ ] 预训练模型权重 / Pretrained model weights
- [ ] 偏倚校正参数 / Bias-correction parameters
- [ ] 推理所需配置文件 / Inference configuration files
- [ ] 授权部署所需私有配置目录 / Private config directory for authorized deployment
- [ ] 示例部署说明 / Example deployment guidance
- [ ] 其他 / Other:

## 4. 拟使用场景说明 / Intended Use

请简要说明 / Please briefly describe:
1. 你的研究或项目目标是什么？ / What is the goal of your research or project?
2. 你计划如何使用该模型？ / How do you plan to use the model?
3. 预期输出是什么（论文、验证报告、内部评估、产品原型等）？ / What outputs do you expect (paper, validation report, internal evaluation, prototype, etc.)?

可参考如下格式 / You may use the following format:

- 项目/研究题目 / Project or Study Title:
- 使用目的 / Purpose:
- 预期成果 / Expected Outputs:
- 时间周期 / Timeline:

## 5. 数据来源与合规情况 / Data Source and Compliance

请说明 / Please provide:
- 数据类型（如胸部 CT radiomics、血液指标、体成分数据等） / Data type (for example chest CT radiomics, hematology, body composition):
- 数据来源 / Data source:
- 是否为内部数据 / 公共数据 / 合作数据 / Internal, public, or collaborative data:
- 是否涉及人体受试者数据 / Whether human-subject data are involved:
- 是否已获得伦理审批或豁免 / Whether ethics approval or exemption has been obtained:
- 是否符合所在机构的数据管理要求 / Whether the data use complies with your institutional requirements:

## 6. 是否涉及公开传播 / Public Dissemination

请说明是否计划 / Please indicate whether you plan to:
- 发表论文或会议摘要 / Publish a paper or conference abstract:
- 制作公开报告或演示 / Prepare a public report or demo:
- 用于对外产品演示 / Use the model for external product demonstrations:
- 集成到商业系统或收费服务中 / Integrate it into a commercial system or paid service:

如是，请补充说明 / If yes, please add details.

## 7. 使用承诺 / Usage Commitments

请确认以下事项 / Please confirm the following:
- [ ] 我理解公开仓库不包含模型权重与受限参数。 / I understand that the public repository does not include model weights or restricted parameters.
- [ ] 我理解公开仓库中的 demo mode 仅用于展示流程，不代表真实模型推理能力。 / I understand that the public demo mode is for workflow demonstration only and does not represent real model inference.
- [ ] 我承诺仅在获批范围内使用所提供资源。 / I will use the provided assets only within the approved scope.
- [ ] 我不会将模型文件、参数包或下载链接转交第三方。 / I will not share model files, parameter bundles, or download links with third parties.
- [ ] 我不会未经许可将模型用于商业产品、商业服务或再分发。 / I will not use the model for commercial products, commercial services, or redistribution without permission.
- [ ] 如有论文、报告或公开成果，我愿意按要求进行引用与致谢。 / I agree to provide citations and acknowledgements as requested in any paper, report, or public output.
- [ ] 我理解模型输出仅用于科研或技术验证，不构成医疗诊断依据。 / I understand that the model outputs are for research or technical validation only and do not constitute clinical diagnosis.

## 8. 附加说明 / Additional Information

如有以下内容，也请一并提供 / If available, please also include:
- 个人主页 / 实验室主页 / Personal or lab website:
- Google Scholar / ORCID:
- 相关论文或项目链接 / Related papers or project links:
- 合作单位说明 / Collaboration notes:
- 其他补充信息 / Other additional information:

---

## 邮件标题建议 / Suggested Email Subject

可使用如下邮件标题，便于归档 / Suggested subject line for easier tracking:

```text
[Model Access Request] BioAge Calculator - Name - Institution - Purpose
```

## 邮件正文建议 / Suggested Opening Paragraph

可在邮件正文开头附上一段简要说明 / You may open the email with a short paragraph such as:

```text
您好，我们希望申请 BioAge Calculator 项目的预训练模型权重访问权限，
用于[学术研究/外部验证/合作评估]。以下为申请信息与用途说明。

Hello, we would like to request access to the pretrained model weights for the
BioAge Calculator project for [academic research / external validation /
collaborative evaluation]. Below is our request information and intended use.
```
