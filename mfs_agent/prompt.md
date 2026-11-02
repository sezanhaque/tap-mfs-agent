# Claude Code Prompt: Rewrite Tap Agent's Receipt and Printing to Match Tap Merchant (TDD)

## 0. Context and rules

**Working repo (to be changed): Tap Agent**
`/Users/sayedul/work/trust_and_pay/tap_agent_app/tap-mfs-agent/mfs_agent`

**Reference repo (READ-ONLY): Tap Merchant**
`/Users/sayedul/work/trust_and_pay/tap_merchant_app/tap_merchant_app/tap_merchant_app`

Tap Merchant has a working receipt feature (receipt-download, receipt dialog, Save, Share, Bluetooth thermal printing via Pigeon). It prints the full receipt correctly on several POS printer models.

Tap Agent has an older implementation (built on `print_bluetooth_thermal` and `esc_pos_utils_plus`). On POS printers it **does not print the whole receipt**. This was isolated: printing the **same transaction on the same printer** works perfectly from Tap Merchant and is cut short from Tap Agent. So the fault is in Tap Agent's pipeline (rendering, encoding, transport or sequencing), **not in the data**.

**Goal:** analyse both apps step by step, find the root cause of the truncation with evidence, then rewrite Tap Agent's receipt and print stack to match Tap Merchant's, using test-driven development, and roll it out completely (old code and old plugins removed, no fallback flag).

**Rules**
- Tap Merchant's **code** is the source of truth for the target behaviour and design. Do not rely on any earlier spec document; if one exists in either repo and disagrees with Merchant's code, follow the code and mention the difference.
- Never modify or commit to Tap Merchant. You may run its existing tests. If you need a byte dump from Merchant's pipeline for comparison, a throwaway scratch test is allowed only if it is deleted afterwards and `git status` in Merchant is clean at the end of the phase. Say when you do this.
- No production code in Tap Agent is created or edited before the Phase 2 approval.
- Decisions in Appendix B are settled. If the code contradicts one, raise it at a stop with file paths; do not silently deviate.
- Anything unknown: ask. Do not guess.
- Every claim in the analysis cites a file path (and line range where useful) or test output.

**Phases**

| Phase | What | Gate |
|---|---|---|
| 0 | Orientation in both repos (read-only) | none |
| 1 | Step-by-step comparison + root cause of the truncation | none |
| 2 | Refactor plan + test list | **HARD STOP. Wait for `APPROVED`.** |
| 3 | TDD: tests and core (data, renderer, encoder, transport contract) | **STOP. Wait for `APPROVED UI`.** |
| 4 | TDD: native Pigeon side, UI, mini statement wiring | **STOP. Wait for `APPROVED CLEANUP`.** |
| 5 | Complete rollout: delete old path and plugins, final verification | Final report |

---

## 1. Test data

- Use the agent app's **mini statement screen**, which has a manual receipt download, as the entry point for manual testing.
- Test transaction: `transactionType` **`DPDCPR`**, transaction ID **`DPDCR197E79O656`**.
- Real response: `json_responses/receipt_download_response.json` inside the Tap Agent repo (`mfs_agent/json_responses/receipt_download_response.json`). Read it in Phase 0.
- Copy it into Tap Agent's test fixtures (`test/fixtures/receipt/dpdcpr_receipt_download.json` or the repo's existing fixture convention). Before committing, mask personal values (names, phone/account numbers) **keeping each value's length and character class**, so rendering heights and wrapping stay identical. Report what you masked.
- Note: Tap Agent sends `DPDCPR` (a code) as `transactionType`, while Merchant sends a display string. Keep **Tap Agent's existing request contract** (path, method, body keys and values) exactly; only the layers above the API change. Report any contract difference between the apps in Phase 1.

---

## 2. Phase 0: Orientation (read-only)

