output "kms_vault_ids" {
  description = "Vault IDs"
  value = {
    for vault in oci_kms_vault.this :
    vault.display_name => vault.id
  }
}

output "kms_vault_management_endpoints" {
  description = "Vault management endpoints"
  value = {
    for vault in oci_kms_vault.this :
    vault.display_name => vault.management_endpoint
  }
}

output "kms_key_ids" {
  description = "Key IDs"
  value = {
    for key in oci_kms_key.this :
    key.display_name => key.id
  }
}
