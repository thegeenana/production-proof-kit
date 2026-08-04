#!/usr/bin/env bash

pp_die() {
  local code="$1"
  shift
  printf 'production-proof-kit: %s\n' "$*" >&2
  exit "$code"
}

pp_timestamp() {
  date -u +'%Y-%m-%dT%H:%M:%SZ'
}

pp_new_run_id() {
  printf '%s-%s-%s\n' "$(date -u +'%Y%m%dT%H%M%SZ')" "$$" "${RANDOM:-0}"
}

pp_create_run_dir() {
  local root="$1"
  local run_id="$2"
  local absolute_root

  mkdir -p "$root"
  absolute_root="$(cd "$root" && pwd)"

  case "$run_id" in
    ''|*/*|*..*) pp_die 3 "unsafe run identifier" ;;
  esac

  local run_dir="$absolute_root/$run_id"
  if [[ -e "$run_dir" ]]; then
    pp_die 3 "run directory already exists: $run_dir"
  fi
  mkdir "$run_dir"
  printf '%s\n' "$run_dir"
}

pp_sha256() {
  local path="$1"
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$path" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$path" | awk '{print $1}'
  else
    pp_die 2 "sha256sum or shasum is required"
  fi
}

pp_source_revision() {
  if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    git rev-parse HEAD 2>/dev/null || printf 'unknown\n'
  else
    printf 'unknown\n'
  fi
}

pp_validate_contract() {
  local path="$1"

  jq -e '
    .schemaVersion == "1" and
    (.project | type == "string" and length > 0) and
    (.claim | type == "string" and length > 0) and
    (.checks | type == "array") and
    all(.checks[];
      (.id | type == "string" and length > 0) and
      (.name | type == "string" and length > 0) and
      (.claim | type == "string" and length > 0) and
      (.required | type == "boolean") and
      (.exec | type == "string" and length > 0)
    )
  ' "$path" >/dev/null 2>&1
}
