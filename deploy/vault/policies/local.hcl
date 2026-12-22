path "secret/metadata/" {
  capabilities = ["list"]
}

path "secret/metadata/local" {
  capabilities = ["list"]
}

path "secret/metadata/local/*" {
  capabilities = ["list", "read"]
}

path "secret/data/local/*" {
  capabilities = ["read"]
}
