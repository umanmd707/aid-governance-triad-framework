# A.I.D. Governance Triad - Pillar 3: Dynamic Authority Scoping
# Vendor-neutral OPA policy. Evaluates one tool-call request per decision.
#
# Enforces:
#   1. RFC 8693 delegation chain: human initiator in `sub`, agents in nested `act`
#   2. JIT token lifetime <= 300 seconds
#   3. Triple intersection: User_Auth ∩ Agent_Auth ∩ Task_Scope
#   4. Risk-adaptive tiers: auto_approve | policy_check | human_in_the_loop
#
# Run:  opa eval -d policies/ -i examples/sample-opa-input.json "data.aid.dynamic_authority.decision"
package aid.dynamic_authority

import rego.v1

max_ttl_seconds := 300

default allow := false

# Fail safe: an unknown or missing risk label is treated as high risk.
default tier := "human_in_the_loop"

# --- Clock (input.now lets tests pin time; otherwise use the wall clock) ---
now_s := input.now if is_number(input.now)

now_s := time.now_ns() / 1000000000 if not is_number(input.now)

# --- Pillar 1 checks: attested identity and delegation chain ---
actors contains input.token.act.sub

actors contains input.token.act.act.sub

actors contains input.token.act.act.act.sub

deny contains "missing_initiator_sub" if not input.token.sub

deny contains "shared_service_principal" if startswith(input.token.sub, "svc:")

deny contains "missing_delegation_chain" if not input.token.act.sub

# Chains deeper than three actors are rejected.
deny contains "delegation_chain_too_deep" if input.token.act.act.act.act

deny contains "actor_not_attested" if {
	some actor in actors
	not startswith(actor, "spiffe://")
}

# --- Pillar 3 checks: JIT lifetime ---
deny contains "token_ttl_exceeds_300s" if {
	input.token.exp - input.token.iat > max_ttl_seconds
}

deny contains "token_expired" if now_s >= input.token.exp

# --- Pillar 3 checks: triple-intersection scope ---
user_set := {s | some s in input.user_auth}

agent_set := {s | some s in input.agent_auth}

task_set := {s | some s in input.task_scope}

effective_scopes := (user_set & agent_set) & task_set

deny contains "scope_outside_triple_intersection" if not input.request.scope in effective_scopes

# --- Risk-adaptive execution matrix ---
tier := "auto_approve" if input.request.risk == "low"

tier := "policy_check" if input.request.risk == "medium"

tier := "human_in_the_loop" if input.request.risk == "high"

# Tiers 2 and 3 require passing Pillar 2 runtime checks.
deny contains "pillar2_checks_failed" if {
	tier != "auto_approve"
	not pillar2_checks_pass
}

pillar2_checks_pass if {
	input.request.checks.prompt_shield == "pass"
	input.request.checks.sql_ast == "read_only"
	input.request.checks.pii_redacted == true
}

# Tier 3 requires a fresh approval from a human who is not the initiator.
deny contains "hitl_approval_missing" if {
	tier == "human_in_the_loop"
	not human_approved
}

human_approved if {
	some a in input.request.approvals
	a.approved == true
	startswith(a.approver, "user:")
	a.approver != input.token.sub
	a.exp > now_s
}

allow if count(deny) == 0

decision := {
	"allow": allow,
	"tier": tier,
	"initiator": input.token.sub,
	"actors": actors,
	"effective_scopes": effective_scopes,
	"deny_reasons": deny,
}
