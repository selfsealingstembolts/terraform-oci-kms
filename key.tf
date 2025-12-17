locals {
  vault_keys = flatten([
    for vault_key, vault in var.vaults : [
      for key_key, key in vault.keys : {
        vault_key           = vault_key
        management_endpoint = oci_kms_vault.this[vault_key].management_endpoint
        key_key             = key_key
        key                 = key
      }
    ]
  ])
}

resource "oci_kms_key" "this" {
  for_each = tomap({
    for key in local.vault_keys : "${key.vault_key}_${key.key_key}" => key
  })
  compartment_id           = var.compartment_id
  display_name             = coalesce(each.value.key.display_name, each.key)
  management_endpoint      = each.value.management_endpoint
  is_auto_rotation_enabled = coalesce(each.value.key.is_auto_rotation_enabled, false)
  protection_mode          = upper(coalesce(each.value.key.protection_mode, "HSM"))

  freeform_tags = each.value.key.freeform_tags
  defined_tags  = each.value.key.defined_tags

  key_shape {
    algorithm = upper(coalesce(each.value.key.key_shape.algorithm, "AES"))
    length    = coalesce(each.value.key.key_shape.length, 32)
  }

  dynamic "auto_key_rotation_details" {
    for_each = each.value.key.is_auto_rotation_enabled != null ? [1] : []
    content {
      last_rotation_message     = each.value.key.auto_key_rotation_details.last_rotation_message
      last_rotation_status      = each.value.key.auto_key_rotation_details.last_rotation_status
      rotation_interval_in_days = each.value.key.auto_key_rotation_details.rotation_interval_in_days
      time_of_last_rotation     = each.value.key.auto_key_rotation_details.time_of_last_rotation
      time_of_next_rotation     = each.value.key.auto_key_rotation_details.time_of_next_rotation
      time_of_schedule_start    = each.value.key.auto_key_rotation_details.time_of_schedule_start
    }
  }

  lifecycle {
    precondition {
      condition     = contains(["AES", "RSA", "ECDSA"], upper(each.value.key.key_shape.algorithm))
      error_message = format("Invalid algorithm: %s. Must be one of 'AES', 'RSA', or 'ECDSA'", upper(each.value.key.key_shape.algorithm))
    }

    ignore_changes = [
      freeform_tags, defined_tags, display_name
    ]
  }

  depends_on = [
    oci_kms_vault.this
  ]

}
