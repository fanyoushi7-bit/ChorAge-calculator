# Public Config Notes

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
