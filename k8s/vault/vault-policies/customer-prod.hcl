# Customer Production - Read-only Vault policy

path "secrets/data/prod/customer/*" {
  capabilities = ["read"]
}

path "secrets/metadata/prod/customer/*" {
  capabilities = ["list"]
}
