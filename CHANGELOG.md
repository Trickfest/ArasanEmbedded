# Changelog

## Unreleased

## 1.8.1 - 2026-12-18

### Fixed

- Preserve spaces in the embedded engine’s NNUE, opening book, and learning
  file paths. Earlier versions could fail to start, skip the opening book,
  or load another network whose name matched the first part of the path.
  Both bundled and caller-supplied networks use the complete path.

### Changed

- Refresh Arasan to `fd331c42be02a5b62d6c75c40a85a89abbe4e00d`. The search
  now skips pre-search pruning when a move is excluded. The Swift API, bundled
  `arasanv11-20261205.nnue` network, and Fathom revision are unchanged.

## 1.8.0 - 2026-12-09

### Changed

- Refresh vendored Arasan to `0b3ed483ce5ec56bb2690837a802089f99cf92af`,
  11 commits after the 1.7.0 snapshot. This includes upstream UCI hash-option
  validation, input buffering fixes, and per-resource initialization tracking.
- Bundle the retrained `arasanv11-20261205.nnue` (35,217,152 bytes). Default
  SwiftPM clients receive the resource automatically. Replace any caller-supplied
  copy of the previous network.

### Fixed

- Clear native resource initialization state when an embedded session ends.
  A native network load failure reports an error and ends the engine session
  without terminating its host.

## 1.7.0 - 2026-11-29

### Changed

- Refresh vendored Arasan to `f9b4f5e5b17b7cb060387918a0946265072310fb`
  (`v26.1-58-gf9b4f5e`), nine upstream commits after the 1.6.0 snapshot.
- Bundle the retrained `arasanv11-20261117.nnue` and update the Swift and native
  preflights for its 35,728,640-byte size. The network format remains version 11.
  Default clients receive the resource through SwiftPM. Clients providing their
  own copy of the old network must update it.
- Retain the upstream x86 SIMD and self-play source updates in the vendor tree.
  The Apple arm64 integration continues to use the same startup, thread,
  stream-input, and Fathom implementations.

### Validation

- Search the four-move promotion mate in Lichess puzzle `00LRq` at depth 14.
  The documented solution remains required.
- Compare the public API against the published `v1.6.0` baseline and verify
  the bundled network's filename, size, SHA-256, and format header.

## 1.6.0 - 2026-11-14

### Changed

- Refresh vendored Arasan to `99adddfbc73c4f51c8f9c068439d0844863dd2e9`
  (`v26.1-49-g99adddf`), forty-five upstream commits after the previous snapshot.
- Adopt version-11 pawn-pair/threat-feature inference and compressed weights,
  bundling `arasanv11-20261105.nnue` in place of the version-8 network. Update
  both Swift and native asset preflights to the matching size and format header.
- Compile the new pawn-pair and threat-feature implementation files and retain
  upstream's Apple-arm64 NEON optimizations. Keep Fathom, the stream-input patch,
  package-owned global initializer and 4 MiB engine-thread stack unchanged.
- Compare public API compatibility against the released `v1.5.0` baseline.

## 1.5.0 - 2026-10-20

### Changed

- Refresh vendored Arasan to `5d6be86cb74dd51df2b29f7f9e6bcbe95fb1765d`
  (`v26.1-4-g5d6be86`), updating package-relevant build/release metadata,
  documentation, and Intel-only SIMD compile-time branching. Upstream
  opening-book tooling/material is not part of the embedded package update.
- Retain the current NNUE, Fathom source, embedded stream-input adjustment,
  package-owned global initializer, and 4 MiB engine-thread stack unchanged.
- Compare public API compatibility against the released `v1.4.0` baseline.

### Tests

- Add the same independently authored opening, tactical, promotion, checkmate,
  and stalemate fixtures as StockfishEmbedded, preserving each engine's native
  no-move token and checking search recovery after terminal positions.
