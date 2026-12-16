# Submission Report

Student ID: **231018365**  
Maintainer ID: **231018365**  
GitHub user: `Mahmoud-Almostshar`  
Repository: https://github.com/Mahmoud-Almostshar/ledger-ci-231018365  
High-value limit: **750** (`500 + 5 × 50`)  
Date: **2026-12-16**

## 1. Configuration summary

| Item | Value |
|---|---|
| Student ID | `231018365` |
| Maintainer ID | `231018365` |
| GitHub username | `Mahmoud-Almostshar` |
| Repository | `ledger-ci-231018365` |
| Visibility | Public |
| Default branch | `main` |
| Required status check | `ledger-ci-gate` |
| High-value threshold | `750` |
| Checkout action | `actions/checkout@v7` |
| Upload action | `actions/upload-artifact@v7` |
| Artifact | `payment-ledger-report` |

## 2. Deliverables checklist

| Requirement | Status | Evidence |
|---|---|---|
| Public GitHub repository | Complete | https://github.com/Mahmoud-Almostshar/ledger-ci-231018365 |
| Dummy CI workflow with first successful run | Complete | [Initial run](https://github.com/Mahmoud-Almostshar/ledger-ci-231018365/actions/runs/49871500461/job/153682645995) |
| Active `Protect Main` ruleset | Complete | [Ruleset 29724262](https://github.com/Mahmoud-Almostshar/ledger-ci-231018365/rules/29724262) |
| Report generator script | Complete | `scripts/generate_ledger.sh` (`100755`) |
| Five-phase quality gate | Complete | `scripts/check_ledger.sh` (`100755`) |
| Production CSV fixtures | Complete | `batches/batch1.csv`, `batches/batch2.csv` |
| Deterministic sample fixture and expected output | Complete | `tests/sample_batches/sample.csv`, `tests/expected_output.txt` |
| Full GitHub Actions workflow | Complete | `.github/workflows/ci.yml` |
| Local tests | Complete | Section 8 |
| PR #1 implemented and merged | Complete | https://github.com/Mahmoud-Almostshar/ledger-ci-231018365/pull/1 |
| PR #2 intentional bugs, RED, blocked, fixed, GREEN, merged | Complete | https://github.com/Mahmoud-Almostshar/ledger-ci-231018365/pull/2 |
| Final documentation | Complete | `README.md`, this report |

## 3. Initial dummy CI verification

A minimal workflow was pushed first to register the required check name. It completed successfully before implementation work.

- Job: `ledger-ci-gate`
- Conclusion: `success`
- Run: https://github.com/Mahmoud-Almostshar/ledger-ci-231018365/actions/runs/49871500461
- Job URL: https://github.com/Mahmoud-Almostshar/ledger-ci-231018365/actions/runs/49871500461/job/153682645995

## 4. Branch protection

Ruleset **Protect Main** is active on the default branch.

- Ruleset ID: `29724262`
- URL: https://github.com/Mahmoud-Almostshar/ledger-ci-231018365/rules/29724262
- Enforcement: `active`
- Target: `branch`
- Applies to: `~DEFAULT_BRANCH`

Active rules:

- `pull_request` — pull request required, `0` required approving reviews
- `required_status_checks` — `ledger-ci-gate`, strict/up-to-date policy enabled
- `non_fast_forward`
- `bypass_actors` — empty (`current_user_can_bypass: never`)

## 5. Pull request history

### PR #1 — implementation

- URL: https://github.com/Mahmoud-Almostshar/ledger-ci-231018365/pull/1
- State: merged
- Merge method: normal merge
- Merge commit: `ee4b06b0711a2a9d63f4796b4a9fc9cce975cce6`
- GREEN job: https://github.com/Mahmoud-Almostshar/ledger-ci-231018365/actions/runs/49871891915/job/153684020328
- Artifact: `payment-ledger-report`, ID `17034546276`, size `370` bytes

### PR #2 — RED → GREEN branch-protection demonstration

- URL: https://github.com/Mahmoud-Almostshar/ledger-ci-231018365/pull/2
- State: merged
- Merge method: normal merge
- Merge commit: `96813266c814bdddfb6abe9de6a39c16f3871b68`
- Commits retained in PR history:
  - `05d383becc0fd1db37c78e9991a9c144e586134b` — intentional defects
  - `2fba4131296dfe9576191173ff82abd57b151585` — fix and TX2006

#### Intentional defects

The RED commit added both required defects:

```bash
CARD_NUMBER=4111-2222-3333-4444
```

and:

```csv
TX9999,travel,INVALID_STATUS,NOT_A_NUM
```

#### Actual RED result

- Check conclusion: `failure`
- Job: https://github.com/Mahmoud-Almostshar/ledger-ci-231018365/actions/runs/49872143642/job/153684928657
- Log evidence:
  - `scripts/generate_ledger.sh:5:CARD_NUMBER=4111-2222-3333-4444`
  - `FAIL: secret-like pattern detected`
  - `FAIL: batches/batch2.csv:6 invalid STATUS: INVALID_STATUS`
  - `FAIL: batches/batch2.csv:6 invalid AMOUNT: NOT_A_NUM`
  - `RESULT: 3 CHECK(S) FAILED!`

#### Blocked merge

A real merge attempt against the protected branch was rejected by GitHub:

```text
HTTP 405
Repository rule violations found

Required status check "ledger-ci-gate" is failing.
```

#### Fix and GREEN result

The fix removed the leaked fake credential pattern, removed the malformed CSV row, and added:

```csv
TX2006,software,APPROVED,990
```

- Fixed head: `2fba4131296dfe9576191173ff82abd57b151585`
- Check conclusion: `success`
- Job: https://github.com/Mahmoud-Almostshar/ledger-ci-231018365/actions/runs/49872330571/job/153685611179
- Artifact: `payment-ledger-report`, ID `17032319883`, size `371` bytes
- Local gate result: `RESULT: ALL CHECKS PASSED!`

The RED commit was not deleted from the PR history. PR #2 was merged normally only after the GREEN check.

## 6. Final `main` verification

Final verified commit: `96813266c814bdddfb6abe9de6a39c16f3871b68`.

| Check | Result |
|---|---|
| Repository visibility | Public |
| Default branch | `main` |
| `ledger-ci-gate` check | `success` |
| Normal PR merges | PR #1, PR #2 |
| Branch protection ruleset | Active, no bypass actors |
| Script modes | `100755` for both scripts |
| `TX2006` in `batches/batch2.csv` | Present |
| Fake credential pattern in final files | Absent |
| Job summary report | Present in job log / step summary |
| Artifact | `payment-ledger-report` |

- Final run: https://github.com/Mahmoud-Almostshar/ledger-ci-231018365/actions/runs/49872417835
- Final job: https://github.com/Mahmoud-Almostshar/ledger-ci-231018365/actions/runs/49872417835/job/153685925160
- Final artifact ID: `17034411826`
- Final artifact size: `371` bytes
- Final artifact digest: `sha256:4229b08133a6fcb68881f21c52f0c9164c119e2f9f2a9ab511e0bd61225c5f29`
- Expired: `false`

## 7. Final production report

Generated from the final `main` batch files:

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

## 8. Local test results

The following were executed locally with Git Bash:

- `bash -n scripts/generate_ledger.sh` — passed
- `bash -n scripts/check_ledger.sh` — passed
- `./scripts/check_ledger.sh` — `RESULT: ALL CHECKS PASSED!`
- `diff -u <(./scripts/generate_ledger.sh tests/sample_batches) tests/expected_output.txt` — no differences
- Production report generation — passed and matched the configured threshold
- Git index mode — `100755` for both shell scripts

## 9. Integrity notes

- The branch protection ruleset was never disabled, weakened, or bypassed.
- All PR merges used the normal `merge` method.
- GitHub itself blocked the RED PR merge with HTTP 405 while the required check was failing.
- The RED commit remains in PR #2 history.
- No required check result was manually created, altered, or marked successful.
