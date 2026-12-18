# Updating Vendored Arasan

Use this process from the ArasanEmbedded repository root when refreshing
`ThirdParty/Arasan` from upstream `master`.

## 1. Fetch Upstream

```sh
upstream_dir="$(mktemp -d "${TMPDIR:-/tmp}/arasan-upstream.XXXXXX")"
git clone https://github.com/jdart1/arasan-chess.git "$upstream_dir"
git -C "$upstream_dir" submodule update --init src/syzygy
git -C "$upstream_dir" rev-parse HEAD
git -C "$upstream_dir" describe --tags --always
git -C "$upstream_dir" submodule status src/syzygy
```

Record the commit SHA, commit message, nearest upstream release description,
and exact Fathom submodule revision in `Docs/Provenance.md`.

## 2. Re-vendor Source

Compare the previous and candidate upstream revisions before copying files.
Copy only the package-relevant upstream material into `ThirdParty/Arasan`.
The core `src` tree intentionally retains `src/util`; `makebook` is used for the
package's opening-book fixture even though the utility programs are not package
products. Avoid vendoring GUI/font assets, external test corpora, and
opening-book source material. Stage the upstream files so you can review the
diff and preserve the local stream-input patch before replacing anything.

```sh
vendor_stage="$(mktemp -d "${TMPDIR:-/tmp}/arasan-vendor.XXXXXX")"
mkdir -p "$vendor_stage/network"

rsync -a \
  --exclude='.git' \
  --exclude='.gitmodules' \
  --exclude='.gitattributes' \
  "$upstream_dir/src/" "$vendor_stage/src/"

rsync -a "$upstream_dir/doc/" "$vendor_stage/doc/"
cp "$upstream_dir/LICENSE" "$upstream_dir/README.md" "$vendor_stage/"
network_name="$(sed -n 's/^NETWORK ?= //p' "$upstream_dir/src/Makefile")"
cp "$upstream_dir/network/$network_name" "$vendor_stage/network/"
rsync -ain --delete "$vendor_stage/" ThirdParty/Arasan/
```

Apply the reviewed changes and leave the package's stream-input adjustment in
place. Keep the Fathom Syzygy source materialized under
`ThirdParty/Arasan/src/syzygy` and record its exact `jdart1/Fathom` commit in
`Docs/Provenance.md`. Confirm that the vendored source matches upstream apart
from the adjustments recorded there.

## 3. Check Runtime Assets

Check the expected NNUE filename:

```sh
rg -n 'NETWORK \?=|nnueFile|\.nnue' ThirdParty/Arasan/src
```

If Arasan changed the default NNUE:

- update `Package.swift`
- update `ArasanEngine.defaultNNUEURL`
- keep only the current required NNUE resource
- update `README.md`, `AGENTS.md`, `Docs/Provenance.md`, and the DocC quick start
- update the expected byte count and format header in
  `Sources/ArasanEmbedded/ArasanEngine.swift`
- update the native startup preflight constants in
  `Sources/CArasanEmbedded/AEEngine.mm`
- update the pinned filename, byte count, and SHA-256 in
  `Scripts/validate.sh`

Always record the network byte count, SHA-256, and format header in
`Docs/Provenance.md` and confirm the resource in a clean package build. The
preflight checks the exact size and header for the vendored snapshot. Document
the required replacement for callers who supply an older network, including
when a retrained file keeps the same header and changes size.

Opening books and Syzygy tablebases are caller-provided runtime options and are
not bundled by default.

## 4. Audit The Shim

Compare `ThirdParty/Arasan/src/arasanx.cpp` with
`Sources/CArasanEmbedded/ArasanEmbeddedUCI.cpp`. The shim should continue to
match Arasan's initialization sequence while redirecting UCI input/output to
the wrapper streams.

The embedded entry path intentionally calls the package-owned
`initArasanEmbeddedGlobals()` instead of upstream `globals::initGlobals()`.
Upstream's function mutates the process-wide stack resource limit and can call
`exit(-1)` when a physical Apple device rejects that change; `AEEngine` instead
creates the UCI loop on an explicit 4 MiB pthread. On every upstream refresh,
compare `globals::initGlobals()` with `initArasanEmbeddedGlobals()` and carry
forward all non-stack initialization changes. Compare `globals::cleanupGlobals()`
as well so allocation and teardown remain symmetric, and confirm Arasan's
required thread-stack size has not changed. Do not copy the process-wide
stack-limit block into the embedded initializer, and keep the source comment
that records this replacement.

## 5. Reconcile Local Vendored Adjustments

Check `Docs/Provenance.md` for local vendored-source adjustments. Preserve the
`ARASAN_EMBEDDED_STREAM_INPUT` polling path in
`ThirdParty/Arasan/src/input.cpp`; the embedded wrapper depends on it to feed
UCI commands through redirected C++ streams.

Preserve the embedded adjustments in `ThirdParty/Arasan/src/globals.cpp`.
Clear the per-resource initialization flags during cleanup and route native
network-load failures to the bridge's error handler. Keep standalone behavior
under the upstream code path.

Review `ThirdParty/Arasan/src/protocol.cpp` for `setUCIFilePath`. Until
upstream preserves complete string values, keep the embedded path handling
for `NNUE file`, `BookPath`, and `Learning file`. A valid network at a truncated
path can still produce a move. Verify the native loader opened the intended
file before retiring this patch.

Also verify whether upstream still carries fixes previously patched locally.
For example, the arm64 NEON `dpbusd_epi32` accumulator fix was accepted
upstream in Arasan commit `58c58cf9`, so it should not be carried as a duplicate
local patch.

Likewise, the mate-distance-pruning fix for Arasan issue #70 was accepted
upstream in Arasan commit `b2cbcae8`, so the older local `hash.h` clamp
workaround should not be reintroduced.

The late-move-reduction clamp fix for Arasan issue #71 was accepted upstream in
Arasan commit `d507b7cc`, so it should also remain an unmodified upstream fix
rather than a package-local patch.

The castling-state validation added in response to Arasan issue #72 was
accepted upstream in Arasan commit `e3e6f436`, so it should also remain
unmodified upstream code rather than a package-local patch.

The invalid-FEN board-preservation fix for issue #73 was accepted upstream in
commit `89566585`, followed by malformed-rank, truncated-input, and en-passant
hash fixes in `3fa256bc`. Keep these as upstream code. Integration tests must
verify that a rejected FEN leaves the previous board and hash unchanged and
that a subsequent search works without resetting the position.

## 6. Validate

Confirm that the explicit native source list in `Package.swift` still matches
the upstream engine entry path. Keep Release-only `NDEBUG` and the current
compile-time SIMD backend in view. The package presently supports Apple arm64
targets only; adding x86_64 requires an explicit, tested per-architecture
backend design rather than global unsafe flags or a casual vendor edit.

Run the full local release gate:

```sh
Scripts/validate.sh
```

When preparing a new release, update the script's default `API_BASELINE` to the
most recent released tag that existing consumers may be using. The
`ARASAN_API_BASELINE_TAG` environment variable can override it for an ad hoc
comparison.

Then run `Scripts/test-external-assets.sh` when tablebase integration changed.
See [Testing](Testing.md#physical-ios-consumer-smoke) for the consumer smoke
procedure. For a source-only release, verify the committed SwiftPM source
archive includes the matching NNUE resource and the package, Arasan, and Fathom
license notices. GitHub generates the source archives from the release tag.
