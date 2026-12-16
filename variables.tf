variable "logic_app_action_https" {
  description = <<EOT
Map of logic_app_action_https, attributes below
Required:
    - logic_app_id
    - method
    - name
    - uri
Optional:
    - body
    - headers
    - queries
    - run_after (block):
        - action_name (required)
        - action_result (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    logic_app_id = string
    method       = string
    name         = string
    uri          = string
    body         = optional(string)
    headers      = optional(map(string))
    queries      = optional(map(string))
    run_after = optional(list(object({
      action_name   = string
      action_result = string
    })))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.logic_app_action_https : (
        can(regex("^(/[^/]+/[^/]+)+$", v.logic_app_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.logic_app_action_https : (
        v.run_after == null || alltrue([for item in v.run_after : (contains(["Succeeded", "Failed", "Skipped", "TimedOut"], item.action_result))])
      )
    ])
    error_message = "must be one of: \"Succeeded\", \"Failed\", \"Skipped\", \"TimedOut\""
  }
  # Note: 1 additional provider-side validator is enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

