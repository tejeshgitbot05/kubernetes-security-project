# Risk Production - Read-only Vault policy

path "secrets/data/prod/risk/*" {
  capabilities = ["read"]
}

path "secrets/metadata/prod/risk/*" {
  capabilities = ["list"]
}
