# Payments Development - Read-only Vault policy

path "secrets/data/dev/payments/*" {
  capabilities = ["read"]
}

path "secrets/metadata/dev/payments/*" {
  capabilities = ["list"]
}