### Tap Agent
1. Project basics: Flutter/Dart versions, `pubspec.yaml` + `pubspec.lock`, state management, DI, networking, models, error handling, localisation, navigation, folder conventions, existing tests and how they run.
2. Every place that downloads, shows, saves, shares or prints a receipt. Expected entry point: the mini statement screen's manual download. Confirm whether any other screen uses the same code.
3. The full receipt pipeline with file paths:
    - `receipt-download` call (path, method, body, response model, error handling)
    - receipt UI widget/dialog
    - how the print image or print content is produced (screenshot of a widget? `RepaintBoundary`? widget-to-image package? `esc_pos_utils_plus` text/image commands?), at what width and pixel ratio, whether the source widget is inside a scroll view or viewport
    - ESC/POS generation: profile, `PaperSize`, commands used, image command (`imageRaster`, `image`, `GS v 0`, `ESC *`), feed and cut
    - transport: `print_bluetooth_thermal` calls, connect/write/disconnect order, whether write results are awaited and checked, chunking, delays
    - Bluetooth permissions, enable flow, device list, pairing, long-press test print
    - saved printer / paper size preferences (key, storage, format)
    - save to gallery and share implementations
4. Resolve exact versions of `print_bluetooth_thermal`, `esc_pos_utils_plus` and their transitive dependencies (including `image`), and read their Dart, Kotlin and Swift sources in the pub cache: write implementation, buffer/chunk sizes, threading, how `writeBytes` signals completion, how images are converted and any height or size limits.
5. Native code in `android/` and `ios/` related to Bluetooth, storage, printing; manifest and Info.plist permissions; min/target SDK; iOS deployment target.

### Tap Merchant (reference)
6. The receipt module and printer module: folder tree, public API, configs (`ReceiptActionsConfig`, branding, printer profiles or their actual names), Pigeon definitions, Kotlin and Swift implementations, ESC/POS encoder, print renderer, 1-bit packer, banding, chunking/pacing, job state machine, device picker, test print, save, share, capture.
7. Its tests: what is covered, fixtures, golden files, fakes.
8. Its dependencies that the module needs (state management, codegen, fpdart, GetIt, Pigeon version, etc.).

---

## 3. Phase 1: Analysis report

### 3.1 Step-by-step parity table

One row per step, columns: **Step | Tap Agent (file:lines, behaviour) | Tap Merchant (file:lines, behaviour) | Difference | Effect**. Steps at minimum:

1. Trigger from the UI (button, debounce, concurrency)
2. receipt-download request and parsing
3. Receipt display
4. Print content generation (widget capture vs direct canvas, width, pixel ratio, colours, text scale, logo/stamp handling)
5. Conversion to printer format (grayscale/threshold/dither, 1-bit packing, width padding)
6. ESC/POS command stream (init, alignment, raster command, band height, feed, cut)
7. Permission and Bluetooth enable
8. Discovery, pairing, connection, timeouts
9. Writing bytes (chunk size, pacing, awaiting completion, error checking)
10. End of job (flush/drain, feed, disconnect timing)
11. Save to gallery
12. Share
13. Test print
14. Saved printer and paper-size preferences
15. Memory: peak allocations per step, isolate use, disposal

### 3.2 Root cause of the truncation

The same transaction prints fully from Merchant on the same printer, so find which step differs. For each hypothesis below, mark **confirmed / rejected / unverifiable** with evidence. Add any others you find.

| # | Hypothesis |
|---|---|
| H1 | The source image is already truncated: the captured widget sits inside a scroll view/viewport or fixed-height box, so only the visible part is captured |
| H2 | The image is wider than the printer's dot width (or the wrong `PaperSize`) and the printer drops or wraps data |
| H3 | One huge raster command exceeds a printer or library height/size limit; no banding |
| H4 | Bytes are written faster than the printer buffer drains (no chunking/pacing) and the tail is dropped |
| H5 | Disconnect (or a new job) happens before all bytes are delivered, because write completion is not awaited or the plugin returns before flushing |
| H6 | The write result is ignored, so partial writes go unnoticed |
| H7 | Insufficient feed at the end: the last lines are printed but stay below the tear bar/cutter |
| H8 | Image conversion in the `image` package resizes/crops or fails on tall images (memory pressure) |
| H9 | iOS BLE writes exceed `maximumWriteValueLength` and are silently truncated |
| H10 | Platform/timing differences only on certain printers (buffer size, baud) |

**Differential evidence (required where possible):** for the DPDCPR fixture, generate the full byte stream from Agent's pipeline and from Merchant's pipeline in tests, and compare: total length, raster width in bytes, raster height in dots, number and size of raster bands, trailing feed/cut, and how bytes are split into writes. Decode Agent's raster back to an image and save it as a test artefact to see whether the receipt is complete before transport (this directly confirms or rejects H1/H2/H8).

