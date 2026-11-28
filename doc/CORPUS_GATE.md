# Corpus gate (Stage B1 / B4 / C3)

Private test-card frames live in a separate **`lens24-corpus`** repository (not shipped on pub.dev).

## Capture (debug builds)

- **Android:** enable frame dump via demo long-press on the intro screen, or `Lens24FrameDump.setEnabled(true)`. Dumps land in `files/lens24-corpus-dump/` as portrait I420 (720×1280) plus `.meta.json`.
- **iOS:** `Lens24FrameDump` in the demo target (`#if DEBUG`); NV12 with `bytesPerRow` in metadata.

## Replay

- **Android:** `CorpusReplayInstrumentedTest` reads `androidTest` assets `corpus/expected.json` when present.
- **iOS:** `Lens24CorpusReplayTests` (device XCTest) reads bundled corpus or skips when absent.

## Acceptance (B4 / C3)

Per field recognition rate must stay within **0.5 percentage points** of the B1 baselines on both platforms, with **no increase** in Luhn-valid false positives.

Record baselines after Stage A3 (FP16 on both platforms) before merging core copies in Stage B.
