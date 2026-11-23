# Agentic AI Governance Module

Blueprint for governing multi-agent orchestration and MCP tool registries with the A.I.D. Triad.

## Orchestration pattern

1. The user authenticates; the IdP issues a user token.
2. The orchestrator exchanges it (RFC 8693) for a delegation token: `sub` = user, `act.sub` = orchestrator SPIFFE ID.
3. For each sub-agent the orchestrator requests a narrower exchange. The sub-agent's SPIFFE ID nests under `act`, scope shrinks to the subtask, and TTL is 300 s or less.
4. Every tool call goes through the gateway, which verifies the chain and calls the OPA policy in `policies/`.

Rules: scopes only narrow down the chain; a sub-agent never receives more than its parent; chains deeper than three actors are rejected; tokens are never persisted in prompts or memory stores.

## MCP registry

Maintain a registry entry for every MCP server and tool:

| Field | Purpose |
|---|---|
| `tool`, `server`, `owner` | Accountability |
| `risk` (low / medium / high) | Maps to execution tier |
| `required_scope` | Input to triple intersection |
| `firewall_profile` | Reference into `policies/mcp-tool-firewall-schema.yaml` |
| `data_classes` | Drives PII redaction |
| `approved_agents` | Agent_Auth source |

Unregistered tools are denied by default. New tools enter at `high` risk until reviewed.

## Observability

Emit one OpenTelemetry span per decision with `initiator_sub`, `actor_chain`, `tool`, `tier`, `decision` and `policy_version`. This gives an audit trail that answers who asked, which agents acted, and what was allowed.
