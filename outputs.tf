output "id" {
  description = "Identifier of the API token (primary cross-module reference; NOT the secret value)."
  value       = cloudflare_api_token.this.id
}

output "name" {
  description = "The API token name."
  value       = cloudflare_api_token.this.name
}

output "status" {
  description = "Token status (active | disabled | expired)."
  value       = cloudflare_api_token.this.status
}

output "value" {
  description = "The generated token secret. Sensitive — capture it out of band (e.g. into a secrets manager); it cannot be retrieved again after creation."
  value       = cloudflare_api_token.this.value
  sensitive   = true
}

output "issued_on" {
  description = "When the token was created."
  value       = cloudflare_api_token.this.issued_on
}

output "last_used_on" {
  description = "When the token was last used (provider-computed)."
  value       = cloudflare_api_token.this.last_used_on
}
