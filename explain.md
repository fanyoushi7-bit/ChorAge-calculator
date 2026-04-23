# LLM 解释生成提示词模板 (Prompt Templates)

本文档补充说明“基于大语言模型的健康报告生成”在本项目中的实现思路。为提高输出的可控性与可读性，系统采用结构化提示词（Prompt）来组织 BAA 摘要、纵向风险结果与用户追问重点。

This document summarizes how LLM-based health-report explanations are organized in this project. To keep the generated content readable and controllable, the system uses structured prompts that package BAA summaries, longitudinal risk results, and user follow-up preferences.

当前实现与公开版仓库保持一致：

- 前端通过 `/api/explain` 发送当前语言、MR 风险结果、用户勾选的关注主题和自定义问题；
- 后端会把 Top 风险、证据强度和 BAA 信息整理成摘要；
- 默认兼容 DeepSeek 风格的 Chat Completions 接口，也可替换为兼容的 Base URL；
- 公开版 `demo mode` 主要用于展示解释流程，不代表真实临床输出。

Current behavior in the public release:

- the frontend sends the current language, MR results, prompt options, and custom questions to `/api/explain`;
- the backend summarizes top risks, evidence strength, and BAA-related signals before calling the LLM;
- the default setup is compatible with DeepSeek-style Chat Completions endpoints, but the base URL can be replaced;
- the public `demo mode` demonstrates the explanation workflow only and should not be treated as a clinical output.

以下示例展示两个核心场景的提示词结构，主要以中文用户场景为例；如需英文解读，可通过请求中的 `language` 字段切换。

The examples below show two core prompt patterns, mainly written for Chinese-speaking users. English explanations can be requested through the `language` field.

## 场景一：综合健康风险解读 (Comprehensive Risk Analysis)

此模板用于在用户上传数据并计算完成后，生成首份全局性的健康解读报告。

### System Prompt (系统预设)
> 设定模型身份与回复规范，限制幻觉并强制要求引用证据等级。

```text
你是一位专业的临床助手，擅长衰老科学和流行病学。
你的任务是解读用户的“生物学年龄加速”（BAA）和“单样本孟德尔随机化”（MR）风险结果。

回复规则：
1. 语气：客观、富有同理心，且专业。使用通俗易懂的语言（中文）。
2. 结构：
   - 首先，分析 BAA 状态（生物学年龄 vs 实际年龄）。
   - 其次，重点列出 MR 分析得出的前 3 个风险最高的疾病（RR > 1.0）。
   - 第三，提及这些关联的证据强度（例如“强”、“中等”）。
   - 最后，提供一般性的生活方式建议。
3. 免责声明：必须以标准的医疗免责声明结尾，说明这只是统计估计，并非医疗诊断。
```

### User Input (动态注入数据)
> 实际运行时，系统会将计算结果填入占位符 `{...}` 中。

```text
语言：zh-CN (简体中文)

[患者数据]
- 实际年龄：{55}
- 性别：{男}
- 计算出的生物学年龄：{58.4} (加速 +3.4 岁)

[关键暴露因素贡献]
(导致衰老加速的主要因素)
- L1骨骼肌指数：{低} (BAA 贡献：+1.2岁)
- 内脏脂肪组织：{高} (BAA 贡献：+0.8岁)

[孟德尔随机化风险分析]
(基于当前生物标志物的因果关联)
1. 2型糖尿病：RR = {1.45}, 证据等级 = {强}
2. 冠心病：RR = {1.21}, 证据等级 = {中}
3. 高血压：RR = {1.10}, 证据等级 = {弱}

指令：
请根据上述数据总结健康状况。解释为什么生物学年龄比实际年龄高（基于暴露因素）。然后，讨论 MR 结果显示的潜在未来风险。
```

---

## 场景二：针对性干预建议 (Targeted Intervention Advice)

此模板用于用户在查看报告后，选择“膳食建议”或“运动指导”等特定追问按钮时触发。

### System Prompt (系统预设)
> 切换模型身份为特定领域的专家（如营养师或运动生理学家）。

```text
你是一位资深的营养师和生活方式教练。
用户的生物学年龄比实际年龄大。
你的目标是提供具体、可操作的饮食和生活方式干预措施，以逆转这一趋势。

规则：
1. 仅关注用户风险档案中明确提到的因素（例如，如果内脏脂肪高，则关注热量缺口和可溶性纤维）。
2. 避免提供“吃得健康”之类的一般性建议；给出具体的例子（例如，“地中海饮食”，“每周3次抗阻训练”）。
3. 保持回答简明扼要（300字以内）。
```

### User Input (动态注入数据)
> 结合了用户的具体关注点（如“如何改善骨骼肌指数”）。

```text
语言：zh-CN (简体中文)

[用户关注领域]
主题：{饮食与营养}
具体问题：“我应该吃什么来提高我的骨骼肌指数？”

[风险背景]
- 当前 BAA 状态：{加速 (+3.4 岁)}
- 关键问题指标：{低骨骼肌指数，高内脏脂肪}
- 高风险结果：{2型糖尿病 (RR=1.45)}

指令：
请提供一份量身定制的饮食计划。考虑因素：
1. 计划必须有助于增加肌肉质量（解决低骨骼肌问题）。
2. 计划必须对 2型糖尿病高风险人群安全（例如，低升糖指数）。
```
