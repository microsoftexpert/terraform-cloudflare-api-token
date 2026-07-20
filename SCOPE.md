# SCOPE.md — terraform-cloudflare-api-token

## Design intent

Manage a single, least-privilege Cloudflare API token as a standalone primitive.
The module makes the caller enumerate exactly what the token may do (policies of
permission groups scoped to resources) and optionally bounds it by source IP and
validity window. The generated secret is emitted only as a sensitive output and
is never accepted as an input.

## In scope

- `cloudflare_api_token.this` — one API token (single keystone; user-scoped).

## Out of scope / consumed by id

- Permission group ids — looked up from Cloudflare's permission-groups catalog (a data source), not created here.
- The resources a token is scoped to (zones/accounts) — referenced by id inside the policy `resources` string.
- Secret storage — the emitted `value` is captured out of band into a secrets manager.

## Consumes

| Input | Type | Source module |
|---|---|---|
| token | object({ name, status?, policies[], condition?, expires_on?, not_before? }) | caller (permission group ids + resource scope) |

## 🔑 Required Cloudflare API Token Permissions

- API Tokens Read
- API Tokens Write

## Cloudflare Prerequisites

- The credential creating this token needs User API Tokens Write.
- The permission group ids to grant (from the permission-groups data source or dashboard).

## Emits

| Output | Description | Consumed by |
|---|---|---|
| id | Token identifier (not the secret) | audit / rotation |
| name | Token name | audit |
| status | Token status | posture checks |
| value | Sensitive token secret (write-once) | secrets manager (out of band) |
| issued_on / last_used_on | Timestamps | audit |

## Provider gotchas

- User-scoped: the resource takes neither `zone_id` nor `account_id`; scope lives inside each policy's `resources` string.
- `value` is returned only at creation and is unrecoverable afterward; the module marks it `sensitive`.
- `policies[].resources` is a JSON object string — build it with `jsonencode({...})`.
- `policies` and `permission_groups` are lists; `status` may be `active`/`disabled` (`expired` is computed).

## Design decisions

- Per this module suite's secure-by-default convention, the token secret is never an input and is emitted only as a `sensitive` output; validations require at least one policy and at least one permission group per policy so a do-nothing token cannot be created.
- Per this suite's typing convention, `resources` is accepted as a string mirroring the provider, with `jsonencode` used caller-side for type safety; policy `effect` and `status` are enum-validated.
- Per this suite's identity convention, the token `id` (not the secret) is emitted first for audit and rotation.
- No universal tail: `cloudflare_api_token` has neither a `tags` nor a `timeouts` field, and none is added.
