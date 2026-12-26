# Platform Development - Read-only Vault policy

path "secrets/data/dev/platform/*" {
  capabilities = ["read"]
}

path "secrets/metadata/dev/platform/*" {
  capabilities = ["list"]
}
