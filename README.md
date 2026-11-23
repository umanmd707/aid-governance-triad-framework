# A.I.D. Governance Triad Framework

> Personal project. The views and experience here are my own and do not represent my employer or any other organization. Reference material for education, not production advice.

A vendor-neutral Zero Trust reference architecture for governing autonomous AI agents: **A**ttested Identity, **I**ntent & Integrity Verification, **D**ynamic Authority Scoping.

Built on open standards: OAuth 2.0 Token Exchange (RFC 8693), OIDC and SPIFFE, Open Policy Agent (Rego), Model Context Protocol (MCP), and OpenTelemetry. It applies to multi-cloud agents, enterprise data lakes and distributed APIs. A Microsoft Fabric and Azure reference implementation is included separately.

Author: Uman Ahmed Mohammed, Enterprise Solutions Architect
Newsletter: [BLISS Systems Thinking](https://lnkd.in/eHvCScwa) | LinkedIn: https://www.linkedin.com/in/umanmohammed/ | Repository: https://github.com/umanmd707/aid-governance-triad-framework

## The problem

Legacy IAM assumes deterministic callers: a service account does what its code does. An agent chooses its own actions at runtime, from natural language, and can be steered by content it reads. Giving that agent a shared service principal creates a confused deputy: it holds broad authority, and nothing ties its actions back to the human who asked.

## The three pillars

| Pillar | Control | Standards |
|---|---|---|
| **A - Attested Identity** | No shared service principals. Every call carries a delegation chain: Human Initiator, Orchestrator Agent, Sub-Agent or MCP Tool. | RFC 8693 (`sub` + nested `act`), OIDC, SPIFFE |
| **I - Intent & Integrity** | Context hygiene against indirect prompt injection, deterministic tool firewall (read-only SQL AST validation), salted SHA-256 PII redaction on egress, behavioral attestation. | MCP, OpenTelemetry |
| **D - Dynamic Authority** | Ephemeral JIT tokens (300 s TTL or less), permissions = User_Auth ∩ Agent_Auth ∩ Task_Scope, risk-adaptive execution. | OPA / Rego |

### Risk-adaptive execution matrix

| Tier | Typical action | Control |
|---|---|---|
| 1 - Auto-approve | Low-risk reads | Token and scope check only |
| 2 - Policy check | Governed data queries | Tier 1 plus prompt shield, SQL AST, PII redaction |
| 3 - Human-in-the-loop | Writes, external sends, bulk export | Tier 2 plus fresh approval from a human who is not the initiator |

## Control plane

```
 Human ──► Orchestrator Agent ──► Sub-Agent ──► MCP Tool Call
 (sub)         (act)               (act.act)
                    │
                    ▼
 ┌───────────────────────────────────────────────────────────┐
 │               A.I.D. RUNTIME CONTROL PLANE                │
 │  [A] Verify chain      [I] Prompt shield, SQL AST,        │
 │      sub + act,            PII redaction, behavior        │
 │      SPIFFE IDs                                           │
 │  [D] OPA decision: TTL <= 300s, User ∩ Agent ∩ Task,      │
 │      tier 1 / 2 / 3                                       │
 │  OpenTelemetry: one span per decision                     │
 └───────────────────────────────────────────────────────────┘
                    │
                    ▼
      Data lakes · Warehouses · APIs · SaaS
```

## Quickstart

Install [OPA](https://www.openpolicyagent.org/docs/latest/#running-opa), then from the repo root:

```bash
opa check policies/ --strict
opa eval -d policies/ -i examples/sample-opa-input.json "data.aid.dynamic_authority.decision" -f pretty
```

The sample payload returns `allow: true` at tier `policy_check`. Edit `examples/sample-opa-input.json` to see denials:

- Set `exp` to `1790000700` (TTL of 700 s) and `deny_reasons` contains `token_ttl_exceeds_300s`.
- Set `request.scope` to `sql:read:finance` (allowed for the user, not in the task scope) and you get `scope_outside_triple_intersection`.
- Set `request.risk` to `high` and you get `hitl_approval_missing` until an approval from a different human is added.

## Repository layout

| Path | Contents |
|---|---|
| `policies/opa-dynamic-authority.rego` | Delegation chain, TTL, triple intersection, HITL gate |
| `policies/mcp-tool-firewall-schema.yaml` | Prompt shield, SQL AST and PII egress spec |
| `modules/agentic-ai-governance/` | Multi-agent orchestration and MCP registry blueprint |
| `modules/data-platform-governance/` | Cross-cloud lakehouse blueprint |
| `implementations/microsoft-data-stack/` | Fabric, Entra Agent ID, APIM, Purview reference |
| `examples/` | Test payload for `opa eval` |
| `docs/` | Companion LinkedIn article |

## 30-60-90 day adoption roadmap

**Days 1-30: see and stop sharing.** Inventory every agent, MCP server and credential it uses. Replace shared service principals with per-agent identities. Turn on OpenTelemetry for tool calls.
**Days 31-60: constrain.** Put a gateway in front of MCP servers. Deploy the firewall spec in monitor mode, then enforce. Issue JIT tokens with a 300 s TTL and move one workload to the OPA policy.
**Days 61-90: govern by risk.** Classify tools into the three tiers. Wire human approval for tier 3. Review denial telemetry weekly and tune scopes and baselines.

## Status and scope

The policy and schema are reference artifacts. Treat them as a starting point to adapt and test against your own identity provider, token format and tool catalog before production use.

## Citation

```bibtex
@misc{mohammed2026aid,
  author       = {Uman Ahmed Mohammed},
  title        = {The A.I.D. Governance Triad Framework: Attested Identity, Intent and Integrity Verification, Dynamic Authority Scoping for AI Agents},
  year         = {2026},
  howpublished = {DATA BASH '26 lightning talk, \url{https://github.com/umanmd707/aid-governance-triad-framework}},
  note         = {Vendor-neutral Zero Trust reference architecture}
}
```

## Disclaimer

This project reflects my personal views and experience. It is not affiliated with, endorsed by, or representative of my employer or any other organization or professional body I am associated with.

It is a reference architecture for education and discussion. It is not production, security, legal, or compliance advice. The policies, schemas, and code are examples: test and adapt them to your own environment and requirements before any use, and rely on your own qualified advisers for decisions.

The material is provided "as is", without warranty, under the MIT License. I take on no obligation to provide support, maintenance, updates, or responses. Issues and pull requests are welcome but are handled on a best-effort basis, with no promised timeline. Product and company names are trademarks of their owners, used for identification only; no endorsement is implied.

## License

MIT. See [LICENSE](LICENSE).
