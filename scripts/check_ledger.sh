#!/usr/bin/env bash
set -u

failures=0

fail() {
  echo "FAIL: $*" >&2
  failures=$((failures + 1))
}

check_structure() {
  echo "[Phase 1/5] Structure"

  [[ -d batches ]] || fail "missing directory: batches/"
  [[ -d scripts ]] || fail "missing directory: scripts/"
  [[ -d tests/sample_batches ]] || fail "missing directory: tests/sample_batches/"
  [[ -f tests/expected_output.txt ]] || fail "missing file: tests/expected_output.txt"
}

check_scripts() {
  echo "[Phase 2/5] Script hygiene and syntax"

  shopt -s nullglob
  local scripts=(scripts/*.sh)
  shopt -u nullglob

  if [[ ${#scripts[@]} -eq 0 ]]; then
    fail "no shell scripts found in scripts/"
    return
  fi

  local script shebang
  for script in "${scripts[@]}"; do
    shebang="$(head -n 1 "$script")"
    if [[ "$shebang" != "#!/usr/bin/env bash" && "$shebang" != "#!/bin/bash" ]]; then
      fail "invalid shebang in $script"
    fi
    if [[ ! -x "$script" ]]; then
      fail "script is not executable: $script"
    fi
    if ! bash -n "$script"; then
      fail "bash syntax error in $script"
    fi
  done
}

check_secrets() {
  echo "[Phase 3/5] Secret scan"

  local matches
  matches="$(grep -RInE 'CARD_NUMBER=|CVV=|SECRET_KEY=' batches scripts --exclude='check_ledger.sh' || true)"
  if [[ -n "$matches" ]]; then
    echo "$matches" >&2
    fail "secret-like pattern detected"
  fi
}

check_batches() {
  echo "[Phase 4/5] CSV schema validation"

  shopt -s nullglob
  local csv_files=(batches/*.csv)
  shopt -u nullglob

  if [[ ${#csv_files[@]} -eq 0 ]]; then
    fail "no production CSV files found in batches/"
    return
  fi

  local csv line line_number fields tx_id category status amount
  for csv in "${csv_files[@]}"; do
    [[ -f "$csv" ]] || { fail "CSV file does not exist: $csv"; continue; }
    [[ -s "$csv" ]] || { fail "CSV file is empty: $csv"; continue; }

    line_number=0
    while IFS= read -r line || [[ -n "$line" ]]; do
      line_number=$((line_number + 1))
      line="${line%$'\r'}"
      IFS=, read -r fields tx_id category status amount <<< "$line,$line,$line,$line"

      local column_count
      column_count="$(awk -F',' '{print NF}' <<< "$line")"
      if [[ "$column_count" -ne 4 ]]; then
        fail "$csv:$line_number must have exactly 4 columns"
        continue
      fi

      IFS=, read -r tx_id category status amount <<< "$line"

      [[ -n "$tx_id" ]] || fail "$csv:$line_number empty TX_ID"
      [[ -n "$category" ]] || fail "$csv:$line_number empty CATEGORY"
      case "$status" in
        APPROVED|DECLINED|FLAGGED) ;;
        *) fail "$csv:$line_number invalid STATUS: $status" ;;
      esac
      [[ "$amount" =~ ^[0-9]+$ ]] || fail "$csv:$line_number invalid AMOUNT: $amount"
    done < "$csv"
  done
}

check_functional_test() {
  echo "[Phase 5/5] Functional test"

  if ! diff -u <(./scripts/generate_ledger.sh tests/sample_batches) tests/expected_output.txt; then
    fail "generated sample report differs from tests/expected_output.txt"
  fi
}

check_structure
check_scripts
check_secrets
check_batches
check_functional_test

if (( failures == 0 )); then
  echo "RESULT: ALL CHECKS PASSED!"
  exit 0
fi

echo "RESULT: $failures CHECK(S) FAILED!" >&2
exit 1
