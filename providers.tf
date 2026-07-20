terraform {
  required_version = ">= 1.12.0"

  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.0"
    }
  }
}

# No provider "cloudflare" {} block — the caller configures the provider and
# supplies authentication (e.g. CLOUDFLARE_API_TOKEN) out of band. This module
# never sees a credential; it takes only the per-resource scope (zone_id or
# account_id).
