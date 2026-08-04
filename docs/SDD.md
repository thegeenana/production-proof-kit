# System Design Description

## 1. Purpose

Production Proof Kit provides a repeatable way to execute a project's declared certification contract and produce inspectable evidence.

It separates several claims that are often incorrectly collapsed:

- source builds;
- automated tests pass;
- a deployable artifact exists;
- a runtime is ready;
- a meaningful business journey works;
- authoritative state survives restart;
- evidence explains exactly what was exercised.

The kit succeeds only when every required check in the declared contract succeeds.

## 2. Scope

### In scope

- versioned JSON configuration;
- configuration validation;
- ordered executable checks;
- required and optional checks;
- per-check timeouts;
- process execution and exit-code handling;
- sanitized stdout and stderr capture;
- evidence-directory creation;
- JSON and Markdown reports;
- cleanup hooks;
- local and CI execution;
- reusable build, container, readiness, journey and restart checks;
- first integration with Principal Context Reference.

### Out of scope

- deployment orchestration for every cloud provider;
- universal production-readiness scoring;
- performance or penetration testing engines;
- secret management;
- long-running observability;
- replacing application-specific integration tests;
- approving business or regulatory risk;
- claiming that one environment proves every environment.

## 3. Users

| User | Need |
|---|---|
| Developer | Reproduce a meaningful proof locally. |
| Reviewer | Understand exactly what a green result establishes. |
| CI pipeline | Execute the same contract non-interactively. |
| Release engineer | Retain evidence tied to source and artifact identity. |
| Application team | Compose reusable checks with product-specific journeys. |

## 4. Core concepts

### Proof contract

A versioned configuration document declaring the proof run.

Planned fields:

- schema version;
- project name;
- claim;
- source metadata;
- required tools;
- evidence policy;
- ordered checks;
- cleanup checks;
- global and per-check timeouts.

### Check

An executable unit implementing a small protocol.

A check has:

- stable identifier;
- human-readable name;
- claim;
- required flag;
- executable path;
- timeout;
- declared evidence outputs;
- redaction policy.

### Run

One immutable execution of one proof contract.

A run has:

- unique run identifier;
- kit version;
- source revision;
- configuration fingerprint;
- start and end timestamps;
- status;
- check results;
- evidence directory.

### Evidence

Allowlisted output that supports a check's claim.

Evidence may include:

- sanitized logs;
- HTTP responses with secrets removed;
- identifiers from authoritative records;
- container image digests;
- test reports;
- database verification results;
- timing and exit status.

Evidence must not include raw credentials or an uncontrolled environment dump.

## 5. Status model

### Run status

| Status | Meaning |
|---|---|
| `PASS` | Every required check passed and required evidence was produced. |
| `FAIL` | At least one required check failed. |
| `INVALID` | Contract or environment validation failed before execution. |
| `ERROR` | The runner itself could not complete reliably. |
| `CANCELLED` | Execution was interrupted and cleanup was attempted. |

### Check status

| Status | Meaning |
|---|---|
| `PASS` | Check claim satisfied and required evidence exists. |
| `FAIL` | Check executed and its claim was not satisfied. |
| `SKIP` | Optional check was not applicable or intentionally skipped. |
| `ERROR` | Check could not produce a reliable result. |
| `TIMEOUT` | Check exceeded its declared limit. |

A required check cannot be converted from failure to skip at runtime.

## 6. Execution lifecycle

1. Parse command-line arguments.
2. Resolve the proof contract.
3. Validate against the versioned JSON Schema.
4. Validate required tools without exposing secrets.
5. Create the run evidence directory.
6. Record source and configuration identity.
7. Execute ordered checks.
8. Stop normal execution after a required failure unless the contract explicitly permits safe continuation.
9. Execute cleanup hooks in reverse order.
10. Validate required evidence outputs.
11. Generate JSON report.
12. Generate Markdown summary from the JSON report.
13. Return the documented exit code.

## 7. Check protocol

The first version uses executable check files.

The runner provides controlled environment variables:

- `PPK_RUN_ID`;
- `PPK_RUN_DIR`;
- `PPK_CHECK_ID`;
- `PPK_PROJECT_DIR`;
- `PPK_CONFIG_PATH`.

A check:

1. performs one declared obligation;
2. writes normal progress to stdout;
3. writes diagnostic information to stderr;
4. places only declared evidence beneath its check evidence directory;
5. returns zero for pass and non-zero for failure.

The runner, not the check, owns the final report and status model.

Checks must never require secrets as command-line arguments because process listings and evidence may expose them.

## 8. Configuration

