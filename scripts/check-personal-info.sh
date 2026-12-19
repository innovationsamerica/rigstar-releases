#!/usr/bin/env bash
# Fails when a file contains a pattern from the gitignored .pii-patterns: as text (case-insensitive), as spaced
# ASCII hex ("4E 30 ...") or as contiguous ASCII hex ("4E30...").
#
#   scripts/check-personal-info.sh FILE...    (the pre-commit hook passes the staged files)
#
# Without .pii-patterns it does nothing, so a fresh clone still commits.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

patterns_file=".pii-patterns"
[[ -f "${patterns_file}" ]] || exit 0
[[ $# -gt 0 ]] || exit 0

to_hex() { printf '%s' "$1" | tr '[:lower:]' '[:upper:]' | od -An -tx1 | tr -d ' \n' | tr '[:lower:]' '[:upper:]'; }

status=0
while IFS= read -r pattern; do
    [[ -z "${pattern}" || "${pattern}" == \#* ]] && continue
    hex="$(to_hex "${pattern}")"
    spaced="$(echo "${hex}" | sed 's/../& /g; s/ $//')"
    for form in "${pattern}" "${spaced}" "${hex}"; do
        if hits="$(grep -rIliF -- "${form}" "$@" 2>/dev/null)"; then
            echo "PERSONAL DATA (a pattern from .pii-patterns) in:" >&2
            while IFS= read -r h; do echo "  $h" >&2; done <<<"${hits}"
            status=1
        fi
    done
done < "${patterns_file}"
exit ${status}