- Run optimized Release tests in the local gate, alongside existing Debug and
  Thread Sanitizer coverage. These test changes do not alter production code
  or public APIs.

### Documentation

- Align README and DocC organization with StockfishEmbedded, make readiness-gated
  search examples explicit, and add architecture/troubleshooting guides while
  clarifying current test-gate scope. These documentation changes do not alter
  public APIs or production/test behavior.

## 1.4.0 - 2026-10-09

### Changed

- Refresh vendored Arasan to `d013300031c382061d37941ca6acad43cd525145`
  (`v26.0-36-gd0133000`), including material-dependent evaluation scaling and
  search/test updates.
- Bundle `arasanv8-20261005.nnue` in place of the previous network; retain the
  unchanged version-8 format, Fathom revision, embedded stream-input patch,
  package-owned global initializer, and 4 MiB engine-thread stack.
- Compare public API compatibility against the released `v1.3.1` baseline.

### Fixed

- Include upstream issue #73's fix: rejecting an invalid FEN preserves the
  prior valid board, allowing a subsequent search without a reset or abort.
- Include upstream malformed-rank and truncated-FEN checks and the corrected
  en-passant hash calculation, with package regressions for these behaviors.
- Explicitly select the library scheme for Swift Package Index macOS Xcode
  builds to avoid automatic scheme-discovery failures.

### Added

- Enable Swift Package Index-hosted DocC documentation and add a concise
  package overview and quick start.
- Fill the remaining meaningful public-API documentation gaps for engine and
  soak-runner configuration.

## 1.3.1 - 2026-09-28

### Changed

- Refresh vendored Arasan source to upstream `master` commit
  `e3e6f436f223f8df8b762897a8ba189f069ee596` (`v26.0-25-ge3e6f436`) while
  retaining the current NNUE, Fathom revision, embedded stream-input
  adjustment, package-owned global initializer, and 4 MiB engine-thread stack.
- Compare public API compatibility against the previously released `v1.3.0`
  package baseline.

### Fixed

- Include Arasan's upstream issue #72 fix, which rejects FEN positions whose
  castling rights conflict with the pieces on the board.
- Add integration regressions for that invalid-FEN rejection and for repeated
  depth-8 searches across the reported position sequence with valid castling
  rights.

## 1.3.0 - 2026-09-15

### Changed

- Refresh vendored Arasan source to upstream `master` commit
  `d507b7cc583c1f0a4d02a794384b6fce2947e1a1` (`v26.0-18-gd507b7cc`), including
  its history-pruning and late-move-reduction updates.
- Update the bundled network to `arasanv8-20260906.nnue` and retain the current
  Fathom revision, embedded stream-input adjustment, package-owned global
  initializer, and 4 MiB engine-thread stack.
- Enable libc++ debug hardening for the native target, add a depth-8 regression
  search for the reported failure, and compare public API compatibility against
  the previously released `v1.2.0` package baseline.

### Fixed

- Include Arasan's upstream issue #71 fix, which clamps the requested
  late-move reduction against a guaranteed nonnegative maximum and prevents
  invalid bounds from reaching `std::clamp`.

## 1.2.0 - 2026-08-06

### Changed

- Refresh vendored Arasan source to upstream `master` commit
  `95e90f5cc2507564f99eaef420795809c0ee4781` (`v26.0-4-g95e90f5c`), covering
  the Arasan 26.0 release metadata and documentation plus four subsequent
  `master` commits with search futility and history heuristic updates.
- Preserve the embedded stream-input adjustment and the package-owned global
  initializer; upstream's NNUE network, Fathom revision, initialization
  sequence, cleanup sequence, and required thread-stack size are unchanged.
- Compare public API compatibility against the previously released `v1.1.0`
  package baseline.

## 1.1.0 - 2026-07-13

### Added

- Add one-command offline validation covering Debug and Release builds, native
  assertion stripping, normal and Thread Sanitizer tests, CLI smoke and soak
  runs, simulator and generic iOS builds, API compatibility, and source-archive
  license contents.
