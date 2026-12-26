# Platform Staging - Read-only Vault policy

path "secrets/data/staging/platform/*" {
  capabilities = ["read"]
}

path "secrets/metadata/staging/platform/*" {
  capabilities = ["list"]
}
