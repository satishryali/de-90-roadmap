path "secret/data/local/*" {
  capabilities = ["create", "read", "update"]
}

path "secret/data/homeserver/*" {
  capabilities = ["create", "read", "update"]
}
