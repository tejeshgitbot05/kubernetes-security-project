# Risk Development - Read-only Vault policy

path "secrets/data/dev/risk/*" {
  capabilities = ["read"]
}

path "secrets/metadata/dev/risk/*" {
  capabilities = ["list"]
}