Conclude with: the root cause(s), the evidence, and **which test will fail on Agent's current code and pass after the rewrite** (the regression test).

### 3.3 Other findings
- Bugs, memory hot spots and missing edge cases in Agent outside the truncation.
- Differences between apps that matter for the port (state management, DI, codegen, Pigeon version, package naming, assets, localisation keys, theme tokens).
- Dependencies Merchant's module needs that Agent lacks.

---

## 4. Phase 2: Plan, then HARD STOP

1. **Target structure** in Agent: the receipt and printer modules ported into a self-contained folder (no imports from Agent app code inside it; Agent-specific wiring in a thin adapter at the entry point). Full file tree, new and deleted files.
2. **Adapter**: how the module's state management and DI fit Agent's existing architecture without changing the module internals.
3. **Data layer**: Agent's existing receipt-download contract kept; mapping into the module's receipt model.
4. **Native**: Pigeon definitions (version-compatible with Agent), Kotlin and Swift files, manifest and Info.plist changes, registration points.
5. **Dependencies**: to add, to remove (`print_bluetooth_thermal`, `esc_pos_utils_plus`, and `image` if nothing else uses it), with justification.
6. **Saved printer migration**: read Agent's existing stored printer/paper size; migrate if the ID format matches what the new module stores, otherwise drop it. Show the key mapping.
7. **Test list** (section 5) in the order you will write them, each with the behaviour it pins and whether it is expected to be red first.
8. **Deletion list** for Phase 5.
9. **Risks** and any questions for me.

**STOP. Do not write production code until I reply `APPROVED`.**

---

## 5. TDD rules and test plan

**Cycle for every unit:** write the test, run it and show it failing (red) for the right reason, write the minimum code to pass (green), refactor, run the full suite. Report each red/green briefly. No production code without a failing test first, except generated code, Pigeon output and pure wiring.

**Port strategy:** port Merchant's tests first (adapted to Agent's paths), watch them fail against the empty module, then port/implement the code until they pass. Do not lower assertions to make ports pass; if a Merchant test doesn't fit Agent, explain why at the next stop.

### Required tests

**Regression (write first)**
- R1: the test identified in 3.2 that reproduces the truncation against Agent's current pipeline. Run it against the old code once and record that it fails, then keep it as a regression test for the new pipeline.

**Data**
- D1: parse the DPDCPR fixture: sections, labels, values, logo handling.
- D2: null/missing logo, empty sections, missing `billingData`, non-success response code, null values render `-`.
- D3: request body for DPDCPR / DPDCR197E79O656 matches Agent's existing contract exactly.

**Rendering (pure Dart, no device)**
- P1: the print raster for the DPDCPR fixture has height equal to the measured content height plus margins (nothing cut), for each printer profile.
- P2: raster width equals the profile's dot width exactly (384 for 58 mm, 576 for 80 mm, plus any profiles Merchant has).
- P3: golden image of the DPDCPR print raster per profile (`matchesGoldenFile`).
- P4: a very tall synthetic receipt (e.g. 60 rows, long wrapping values) renders completely and is sliced so peak memory stays under the agreed threshold.
- P5: text scale and theme do not change the raster.

**Encoding**
- E1: 1-bit packer: known small images to exact bytes, including widths not divisible by 8 and pure black/white edges.
- E2: ESC/POS encoder golden bytes: init, alignment, raster band header (`GS v 0` width/height bytes little-endian), feed, cut.
- E3: banding: concatenated bands decode back to the original raster; no band exceeds the max height.
- E4: full job bytes for the DPDCPR fixture: total length and structure match Merchant's pipeline for the same profile.

**Transport contract (fake transport recording calls)**
- T1: chunking: chunks concatenate to exactly the job bytes, in order, each ≤ chunk size.
- T2: disconnect is never called before the final write completes.
- T3: a failed write mid-job ends in a failed state with the right reason; no further writes.
- T4: concurrent print requests: second is ignored while one is running.
- T5: closing the dialog mid-job: no crash, connection released.

