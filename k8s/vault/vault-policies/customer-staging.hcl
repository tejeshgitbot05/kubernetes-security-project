# Customer Staging - Read-only Vault policy

path "secrets/data/staging/customer/*" {
  capabilities = ["read"]
}

path "secrets/metadata/staging/customer/*" {
  capabilities = ["list"]
}