The first public contract format will be JSON because:

- JSON Schema validation is mature;
- configuration fingerprints are deterministic after canonicalization;
- no additional YAML ambiguity is introduced;
- CI can generate and inspect it easily.

Example shape:

~~~json
{
  "schemaVersion": "1",
  "project": "principal-context-reference",
  "claim": "The reference journey enforces contextual authorization and restart-safe tenant isolation.",
  "checks": [
    {
      "id": "compose-config",
      "name": "Validate Compose configuration",
      "required": true,
      "exec": "checks/compose-config"
    }
  ]
}
~~~

This example describes a future contract and is not yet executable.

## 9. Evidence model

The JSON report is authoritative. The Markdown report is a projection for people.

Top-level report fields:

- schema version;
- run identifier;
- kit version;
- project;
- claim;
- source revision;
- configuration fingerprint;
- environment summary;
- timestamps and duration;
- status;
- ordered check results;
- cleanup result;
- evidence references.

Each check result includes:

- identifier;
- claim;
- required flag;
- status;
- exit code;
- timing;
- sanitized output references;
- declared evidence references;
- error category when applicable.

Reports are written to a new run directory and never silently overwritten.

## 10. Security

### Secret handling

- configuration references secret names, not values;
- secrets are obtained from the execution environment;
- environment values are never dumped wholesale;
- command lines are sanitized before reporting;
- evidence paths are allowlisted;
- common credential patterns are redacted as defence in depth;
- raw HTTP authorization headers are never retained.

### Command execution

A proof contract is executable code configuration and must be trusted like repository code.

The runner will not execute remote check content fetched dynamically during a run.

### Path safety

- evidence paths remain beneath the run directory;
- project paths are normalized;
- cleanup targets are explicit;
- broad destructive paths are rejected.

## 11. Failure and cleanup

Cleanup is evidence-producing work, not an afterthought.

The report records whether cleanup:

- completed;
- partially completed;
- failed;
- was not required.

A cleanup failure cannot change a failed run into a pass. It may change a successful check sequence into an overall error when the contract requires clean teardown.

## 12. Extensibility

Reusable checks live in the kit. Product-specific journeys live with the example or consuming project.

The check protocol avoids requiring the runner to understand:

- Java;
- Node.js;
- a particular database;
- a particular container platform;
- the application's business model.

Shared checks should remain narrowly scoped.

## 13. Reference checks

Planned reusable checks:

- required-tool validation;
- Git working-tree and revision capture;
- Maven test;
- npm test;
- Docker Compose configuration;
- container image build and digest capture;
- runtime readiness;
- Flyway migration verification;
- HTTP contract assertion;
- runtime restart;
- evidence-file assertion.

Product-specific checks will prove meaningful business journeys.

## 14. Testing strategy

### Unit tests

- configuration parsing and validation;
- status aggregation;
- timeout behaviour;
- redaction;
- path normalization;
- report generation.

### Contract tests

- passing executable;
- failing executable;
- timeout;
- missing evidence;
- optional skip;
- cleanup after failure;
- signal interruption.

### Self-certification

The repository will use its own runner to prove a small fixture application before version `v0.1.0`.

### Reference integration

Principal Context Reference will provide the first full external contract.

## 15. Exit codes

| Code | Meaning |
|---|---|
| `0` | Required proof contract passed. |
| `1` | One or more required checks failed. |
| `2` | Contract or invocation was invalid. |
| `3` | Runner internal error. |
| `130` | Interrupted by user or CI cancellation signal. |

## 16. Delivery phases

### Phase 1 — Runner foundation

CLI arguments, contract parsing, schema validation, run directories and exit codes.

### Phase 2 — Check protocol

Executable checks, timeouts, output capture, required and optional semantics.

### Phase 3 — Evidence

Structured result model, redaction, JSON report and Markdown projection.

### Phase 4 — Reusable checks

Build, test, package, Compose, readiness, migration and restart checks.

### Phase 5 — Reference integration

Principal Context Reference contract and product-specific journey checks.

### Phase 6 — Self-certification and release

CI, fixtures, cleanup tests, documentation and version `v0.1.0`.

## 17. Definition of done

The first release is real only when:

- a clean checkout runs the documented test suite;
- the kit validates its own fixture;
- required failures produce non-zero exits;
- missing evidence cannot produce PASS;
- secrets are absent from retained fixtures and reports;
- interruption executes cleanup;
- JSON evidence validates against its schema;
- Markdown is generated from the JSON source;
- Principal Context Reference completes its declared proof contract;
- documentation matches observed commands and outputs.
