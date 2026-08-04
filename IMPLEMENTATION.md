# Phase 1 implementation status

This branch implements the CLI, contract-validation and run-lifecycle foundation for issue #1.

## Implemented

- `prove --help` and `prove --version`;
- version 1 JSON contract validation;
- required `--validate-only` boundary;
- immutable run-directory creation;
- source revision and configuration fingerprint capture;
- structured `VALIDATED` run record;
- documented exit codes for invalid input and unimplemented execution;
- local lifecycle tests and GitHub Actions.

## Intentionally not implemented

Executable checks, timeouts, cleanup and PASS/FAIL aggregation belong to issue #2.

The Phase 1 command is:

~~~bash
bash ./bin/prove \
  --config examples/minimal/proof.json \
  --validate-only
~~~

The runner refuses normal check execution with exit code 3 until issue #2 is implemented. A validated contract is not represented as a passed proof.
