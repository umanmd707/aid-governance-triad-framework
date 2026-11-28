# A.I.D. Governance Triad Framework

> [!IMPORTANT]
> **INDEPENDENT PROFESSIONAL REFERENCE ARCHITECTURE**
>
> The A.I.D. Governance Triad Framework is an independent personal research and professional initiative for education, architectural discussion and technical evaluation. It is not a validated production solution or certified security framework. No employer, institutional or technology-provider affiliation, sponsorship or endorsement is implied.

A vendor-neutral Zero Trust reference architecture for governing autonomous AI agents: **A**ttested Identity, **I**ntent & Integrity Verification, **D**ynamic Authority Scoping.

The framework draws on open standards, protocols and technologies, including OAuth 2.0 Token Exchange (RFC 8693), OIDC, SPIFFE, Open Policy Agent (Rego), Model Context Protocol (MCP) and OpenTelemetry. It explores governance patterns for multi-cloud agents, enterprise data lakes and distributed APIs. A Microsoft Fabric and Azure reference architecture blueprint is included separately.

**Author:** Uman Ahmed Mohammed, Enterprise Solutions Architect  
**Newsletter:** [BLISS Systems Thinking](https://lnkd.in/eHvCScwa) | [LinkedIn](https://www.linkedin.com/in/umanmohammed/) | [Repository](https://github.com/umanmd707/aid-governance-triad-framework)

## The problem

Traditional IAM policies often govern identities and permissions without explicitly accounting for the dynamic actions an AI agent selects at runtime. An agent can interpret natural language, choose tools and be influenced by untrusted content it reads. Giving that agent a broadly privileged shared service principal without task-level authorization or delegation context can create confused-deputy risks and weaken accountability to the human initiator.

A.I.D. proposes connecting identity, intent and authority at the point of action, rather than relying on authentication alone.

## The three pillars

| Pillar | Proposed architectural controls | Relevant standards and technologies |
|---|---|---|
| **A — Attested Identity** | Prefer dedicated agent identities over broadly shared service principals. Preserve verifiable delegation context from the human initiator through the orchestrator, sub-agent and tool invocation, where supported. | RFC 8693 (`sub` and nested `act`), OIDC, SPIFFE |
| **I — Intent & Integrity Verification** | Context hygiene against indirect prompt injection, deterministic tool firewall (read-only SQL AST validation), illustrative salted SHA-256 PII pseudonymization on egress, and behavioral attestation. | MCP, OpenTelemetry |
| **D — Dynamic Authority Scoping** | Ephemeral just-in-time tokens with a proposed maximum TTL of 300 seconds; permissions constrained by the intersection of `User_Auth`, `Agent_Auth` and `Task_Scope`; risk-adaptive execution. | OPA / Rego |

The controls and thresholds are proposed framework design choices, not requirements imposed by the referenced standards. Hashing alone does not guarantee anonymization or adequate protection of personal data. Prompt-injection controls reduce risk but do not establish that an agent is immune to manipulation.

### Illustrative risk-adaptive execution matrix

| Tier | Typical action | Proposed control |
|---|---|---|
| 1 — Auto-approve | Low-risk reads | Token and scope checks |
| 2 — Policy check | Governed data queries | Tier 1 plus prompt shield, SQL AST validation and PII egress controls |
| 3 — Human-in-the-loop | Writes, external sends, bulk export | Tier 2 plus fresh approval from a human who is not the initiator |

The tier assignments are illustrative and should be adapted to the organization's data sensitivity, threat model and approval requirements.

## Control plane

The following conceptual diagram illustrates the proposed delegation and runtime control flow. It does not imply that all referenced controls have been integrated or deployed.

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

The token lifetime and telemetry pattern shown are illustrative design choices. Delegation claims require appropriate issuance, cryptographic verification and trust validation; the presence of a claim alone does not establish identity attestation.

## Quickstart

The repository includes an illustrative OPA policy and sample input for local evaluation. Install [OPA](https://www.openpolicyagent.org/docs/latest/#running-opa), then run the following commands from the repository root:

```bash
opa check policies/ --strict
opa eval -d policies/ -i examples/sample-opa-input.json "data.aid.dynamic_authority.decision" -f pretty
```

The expected result for the supplied sample payload is `allow: true` at tier `policy_check`. Modify a copy of `examples/sample-opa-input.json` to explore the following expected denial conditions:

- Set `exp` to `1790000700` (TTL of 700 seconds for the supplied sample) to trigger `token_ttl_exceeds_300s`.
- Set `request.scope` to `sql:read:finance` (allowed for the user but outside the task scope) to trigger `scope_outside_triple_intersection`.
- Set `request.risk` to `high` to trigger `hitl_approval_missing` until an approval from a different human is supplied.

These are illustrative policy-evaluation examples, not end-to-end security tests or evidence of production validation.

## Repository layout

| Path | Contents |
|---|---|
| [`policies/opa-dynamic-authority.rego`](policies/opa-dynamic-authority.rego) | Delegation chain, TTL, triple intersection and human-approval gate |
| [`policies/mcp-tool-firewall-schema.yaml`](policies/mcp-tool-firewall-schema.yaml) | Proposed prompt shield, SQL AST and PII egress specifications |
| [`modules/agentic-ai-governance/`](modules/agentic-ai-governance/) | Multi-agent orchestration and MCP registry blueprint |
| [`modules/data-platform-governance/`](modules/data-platform-governance/) | Cross-cloud lakehouse blueprint |
| [`implementations/microsoft-data-stack/`](implementations/microsoft-data-stack/) | Fabric, Entra Agent ID, APIM and Purview reference blueprint |
| [`examples/`](examples/) | Sample policy-evaluation payload |
| [`docs/`](docs/) | Companion LinkedIn article |

## Illustrative 30–60–90 day adoption roadmap

This roadmap is a proposed evaluation and adoption sequence, not a committed delivery schedule. Timing and implementation depend on organizational readiness, risk and validation results.

**Days 1–30: Establish visibility and identity boundaries.** Inventory agents, MCP servers and the credentials they use. Evaluate replacing broadly shared service principals with dedicated agent identities. Assess telemetry coverage for tool calls using OpenTelemetry.

**Days 31–60: Constrain authority.** Evaluate an MCP gateway and the proposed firewall controls in monitor mode before considering enforcement. Assess short-lived just-in-time tokens, using the framework's proposed 300-second maximum TTL as a starting point. Pilot the OPA policy with a suitably bounded workload.

**Days 61–90: Govern by risk.** Classify tools using the proposed risk tiers. Evaluate independent human approval for Tier 3 actions. Review denial telemetry and refine scopes, thresholds and baselines before broader adoption.

## Status and scope

A.I.D. is a reference architecture with illustrative policies, schemas, sample inputs and implementation blueprints. These artifacts are starting points for technical evaluation, not a complete deployable security platform.

The sample policy does not by itself establish trusted token issuance or verification, enforce all tool-level controls, or provide end-to-end security assurance. Integration with identity providers, gateways, policy enforcement points, telemetry systems and approval workflows requires separate design, testing and validation. No production deployment, measured security effectiveness, certification or compliance outcome is claimed by this repository.

## Citation

If you reference the framework in research, technical publications or presentations, please cite the repository and identify the version or commit used where relevant.

```bibtex
@misc{mohammed2026aid,
  author       = {Uman Ahmed Mohammed},
  title        = {The A.I.D. Governance Triad Framework: Attested Identity, Intent and Integrity Verification, Dynamic Authority Scoping for AI Agents},
  year         = {2026},
  howpublished = {GitHub repository},
  url          = {https://github.com/umanmd707/aid-governance-triad-framework},
  note         = {Vendor-neutral Zero Trust reference architecture}
}
```

## Disclaimer

**Purpose and limitations.** The A.I.D. Governance Triad Framework is an independent personal research and professional reference architecture intended for education, technical exploration and industry discussion. The architectural patterns, policies, schemas and examples are illustrative reference materials. They do not constitute validated production solutions, certified security controls or professional security, legal or compliance advice. Organizations should independently evaluate, adapt and validate the materials against their own requirements and threat models before operational adoption.

**Independence.** This project does not represent the views, products or services of any employer, academic institution, professional association or referenced technology provider. No affiliation, sponsorship or endorsement is implied.

**Warranty and support.** The materials are provided "AS IS", without warranty, subject to the MIT License and applicable law. No obligation to provide maintenance, security updates, support, responses or future development is assumed. Issues and pull requests may be considered on a best-effort basis, without a promised response or resolution timeline.

**Third-party rights.** Referenced standards, technologies, products and trademarks remain subject to their respective intellectual property rights and licensing terms. Product and company names are used for identification only; no endorsement is implied.

## Copyright and Licensing

Copyright © 2026 Uman Ahmed Mohammed.

### Previously Published Materials

The [v1.0.0-mit Reference Edition](https://github.com/umanmd707/aid-governance-triad-framework/releases/tag/v1.0.0-mit) and other materials previously published under the [MIT License](LICENSE) remain subject to their original licensing terms.

### Future Original Contributions

New original materials expressly designated as reserved-rights contributions are not granted an open-source license unless explicitly stated.

See [COPYRIGHT.md](COPYRIGHT.md) for the copyright, licensing and usage policy.

Nothing in this policy revokes permissions previously granted under the MIT License.
