# ADR-003 — Produce immutable structured evidence

- **Status:** Accepted
- **Date:** 2026-08-04

## Context

Console output is useful during execution but weak as retained proof. It is difficult to validate, correlate, compare or safely share.

Human-readable summaries are valuable but can drift from machine results if maintained separately.

Repeated runs must not overwrite earlier evidence or obscure which source and configuration produced a result.

## Decision

Each run creates a new evidence directory identified by a unique run ID.

The authoritative result is a versioned JSON report validated against JSON Schema.

A Markdown summary is generated from that JSON report.

The evidence records:

- source revision;
- kit version;
- configuration fingerprint;
- environment summary;
- timestamps;
- ordered check results;
- durations;
- sanitized evidence references;
- cleanup result;
- final status.

Evidence collection is allowlisted and redacted. Existing run directories are never silently overwritten.

## Truth preserved

A reported PASS remains traceable to the source, contract, environment, checks and evidence that produced it.

## Consequences

### Positive

- CI can retain and inspect artifacts;
- people and machines use one authoritative result;
- repeated runs remain distinguishable;
- reports can evolve through schema versions.

### Negative

- evidence consumes storage;
- schema evolution requires compatibility decisions;
- redaction cannot rely on one heuristic;
- retained evidence still requires access control.

## Proof obligations

- [ ] JSON report validates against its declared schema.
- [ ] Markdown is generated from JSON, not independently assembled.
- [ ] Run IDs prevent accidental overwrite.
- [ ] Secret fixtures are removed or redacted.
- [ ] Configuration and source identity are present.
- [ ] Missing required evidence prevents PASS.

## Review trigger

Reconsider retention and signing when the kit is used for formal release attestations or regulated evidence.
