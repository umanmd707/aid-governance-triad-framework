# Microsoft Data Stack Reference Implementation (DATA BASH '26)

Maps the vendor-neutral A.I.D. Triad onto Microsoft Fabric and Azure services. This directory is intentionally isolated from the core framework.

| A.I.D. control | Microsoft service |
|---|---|
| A - Attested identity, delegation chain | Microsoft Entra Agent ID, Entra token exchange (on-behalf-of) |
| I - Gateway, tool firewall | Azure API Management as AI gateway |
| I - Prompt shield | Azure AI Content Safety (Prompt Shields) |
| D - Data-level authority | Microsoft Fabric OneLake with row-level (RLS) and column-level (CLS) security |
| Classification, lineage, audit | Microsoft Purview |
| D - Policy decision | OPA sidecar or service called from APIM (policy in `../../policies/`) |

## Flow

1. The user signs in with Entra. The orchestrator agent runs under its own Entra Agent ID, not a shared service principal.
2. The agent calls the MCP tool through APIM. `azure-apim-ai-gateway-policy.xml` validates the JWT, requires a delegation (`act`) claim, enforces the 300 s lifetime, and runs content safety on the prompt.
3. APIM calls the OPA decision endpoint for scope and tier.
4. The data call to Fabric runs with an on-behalf-of token for the human, so OneLake RLS and CLS apply to the agent as to the user.
5. Purview supplies classification used for PII redaction and records lineage and audit.

## Notes

- Entra Agent ID and the APIM AI gateway policies are evolving. Check product names, claim names and policy elements against current Microsoft documentation before deploying.
- Replace every `{{placeholder}}` in the policy file. Treat it as a reference to adapt and test, not a drop-in.
