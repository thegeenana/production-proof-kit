# ADR-001 — Use explicit certification contracts

- **Status:** Accepted
- **Date:** 2026-08-04
- **Related principles:** [Systems Must Not Lie](https://github.com/thegeenana/systems-must-not-lie/blob/main/principles/001-systems-must-not-lie.md), [Real Means End to End](https://github.com/thegeenana/systems-must-not-lie/blob/main/principles/002-real-means-end-to-end.md)

## Context

Terms such as “production ready,” “certified” and “healthy” frequently hide different claims.

A process responding to a health request does not prove that a business journey works. One successful journey does not prove capacity, security or regulatory compliance.

The toolkit needs a precise boundary around every run.

## Decision

Every proof run requires an explicit, versioned certification contract.

The contract declares:

- the claim being tested;
- source identity;
- ordered required and optional checks;
- timeouts;
- evidence obligations;
- cleanup behaviour;
- the environment assumptions.

The final report repeats the declared claim and records the evidence produced. It does not replace the claim with a universal readiness score.

## Truth preserved

A successful run means only that the named checks supporting the named claim passed in the recorded environment.

## Consequences

### Positive

- readers can understand what PASS means;
- projects can define product-specific obligations;
- contract changes are reviewable;
- evidence remains tied to a bounded claim.

### Negative

- project teams must do the work of defining meaningful proof;
- contracts may be incomplete;
- comparisons between projects require judgement.

## Proof obligations

- [ ] Configuration schema requires a non-empty claim.
- [ ] Every required check declares its purpose.
- [ ] Reports reproduce contract and source identity.
- [ ] No output uses an unqualified “production ready” result.
- [ ] Contract fingerprint is retained with the evidence.

## Review trigger

Reconsider if contracts become too application-specific to share a stable runner model.
