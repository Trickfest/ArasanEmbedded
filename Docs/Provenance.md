# Provenance

`ArasanEmbedded` vendors Arasan from:

```text
https://github.com/jdart1/arasan-chess
```

Current vendored upstream commit:

```text
f9b4f5e5b17b7cb060387918a0946265072310fb
```

Commit message:

```text
fix game reference
```

Git describes this snapshot as `v26.1-58-gf9b4f5e`. The nine commits since
1.6.0 include a version-11 network retrained using additional Leela Chess Zero
self-play data, upstream self-play tool updates, and an x86 VNNI build change.
The package builds the Apple arm64 NEON path and bundles the retrained network.
See the [upstream snapshot comparison][arasan-compare] and
[network training commit][arasan-training].

[arasan-compare]: https://github.com/jdart1/arasan-chess/compare/99adddfbc73c4f51c8f9c068439d0844863dd2e9...f9b4f5e5b17b7cb060387918a0946265072310fb
[arasan-training]: https://github.com/jdart1/arasan-chess/commit/b73b4359e5b63b1c2adc9f859efe53fee832b571

The upstream entry point, global initialization/cleanup, required 4 MiB thread
stack and Fathom revision are unchanged from the previous snapshot. The existing
package-owned startup replacement and stream-input integration remain in place.

## Included Upstream Material

The vendored copy under `ThirdParty/Arasan` includes:

- Arasan engine source under `ThirdParty/Arasan/src`
- selected upstream documentation under `ThirdParty/Arasan/doc`
- upstream `LICENSE` and `README.md`
- the current Arasan NNUE network file required by this package
- the Fathom Syzygy probing submodule materialized under
  `ThirdParty/Arasan/src/syzygy`

The package currently bundles this Arasan NNUE file as a SwiftPM resource:

```text
ThirdParty/Arasan/network/arasanv11-20261117.nnue
```

Its checked-in identity is:

```text
Byte count: 35728640
SHA-256: 56a2efb6b1d007719a9b123b695b6740c3810f2fab59d7dfc740d8669a6c4ca1
Format header: 41 52 41 0b (ARA plus version 11)
Upstream Git blob: 0b5252a3f38a0da113f6b9cdfb5bc7a3360aa162
```

`Scripts/validate.sh` verifies the file's byte count, SHA-256, and format
header before building. The Git blob ID identifies the upstream copy.

The materialized Fathom source comes from:

```text
https://github.com/jdart1/Fathom
c9c6fef0dddc05d2e242c183acf5833149ab676d
```

## Local Vendored Adjustments

`ArasanEmbedded` carries wrapper-specific adjustments in the vendored source:

- `ThirdParty/Arasan/src/input.cpp`: when `ARASAN_EMBEDDED_STREAM_INPUT` is
  defined, command polling reads from redirected C++ streams instead of polling
  platform stdin file descriptors. This lets the in-process wrapper feed UCI
  commands without running Arasan as a separate process.

The arm64 NEON `dpbusd_epi32` sparse NNUE accumulation fix is now included
upstream in Arasan commit `58c58cf9`, so this package no longer carries that
fix as a local vendored adjustment.

Arasan's mate-distance-pruning fix for issue #70 is now included upstream in
Arasan commit `b2cbcae8`, so this package no longer carries a local hash-score
clamp workaround for that debug assertion.

Arasan's late-move-reduction clamp fix for issue #71 is included upstream in
commit `d507b7cc`. The package carries that corrected search code directly and
does not maintain a duplicate local patch.

Arasan's response to the bare-FEN correction-history report in issue #72 is
included upstream in commit `e3e6f436`. The package carries the added
castling-state validation directly and exercises both invalid-rights rejection
and the reported ten-position sequence with valid castling rights in its
integration tests.

Arasan's issue #73 fix is included upstream in commit `89566585`: FEN parsing
uses a temporary board and only replaces the current position on success.
Commit `3fa256bc` also rejects malformed ranks, avoids reading past truncated
input, and corrects the en-passant hash calculation. The package carries these
as unmodified upstream code, with regressions for board/hash preservation and
a depth-8 UCI search after rejecting the originally reported castling FEN.

No local adjustment is carried in `ThirdParty/Arasan/src/globals.cpp`. The
package-owned embedded entry point instead calls
`initArasanEmbeddedGlobals()`, which mirrors upstream
`globals::initGlobals()` without its process-wide stack-limit mutation.
`AEEngine` supplies the required 4 MiB pthread stack directly, preventing the
upstream failure path from terminating a physical Apple host. The two
initializers must be reconciled whenever the upstream snapshot changes.
The upstream entry point, initialization, cleanup, and thread-pool source are
byte-identical to 1.6.0. The new weights use the existing compressed version-11
format. Both Swift and native preflights now require the new byte count, so
caller-supplied copies of the 1.6.0 network fail startup validation. The
materialized Fathom source remains byte-identical to the previous release.

Package-owned bridge code converts Fathom's otherwise fatal allocation/mapping
paths into C++ exceptions at the include boundary and catches them on the
engine thread. That containment lives in
`Sources/CArasanEmbedded/ArasanSyzygyProbe.cpp`; the materialized Fathom files
are unchanged.

## Excluded Upstream Material

The retained core `src` tree includes `src/util`, including the upstream
`makebook` source used to regenerate the package's tiny opening-book fixture.
Those utility programs are not exposed as package products. The package
intentionally does not vendor Arasan's GUI, GUI fonts, Visual Studio project
files, external upstream test corpus, opening-book source material, training
logs, or NNUE training-source files. Those assets are not needed to build or
use the embedded UCI wrapper and would make the Swift package larger and less
focused.

Opening-book support remains available through caller-provided `book.bin`
files; see `Docs/OpeningBooks.md`.

## License

Arasan is MIT licensed by Jon Dart. The upstream license file is preserved at:

```text
ThirdParty/Arasan/LICENSE
```

The Fathom Syzygy probing source carries its own upstream license file at:

```text
ThirdParty/Arasan/src/syzygy/LICENSE
```

Do not remove either notice when updating vendored source.

Source and binary distributors must also retain the package-owned MIT notice at
the repository root. A binary-distribution notice bundle should therefore
include all three license files.