**State machine (bloc tests)**
- S1: permission denied → granted; permanently denied → settings.
- S2: Bluetooth off; enable accepted/declined.
- S3: discovery results, timeout, picker closed.
- S4: pairing failure, connect timeout, disconnect at 50%.
- S5: success with progress; test print via long press.
- S6: remembered printer path, if Merchant has it.

**Native (where the repo setup allows)**
- N1: Kotlin unit tests for chunk/pacing logic extracted into a pure class.
- N2: Swift tests for write-length chunking if the iOS test target exists; otherwise document why not.

**UI (widget tests)**
- U1: mini statement manual download opens the new receipt dialog.
- U2: Save/Share/Print visibility follows config.
- U3: print button disabled/ignored while a job runs.

**Manual matrix (document, run by me)**
- DPDCPR / DPDCR197E79O656 printed from **both** apps on the same printer, compared physically. Must be identical in content and complete.
- 58 mm and 80 mm printers available to me; Android 9, 11, 12, 14+; iOS with a BLE printer.
- Test print via long press; printer off; disconnect mid-print; Bluetooth off mid-print.

---

## 6. Phase 3 to 5

**Phase 3 (TDD core):** fixtures, R1, data, rendering, encoding, transport contract and state machine against fakes. No native code, no UI. Run `flutter test` and `flutter analyze`.
**STOP.** Report test results, the R1 red→green evidence, and the root cause confirmation. Wait for `APPROVED UI`.

**Phase 4 (TDD native + UI):** Pigeon definitions and generated code, Kotlin, Swift, device picker, receipt dialog, save, share, adapter, mini statement wiring.
**STOP.** Report what to test on device and how. Wait for `APPROVED CLEANUP`.

**Phase 5 (complete rollout):**
- Delete Agent's old receipt/print code, unused assets and helpers.
- Remove `print_bluetooth_thermal`, `esc_pos_utils_plus` (and `image` if unused) from `pubspec.yaml`; remove native config they required if nothing else needs it.
- No feature flag, no fallback path.
- `grep` proves no references remain.
- Full `flutter test`, `flutter analyze`, Android release build and iOS build succeed.
- Final report: root cause, what changed, test summary, deleted files and packages, manual test matrix with expected results, known limitations (e.g. iOS cannot reach Bluetooth Classic-only printers, paper-out usually not reported).

---

## Appendix A: Constraints carried over from Merchant

- ESC/POS bytes built in Dart; native side is transport only.
- Print raster rendered directly at the printer's dot width, black on white, not a scaled screenshot.
- 1-bit conversion off the main isolate; buffers released as soon as possible; tall receipts sliced.
- Chunked writes with pacing; job completes only after the last chunk is delivered.
- Saved/shared image captured once at a fixed width, reused, temp files cleaned.
- No receipt payloads, names or numbers in logs.

If Merchant's code differs from any line above, Merchant's code wins; note the difference.

## Appendix B: Decision log (settled)

| # | Decision | Status |
|---|---|---|
| B1 | Tap Agent's receipt and print stack is rewritten to match Tap Merchant's | Confirmed |
| B2 | Test-driven development throughout | Confirmed |
| B3 | Analyse every step in both apps before planning | Confirmed |
| B4 | The truncation is not data-related: same transaction on the same printer prints fully from Merchant | Confirmed |
| B5 | Entry point in Agent is the mini statement screen (manual receipt download) | Confirmed |
| B6 | Test case: `DPDCPR` / `DPDCR197E79O656`; response JSON at `mfs_agent/json_responses/receipt_download_response.json` | Confirmed |
| B7 | Complete rollout: old implementation removed, no fallback flag | Confirmed |
| B8 | Scope: whole receipt stack (data mapping, dialog, capture, save, share, Pigeon transport, ESC/POS, rendering, device picker); Agent's statement screens otherwise unchanged | Default |
| B9 | Module internals kept as in Merchant; only a thin adapter matches Agent's conventions | Default |
| B10 | Module copied into a self-contained folder in Agent with no app imports inside, ready for later extraction to a shared package | Default |
| B11 | `print_bluetooth_thermal` and `esc_pos_utils_plus` removed from Agent | Default |
| B12 | Saved printer settings migrated if the ID format is compatible, otherwise dropped | Default |
| B13 | Agent's existing receipt-download request contract kept unchanged | Default |
| B14 | Fixture committed with personal values masked, lengths preserved | Default |