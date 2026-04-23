# Public Config Notes | 公开配置说明

This `config/` directory in the public repository only contains:

- demo-safe example files;
- public risk-display scaffolding;
- placeholders that document the expected structure.

It does **not** contain:

- pretrained model weights;
- production bias-correction bundles;
- restricted deployment configurations;
- private credentials.

For approved academic validation or private deployment, point
`BIOAGE_PRIVATE_CONFIG_DIR` to a separate non-public directory that contains the
authorized parameter files.

---

本公开仓库中的 `config/` 目录仅包含：

- 可安全公开的 demo 示例文件；
- 用于风险展示的公开配置骨架；
- 说明正式配置结构的占位模板。

其中 **不包含**：

- 预训练模型权重；
- 正式偏倚校正参数包；
- 受限部署配置；
- 私有凭证或密钥。

如需在获批的学术验证或私有部署环境中启用正式参数，请将
`BIOAGE_PRIVATE_CONFIG_DIR` 指向一个独立的非公开目录，并在该目录中放置经授权的参数文件。
