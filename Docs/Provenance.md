# Provenance

`ArasanEmbedded` vendors Arasan from:

```text
https://github.com/jdart1/arasan-chess
```

Current vendored upstream commit:

```text
fd331c42be02a5b62d6c75c40a85a89abbe4e00d
```

The four upstream commits since 1.8.0 include a search change that disables
pre-search pruning when the search excludes a move. The vendored update also
refreshes upstream move-generation tests and build notes. The training utility
change falls outside the packaged files. The version-11 network is unchanged.
See the [upstream snapshot comparison][arasan-compare] and the original
[network training commit][arasan-training].

[arasan-compare]: https://github.com/jdart1/arasan-chess/compare/0b3ed483ce5ec56bb2690837a802089f99cf92af...fd331c42be02a5b62d6c75c40a85a89abbe4e00d
[arasan-training]: https://github.com/jdart1/arasan-chess/commit/7ed4359e1ea4ffdbb7b6cb12ca6f66233520ff7f

The package keeps its 4 MiB engine-thread stack, its in-process stream
adapter, and the same Fathom revision. The native bridge uses upstream's
per-resource readiness query when it releases tablebases.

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
ThirdParty/Arasan/network/arasanv11-20261205.nnue
```

Its checked-in identity is:

```text
Byte count: 35217152
SHA-256: 8c0299586f84a3366cbc7e1dd302fcc4faa9f3b238cee3aa5651f6e25400c635
Format header: 41 52 41 0b (ARA plus version 11)
Upstream Git blob: c19e9898e6f609e793b8dfbac704b03d04518bb4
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
- `ThirdParty/Arasan/src/protocol.cpp` preserves the full value of the
  `NNUE file`, `BookPath`, and `Learning file` UCI options in embedded builds.
  The upstream string extractor stops at the first whitespace character.
  `SyzygyPath` already takes the complete value. Standalone parsing is unchanged.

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

The package-owned entry point calls `initArasanEmbeddedGlobals()`, which
mirrors upstream `globals::initGlobals()` without changing the process-wide
stack limit. `AEEngine` provides a 4 MiB pthread stack. Reconcile the two
initializers when updating the vendored source.

The embedded build also adjusts `ThirdParty/Arasan/src/globals.cpp`. Cleanup
clears the engine's per-resource initialization flags so a new session loads
its own configured network. A fatal network load throws to the existing
native bridge error handler, which reports the error and ends the session.
Both preflights check the compressed version-11 header and byte count above.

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
