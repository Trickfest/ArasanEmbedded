#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SYZYGY_DIR="${ARASAN_SYZYGY_FIXTURE_DIR:-$ROOT_DIR/.build/test-assets/syzygy}"
[[ "$SYZYGY_DIR" = /* ]] || SYZYGY_DIR="$PWD/$SYZYGY_DIR"

ARASAN_SYZYGY_FIXTURE_DIR="$SYZYGY_DIR" \
  "$ROOT_DIR/Scripts/prepare-syzygy-fixtures.sh"

cd "$ROOT_DIR"

ARASAN_RUN_EXTERNAL_ASSET_TESTS=1 \
ARASAN_SYZYGY_PATH="$SYZYGY_DIR" \
swift test --filter downloadedKQvKSyzygyFixtureProducesTablebaseHits

# Exercise the same real probes with repeated spaces in the directory name.
scratch="$(mktemp -d "${TMPDIR:-/tmp}/arasan-syzygy.XXXXXXXX")"
trap 'rm -rf "$scratch"' EXIT
mkdir "$scratch/My  Tables"
cp "$SYZYGY_DIR/KQvK.rtbw" "$SYZYGY_DIR/KQvK.rtbz" "$scratch/My  Tables/"
ARASAN_RUN_EXTERNAL_ASSET_TESTS=1 \
ARASAN_SYZYGY_PATH="$scratch/My  Tables" \
swift test --filter downloadedKQvKSyzygyFixtureProducesTablebaseHits

printf 'External asset Swift Testing suite passed.\n'
