variable "compartment_id" {
  type        = string
  description = "The OCID of the compartment to create resources in."
}

variable "vaults" {
  default     = {}
  description = "The object containing the configuration for a KMS vault."
  type = map(object({
    display_name  = optional(string)
    vault_type    = optional(string)
    freeform_tags = optional(map(any), {})
    defined_tags  = optional(map(any), {})
    keys = map(object({
      display_name             = optional(string)
      management_endpoint      = optional(string)
      is_auto_rotation_enabled = optional(bool)
      protection_mode          = string
      key_shape                = object({ algorithm = optional(string), length = optional(number) })
      auto_key_rotation_details = optional(object({
        last_rotation_message     = optional(string)
        last_rotation_status      = optional(string)
        rotation_interval_in_days = optional(number)
        time_of_last_rotation     = optional(string)
        time_of_next_rotation     = optional(string)
        time_of_schedule_start    = optional(string)
      }))
      freeform_tags = optional(map(any), {})
      defined_tags  = optional(map(any), {})
    }))
  }))
}
