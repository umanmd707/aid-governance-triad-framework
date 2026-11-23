# Governing AI Agents: Rethinking Identity, Trust, Authority

*Uman Ahmed Mohammed, Enterprise Solutions Architect. Companion to my DATA BASH '26 lightning talk.*

Most enterprise IAM was designed for callers whose behavior is fixed at deploy time. A service account runs the code it was given. An autonomous agent does not. It decides what to do at runtime, from natural language, using content it retrieves along the way. That content can include instructions an attacker planted.

When we give that agent a shared service principal, we build a confused deputy. The agent holds broad standing access, it can be steered by a document or a web page, and the audit log shows the service principal, not the person who asked. Nothing connects the action to a human who was entitled to take it.

I use a three-part model to close that gap. I call it the A.I.D. Governance Triad.

## A: Attested Identity

Every call an agent makes should say who started it and which agents acted on the way. OAuth 2.0 Token Exchange (RFC 8693) already has the structure: the human initiator in `sub`, and each delegating agent in a nested `act` claim. The chain reads Human, Orchestrator, Sub-Agent, Tool. Agent identities can be anchored with SPIFFE or your IdP's workload identity so a claim cannot be self-asserted.

## I: Intent & Integrity Verification

You cannot make the model reliably ignore injected instructions, so put deterministic controls around it. At the MCP boundary:

- Treat retrieved content as data and label its provenance.
- Parse SQL to an AST and allow SELECT only. Regex filters get bypassed.
- Redact PII on egress with salted SHA-256 so values stay joinable without being readable.
- Baseline agent behavior and escalate on anomalies.

## D: Dynamic Authority Scoping

Static RBAC grants a role everything it might ever need. Agents should get only what one task needs, for as long as it takes. I use JIT tokens with a TTL of 300 seconds or less, and an effective permission set of User_Auth ∩ Agent_Auth ∩ Task_Scope. The agent can never exceed the user, the agent's own grant, or the task.

Then match friction to risk. Low-risk reads auto-approve. Governed queries pass a policy check. Writes, external sends and bulk exports stop at a human-in-the-loop circuit breaker, with approval from someone other than the initiator.

## Make it enforceable

The framework is expressed as an Open Policy Agent policy, an MCP tool firewall spec and OpenTelemetry spans, so decisions are testable and auditable. The repository includes a working `opa eval` example, and a separate reference implementation on Microsoft Fabric, Entra Agent ID, Azure API Management, Azure AI Content Safety and Purview.

## Three things to do Monday

1. **Inventory agent credentials.** List every agent and MCP server and the identity each uses. Flag every shared service principal.
2. **Put one gateway in front of tool calls.** Log initiator, actor chain, tool and decision, even before you enforce anything.
3. **Move one workload to short-lived, task-scoped tokens** and require human approval for its highest-risk tool.

Repository: https://github.com/umanmd707/aid-governance-triad-framework
Newsletter: BLISS Systems Thinking, https://lnkd.in/eHvCScwa
LinkedIn: https://www.linkedin.com/in/umanmohammed/

DATA BASH '26 supports Worldwide Cancer Research: https://www.justgiving.com/page/data-bash-2026

*The views in this article are my own and do not represent my employer or any other organization. It is educational material, not production, security, or legal advice.*
