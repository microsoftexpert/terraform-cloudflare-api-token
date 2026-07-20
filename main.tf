# ── Keystone: a least-privilege API token ──────────────────────────────────────
# This is a user-scoped resource: it takes neither zone_id nor account_id.
# The generated secret is never an input; it surfaces only as a sensitive output.
resource "cloudflare_api_token" "this" {
  name       = var.token.name
  status     = try(var.token.status, null)
  policies   = var.token.policies
  condition  = try(var.token.condition, null)
  expires_on = try(var.token.expires_on, null)
  not_before = try(var.token.not_before, null)
}
