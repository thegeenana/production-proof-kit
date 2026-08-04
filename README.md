# Production Proof Kit

**A reusable, evidence-producing toolkit for proving that declared application journeys work in a declared environment.**

A build passing is not proof that a product works. A healthy process is not proof that a customer journey completes. A polished demonstration is not proof that authoritative state survives failure or restart.

Production Proof Kit is intended to connect those claims to repeatable evidence.

> **Certify the claim you can prove. Name the uncertainty that remains.**

## Status

**Current phase: design foundation**

The certification contract, evidence model, system design and implementation backlog are being established before code. No runnable `prove` command is claimed yet.

Track implementation through the repository issues.

## What the kit will prove

A configured proof run may establish several distinct levels of evidence:

| Level | Question |
|---|---|
| Configuration | Is the declared runtime configuration complete and valid? |
| Build | Can the source be compiled and tested reproducibly? |
| Package | Can the deployable artifact or container be produced and identified? |
| Runtime | Do the application and required dependencies become ready? |
| Journey | Can a meaningful business action complete through real boundaries? |
| Recovery | Does authoritative truth survive restart or recovery? |
| Evidence | Can another person inspect what was tested and what happened? |

A proof report must never collapse these different claims into a vague “production ready” badge.

## Planned execution

~~~bash
./bin/prove --config proof.json
~~~

Planned output:

~~~text
Configuration       PASS
Build               PASS
Tests               PASS
Package             PASS
Runtime readiness   PASS
Business journey    PASS
Restart safety      PASS
Evidence report     GENERATED
~~~

The command must exit non-zero when a required check fails.

## Certification contract

Each project declares:

- the source revision being tested;
- the environment and required tools;
- ordered checks;
- which checks are required or optional;
- timeouts;
- secret-redaction rules;
- evidence to collect;
- cleanup behaviour;
- the claim supported by a successful run.

The kit executes that contract. It does not invent proof obligations on behalf of the application.

## Planned check lifecycle

~~~text
Validate configuration
  → Build and test
  → Package artifact
  → Start dependencies
  → Apply migrations
  → Start application
  → Verify readiness
  → Execute real journey
  → Restart relevant runtime
  → Verify authoritative state
  → Generate evidence report
  → Clean up
~~~

## Evidence

Each run will create an immutable evidence directory containing:

- run identifier;
- kit version;
- source commit;
- configuration fingerprint;
- artifact or image digest when available;
- start and completion timestamps;
- individual check results and durations;
- sanitized logs and evidence references;
- final status;
- JSON report for machines;
- Markdown summary for people.

Secrets, complete environment dumps and credential-bearing commands must not be written into evidence.

## Planned repository structure

~~~text
production-proof-kit/
├── bin/                 # Proof entry point
├── lib/                 # Orchestration and evidence functions
├── checks/              # Reusable executable checks
├── schemas/             # Configuration and evidence schemas
├── examples/            # Reference integrations
├── tests/               # Runner and check-contract tests
├── docs/
│   ├── SDD.md
│   └── adr/
└── .github/workflows/   # Self-certification
~~~

## First reference integration

[principal-context-reference](https://github.com/thegeenana/principal-context-reference) will be the first full example.

Its proof contract will require:

1. application and PostgreSQL startup;
2. database migrations;
3. allowed resource creation and retrieval;
4. membership, role and entitlement denials;
5. database-enforced cross-tenant isolation;
6. application restart;
7. authoritative state verification;
8. authorization-decision evidence.

This keeps the doctrine, implementation and proof connected.

## Design principles

- **Claims are explicit.** PASS always names what passed.
- **Required checks fail closed.** Missing evidence is not success.
- **Business journeys matter.** Infrastructure health alone is insufficient.
- **Evidence is durable.** Results can be inspected after execution.
- **Secrets stay secret.** Evidence collection is allowlisted and sanitized.
- **Checks are composable.** Projects select obligations without modifying the runner.
- **Cleanup is deliberate.** Failed runs do not silently leave misleading state.
- **The kit proves a contract, not universal readiness.**

## Documentation

- [System Design Description](docs/SDD.md)
- [ADR-001: Use explicit certification contracts](docs/adr/ADR-001-explicit-certification-contracts.md)
- [ADR-002: Use an executable check protocol](docs/adr/ADR-002-executable-check-protocol.md)
- [ADR-003: Produce immutable structured evidence](docs/adr/ADR-003-immutable-structured-evidence.md)

## Relationship to Systems Must Not Lie

This project operationalizes two principles:

- [Systems Must Not Lie](https://github.com/thegeenana/systems-must-not-lie/blob/main/principles/001-systems-must-not-lie.md)
- [Real Means End to End](https://github.com/thegeenana/systems-must-not-lie/blob/main/principles/002-real-means-end-to-end.md)

## Author

Created by [George Wiafe](https://github.com/thegeenana), Product & Solutions Architect.

---

**A green check is meaningful only when its claim and evidence are clear.**
