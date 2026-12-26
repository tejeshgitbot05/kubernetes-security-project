# Payments Staging - Read-only Vault policy

path "secrets/data/staging/payments/*" {
  capabilities = ["read"]
}

path "secrets/metadata/staging/payments/*" {
  capabilities = ["list"]
}
