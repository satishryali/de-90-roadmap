path "secret/metadata/" {
  capabilities = ["list"]
}

path "secret/metadata/homeserver" {
  capabilities = ["list"]
}

path "secret/metadata/homeserver/*" {
  capabilities = ["list", "read"]
}

path "secret/data/homeserver/*" {
  capabilities = ["read"]
}
