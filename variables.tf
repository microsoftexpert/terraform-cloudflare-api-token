variable "token" {
  description = <<-EOT
    The API token to manage. This module creates a least-privilege token: you
    scope it with one or more policies, and may restrict it by source IP and by
    validity window. The generated token value is emitted as a sensitive output;
    the token itself is never taken as an input.

    object({
      name = string                              # human-readable token name (REQUIRED)
      status = optional(string)                  # "active" (default) | "disabled"  ("expired" is a computed state)
      policies = list(object({                   # REQUIRED, non-empty: what the token may do
        effect            = string               # "allow" | "deny"
        permission_groups = list(object({ id = string }))  # permission group ids granted/denied
        resources         = string               # JSON object string of scoped resources — use jsonencode({...})
      }))
      condition = optional(object({              # optional runtime restrictions
        request_ip = optional(object({
          in     = optional(list(string))        # allow only these IPv4/IPv6 CIDRs
          not_in = optional(list(string))        # deny these CIDRs
        }))
      }))
      expires_on = optional(string)              # RFC3339; token invalid on/after this time
      not_before = optional(string)              # RFC3339; token invalid before this time
    })

    Least-privilege guidance: grant the fewest permission_groups on the narrowest
    resources; prefer setting expires_on and an IP allowlist for automation
    tokens. Rotate tokens rather than widening an existing one.
  EOT
  type = object({
    name   = string
    status = optional(string)
    policies = list(object({
      effect            = string
      permission_groups = list(object({ id = string }))
      resources         = string
    }))
    condition = optional(object({
      request_ip = optional(object({
        in     = optional(list(string))
        not_in = optional(list(string))
      }))
    }))
    expires_on = optional(string)
    not_before = optional(string)
  })

  validation {
    condition     = length(var.token.name) > 0
    error_message = "token.name must be a non-empty token name."
  }

  validation {
    condition     = length(var.token.policies) > 0
    error_message = "token.policies must contain at least one policy — a token with no policies grants nothing."
  }

  validation {
    condition     = alltrue([for p in var.token.policies : contains(["allow", "deny"], p.effect)])
    error_message = "each policy effect must be \"allow\" or \"deny\"."
  }

  validation {
    condition     = alltrue([for p in var.token.policies : length(p.permission_groups) > 0])
    error_message = "each policy must grant at least one permission group."
  }

  validation {
    condition     = var.token.status == null ? true : contains(["active", "disabled"], var.token.status)
    error_message = "token.status, if set, must be \"active\" or \"disabled\" (\"expired\" is a computed state)."
  }
}
