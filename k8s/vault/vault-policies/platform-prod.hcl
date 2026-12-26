# Platform Production - Read-only Vault policy

path "secrets/data/prod/platform/*" {
  capabilities = ["read"]
}

path "secrets/metadata/prod/platform/*" {
  capabilities = ["list"]
}
