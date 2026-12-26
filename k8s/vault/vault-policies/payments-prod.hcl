# Payments Production - Read-only Vault policy

path "secrets/data/prod/payments/*" {
  capabilities = ["read"]
}

path "secrets/metadata/prod/payments/*" {
  capabilities = ["list"]
}