- Add `Scripts/run-github-ci.sh` to manually dispatch optional GitHub-hosted
  validation for an existing remote branch or tag without committing or pushing.
- Add regression coverage for callback-safe shutdown, raw `quit`, restart,
  concurrent lifecycle calls, process-option reset, command validation,
  callback ordering and suppression, stream framing/restoration, native stack
  size, wrapper-owned global initialization, startup under a constrained host
  stack limit, soak cancellation and event ordering, timeout recovery, and
  CLI/corpus validation.
- Package the default Lichess-derived corpus with `arasan-soak`, so an installed
  executable can run without relying on the source checkout.

### Changed

- Refresh vendored Arasan source to upstream `master` commit
  `c51273aa812c38bd54460adf68f2e15c32e74d71`, including removal of its
  unmaintained NUMA-only code.
- Deliver engine output in order on a wrapper-owned serial background queue and
  start each configured engine with one atomic UCI command batch.
- Make lifecycle operations serialized and restartable, enforce one active
  engine per linked package copy, use a 4 MiB native engine-thread stack, and
  make `stop()` idempotent, callback-safe, and blocking through teardown.
- Replace upstream `globals::initGlobals()` in the embedded entry path with the
  package-owned `initArasanEmbeddedGlobals()`, which mirrors its non-stack
  initialization without modifying vendored source.
- Validate NNUE format, resource paths, raw UCI commands, soak settings, FEN
  input, CLI numeric arguments, and external-asset manifests before native
  engine work begins.
- Require every timed-out soak search to reach its terminal `bestmove` before
  another position can start, and serialize structured event delivery.
- Build native assertions out of Release configurations while retaining them in
  Debug, and document the current Apple arm64 architecture boundary.
- Fix embedded searches at one Arasan thread because the current vendored pool
  cannot safely shrink a dynamically created worker during in-process teardown.
- Keep GitHub-hosted validation optional, manual-only, and nonblocking while
  running the complete validation script with release-tag history available for
  API comparison.

### Fixed

- Prevent handler-initiated shutdown from joining the callback's own thread and
  eliminate start/stop/restart races, early-returning concurrent stops, queued
  command backlog during shutdown, and stale callbacks after stop.
- Reset Arasan's process-global options between instances and fully restore the
  host process's C++ stream buffers, ties, locale, format flags, and state.
- Release Fathom tablebase mappings during teardown.
- Prevent physical Apple hosts from terminating during Arasan startup by
  avoiding process-wide stack resource changes and using the explicitly sized
  engine thread instead.
- Treat output flushes as flushes rather than fabricated newlines, synchronize
  shared output framing, and preserve partial final output safely.
- Contain recoverable NNUE, tablebase, engine-thread, and native exception
  failures at the package boundary instead of allowing vendor fatal exits.
- Make CLI failures return a normal nonzero status, harden fixture scripts, and
  cap corpus reads even through symlinks, remove false-positive soak success
  paths, and prevent stale-`bestmove` attribution.

### Compatibility

- Existing public entry points remain available, including recovered-timeout
  continuation, and `ArasanSoakRunner.stop()` is additive. New resource
  validation failures use an internal `LocalizedError`, preserving exhaustive
  switches over the existing public `ArasanEngine.Error` cases. Runtime NNUE
  changes through raw UCI are now rejected; create a new configured engine
  instead. Runtime `Threads` changes are also rejected, and embedded searches
  remain at one engine thread.

## 1.0.6 - 2026-07-05

- Update vendored Arasan source to upstream `master` commit
  `c4bfcab0d5873cb5f61531426fad7a1b3abfe7f1`.
- Replace the local mate-score hash clamp workaround with Arasan's upstream
  mate-distance-pruning root-cause fix for debug assertion crashes when
  quiescence search stores mate-range hash scores.
