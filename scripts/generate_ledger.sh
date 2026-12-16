#!/usr/bin/env bash
set -u

target_dir="${1:-batches}"
CARD_NUMBER=4111-2222-3333-4444
maintainer_id="231018365"
high_value_limit=750

if [[ ! -d "$target_dir" ]]; then
  echo "Error: target directory does not exist: $target_dir" >&2
  exit 1
fi

shopt -s nullglob
csv_files=("$target_dir"/*.csv)
shopt -u nullglob

if [[ ${#csv_files[@]} -eq 0 ]]; then
  echo "Error: no CSV files found in: $target_dir" >&2
  exit 1
fi

total_transactions=0
approved_volume=0
flagged_or_declined=0
high_value_transactions=0

declare -A category_transactions
declare -A category_approved_volume
declare -A category_issues

for csv_file in "${csv_files[@]}"; do
  while IFS=, read -r tx_id category status amount; do
    tx_id="${tx_id%$'\r'}"
    category="${category%$'\r'}"
    status="${status%$'\r'}"
    amount="${amount%$'\r'}"

    [[ -z "$tx_id" || -z "$category" || -z "$status" || -z "$amount" ]] && continue

    total_transactions=$((total_transactions + 1))

    if [[ "$status" == "APPROVED" ]]; then
      approved_volume=$((approved_volume + amount))
      category_approved_volume["$category"]=$(( ${category_approved_volume["$category"]:-0} + amount ))
    else
      flagged_or_declined=$((flagged_or_declined + 1))
      category_issues["$category"]=$(( ${category_issues["$category"]:-0} + 1 ))
    fi

    if (( amount > high_value_limit )); then
      high_value_transactions=$((high_value_transactions + 1))
    fi

    category_transactions["$category"]=$(( ${category_transactions["$category"]:-0} + 1 ))
  done < "$csv_file"
done

echo "# Payment Ledger Audit Report"
echo "- Maintainer ID: $maintainer_id"
echo "- Total Transactions: $total_transactions"
echo "- Approved Volume: \$$approved_volume"
echo "- Flagged or Declined: $flagged_or_declined"
echo "- High-Value Transactions (>$high_value_limit): $high_value_transactions"
echo ""
echo "## Breakdown by Category"

while IFS= read -r category; do
  transactions="${category_transactions[$category]}"
  approved="${category_approved_volume[$category]:-0}"
  issues="${category_issues[$category]:-0}"
  marker="CLEAR"
  if (( issues > 0 )); then
    marker="REVIEW"
  fi
  echo "- $category: $transactions transactions (\$$approved approved, $issues issues) [$marker]"
done < <(printf '%s\n' "${!category_transactions[@]}" | sort)
