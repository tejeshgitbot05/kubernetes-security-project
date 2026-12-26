# Customer Development - Read-only Vault policy

path "secrets/data/dev/customer/*" {
  capabilities = ["read"]
}

path "secrets/metadata/dev/customer/*" {
  capabilities = ["list"]
}