- Refresh vendored Fathom Syzygy source and Arasan provenance documentation for
  the new upstream snapshot.

## 1.0.5 - 2026-07-02

- Clamp Arasan mate-score hash conversion at mate bounds instead of aborting in
  debug builds when a mate-range score is stored from a deeper ply.

## 1.0.4 - 2026-07-02

- Update vendored Arasan source to upstream `master` commit
  `36774cd7581685491ad0e0f77ec7b3a0a5763376`.
- Pick up Arasan's upstream arm64 NEON sparse NNUE accumulation fix, replacing
  the previous local vendored patch for that issue.
- Preserve and document the package-specific embedded stream-input polling path
  used by the in-process UCI wrapper.
- Refresh Arasan provenance and vendored-update documentation for the new
  snapshot.

## 1.0.3 - 2026-06-29

- Detach `std::cin` from `std::cout` while Arasan runs against wrapper-provided
  streams, avoiding flushes against redirected output during engine shutdown
  and restart.
- Add repeated stop/search lifecycle coverage for active searches and fresh
  engine starts.

## 1.0.2 - 2026-06-29

- Fix embedded search-time command polling so `stop` is observed while Arasan is
  actively searching through the wrapper's C++ stream input.
- Stop joining the engine thread only after it exits, avoiding a detached native
  thread reading from wrapper input objects that have already been destroyed.
- Add lifecycle regression coverage for stopping an active deep search and
  starting a fresh `ArasanEngine` instance.

## 1.0.1 - 2026-06-29

- Fix arm64 NEON sparse NNUE accumulation so Arasan reports material
  imbalances correctly on Apple Silicon.
- Add a material-imbalance integration regression test that verifies large
  positive and negative centipawn scores.
- Document the local vendored Arasan NEON adjustment and update the vendored
  refresh process to preserve or reconcile it.
- Refresh the README relationship note now that `SwiftChessDemo` can run with
  either `StockfishEmbedded` or `ArasanEmbedded`.

## 1.0.0 - 2026-06-28

- Prepare the first public `ArasanEmbedded` release.
- Update README status and installation guidance for public SwiftPM use.
- Keep the package SPI-ready with a root `Package.swift`, `.spi.yml`, CI,
  semantic-version release guidance, and focused product documentation.
- Confirm the package remains intentionally narrow: it starts Arasan, applies
  runtime asset options, sends UCI commands, and returns raw UCI output lines.
- Keep the bundled Arasan NNUE resource model and caller-provided opening-book
  and Syzygy tablebase configuration.
- Suppress a third-party Fathom conversion warning at the wrapper boundary
  without modifying vendored source.
- Add `ArasanSoakRunner` and the `arasan-soak` CLI for repeated non-GUI engine
  validation.
- Add a curated Lichess CC0 puzzle corpus for soak and search regression tests.
- Expand package tests with lifecycle contract coverage and Lichess-backed
  tactical regression coverage.
- Add the short CLI soak run to CI and the documented release gate.
- Add `Docs/Testing.md` as the canonical guide for the test suite, CLI smoke,
  CLI soak, CI coverage, and release validation.
- Add a real opening-book integration fixture and optional external Syzygy
  tablebase integration test with cached, checksum-verified downloads.
- Migrate package tests from XCTest to Swift Testing, with engine-starting
  coverage isolated in one serialized suite.

## 0.1.0 - 2026-06-24

- Initial `ArasanEmbedded` package scaffold.
- Vendor Arasan from upstream `master` commit `ac0b2c14fdcaec44812407ca3af795c41c6460ac`.
- Add SwiftPM-first `ArasanEmbedded` library product and `arasan-smoke` CLI.
- Add in-process Arasan UCI wrapper, bundled NNUE resource, opening-book options,
  and caller-provided Syzygy tablebase configuration.
- Add package tests covering configuration validation, UCI handshake, short
  search, and process-wide single-engine policy.
- Add SPI-ready package metadata and CI workflow.
