# ADR-002 — Use an executable check protocol

- **Status:** Accepted
- **Date:** 2026-08-04

## Context

The kit must validate applications built with different languages and tools.

Embedding knowledge of Maven, npm, Docker, PostgreSQL and every business journey inside one runner would create a large, tightly coupled certification application.

Free-form shell configuration, however, would make status and evidence inconsistent.

## Decision

Use a small executable check protocol.

The runner owns:

- ordering;
- timeouts;
- required and optional semantics;
- controlled environment variables;
- output capture;
- evidence directories;
- final status;
- cleanup ordering;
- reports.

Each check owns one bounded proof obligation and communicates success through its exit status plus declared evidence files.

Version one will use repository-controlled executables. It will not download executable check code during a run.

## Truth preserved

The runner reports only the status and evidence produced through the defined protocol; it does not infer success from arbitrary log text.

## Consequences

### Positive

- checks can use the application's natural tools;
- shared and product-specific checks use one protocol;
- individual checks remain directly executable;
- the runner stays language-agnostic.

### Negative

- shell and process behaviour varies across platforms;
- check authors must follow security and evidence rules;
- protocol compatibility needs versioning.

## Proof obligations

- [ ] Passing, failing, timeout and interruption fixtures exist.
- [ ] Missing declared evidence fails a required check.
- [ ] Optional skips are distinguishable from passes.
- [ ] Check output cannot escape its evidence directory.
- [ ] Cleanup executes after a required failure.
- [ ] Unsupported protocol versions fail before check execution.

## Review trigger

Reconsider when a compiled plugin API can materially improve portability without hiding command execution or evidence.
