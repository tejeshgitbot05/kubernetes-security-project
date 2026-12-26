# Risk Staging - Read-only Vault policy

path "secrets/data/staging/risk/*" {
  capabilities = ["read"]
}

path "secrets/metadata/staging/risk/*" {
  capabilities = ["list"]
}
