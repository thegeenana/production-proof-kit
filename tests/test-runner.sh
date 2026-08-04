#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

bash "$repo_dir/bin/prove" --help >/dev/null
[[ "$(bash "$repo_dir/bin/prove" --version)" == "0.1.0-dev" ]] || fail "unexpected version"

evidence_root="$tmp_dir/evidence"
output="$(
  cd "$repo_dir"
  bash ./bin/prove \
    --config examples/minimal/proof.json \
    --validate-only \
    --evidence-dir "$evidence_root"
)"

grep -q 'Contract: VALID' <<<"$output" || fail "valid contract was not reported"
run_json="$(find "$evidence_root" -mindepth 2 -maxdepth 2 -name run.json -print -quit)"
[[ -n "$run_json" ]] || fail "run evidence was not created"
jq -e '.status == "VALIDATED" and .project == "minimal-fixture"' "$run_json" >/dev/null \
  || fail "run evidence is invalid"
jq -e '.configurationFingerprint | test("^[a-f0-9]{64}$")' "$run_json" >/dev/null \
  || fail "configuration fingerprint is invalid"

cat > "$tmp_dir/invalid.json" <<'JSON'
{"schemaVersion":"1","project":"","claim":"missing project","checks":[]}
JSON

set +e
bash "$repo_dir/bin/prove" --config "$tmp_dir/invalid.json" --validate-only >/dev/null 2>&1
invalid_status=$?
bash "$repo_dir/bin/prove" --config "$repo_dir/examples/minimal/proof.json" >/dev/null 2>&1
unsupported_status=$?
set -e

[[ "$invalid_status" -eq 2 ]] || fail "invalid contract must exit 2"
[[ "$unsupported_status" -eq 3 ]] || fail "unimplemented execution must exit 3"

printf 'Production Proof Kit Phase 1 tests: PASS\n'
