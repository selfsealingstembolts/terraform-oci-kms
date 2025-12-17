resource "oci_kms_vault" "this" {
  for_each       = var.vaults
  compartment_id = var.compartment_id
  display_name   = coalesce(each.value.display_name, each.key)
  vault_type     = upper(coalesce(each.value.vault_type, "DEFAULT"))
  freeform_tags  = each.value.freeform_tags
  defined_tags   = each.value.defined_tags

  lifecycle {
    ignore_changes = [
      freeform_tags, defined_tags, display_name
    ]
  }
}
