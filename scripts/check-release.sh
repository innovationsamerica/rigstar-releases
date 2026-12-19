#!/usr/bin/env bash
# Checks everything a release will publish before it is uploaded: the files to attach and the notes.
#
#   scripts/check-release.sh UPLOAD_DIR NOTES_FILE
#
# 1. gitleaks over the files and the notes (secrets).
# 2. scripts/check-personal-info.sh over the notes and every text file (personal data; needs .pii-patterns).
# 3. rigstar-image-scan over every image, firmware and source bundle, when it is on PATH: symbols, debug info,
#    build-host paths, secrets and personal data inside the binaries. A release is not uploaded without it.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
dir=${1:?usage: scripts/check-release.sh UPLOAD_DIR NOTES_FILE}
notes=${2:?usage: scripts/check-release.sh UPLOAD_DIR NOTES_FILE}
[[ -d "$dir" && -f "$notes" ]] || { echo "no such upload folder or notes file" >&2; exit 2; }

fail=0
say() { printf '\n== %s\n' "$*"; }

say "secrets (gitleaks)"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp "$notes" "$tmp/"
find "$dir" -maxdepth 1 -type f \( -name '*.txt' -o -name '*.md' -o -name '*.sha256' \) -exec cp {} "$tmp/" \;
gitleaks dir --no-banner --redact "$tmp" || fail=1

say "personal data (.pii-patterns)"
if [[ -f .pii-patterns ]]; then
    mapfile -t text < <(find "$tmp" -type f)
    scripts/check-personal-info.sh "${text[@]}" && echo "none found" || fail=1
else
    echo "FAIL: no .pii-patterns; copy .pii-patterns.sample and fill it in" >&2
    fail=1
fi

say "binaries (rigstar-image-scan)"
if command -v rigstar-image-scan >/dev/null; then
    shopt -s nullglob
    for f in "$dir"/*.img.xz "$dir"/*.bin "$dir"/*.elf; do
        rigstar-image-scan "$f" --pii .pii-patterns >"$tmp/scan.txt" || { cat "$tmp/scan.txt"; fail=1; continue; }
        echo "PASS $(basename "$f")"
    done
    for f in "$dir"/*-sources.tar.xz; do
        mkdir -p "$tmp/src" && tar -xJf "$f" -C "$tmp/src"
        rigstar-image-scan "$tmp/src" --pii .pii-patterns >"$tmp/scan.txt" || { cat "$tmp/scan.txt"; fail=1; continue; }
        echo "PASS $(basename "$f")"
        rm -rf "$tmp/src"
    done
else
    echo "FAIL: rigstar-image-scan is not on PATH (cargo install --locked --path pi-bridge/tools/image-scan in RigStar)" >&2
    fail=1
fi

say "result"
if [[ $fail -eq 0 ]]; then echo "PASS: ready to upload"; else echo "FAIL: do not upload"; fi
exit $fail
