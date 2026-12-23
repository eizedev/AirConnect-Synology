#!/bin/sh
# Check the "What's New" text src/dsm7/info_changelog.sh writes into INFO,
# above all which upstream versions it covers: a package often skips some,
# and everything since the previous package has to be in the text.
#
# Usage: tests/info_changelog.sh
# Exit status: 0 if every case behaves as expected.

set -eu

REPO_ROOT=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
FAIL=0

cat >"$WORK/upstream" <<'END'
2.0.4
 - fourth

2.0.3
 - third a
 - third b

2.0.2
 - second

2.0.1
 - first
END

# upstream_lines <bundled version> <release heading>...: the upstream lines
# of the text for a package whose CHANGELOG.md has these releases.
upstream_lines() {
    version="$1"
    shift
    {
        printf '## [Unreleased]\n\n'
        for release in "$@"; do
            printf '## [%s] - 2026-01-01\n\n### Fixed\n\n- A fix.\n\n' "$release"
        done
    } >"$WORK/CHANGELOG.md"
    sh "$REPO_ROOT/src/dsm7/info_changelog.sh" Package "$WORK/CHANGELOG.md" pkg-url \
        Upstream "$WORK/upstream" upstream-url "$version" |
        awk '{ gsub(/<br\/>/, "\n"); print }' | sed -n 's/^- //p' | tr '\n' '|'
}

# check <what> <expected> <actual>
check() {
    if [ "$2" = "$3" ]; then
        echo "  ok: $1"
    else
        echo "  FAIL: $1"
        echo "    expected: $2"
        echo "    actual:   $3"
        FAIL=1
    fi
}

ALL='2.0.4: fourth|2.0.3: third a|2.0.3: third b|2.0.2: second|'

check "skipped versions are listed, each with its version" "$ALL" \
    "$(upstream_lines 2.0.4 2.0.4-20260301 2.0.1-20260101)"
check "a build before the release has its section lists the same" "$ALL" \
    "$(upstream_lines 2.0.4 2.0.1-20260101)"
check "a second package of the same version lists the same" "$ALL" \
    "$(upstream_lines 2.0.4 2.0.4-20260302 2.0.4-20260301 2.0.1-20260101)"
check "a pre-release does not count as the previous package" "$ALL" \
    "$(upstream_lines 2.0.4 2.0.4-20260301 2.0.3-20260201-pre 2.0.1-20260101)"
check "a second release of the same day counts" "2.0.4: fourth|2.0.3: third a|2.0.3: third b|" \
    "$(upstream_lines 2.0.4 2.0.4-20260301 2.0.2-20260201-2 2.0.1-20260101)"
check "without a skipped version the entries stand alone" "third a|third b|" \
    "$(upstream_lines 2.0.3 2.0.3-20260301 2.0.2-20260101)"
check "a previous version upstream does not list means only the bundled one" "fourth|" \
    "$(upstream_lines 2.0.4 2.0.4-20260301 1.9.9-20260101)"
check "the first package lists only the bundled version" "fourth|" \
    "$(upstream_lines 2.0.4 2.0.4-20260301)"

exit "$FAIL"
