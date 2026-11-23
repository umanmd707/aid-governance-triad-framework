# Data Platform Governance Module

Blueprint for applying the A.I.D. Triad across lakehouses and warehouses: Apache Iceberg, Delta Lake, Snowflake, Databricks, BigQuery and Microsoft Fabric.

## Principle

Agents never hold platform credentials. The gateway exchanges the delegation token for a short-lived, platform-native credential that carries the human initiator's identity, so the platform's own row and column security applies to the agent exactly as it applies to the person.

## Mapping

| Control | Pattern | Platform examples |
|---|---|---|
| Identity propagation | Exchange the delegation token for an on-behalf-of credential | Snowflake external OAuth, Databricks OAuth federation, BigQuery workload identity federation, Fabric Entra tokens |
| Row and column security | Enforce in the platform, keyed to the initiator | Snowflake row access and masking policies, Databricks Unity Catalog, BigQuery policy tags, Fabric RLS/CLS |
| Query validation | Parse SQL to an AST at the gateway; allow SELECT only | Dialect-aware parser per engine |
| Egress | Salted SHA-256 redaction of classified columns | Classification from the platform catalog |
| Open table formats | Apply policy at the catalog layer so Iceberg and Delta tables get the same rules | Catalog-level grants and tags |
| Audit | Platform query history joined to OpenTelemetry decision spans by trace ID | All |

## Adoption order

1. Classify columns in the catalog; this drives redaction.
2. Enable initiator-bound credentials for one platform.
3. Put read-only SQL validation in front of agent queries.
4. Extend to the next platform using the same policy bundle.
