# Payment Ledger CI

Public assignment repository for Student ID **231018365**.

- Repository: https://github.com/Mahmoud-Almostshar/ledger-ci-231018365
- GitHub user: `Mahmoud-Almostshar`
- Maintainer ID: `231018365`
- High-value limit: **750** (`500 + 5 × 50`)
- Required CI check: `ledger-ci-gate`
- Currency in generated report: USD (`$`)

## What this repository does

The repository contains a deterministic Bash pipeline that audits payment batches, validates CSV input, detects obvious secret-like strings, and publishes a Markdown audit report through GitHub Actions.

The workflow runs on every push to `main` and on every pull request targeting `main`. The `ledger-ci-gate` job must pass before a pull request can merge into the protected `main` branch.

## Configuration

| Setting | Value |
|---|---|
| Student ID | `231018365` |
| Maintainer ID | `231018365` |
| High-value threshold | `750` |
| High-value rule | `amount > 750` |
| Default branch | `main` |
| Visibility | Public |
| Workflow file | `.github/workflows/ci.yml` |
| Job name | `ledger-ci-gate` |
| Checkout action | `actions/checkout@v7` |
| Artifact action | `actions/upload-artifact@v7` |
| Artifact name | `payment-ledger-report` |

## Repository layout

```text
.github/workflows/ci.yml       CI workflow: gate, report, summary, artifact
batches/batch1.csv             Production batch 1
batches/batch2.csv             Production batch 2, including TX2006
scripts/generate_ledger.sh     Markdown audit report generator
scripts/check_ledger.sh        Five-phase CI quality gate
tests/expected_output.txt      Byte-for-byte expected sample report
tests/sample_batches/sample.csv Deterministic functional-test fixture
SUBMISSION_REPORT.md           Verification evidence and submission report
```

## Scripts

### `scripts/generate_ledger.sh`

Usage:

```bash
./scripts/generate_ledger.sh [batch-directory]
```

If no directory is supplied, it reads `batches/`. It emits a Markdown report containing:

- Maintainer ID
- Total transactions
- Approved volume
- Flagged or declined count
- High-value transaction count using `amount > 750`
- Per-category breakdown with `CLEAR` or `REVIEW` marker

The script fails with exit code `1` when the target directory is missing or contains no CSV files.

### `scripts/check_ledger.sh`

The quality gate runs five phases:

1. **Structure** — required directories and expected-output file exist.
2. **Script hygiene and syntax** — valid shebang, executable bit, and `bash -n`.
3. **Secret scan** — rejects `CARD_NUMBER=`, `CVV=`, and `SECRET_KEY=` patterns.
4. **CSV schema validation** — exactly four columns, non-empty ID/category, allowed statuses, numeric amounts.
5. **Functional test** — generated sample report exactly matches `tests/expected_output.txt`.

Allowed statuses are `APPROVED`, `FLAGGED`, and `DECLINED`.

## GitHub Actions workflow

The `ledger-ci-gate` job performs these steps:

1. Checkout with `actions/checkout@v7`.
2. Run `./scripts/check_ledger.sh`.
3. Generate `REPORT.md`, print it to the job log, and append it to `$GITHUB_STEP_SUMMARY`.
4. Upload `REPORT.md` as the `payment-ledger-report` artifact with `actions/upload-artifact@v7`.

## Local verification

Run the gate locally from the repository root:

```bash
bash -n scripts/generate_ledger.sh
bash -n scripts/check_ledger.sh
./scripts/check_ledger.sh
diff -u <(./scripts/generate_ledger.sh tests/sample_batches) tests/expected_output.txt
./scripts/generate_ledger.sh batches
```

The expected result is `RESULT: ALL CHECKS PASSED!` and an empty `diff`.

## Production report

The final `main` branch produces:

```markdown
# Payment Ledger Audit Report
- Maintainer ID: 231018365
- Total Transactions: 11
- Approved Volume: $4215
- Flagged or Declined: 4
- High-Value Transactions (>750): 5

## Breakdown by Category
- electronics: 3 transactions ($1500 approved, 1 issues) [REVIEW]
- food: 3 transactions ($205 approved, 1 issues) [REVIEW]
- software: 3 transactions ($1670 approved, 1 issues) [REVIEW]
- travel: 2 transactions ($840 approved, 1 issues) [REVIEW]
```

## Branch protection

The repository ruleset **Protect Main** is active and applies to the default branch. It requires:

- A pull request before merging
- The `ledger-ci-gate` status check
- Branches to be up to date before merging
- No fast-forward pushes
- No bypass actors

Ruleset: https://github.com/Mahmoud-Almostshar/ledger-ci-231018365/rules/29724262

## Evidence

Detailed RED/GREEN, merge, CI, artifact, and final-verification evidence is in [SUBMISSION_REPORT.md](SUBMISSION_REPORT.md).
