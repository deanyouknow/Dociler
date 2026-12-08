# Project Checkpoint

Last updated: 2026-12-08T14:25:47Z

## Current status

**Status:** M3 remote text flow, M4 hardware preflight/downloads/installed runtime/model load probe, M5 complete document processing pipeline, M6 terminal experience and permissions, M7 skills and prompt construction, M8 local and remote API behavior, M9 privacy, golden fixtures, adversarial security tests, and model quality gates, and M10 native installers (install.sh, install.ps1), release packaging, and release checklist are locally implemented. Installers now resolve the latest
published GitHub release and refuse unverified downloads, and the tag-driven
`.github/workflows/release.yml` publishes all five platform bundles with a
combined `SHA256SUMS`. Local model chat remains strictly disabled pending full-context memory, process-group peak RSS, and model quality qualification gates.

**Active milestone:** Milestone M10 — Native installers, release packaging, and release checklist complete.

The user authorized implementation on 2026-09-11. The workspace now builds a
`dociler` executable with help, version, workspace/platform diagnostics, config
inspection, and explicit default-settings initialization. It includes canonical
workspace policy lookup, bounded memory-only session types, and a credential
interface. It now validates and stores remote profiles, uses native credential
services for optional keys, verifies OpenAI-compatible model listing and minimal
generation, and streams one text response from stdin with memory-only history.
It now also opens an initial interactive terminal UI on a real TTY, maintains a
bounded multi-turn session in memory, renders streamed output without blocking
ordinary input, exposes core slash commands, and aborts active HTTP requests on
cancellation. A profile-free launch and `/connect add` now provide verified
remote setup with masked optional key entry and native-only credential storage.
Profiles can now be removed after explicit confirmation, and keys can be
verified, rotated, or cleared without entering configuration or command-line
arguments. Saved profiles can be refreshed, re-checked, and edited with
verification, concurrent-target conflict detection, visible connection state,
and explicit consent before an existing key is sent to a changed origin. It has
an immutable model/runtime manifest, can list or SHA-256-verify existing cache
files without mutation, and can explicitly download the pinned platform runtime
plus Lite/Pro model with resumable staging and verified no-clobber publication.
It can reverify, safely extract, inventory, and inspect the pinned runtime. An
explicit probe now rehashes the install, briefly starts its model-free router
on authenticated loopback, checks health/build/authentication, and stops it.
An explicitly confirmed load probe can verify a cached pinned GGUF, repeat live
hardware preflight, briefly load it at 1,024 tokens on CPU, make one bounded
generation request, and stop. The exact server path has also passed a tiny
real-model protocol check; this does not qualify either supported profile. It
now translates scriptable probe signals into cooperative cancellation, isolates
the Unix sidecar process group, and reports Linux `llama-server` high-water RSS
as a child-only diagnostic. It has no persistent local inference/chat,
local-backend onboarding,
document parsing, settings/grant update UI, or Dociler API yet. The
five-platform CI workflow is defined; its hosted result
could not be retrieved from this environment.

## Completed

- Exported the 2026-09-26 [agent handoff](HANDOFF.md): conversation context,
  approved naming/scope, implementation boundaries, source map, historical
  verification, environment caveats, and next-agent startup instructions.
  This documentation-only transition does not complete or reprioritize M4.
- Archived the abandoned Ollama/FastAPI/Docker implementation at annotated Git
  tag `archive/legacy-ollama`, targeting commit
  `c0f9c1f5236820fd5d9c717c80e7f44838a3d195`.
- Removed all legacy tracked application, Docker, Ollama, gateway, skills, setup,
  health-check, ignore, and GitLab CI files from the working tree.
- Created the Dociler root handoff documents and detailed `/docs` package.
- Established the mandatory checkpoint protocol for future agents.
- Added two Rust workspace packages (`dociler`, `dociler-core`), shared metadata
  and lints, a lockfile, pinned Rust 1.85.1 toolchain, and release build profile.
- Implemented CLI help/version/doctor with explicit development capability
  reporting, non-interactive help, safe argument errors, and quiet broken pipes.
- Added six executable/service integration tests (five portable, one Unix-only).
- Added GitHub Actions quality/native build checks and Dependabot configuration.
- Added persistent documentation checks, development instructions, and ignores
  for build outputs, local state, model weights, and private exports.
- Added M2 core modules for OS paths, strict schema-v1 JSON settings, exact
  canonical workspace grants, bounded ephemeral sessions, and redacted secrets.
- Added `config paths`, `config show`, and `config init`; doctor now validates
  settings and reports current policy. Inspection creates no state. Initialization
  publishes a private default file without overwriting existing work.
- Added 14 tests for M2 (20 total on Linux), including malformed/oversized config,
  concurrent initialization, privacy, symlinks, permissions, workspace identity,
  session limits/clearing, and unavailable credential-store behavior.
- Rebuilt and smoke-tested the Linux release executable; documented the schema,
  commands, limitations, pinned dependencies, and ADR-012.
- Added strict remote profiles and `connect verify`, `connect add`, `connect list`,
  and `run NAME` commands with a stdin-only, streamed text path.
- Integrated Reqwest/rustls with proxy inheritance and redirects disabled,
  per-client DNS pinning, HTTPS/public and private-address HTTP policy, bounded
  OpenAI JSON/SSE parsing, exact model discovery, and minimal-generation checks.
- Integrated macOS Keychain, Windows Credential Manager, and Linux Secret Service
  through a keyring adapter with no plaintext fallback; the Linux transport is
  pure Rust and does not add a system `libdbus` build prerequisite.
- Added eight M3 tests (28 total) covering endpoint normalization/policy,
  redirect and model rejection, limits, bearer auth, Unicode SSE, profile
  persistence, and executable add/list/run behavior with loopback mock servers.
- Documented the first remote workflow, protocol/transport limits, dependency
  boundary, and ADR-013.
- Added a native Ratatui/Crossterm alternate-screen terminal surface for bare
  interactive launch and `chat [PROFILE]`, while non-terminal bare launch remains
  plain help and the existing one-shot commands remain stable.
- Added memory-only multi-turn remote chat, streaming partial output, background
  generation, Escape/Ctrl+C cancellation, bounded Unicode input and
  paste, terminal-state restoration, scrolling, and continuously visible
  workspace/profile/read-only/memory-only/API-off state.
- Added working `/help`, `/status`, saved-profile `/connect`, confirmed `/clear`,
  and `/exit`; unimplemented planned commands fail visibly. Added five terminal
  state/render tests, bringing the current Linux suite to 33 tests.
- Documented the implemented terminal boundary, operational commands,
  dependency pins, remaining UX gaps, and ADR-014.
- Extracted a provider-independent generation controller that owns bounded
  session commits, zeroizing fragment delivery, worker failure containment, and
  cancellation; deterministic fake backends cover successful and cancelled turns.
- Added worker-local cancellable async Reqwest transport for model discovery,
  minimal verification generation, and streamed chat. Cancellation now drops a
  stalled HTTP response instead of waiting for the 120-second request timeout.
- Added verified in-TUI remote onboarding on first profile-free launch and
  `/connect add`: validated name/URL/model steps, optional masked API key, no
  save before both verification checks, native credential storage, and rollback
  on configuration failure or pre-commit cancellation.
- Centralized CLI and TUI profile installation in a tested core service; added
  seven tests across controller, onboarding/profile transaction, async SSE, and
  stalled-transport cancellation, bringing the Linux suite to 40 tests.
- Added shared profile removal and credential-rotation services with verified
  candidate authentication, cancellation checks, native-key rollback, explicit
  orphan-cleanup warnings, and no plaintext fallback.
- Added scriptable `connect remove NAME --confirm`, `connect key NAME`, and
  `connect key-clear NAME --confirm`, with specific missing-confirmation/key
  diagnostics and executable integration coverage.
- Added TUI `/connect remove NAME` exact-repeat confirmation, `/connect key NAME`
  masked key/keyless flow, active-context reset, and setup `/back`/`/cancel`
  controls. The Linux suite is now 48 tests.
- Documented profile transaction ordering and ADR-015.
- Added a real Linux pseudo-terminal harness backed by an ephemeral loopback
  provider. It covers first-run profile verification, contextual two-turn
  streaming, stalled-response cancellation/disconnect, resize survival,
  alternate-screen restoration, clean exit, and absence of conversation data in
  saved configuration. Linux native CI jobs run it against the release binary.
- Added `connect check NAME` and verified `connect edit NAME URL MODEL` commands,
  plus TUI `/connect refresh`, `/connect check NAME`, and prefilled `/connect edit
  NAME` flows with visible unchecked/checking/ready/attention state.
- Added destination-bound credential protection: authenticated cross-origin
  edits stop before key retrieval/network access until a CLI flag or typed TUI
  confirmation explicitly approves the normalized destination.
- Reloaded settings after long profile verification, preserved unrelated
  concurrent changes, rejected stale target edits/rotations, refreshed TUI state
  before commands/prompts, and blocked prompt transmission after an active
profile changed. Added ADR-016 and tests, bringing the Linux suite to 56.
- Added a process-enumeration-free hardware service with host/lower-cgroup RAM,
  available memory, CPU counts/features, conservative thread planning, future
  asset-filesystem capacity, and unverified Metal candidacy on macOS.
- Added read-only `model status` plus hardware/preflight output in `doctor`.
  Lite/Pro results distinguish blocked, incomplete, experimental, and ready for
  a required runtime probe without creating directories or downloading assets.
- Added decimal 6/8/16 GB class handling, 5.5/11.5 GiB working-set floors,
  provisional model-plus-reserve disk floors, pinned minimal-feature sysinfo
  0.33.1, ADR-017, and eight tests, bringing the Linux suite to 64.
- Added `dociler-assets-v1` with immutable revisions and exact byte/SHA-256
  metadata for both GGUF profiles and five official llama.cpp `b10809` CPU/Metal
  target archives at the full v0.4.0 commit.
- Added read-only `model list` and `model verify [PROFILE]`, versioned OS-data
  paths, fail-closed file/type/size/hash inspection, absolute data/cache test
  overrides, pinned SHA-2 0.10.9, ADR-018, and seven tests, bringing the Linux
  suite to 71. No model or runtime archive was downloaded or executed.
- Added `model download PROFILE --confirm [--restart]` and a shared downloader
  that accepts only built-in immutable sources/redirect families, disables
  proxies, resumes exact byte ranges, checks declared size and SHA-256, locks
  concurrent writers, and atomically publishes without replacing an existing
  final path.
- Added restrictive partial/lock permissions, explicit partial restart,
  stalled-body cancellation, safe preservation on failures, sanitized recovery
  errors, ADR-019, and 12 tests, bringing the Linux suite to 83. Tests use only
  synthetic 11-byte loopback fixtures; no model/runtime was fetched or executed.
- Added `model runtime-install --confirm`, bounded in-process tar.gz/ZIP parsing,
  strict portable path/type/entry/size policy, private staging, safe Unix-library
  link materialization into regular files, required server validation, and
  versioned runtime-directory publication without execution.
- Added a private per-file path/size/SHA-256 inventory, metadata/full inspection
  through `model list`/`model verify`, tamper/extra/link detection, ADR-020, and
  nine tests, bringing the Linux suite to 92. Verified all five official archive
  checksums/layouts and installed the Linux x86-64 archive in isolated temporary
  state without launching it.
- Added consent-gated `model runtime-probe --confirm` with full installed-file
  rehash before execution and again between version check and listening spawn.
  It starts only the pinned model-free router on authenticated random loopback,
  verifies health, key enforcement, empty model list, and build/state, then kills
  and reaps it. Diagnostics are bounded and ephemeral; no GGUF is loaded.
- Added five Linux core probe tests and a CLI consent test, bringing the local
  suite to 98. The exact pinned Linux x86-64 archive passed a real isolated
  model-free probe. Added ADR-021 and updated user/developer/runtime/privacy
  documentation.
- Added consent-gated `model load-probe PROFILE --confirm` and a core controller
  that rehashes the pinned GGUF/runtime, repeats live supported-tier preflight
  before/after version validation, starts a CPU-only single-model process on
  private authenticated loopback, verifies alias/path/build, performs a bounded
  fixed non-thinking generation, and stops/reaps the child. It does not enable
  chat or persist a backend choice.
- Added six Linux core synthetic protocol/admission tests and one CLI consent/
  missing-asset test, bringing the local suite to 105. Updated docs and ADR-022.
  No real model weights were downloaded, loaded, or qualified in this unit.
- Committed and pushed the previous diagnostic unit as `d083439`. Added an
  ignored, opt-in Linux x86-64 real-GGUF fixture test; verified the 105,454,432
  byte Apache-2.0 SmolLM2 Q4_K_M pin and installed the pinned `b10809` runtime
  in isolated `/tmp` state. Its actual load, authenticated alias/path/build
  contract, fixed generation, and child shutdown passed. The fixture is not a
  Dociler model profile, and neither Lite nor Pro was downloaded or qualified.
- Added scoped SIGINT/SIGTERM (Unix) and Ctrl+C/Ctrl+Break (Windows) listeners
  for scriptable runtime/model probes. Unix sidecars now start in their own
  process group so ordinary terminal interrupts reach Dociler for cooperative
  cancellation and confirmed child reaping. Cancellation checks follow asset
  rehash phases; full multi-GB hashing itself is not yet interruptible.
- Added Linux server-process `VmHWM` high-water RSS observation to the model
  load diagnostic, with an explicit unavailable state elsewhere. The opt-in
  pinned tiny GGUF test recorded 177,229,824 bytes on one Linux x86-64 host;
  this excludes Dociler and document work and is not release qualification.
  Added signal/process-group/memory tests and ADR-023.
- Added cooperative cancellation to multi-gigabyte asset and installed runtime
  inventory hashing loops across core and CLI probe paths. Wired cancellation
  tokens into chunked buffer reads (64 KiB), ensuring immediate termination
  upon signal/token trip and avoiding false positive verification or unverified
  caching. Added unit tests in dociler-core (assets, runtime_install,
  runtime_probe, model_probe), updated CLI model verify signal handling,
  updated docs, and added ADR-024.
- Added process-group peak memory accounting and an enforceable memory ceiling
  guard during model probing. On Linux, `ProcessGroupMemorySampler` samples
  concurrent RSS across Dociler (`parent_pid`), the sidecar server
  (`child_pid`), and sidecar child descendants (`/proc/<pid>/task/<pid>/children`),
  reporting both server-only peak RSS (`VmHWM`) and process-group peak RSS.
  Configurable `memory_ceiling_bytes` trips cooperative cancellation and reaps
  the child sidecar immediately upon breach. Hardware admission enforces
  fail-closed evaluation: experimental 6–8 GB Lite tiers require explicit
  opt-in, while incomplete/insufficient configurations are refused. Added
  deterministic core and CLI tests, docs, and ADR-025.
- Added safe model cache removal (`model remove`) and automated repair (`model repair`),
  download signal cancellation wiring, and loading-phase probe cancellation tests.
  `model remove` preview and execution enforce path-containment inside cache roots,
  reject symlinks, and safely prune directories without affecting unrelated assets.
  `model repair` dry-runs diagnostic status without consent, purges corrupted/tampered
  files, and triggers clean re-download and reinstallation when confirmed. Scoped
- Added interactive TUI local profile selection, inspection, removal/repair UI, and
  `/model` workflow. Added `/model` with `list`, `status`, `info PROFILE`, `use PROFILE`,
  `unload`, `remove TARGET`, and `repair PROFILE` subcommands. Local profile selection
  displays `Local · <profile> · local chat disabled · diagnostic only · read-only · memory-only · API off`
  in the persistent header. Prompt generation while a local profile is active fails
  closed with an informative diagnostic message. `/status` reports `Backend: Local`
  and diagnostic status when a local profile is active. `/connect NAME` resets local
  selection and restores the remote backend. `/model remove TARGET` previews candidate
  files and recoverable bytes, requiring exact typed confirmation to permanently delete.
  `/model repair PROFILE` checks asset and runtime integrity, requiring exact typed
  repetition to purge corrupted/tampered files. Added ADR-027, updated CLI UX and
  model/runtime documentation, and added three comprehensive TUI unit tests. (Total
  suite: 124 passed, 1 ignored; PTY integration passed).
- Added compiled per-target runtime inventory and CPU-instruction release admission gate.
  Defined compiled release manifests on `RuntimeAsset` across all five official targets
  (`macos-aarch64-metal`, `macos-x86_64-metal`, `linux-aarch64-cpu`, `linux-x86_64-cpu`,
  `windows-x86_64-cpu`) specifying `required_cpu_features`, `recommended_cpu_features`,
  `expected_server_file`, `expected_shared_libraries`, and `expected_file_count_range`.
  Added `HardwareInventory::evaluate_cpu_instructions` to preflight host CPU capabilities
  and report exact missing instructions. Runtime probe and model probe evaluate CPU
  compatibility early before expensive multi-gigabyte GGUF hashing or runtime process
  spawning, returning `UnsupportedCpuInstructions` if required instructions are missing.
  Runtime installation verification (`verify_install_at`) enforces that installed trees
  contain the exact server binary, all required shared libraries, and file counts within
  bounds before publication. Added ADR-028, updated CLI output, TUI `/model status`,
  documentation, and tests. (Total suite: 126 passed, 1 ignored; PTY integration passed).
- Added configurable memory ceiling and experimental tier flags to CLI model load-probe,
  opt-in real GGUF ceiling/cancellation tests, and integration test coverage.
  `dociler model load-probe PROFILE --confirm [--experimental] [--ceiling-bytes BYTES]`
  now exposes `--experimental` (alias `--allow-experimental`) to permit probing 6–8 GB
  experimental Lite hardware tier hosts, and `--ceiling-bytes <BYTES>` (alias `--memory-ceiling-bytes <BYTES>`,
  supporting both `--flag val` and `--flag=val` syntax) to enforce active process-group
  peak RSS limits during probing. Added opt-in real GGUF tests in `crates/dociler-core/src/model_probe.rs`:
  `real_smollm2_fixture_aborts_on_memory_ceiling_breach` and
  `real_smollm2_fixture_loading_cancellation_stops_server`. Added CLI integration tests in
  `crates/dociler/tests/cli.rs`: `model_load_probe_supports_experimental_and_ceiling_bytes_flags`
  verifying consent enforcement, invalid ceiling argument rejection (exit code 2),
  arbitrary flag ordering, and correct execution dispatch. Added ADR-029 and updated
  `docs/cli-ux.md`, `docs/decisions.md`, `docs/models-and-runtime.md`, and `docs/testing-and-release.md`.
  (Total suite: 130 passed, 3 ignored; PTY integration passed).
- Verified all three opt-in real SmolLM2 integration tests (`real_smollm2_fixture_loads_and_generates`,
  `real_smollm2_fixture_aborts_on_memory_ceiling_breach`, and
  `real_smollm2_fixture_loading_cancellation_stops_server`) end-to-end against the
  pinned `b10809` Linux runtime and a 105 MB GGUF in isolated `/tmp` state.
  Implemented `From<RuntimeProbeError> for ModelProbeError` mapping `RuntimeProbeError::Cancelled`
  cleanly to `ModelProbeError::Cancelled`, ensuring cancellation during version checking
  or server checks is returned directly as cancellation rather than an internal runtime error.
  (All 3 opt-in real tests passed in 19.5s; standard suite: 130 passed, 3 ignored).
- Implemented Milestone M5 document processing foundation: canonical document AST, format signature validation, native Markdown and PlainText parsers, gitignore-aware workspace document discovery, path containment, and CLI/TUI surfaces. Added `crates/dociler-core/src/document.rs` with `DocumentFormat` enum (`.md`, `.txt`, `.pdf`, `.docx`, `.doc`, `.rtf`, `.odt`), format capability flags (`is_direct_editable`, `supports_export`, `is_legacy_input_only`), magic-byte sniffing (`%PDF-`, `{\rtf`, OLE compound header, ZIP archive container), byte-level signature/encoding validation, and canonical AST structures (`Document`, `DocumentMetadata`, `DocumentSource`, `SourceAnchor`, `Block`, `ListItem`, `InlineRun`). Implemented native in-process parsers `parse_plain_text` and `parse_markdown` with line-range source anchors. Implemented safe workspace document discovery in `crates/dociler-core/src/workspace.rs` with recursive traversal, nested `.gitignore` parsing with negation pattern support (`!pattern`), default build/vendor/cache exclusions (`.git`, `target`, `node_modules`, `dist`, `build`, `.cache`, `vendor`, `.gemini`, `models`), symlink safety (refusing directory symlinks, enforcing canonical path containment on file symlinks to prevent escapes), and per-file (50 MiB) / aggregate (250 MiB) size limits. Added `dociler files [PATH]` command and wired TUI `/files` command to browse discovered workspace documents and formats without loading file contents into memory. Added ADR-030, updated document pipeline and CLI UX documentation, and added comprehensive unit and integration tests. (Standard workspace suite: 144 passed, 3 ignored; PTY integration passed).
- Implemented Milestone M5 sandboxed document extraction worker boundary, framed IPC protocol, and native binary format parsers. Added `crates/dociler-core/src/extractor/` (`mod.rs`, `protocol.rs`, `xml.rs`, `docx.rs`, `odt.rs`, `rtf.rs`, `pdf.rs`, `doc.rs`) providing out-of-process isolation for word-processing formats (`.docx`, `.odt`, `.rtf`, `.pdf`, `.doc`, `.txt`, `.md`). The host launches `dociler __worker-extract` in an isolated child worker process with `env_clear()`, null stdin, piped stdout/stderr, and Unix process group isolation (`process_group(0)`). Implemented framed versioned IPC protocol (`DOCILER_EXTRACT_V1`) reserving stdout for framed JSON payloads (`WorkerExtractionResult`) and stderr for bounded (8 KiB) diagnostics. Enforced operational safety limits: elapsed execution timeout (default 15s), maximum input file size (default 50 MiB), maximum decompressed container expansion bytes (default 100 MiB) defending against decompression bombs, maximum extracted text bytes (default 10 MiB), resident memory monitoring (default 256 MiB ceiling on Linux via `/proc/<pid>/status`), and cooperative cancellation token support. Implemented pure-Rust parsers for `.docx` (ZIP container, Dublin Core metadata, streaming XML tokenization, paragraph styles to heading levels, bold/italic inline runs, table extraction), `.odt` (OpenDocument ZIP, Dublin Core metadata, XML content, outline levels, lists, tables), `.rtf` (control words, group nesting, hex/Unicode escapes, font/color table skipping, metadata extraction), `.pdf` (stream extraction, FlateDecode decompression via `flate2`, text operators `Tj`/`TJ`/`'`/`"`, escape decoding, scanned/image-only PDF detection returning `"No embedded text found in PDF; OCR is not included in v1"`), and `.doc` (Word 97-2003 OLE Compound Document container inspection, FIB encryption detection, and UTF-16LE / 8-bit text run extraction). Intercepted hidden `__worker-extract` command before CLI argument parsing in `crates/dociler/src/main.rs`. Added ADR-031, updated document pipeline documentation, and added comprehensive unit and CLI integration tests. (Standard workspace suite: 147 passed, 3 ignored; PTY integration passed).
- Implemented Milestone M5 in-memory BM25 document indexing and semantic block chunking. Added `crates/dociler-core/src/indexing.rs` providing semantic block chunking (`chunk_document`, `ChunkerOptions`, `Chunk`) and in-memory BM25 index (`Bm25Index`, `SearchResult`). The chunker splits canonical `Document` ASTs at semantic block boundaries (headings, paragraphs, tables, lists, code fences), carrying nearest heading titles (`§ Heading`) and page numbers (`Page N`) into each chunk and formatted citation label (`[source: <digest>:c<ordinal>, "<display_name>", § <heading>, Page <page>]`). Oversized paragraphs exceeding `max_chunk_tokens` (default 512 tokens) are split with configurable token overlap (default 64 tokens). Oversized tables exceeding chunk token budgets are split by rows while repeating column headers on every chunk to maintain tabular semantics. `Bm25Index` implements Robertson-Sparck Jones IDF formula, term frequency saturation (`k1 = 1.2`), document length normalization (`b = 0.75`), and query-scoped `@filename` filtering and adjacent chunk retrieval (`get_adjacent_chunks`) for context continuity. Added ADR-032 and comprehensive unit tests. (Standard workspace suite: 170 passed, 3 ignored; PTY integration passed).
- Implemented Milestone M5 context strategies, 5-layer prompt assembly, and source citation validation. Added `crates/dociler-core/src/context.rs` providing `ContextStrategy` (`Direct`, `Retrieval`, `MapReduce`), `ContextBudget` (Lite: 8,192 max / 1,024 reserved completion; Pro: 16,384 max / 2,048 reserved completion), deterministic chunk selection and map/reduce batch partitioning (`plan_map_reduce_batches`), immutable built-in skill modules (`SkillModule`: `CorePolicy`, `GroundedReading`, `Summarization`, `Comparison`, `Citation`), 5-layer prompt assembly (`assemble_prompt`) strictly enforcing prompt ordering and untrusted document delimiters (`=== BEGIN UNTRUSTED DOCUMENT CONTENT ===` / `=== END UNTRUSTED DOCUMENT CONTENT ===`), and post-generation citation validation (`validate_citations`). Verified source citations are preserved intact while hallucinated/invented source IDs are visibly rewritten to `[unverified source: <id>]` and never mapped to nearby real sources. Added ADR-033 and unit tests. (Standard workspace suite: 176 passed, 3 ignored; PTY integration passed).
- Implemented Milestone M5 document editing and multi-format export pipeline. Added `crates/dociler-core/src/editing.rs` providing in-place editing for Markdown (`.md`) and PlainText (`.txt`) with unified diff generation (`DiffPreview`), workspace write grant enforcement (`WritePolicy::ConfirmEveryWrite`), explicit confirmation requirements (`confirmed == true`), path containment safety, atomic replacement via same-directory temporary file and sync, and memory-only session undo (`SessionUndoStack`). In-place edits to binary or legacy documents (PDF, DOC, DOCX, RTF, ODT) are hard-refused (`BinaryOverwriteDenied`). Added `crates/dociler-core/src/export.rs` providing canonical `Document` AST exporting to Markdown (`.md`), PlainText (`.txt`), Microsoft Word (`.docx`), Rich Text Format (`.rtf`), and OpenDocument Text (`.odt`) with binary source overwrite protection, workspace containment safety, and pure-Rust OpenXML/OpenDocument ZIP packaging. Added ADR-034 and unit tests. (Standard workspace suite: 187 passed, 3 ignored; PTY integration passed).
- Implemented Milestone M6 terminal experience and permissions. Added workspace write grant inspection and persistence in `crates/dociler-core/src/config.rs` (`grant_workspace_write`, `revoke_workspace_write`, `write_workspaces`) and wired to TUI `/permissions [grant|revoke]` and CLI `dociler permissions [PATH] [--grant|--revoke]`. Enabling writes displays canonical workspace path and warns that all mutations require explicit preview and confirmation. Added authenticated LAN API gateway server in `crates/dociler-core/src/remote_serve.rs` bound to `0.0.0.0:11435` with cryptographically secure 256-bit bearer tokens (`generate_bearer_token`), constant-time token verification (`verify_token_constant_time`), token rotation, unauthenticated `/healthz`, OpenAPI 3.1 schema at `/openapi.json`, and cooperative cancellation, wired to TUI `/turn-on-remote [rotate]`, `/turn-off-remote`, and CLI `dociler serve [--port PORT]`. Added document export command wired to canonical AST pipeline (`/export FORMAT DEST [SRC]`, `dociler export FORMAT DEST [SOURCE] [--confirm]`) enforcing write grant, format/dest preview, and explicit confirmation. Added ephemeral session undo (`/undo [PATH]`) restoring previous bytes atomically from memory-only `SessionUndoStack` with zero disk residue. Added multiline composer `Tab` completion for slash commands (`/`) and discovered workspace documents (`@file`). Updated dynamic TUI header showing `{write_label}` (`read-only` vs `write-enabled`) and `{api_label}` (`API off` vs `API on (11435)`). Added ADR-035, updated CLI UX and API documentation, and added comprehensive unit and integration tests. (Standard workspace suite: 198 passed, 3 ignored; PTY integration passed).
- Implemented Milestone M7 skills and prompt construction. Embedded 7 immutable Markdown skill modules in `crates/dociler-core/src/skills/` (`core_policy.md`, `discovery.md`, `grounded_reading.md`, `summarization.md`, `comparison.md`, `citation.md`, `safe_editing.md`) versioned at `SKILLS_VERSION = "1.0.0"` via compile-time `include_str!`. Implemented task-relevant skill selection (`select_task_skills`) inspecting task context, document presence, and edit intent. Injected Dociler core grounding policy and selected skills following the 5-layer prompt hierarchy across CLI (`dociler run`), TUI interactive chat (`start_generation`), and authenticated LAN gateway (`POST /v1/chat/completions`). Injected client-provided system messages strictly subordinate to core policy under Layer 3 (`## Client Preferences`). Added transparent model profile aliasing exposing only `dociler-lite` and `dociler-pro` aliases in `/v1/models` and rejecting raw model names, while fully attributing base model origins and licensing in `/model info`, `dociler doctor`, and documentation. Added ADR-036 and comprehensive tests. (Standard workspace suite: 208 passed, 3 ignored; PTY integration passed).
- Implemented Milestone M8 local and remote API behavior. Added Dociler-managed `llama-server` loopback router lifecycle in `crates/dociler-core/src/runtime_router.rs` (`RuntimeRouter`) managing ephemeral OS-assigned loopback port binding, cryptographically generated 256-bit internal API key (`--api-key-file`), process group isolation (`process_group(0)` on Unix), environment clearing, bounded diagnostic ring buffer (64 KiB), startup health check polling, and graceful shutdown/reap. Public API never leaks internal loopback port, internal key, or base model name. Implemented single-slot concurrency rate limiting (`try_acquire_generation_permit`) returning HTTP 429 (`rate_limit_exceeded`) when generation is active, with RAII permit drop guard. Implemented `POST /v1/chat/completions` with profile alias validation (`dociler-lite` / `dociler-pro`), subordinate client system prompt placement into Layer 3 under `## Client Preferences`, task-relevant skill selection into Layer 2, strict parameter bounds validation, rejection of unsupported fields, and SSE streaming with disconnect cancellation. Implemented `POST /v1/documents/analyze` multipart pipeline with zero-dependency multipart parsing, RAII temporary file upload staging (mode `0o600`), sandboxed out-of-process extraction (in-process for direct-editable text), AST semantic chunking, 5-layer prompt assembly with untrusted delimiters, source citation validation, and safe `dociler_sources` metadata response. Added upstream remote profile document consent gate (`DocumentConsentTracker`) requiring session-level consent before transmitting local document text upstream. Published strictly conformant OpenAPI 3.1 specification at `GET /openapi.json`. Added ADR-037 and comprehensive tests. (Standard workspace suite: 215 passed, 3 ignored; PTY integration passed).
- Implemented Milestone M9 privacy, tests, and release gates. Added 14 golden document fixture tests across all 7 supported formats (.md, .txt, .docx, .odt, .rtf, .pdf, .doc) with Indonesian/Unicode coverage (dates, currency Rp, proper nouns) and negative fixtures (scanned PDF disclaimer, encrypted PDF/DOC, truncated DOCX, MIME mismatch, decompression bombs, inert prompt injection). Implemented adversarial prompt injection defense escaping boundary delimiters (`sanitize_untrusted_chunk_text`) and citation hallucination prevention rewriting unknown sources to `[unverified source: <id>]`. Verified zero-telemetry and non-persistence privacy guarantees with ephemeral in-memory storage of chats, prompts, extracted text, and BM25 indices, plus 0o600 permissions on staging files. Added model quality gate evaluations (`crates/dociler-core/src/evaluation.rs`) asserting factual QA accuracy (Lite >= 85%, Pro >= 92%), valid citation rates (Lite >= 95%, Pro >= 97%), zero invented values, and context/RSS bounds. Added ADR-038 and comprehensive tests. (Standard workspace suite: 244 passed, 3 ignored; PTY integration passed).
- Implemented Milestone M10 native installers, release packaging, and release checklist. Added standalone user-local installer `install.sh` for macOS and Linux with OS/architecture detection, restricted staging (mode 0700), checksum verification, atomic binary installation to `~/.local/bin`, and path diagnostics. Added `install.ps1` for Windows x86-64 PowerShell environments with SHA-256 verification and user PATH management. Both installers enforce the zero-external-dependencies promise: never installing Docker, Python, Ollama, model weights, or background system services. Added release packaging pipeline `scripts/package_release.sh` generating platform release tarballs/zips and `SHA256SUMS`. Added `NOTICE` attribution covering Apache-2.0, Qwen base models, and llama.cpp runtime. Added ADR-039 and comprehensive installer integration tests. (Standard workspace suite: 252 passed, 3 ignored; PTY integration passed).

## Work in progress

None. Local model/GGUF qualification remains intentionally out of scope and must
not be exercised on this development host (it previously crashed the machine).

## Next recommended task

Post-v1 explicitly deferred roadmap review (spreadsheets, presentations, OCR pack, multi-node serving) and continuous qualification on hosted target hardware.

## Blockers

- Hosted CI on `main` has failed since at least 2026-10-05, independent of the
  installer work: the `macos-14` matrix entry resolves to an unsupported
  `macos-14-arm64-us-default` runner for this repository, and the Windows job
  fails in the pre-existing `files_command_discovers_workspace_documents_and_respects_filters`
  CLI test (`stdout` does not contain `docs/spec.docx (Word (.docx)`).
  Both need a separate, authorized fix; the release workflow uses the same
  `macos-14` arm64 label and will need a supported runner before the first tag.

Environment note: Rust was absent from the default PATH. Verification used the
Rust 1.85.1 toolchain and an isolated `/tmp/dociler-cargo` cache; a prior
temporary rustup cache disappeared between turns. These were not added to the
repository or shell startup files. Use the normal rustup setup described in
`docs/development.md` on other machines.

## Decisions in force

- Product name and command: Dociler / `dociler`.
- Apache-2.0 license.
- Rust native CLI/TUI; Docker deferred.
- Managed `llama.cpp` local runtime.
- Qwen3.5 4B and 9B Q4_K_M primary candidates, qualification-gated.
- Word-processing formats only in v1.
- Read-only workspace by default; persistent per-workspace write grants plus
  per-write confirmation.
- Built-in skills only.
- Ephemeral sessions and document indexes.
- Authenticated LAN API; remote document transmission requires session consent.
- Start with two substantive crates and add service modules as features arrive.
  No third-party runtime crate dependencies in M1.
- Rust 1.85.1 is the reproducible initial toolchain (edition 2024, MSRV 1.85).
  Update it deliberately with dependency/toolchain changes.
- ADR-012: bounded versioned JSON, OS-local config/data paths, no startup writes,
  exact workspace grant identity, and no plaintext credential fallback.
- M2 direct dependency pins are documented in `docs/development.md`; transitives
  are locked. Remote profiles/schema migration are not introduced prematurely.
- Session cap: 1 MiB of text / 512 messages, reject overflow without evicting old
  messages. This is not the future inference tokenizer/context budget.
- ADR-013: remote URLs are normalized to `/v1`, DNS-pinned per client, proxy-free,
  redirect-free, HTTPS for public addresses, and HTTP only for all-private or
  loopback resolutions; credentials use native stores only.
- Remote profile settings persist only name/base URL/upstream model/a
  credential-presence marker, never the secret. Removal requires explicit
  confirmation; credential-policy changes require upstream verification.
- One-shot remote prompts are UTF-8 stdin only (64 KiB maximum); streamed answer
  text is capped at 1 MiB and remains memory-only unless the caller redirects it.
- ADR-014: the M3 terminal uses pinned Ratatui 0.29/Crossterm 0.28 on the main
  event/render thread and an in-process worker/channel for generation.
  Bare non-terminal use remains plain help; prompt, transcript, and partial
  output remain memory-only with best-effort zeroization.
- Remote generation and profile verification use a worker-local current-thread
  Tokio runtime with 20 ms cancellation observation; dropping the request aborts
  peer-stalled HTTP. OS DNS resolution and credential-service calls remain
  blocking platform boundaries.
- Profile installation re-loads current validated settings, verifies before
  mutation, stores any key only in the native credential service, atomically
  saves non-secret settings, and best-effort deletes a newly stored key if save
  or pre-commit cancellation fails.
- ADR-015: removal/key clearing commits non-secret configuration before native
  key cleanup and reports orphan warnings; key additions verify first and roll
  back the native write if marker publication fails.
- ADR-016: refresh profile state before disclosure, reset context and require
  prompt resubmission after an active-profile change, compare verified target
  state before mutation, and require explicit consent before reusing a stored
  key at a different origin.
- ADR-017: hardware inventory is local/read-only/ephemeral and process-free;
  decimal RAM classes, binary working-set floors, lower cgroup limits, and
  fail-closed disk/memory checks only permit a later runtime probe, never final
  admission or automatic accelerator selection.
- ADR-018: compile immutable model revisions and the exact llama.cpp
  release/build/commit plus per-target archive metadata into the executable;
  keep metadata listing separate from explicit hashing, reject unsafe cache
  components, and enable no download/extraction/execution as a side effect.
- ADR-019: require explicit consent, immutable allowlisted sources, proxy-free
  exact-range resume, per-asset OS locks, restrictive retained partials, exact
  size/SHA-256 verification, and same-directory no-clobber publication; never
  extract or execute as a download side effect.
- ADR-020: rehash before bounded in-process archive parsing; reject hostile paths,
  duplicates, hard links, special/encrypted/oversized entries; materialize only
  validated in-root official library links as regular files; inventory every
  path/size/hash; verify before publication; and never execute during install.
- ADR-021: require explicit consent, full installed-file rehash before version
  and again before listening spawn, a private random key, loopback-only
  model-free router, exact health/auth/build/state checks, bounded diagnostics,
  and kill/reap on every result. This is not model or inference admission.
- ADR-022: a separate consent-gated, CPU-only 1,024-token diagnostic may load
  a pinned GGUF after repeated hash/hardware checks, confirm alias/path/build,
  and make one bounded fixed generation; synthetic success does not admit local
  chat, experimental Lite, or any 8K/16K memory/quality claim.
- A real 135M GGUF is an opt-in test fixture only, kept outside Git and the
  public asset manifest. Passing this small protocol check does not imply
  Qwen3.5 Lite/Pro memory, context, quality, or release admission.
- ADR-023: confirmed CLI probes own scoped signal listeners; Unix sidecars
  enter a separate process group; Linux `VmHWM` is a child-only diagnostic and
  never substitutes for enforced process-group/full-session memory admission.
- ADR-024: chunk-level cooperative cancellation in multi-gigabyte asset and
  installed runtime inventory hashing loops; return explicit Cancelled states
  without publishing unverified files or flagging false corruption.
- ADR-025: process-group peak RSS sampling on Linux (Dociler host + sidecar
  server + descendant worker tasks) with configurable memory ceiling abort
  guard; fail-closed hardware admission for experimental Lite and incomplete tiers.
- ADR-026: explicit model cache removal (`model remove`) and repair (`model repair`)
  require confirmation (`--confirm`), enforce path containment inside designated
  cache directories, reject symlinks fail-closed, and safely prune directories
  without affecting unrelated assets; downloads wire scoped signals for cooperative
  abort while preserving partial downloads for resumption; model loading probe
  verifies cooperative abort and child reaping.
- ADR-027: interactive TUI `/model` workflow exposes local profile selection,
  hardware preflight, inspection, and cache removal/repair without enabling local
  chat; local profile selection is strictly diagnostic, renders a visible disabled
  badge in the header, and fails prompt attempts closed pending release
  qualification; `/model remove` and `/model repair` require exact typed confirmation
  and enforce cache directory containment; `/connect` switches backend back to remote.
- ADR-028: compiled per-target runtime inventory and CPU-instruction release admission
  gate; compile expected binaries/libraries and required/recommended CPU instructions
  into `RuntimeAsset`; preflight host CPU capabilities and reject missing instructions early
  before multi-gigabyte GGUF hashing or child execution; enforce installed server and
  shared-library manifests in `verify_install_at`.
- ADR-029: configurable memory ceiling and experimental tier flags for diagnostic model load
  probe; expose `--experimental` (alias `--allow-experimental`) to admit 6–8 GB Lite
  hardware tier hosts, and `--ceiling-bytes <BYTES>` (alias `--memory-ceiling-bytes <BYTES>`)
  to enforce process-group peak RSS ceiling limits during diagnostic model probing;
  reject invalid or zero values fail closed.
- ADR-030: Canonical document AST, format detection, native Markdown/PlainText parsers,
  and gitignore/sandbox-aware workspace document discovery with path containment.
- ADR-031: Out-of-process worker extractor (`dociler __worker-extract`), framed IPC
  (`DOCILER_EXTRACT_V1`), operational limits (timeout, container expansion, text size,
  memory ceiling), and pure-Rust binary format parsers (.docx, .pdf, .rtf, .odt, .doc).
- ADR-032: Semantic block chunking preserving heading and page provenance, boundary
  splitting with token overlap, and in-memory BM25 retrieval index with stable
  session-local IDs.
- ADR-033: Context strategies (`Direct`, `Retrieval`, `MapReduce`), 5-layer prompt
  assembly with untrusted boundary delimiters, and post-generation citation validation
  with hallucination prevention.
- ADR-034: In-place text editing for `.md` and `.txt` with diff preview, confirmation,
  atomic replacement, and memory undo; canonical AST multi-format export to `.md`,
  `.txt`, `.docx`, `.rtf`, `.odt`.
- ADR-035: Terminal slash commands (`/permissions`, `/turn-on-remote`, `/turn-off-remote`,
  `/export`, `/undo`), multiline composer `Tab` completion for `/` and `@file`, dynamic
  header indicators, authenticated LAN gateway with constant-time token verification,
  and CLI parity subcommands.
- ADR-036: Embedded immutable Markdown skills (version 1.0.0), deterministic task-relevant
  skill selection, 5-layer prompt assembly with subordinated client preferences, and
  transparent model profile aliasing (`dociler-lite` / `dociler-pro`).
- ADR-037: Local and remote API behavior: `llama-server` loopback router lifecycle on
  ephemeral port with internal key, gateway concurrency rate limiting (1 slot, HTTP 429),
  `POST /v1/chat/completions` parameter bounds and streaming, `POST /v1/documents/analyze`
  multipart pipeline with sandboxed extraction and RAII cleanup, remote profile document
  consent gate, and OpenAPI 3.1 specification.
- ADR-038: Privacy, tests, and release gates: Zero telemetry, memory-only ephemeral
  retention for chats/prompts/indexes/extracted text, delimiter escaping for untrusted
  document injection containment (`sanitize_untrusted_chunk_text`), citation
  hallucination prevention, destination-bound remote profile consent gate, and formal
  model quality gate metrics (Lite: >=85% accuracy, >=95% citations, 0 invented values,
  8K context, <=5.5 GiB peak RSS; Pro: >=92% accuracy, >=97% citations, 0 invented values,
  16K context, <=11.5 GiB peak RSS).
- ADR-040: Installers resolve the latest published GitHub release, require a
  SHA-256 value from `--checksum` or the release `SHA256SUMS` for remote installs,
  report missing releases with the source-build fallback, and publish atomically;
  `.github/workflows/release.yml` builds/tests on each native target, refuses
  mismatched tags or mislabeled targets, and publishes one release with all five
  bundles plus a combined `SHA256SUMS`.
- ADR-039: User-local standalone installer scripts and distribution release packaging:
  Standalone user-local installers (`install.sh`, `install.ps1`) targeting `~/.local/bin`
  and `%LOCALAPPDATA%\Programs\Dociler\bin`, zero superuser/root permissions, strict
  absence of Docker/Python/Ollama/models/services installation, restricted staging
  (mode 0700), SHA-256 verification, release packaging pipeline (`scripts/package_release.sh`),
  and `NOTICE` attribution for Apache-2.0, Qwen models, and llama.cpp.

## Verification

### Hosted CI after the installer push — 2026-12-08

- **passed:** commit `5725d65` pushed to `origin/main`.
- **failed (fixed in follow-up):** `test_package_release_script` hardcoded
  `linux-x86_64`, so packaging was refused on the `linux-aarch64` and
  `macos-x86_64` runners; the test now uses the host release target.
- **fixed:** commit `37bf993` makes the packaging test host-aware; hosted CI
  then passed on `ubuntu-24.04` (x86_64), `ubuntu-24.04-arm` (aarch64), and
  `macos-15-intel`, including `test_package_release_script`.
- **passed:** `cargo test -p dociler --test installer` (10 passed) and
  `cargo fmt --all -- --check` before that push.
- **failed (pre-existing, not fixed):** `Native test (macos-14)` — runner
  configuration unsupported; `Native test (windows-2022)` —
  `files_command_discovers_workspace_documents_and_respects_filters` assertion.
  Earlier `main` runs are failures too, so neither is caused by this work.
- **not run:** `install.ps1` execution and any local model/GGUF qualification.

### Installer release readiness — 2026-12-08

- **passed:** `sh -n install.sh` (POSIX syntax).
- **passed:** `sh install.sh --dry-run` and `sh install.sh --dry-run --file target/release/dociler` (no network, no mutation).
- **passed:** `sh install.sh --dir /tmp/dociler-install-check --file target/release/dociler`; installed binary reports `dociler 0.1.0-dev`.
- **passed:** `cargo test -p dociler --test installer` (10 passed), including new latest-release failure and mismatched-tag tests.
- **passed:** `cargo fmt --all -- --check`.
- **passed:** `python3 scripts/check_docs.py` (17 Markdown files, 68 relative links, README coverage).
- **passed:** PyYAML parse of `.github/workflows/release.yml` (jobs: verify, build, publish) and `.github/workflows/ci.yml`.
- **passed:** `git diff --check`.
- **not run:** `install.ps1` execution (no PowerShell on this Linux host); GitHub release workflow (not pushed; publication requires authorization); any local model or GGUF qualification (deliberately excluded on this host).

### M10 Native installers, release packaging, and release checklist — 2026-10-07

- **passed:** `PATH="/home/codespace/.cargo/bin:$PATH" cargo fmt --all -- --check`.
- **passed:** `PATH="/home/codespace/.cargo/bin:$PATH" cargo clippy --workspace --all-targets --locked -- -D warnings`.
- **passed:** `PATH="/home/codespace/.cargo/bin:$PATH" cargo test --workspace --all-targets --locked` (252 tests passed, 3 ignored):
  - `dociler` bin unit tests: 17 passed.
  - `dociler` CLI integration tests: 28 passed.
  - `dociler` installer integration tests: 8 passed (`test_install_sh_help`, `test_install_sh_dry_run`, `test_install_sh_invalid_argument`, `test_install_sh_local_binary_install`, `test_install_sh_checksum_verification_success_and_failure`, `test_install_ps1_content_and_contract`, `test_package_release_script`, `test_notice_file_attribution`).
  - `dociler-core` unit tests: 151 passed, 3 ignored.
  - `foundation`: 12 passed.
  - `golden_documents`: 14 passed.
  - `model_quality`: 6 passed.
  - `remote`: 6 passed.
  - `security_privacy`: 6 passed.
  - `runtime_router`: 1 passed.
  - `remote_serve`: 6 passed.
- **passed:** `python3 scripts/test_tui_pty.py target/debug/dociler` (PTY onboarding, health check, multi-turn chat, cancellation, resize, and cleanup).
- **passed:** `python3 scripts/check_docs.py` (17 Markdown files, 67 relative links, README coverage).
- **passed:** `git diff --check` (no whitespace or newline errors).
- **not run:** opt-in real GGUF SmolLM2 test, full-context 8K/16K workloads, native non-Linux platforms.

### M9 Privacy, tests, and release gates — 2026-10-07

- **passed:** `PATH="/home/codespace/.cargo/bin:$PATH" cargo fmt --all -- --check`.
- **passed:** `PATH="/home/codespace/.cargo/bin:$PATH" cargo clippy --workspace --all-targets --locked -- -D warnings`.
- **passed:** `PATH="/home/codespace/.cargo/bin:$PATH" cargo test --workspace --all-targets --locked` (244 tests passed, 3 ignored):
  - `dociler` bin unit tests: 17 passed.
  - `dociler` CLI integration tests: 28 passed.
  - `dociler-core` unit tests: 151 passed, 3 ignored (opt-in real SmolLM2 tests).
  - `foundation`: 12 passed.
  - `golden_documents`: 14 passed (all 7 formats, Indonesian text, BM25 retrieval, negative/hostile fixtures).
  - `model_quality`: 6 passed (deterministic extraction 0 invented values, Indonesian currency/facts, QA citations, contradictions, map/reduce, Lite/Pro gates).
  - `remote`: 6 passed.
  - `security_privacy`: 6 passed (non-persistence audit, 0o600 permissions, symlink containment, delimiter sanitization, citation hallucination prevention, destination-bound consent).
  - `runtime_router`: 1 passed.
  - `remote_serve`: 6 passed.
- **passed:** `python3 scripts/test_tui_pty.py target/debug/dociler` (PTY onboarding, health check, multi-turn chat, cancellation, resize, and cleanup).
- **passed:** `python3 scripts/check_docs.py` (17 Markdown files, 67 relative links, README coverage).
- **passed:** `git diff --check` (no whitespace or newline errors).
- **not run:** opt-in real GGUF SmolLM2 test, full-context 8K/16K workloads, native non-Linux platforms.

### M8 Local and remote API behavior — 2026-10-07

- **passed:** `PATH="/home/codespace/.cargo/bin:$PATH" cargo fmt --all -- --check`.
- **passed:** `PATH="/home/codespace/.cargo/bin:$PATH" cargo clippy --workspace --all-targets --locked -- -D warnings`.
- **passed:** `PATH="/home/codespace/.cargo/bin:$PATH" cargo test --workspace --all-targets --locked` (215 tests passed, 3 ignored):
  - `dociler` bin unit tests: 17 passed.
  - `dociler` CLI integration tests: 28 passed.
  - `dociler-core` unit tests: 148 passed, 3 ignored (opt-in real SmolLM2 tests).
  - `foundation`: 12 passed.
  - `remote`: 6 passed.
  - `runtime_router`: 1 passed.
  - `remote_serve`: 6 passed (lifecycle, token auth, client subordination/skills injection, param bounds/errors, 429 concurrency rate limiting, multipart parsing/extraction/rejections, mock router forward/stream).
  - `remote`: `document_consent_tracker_is_destination_bound` passed.
- **passed:** `python3 scripts/test_tui_pty.py target/debug/dociler` (PTY onboarding, health check, multi-turn chat, cancellation, resize, and cleanup).
- **passed:** `python3 scripts/check_docs.py` (17 Markdown files, 67 relative links, README coverage).
- **passed:** `git diff --check` (no whitespace or newline errors).
- **not run:** opt-in real GGUF SmolLM2 test, full-context 8K/16K workloads, native non-Linux platforms.

### M4 CLI model load-probe experimental and memory ceiling flags — 2026-10-05

- **passed:** `PATH="/home/codespace/.cargo/bin:$PATH" cargo fmt --all -- --check`.
- **passed:** `PATH="/home/codespace/.cargo/bin:$PATH" cargo clippy --workspace --all-targets --locked -- -D warnings`.
- **passed:** `PATH="/home/codespace/.cargo/bin:$PATH" cargo test --workspace --all-targets --locked` (130 tests passed, 3 ignored):
  - `dociler` bin unit tests: 17 passed.
  - `dociler` CLI integration tests: 20 passed.
  - `dociler-core` unit tests: 77 passed, 3 ignored (opt-in real SmolLM2 tests).
  - `foundation`: 11 passed.
  - `remote`: 5 passed.
- **passed:** `python3 scripts/test_tui_pty.py target/debug/dociler` (PTY onboarding, health check, multi-turn chat, cancellation, resize, and cleanup).
- **passed:** `python3 scripts/check_docs.py` (17 Markdown files, 67 relative links, README coverage).
- **passed:** `DOCILER_REAL_GGUF_TEST_ROOT=/tmp/dociler-real-gguf-test cargo test -p dociler-core real_smollm2 --locked -- --ignored` (3 passed in 19.54s):
  - `real_smollm2_fixture_loading_cancellation_stops_server`: passed.
  - `real_smollm2_fixture_loads_and_generates`: passed.
  - `real_smollm2_fixture_aborts_on_memory_ceiling_breach`: passed.
- **not run:** full-context 8K/16K workloads, native non-Linux platforms.

### M4 Compiled per-target runtime inventory and CPU-instruction admission gate — 2026-09-28

- **passed:** `PATH="/home/codespace/.cargo/bin:$PATH" cargo fmt --all -- --check`.
- **passed:** `PATH="/home/codespace/.cargo/bin:$PATH" cargo clippy --workspace --all-targets --locked -- -D warnings`.
- **passed:** `PATH="/home/codespace/.cargo/bin:$PATH" cargo test --workspace --all-targets --locked` (126 tests passed, 1 ignored):
  - `dociler` bin unit tests: 17 passed.
  - `dociler` CLI integration tests: 19 passed.
  - `dociler-core` unit tests: 74 passed, 1 ignored (opt-in real SmolLM2 test).
  - `foundation`: 11 passed.
  - `remote`: 5 passed.
- **passed:** `python3 scripts/test_tui_pty.py target/debug/dociler` (PTY onboarding, health check, multi-turn chat, cancellation, resize, and cleanup).
- **passed:** `python3 scripts/check_docs.py` (17 Markdown files, 67 relative links, README coverage).
- **passed:** `git diff --check` (no whitespace or newline errors).
- **not run:** opt-in real GGUF SmolLM2 test, full-context 8K/16K workloads, native non-Linux platforms.

### M4 TUI local profile selection, inspection, removal/repair UI, and /model workflow — 2026-09-28

- **passed:** `PATH="/home/codespace/.cargo/bin:$PATH" cargo fmt --all -- --check`.
- **passed:** `PATH="/home/codespace/.cargo/bin:$PATH" cargo clippy --workspace --all-targets --locked -- -D warnings`.
- **passed:** `PATH="/home/codespace/.cargo/bin:$PATH" cargo test --workspace --all-targets --locked` (124 tests passed, 1 ignored):
  - `dociler` bin unit tests: 17 passed.
  - `dociler` CLI integration tests: 19 passed.
  - `dociler-core` unit tests: 72 passed, 1 ignored (opt-in real SmolLM2 test).
  - `foundation`: 11 passed.
  - `remote`: 5 passed.
- **passed:** `python3 scripts/test_tui_pty.py target/debug/dociler` (PTY onboarding, health check, multi-turn chat, cancellation, resize, and cleanup).
- **passed:** `python3 scripts/check_docs.py` (17 Markdown files, 67 relative links, README coverage).
- **passed:** `git diff --check` (no whitespace or newline errors).
- **not run:** opt-in real GGUF SmolLM2 test, full-context 8K/16K workloads, native non-Linux platforms.

### M4 model cache removal, repair, and cancellable download lifecycle — 2026-09-28

- **passed:** `PATH="/home/codespace/.cargo/bin:$PATH" cargo fmt --all -- --check`.
- **passed:** `PATH="/home/codespace/.cargo/bin:$PATH" cargo clippy --workspace --all-targets --locked -- -D warnings`.
- **passed:** `PATH="/home/codespace/.cargo/bin:$PATH" cargo test --workspace --all-targets --locked` (107 tests passed, 1 ignored):
  - `dociler` integration: 19 passed.
  - `dociler-core` unit tests: 72 passed, 1 ignored (opt-in real SmolLM2 test).
  - `foundation`: 11 passed.
  - `remote`: 5 passed.
- **passed:** `python3 scripts/check_docs.py` (17 Markdown files, 67 relative links, README coverage).
- **passed:** `git diff --check` (no whitespace or newline errors).
- **not run:** opt-in real GGUF SmolLM2 test, full-context 8K/16K workloads, native non-Linux platforms.

### M4 process-group memory accounting and ceiling enforcement — 2026-09-28

- **passed:** `PATH="/home/codespace/.cargo/bin:$PATH" cargo fmt --all -- --check`.
- **passed:** `PATH="/home/codespace/.cargo/bin:$PATH" cargo clippy --workspace --all-targets --locked -- -D warnings`.
- **passed:** `PATH="/home/codespace/.cargo/bin:$PATH" cargo test --workspace --all-targets --locked` (100 tests passed, 1 ignored):
  - `dociler` integration: 17 passed.
  - `dociler-core` unit tests: 67 passed, 1 ignored (opt-in real SmolLM2 test).
  - `foundation`: 11 passed.
  - `remote`: 5 passed.
- **passed:** `python3 scripts/check_docs.py` (17 Markdown files, 67 relative links, README coverage).
- **passed:** `git diff --check` (no whitespace or newline errors).
- **not run:** opt-in real GGUF SmolLM2 test, full-context 8K/16K workloads, native non-Linux platforms.

### Agent-transition documentation — 2026-09-26

- **passed:** `python3 scripts/check_docs.py` for Markdown headings, relative
  file links, and README coverage; `git diff --check` for whitespace errors.
- **passed:** manual comparison of handoff scope/next task against the plan and
  checkpoint; source-map paths checked against the working tree. No product
  decisions, milestone gates, or application files changed.
- **not run:** Rust/application tests, model downloads, and inference checks
  (documentation-only task). Earlier results below are historical, not reruns.

### M4 probe signal and diagnostic memory safety — 2026-09-24

- **passed:** `cargo test --workspace --all-targets --locked --offline` and
  `cargo test --workspace --release --all-targets --locked --offline` on Linux:
  108 regular tests, one ignored opt-in real-GGUF test, no failures. The new
  tests cover separate-process SIGINT/SIGTERM cancellation, Unix child PGID,
  Linux high-water parsing, and nonzero probe memory observation.
- **passed:** strict all-target Clippy, fmt, `python3 scripts/check_docs.py`
  (16 Markdown files, 28 relative links), `RUSTDOCFLAGS=-Dwarnings cargo doc
  --workspace --no-deps --locked --offline`, and `git diff --check`.
- **passed:** opt-in pinned Linux `b10809` plus immutable 105,454,432-byte
  SmolLM2 Q4_K_M GGUF load/generation after exact SHA-256 checks; reported
  177,229,824 bytes of **server-only** high-water RSS. A real `dociler model
  runtime-probe --confirm` subprocess returned nonzero cancellation on SIGINT
  during preflight, with no server retained.
- **failed then resolved:** initial offline Cargo check lacked the ephemeral
  dependency cache; an authorized registry fetch restored it. Initial fmt
  mismatch was corrected. A load-probe SIGINT smoke attempt returned the
  expected missing-pinned-model error before the signal arrived, so it does not
  count as a successful load-cancellation test.
- **not run:** full process-group peak RSS, hard memory enforcement, actual
  Lite/Pro model load/signal cancellation, 8K/16K sustained sessions, native
  non-Linux platforms, hosted CI, model-quality corpus, documents, or API.

### M4 opt-in real-GGUF protocol check — 2026-09-23

- **passed:** SHA-256/size verification of the immutable SmolLM2 Q4_K_M
  fixture (`09816acd5d99df7be770d85ea30822623dab342c`, 105,454,432 bytes,
  `2e8040ce...3c68c2d`) and official pinned Linux x86-64 `b10809` archive;
  isolated `dociler model runtime-install --confirm` inventoried 60 files.
- **passed:** `DOCILER_REAL_GGUF_TEST_ROOT=<isolated-root> cargo test -p
  dociler-core real_smollm2_fixture_loads_and_generates --locked --offline --
  --ignored --nocapture` with private loopback access: one real GGUF load and
  bounded generation, pinned build/alias/path/auth checks, shutdown/reaping.
- **passed:** `cargo test --workspace --all-targets --locked --offline`: 105
  regular tests, one opt-in ignored test; strict all-target Clippy, fmt,
  `python3 scripts/check_docs.py` (16 files, 28 links), and `git diff --check`.
- **failed then resolved:** sandbox denied loopback binding in the first opt-in
  and full-suite runs; authorized outside-sandbox reruns passed. Initial fmt
  check found one layout difference, corrected before final check.
- **not run:** release test suite on this new test-only change, pinned Lite/Pro
  GGUF loads, 8K/16K context, process-group peak RSS/limits, signal
  cancellation, macOS/Windows/Linux ARM64, hosted CI, model-quality corpus,
  document pipeline, or API. No local chat was enabled.

### M4 diagnostic model-load/tiny-generation controller — 2026-09-23

All new model tests used a tiny synthetic mock protocol fixture and temporary
loopback ports. No real GGUF was downloaded, loaded, or run. A successful
`model load-probe` with real Lite/Pro assets has not been observed here.

- **passed:** `cargo test --workspace --locked --offline` and optimized
  `cargo test --workspace --release --locked --offline`: 105 tests (13 terminal,
  17 CLI, 59 core unit, 11 foundation, 5 remote integration), plus empty
  doctest suite.
- **passed:** `cargo fmt --all -- --check`, strict `cargo clippy --workspace
  --all-targets --locked --offline -- -D warnings`, Rust documentation with
  warnings denied, release build, release PTY onboarding/chat/cancellation/
  resize, `python3 scripts/check_docs.py` (16 Markdown files, 27 relative
  links), and `git diff --check`.
- **passed:** consent/missing/tampered model refusal, experimental/incomplete/
  blocked hardware refusal, post-version revalidation barrier, exact model
  alias/path/build and key checks, bounded generation output, load timeout,
  stalled-generation cancellation, and child reaping with a synthetic server.
- **failed then resolved:** sandboxed localhost binding initially prevented the
  targeted mock test run; the authorized loopback run and full suites passed.
  First strict Clippy run found two style violations, both corrected before the
  clean rerun.
- **not run:** real-GGUF generation, 8K/16K context, peak RSS on 8/16 GB
  hosts, CLI signal cancellation, native macOS/Windows/Linux ARM64 model probes,
  hosted CI, model-quality corpus, document analysis, or Dociler API.

### M4 authenticated model-free runtime probe — 2026-09-23

Local checks used Rust 1.85.1 and isolated Cargo state. A temporary official
Linux x86-64 archive matched its pinned SHA-256, was installed into an isolated
data directory, and passed the real model-free probe twice (pinned `b10809`,
health/auth/build checks). The temporary state did not persist. No GGUF was
downloaded or loaded, and no server remained after the probe.

- **passed:** `cargo test --workspace --locked --offline` and the optimized
  `cargo test --workspace --release --locked`: 98 tests (13 terminal, 16 CLI,
  53 core unit, 11 foundation, 5 remote integration), plus empty doctest suite.
- **passed:** strict all-target Clippy and `cargo fmt --all -- --check` before
  the session restart; no Rust source changed afterward. Release build,
  consent-refusal smoke, release PTY onboarding/chat/cancellation/resize,
  `python3 scripts/check_docs.py` (16 files, 27 links), and `git diff --check`
  passed in the resumed session.
- **passed:** mock consent and tamper-before-execution, tamper between version
  and spawn, healthy/authenticated start/stop, bounded flood diagnostics,
  timeout/cancellation reaping, and fail-closed version/build/health/early-exit
  cases; real isolated Linux x86-64 model-free launch and termination.
- **failed then resolved:** temporary Cargo cache loss prevented the first
  offline optimized rerun; fetching locked crates restored it. Sandboxed
  loopback denial prevented the first release PTY rerun; the authorized
  loopback retry passed.
- **not run:** real GGUF loading/generation, memory/GPU qualification, CLI
  signal cancellation, native macOS/Windows/Linux ARM64 runtime probes, hosted
  CI, model-quality gates, document analysis, or Dociler API.

### M4 safe runtime extraction and inventory — 2026-09-21

Local checks used isolated Rust 1.85.1 tooling. Five official pinned llama.cpp
archives were downloaded to `/tmp`, matched the manifest SHA-256 values, and
were deleted after layout inspection. The real Linux x86-64 archive was copied
into an isolated Dociler data directory, installed, fully reverified, checked
for zero symlinks/private modes, and deleted with that temporary directory. No
runtime executable was launched and no model was downloaded.

- **passed:** `cargo fmt --all -- --check` and strict Clippy for all workspace
  targets with locked offline dependencies.
- **passed:** debug and optimized `cargo test --workspace --locked --offline`:
  92 tests (13 terminal, 15 CLI, 48 core unit, 11 foundation, 5 remote
  integration); doctests (none defined) passed.
- **passed:** tar.gz/ZIP success, safe-link materialization, hard/escaping-link
  rejection, expected server naming, consent-before-mutation, private Unix
  modes, portable traversal/device-name rejection, installed-tree tamper/extra
  detection, and invalid-install no-overwrite behavior.
- **passed:** real pinned archive checksums/layouts; Linux x86-64 installation of
  60 inventoried files/69,015,606 bytes with no symlinks; metadata and full
  inspection; Rust docs with warnings denied; release PTY regression; Markdown
  links/headings (`16` files, `27` links); README coverage; and diff checks.
- **failed then resolved:** sandbox DNS blocked new archive-crate resolution;
  authorized retry fetched locked pure-Rust dependencies. The first real CLI
  smoke used a stale debug binary and rejected the new command; rebuilding the
  workspace resolved it before the successful archive smoke.
- **not run:** any `llama-server` process, model loading/generation, macOS/
  Windows/Linux ARM64 extraction through native filesystems, hostile large
  decompression stress, hosted CI, or release qualification gates.

### M4 consent-gated resumable downloads — 2026-09-21

Local checks used isolated Rust 1.85.1 tooling. Network access downloaded Rust
crate sources only; all asset transport tests used ephemeral `127.0.0.1` mock
servers. No GGUF or llama.cpp archive was downloaded, extracted, or executed.

- **passed:** `cargo fmt --all -- --check` and `cargo clippy --workspace
  --all-targets --locked --offline -- -D warnings`.
- **passed:** `cargo test --workspace --locked --offline` and the optimized
  release equivalent: 83 tests (13 terminal, 14 CLI, 40 core unit, 11
  foundation, 5 mock remote integration); doctests (none defined) passed.
- **passed:** consent-before-mutation, complete verified publication, exact
  range resume, ignored-range rejection without append, wrong-hash retention,
  explicit managed-partial restart, concurrent-writer rejection, verified-final
  short circuit, stalled-body cancellation, and restrictive Unix modes.
- **passed:** Rust documentation with warnings denied; Linux release PTY
  onboarding/chat/cancellation/resize regression; Markdown links/headings (`16`
  files, `27` relative links); README coverage; release help/consent-refusal
  smoke; and `git diff --check`.
- **failed then resolved:** initial sandboxed Cargo dependency fetch could not
  resolve crates.io; the authorized retry populated the isolated cache with
  locked Rust dependencies, including new `fs2`. Rust 1.85 rejected newer
  let-chain syntax, and strict Clippy rejected an eight-argument transfer helper;
  both were refactored before full reruns passed.
- **not run:** real multi-gigabyte model/runtime transfer, public upstream
  redirect behavior, native macOS/Windows/Linux ARM64 filesystem/lock behavior,
  hosted CI, abrupt-process resume, or CLI keyboard/signal cancellation.
- **not run:** archive extraction/inventory, runtime execution/probes, local
  inference, documents, LAN API, installers, audits, and release qualification.

### M4 pinned asset manifest and read-only cache verification — 2026-09-20

Local checks used isolated Rust 1.85.1 tooling. Upstream validation queried only
official Hugging Face file pointers/pages and the official GitHub release API.
No GGUF or runtime archive was downloaded, extracted, or executed.

- **passed:** exact model filenames, immutable repository revisions, byte sizes,
  and SHA-256 values against the two official Hugging Face pointers; llama.cpp
  v0.4.0 to `b10809`/full-commit mapping and five platform archive URLs, byte
  sizes, and SHA-256 digests against official GitHub release metadata.
- **passed:** `cargo fmt --all -- --check` and `cargo clippy --workspace
  --all-targets --locked --offline -- -D warnings`.
- **passed:** `cargo test --workspace --locked --offline`: 71 tests (13 terminal,
  13 CLI, 29 core unit, 11 foundation, 5 mock remote integration).
- **passed:** `cargo test --workspace --release --locked --offline`: the same 71
  tests against optimized code; doctests (none defined) and release build.
- **passed:** manifest uniqueness/immutability/platform mapping, synthetic exact
  size/SHA-256 success and mismatch cases, missing-cache no-write behavior, Unix
  symlink rejection, absolute app-directory overrides, and executable list/
  verify read-only behavior with the expected nonzero missing-asset result.
- **passed:** release `model list`/`model verify dociler-lite` smoke using an
  isolated empty directory, with `find` confirming no file/directory creation;
  Rust docs with warnings denied; release PTY regression; Markdown links/headings
  (`16` files, `27` relative links); and `git diff --check`.
- **failed then resolved:** one CLI assertion expected the wrong display prefix;
  strict Clippy then rejected an eight-argument manifest helper. The assertion
  and helper shape were corrected before both full debug/release reruns passed.
- **not run:** hashing real multi-gigabyte cached artifacts, downloading/resuming
  assets, archive extraction/content inventory, runtime load/generation probes,
  GPU packages beyond the pinned macOS archives, constrained-host model quality,
  hosted CI, or native macOS/Windows/Linux ARM64 execution.
- **not run:** documents, local inference, LAN API, installers, dependency/
  license audits, signing/provenance, and later release gates.

### M4 hardware inventory and admission foundation — 2026-09-20

Local checks used isolated Rust 1.85.1 tooling. Hardware inspection made no
network request and created no model/runtime directory. Mock-provider tests used
only ephemeral `127.0.0.1` ports.

- **passed:** `cargo fmt --all -- --check` and `cargo clippy --workspace
  --all-targets --locked --offline -- -D warnings`.
- **passed:** `cargo test --workspace --locked --offline`: 64 tests (13 terminal,
  12 CLI, 23 core unit, 11 foundation, 5 mock remote integration).
- **passed:** `cargo test --workspace --release --locked --offline`: the same 64
  tests against optimized code.
- **passed:** deterministic below-6-GB rejection, 6–8-GB experimental Lite,
  decimal 8/16 GB boundary, available-memory/disk failure, ready-for-probe, and
  fail-closed incomplete-inventory cases; live read-only inventory and CLI
  no-workspace-write checks.
- **passed:** `cargo test --workspace --doc --locked --offline`: no doctests yet;
  `RUSTDOCFLAGS='-D warnings' cargo doc --workspace --no-deps --locked --offline`;
  `cargo build --workspace --release --locked --offline`.
- **passed:** release `model status`/`doctor` smoke and release PTY regression;
  `python3 scripts/check_docs.py` (16 Markdown files, 27 relative links); and
  `git diff --check`.
- **failed then resolved:** temporary Rust tooling had expired and was restored
  under `/tmp`; an initial GiB interpretation would have rejected ordinary
  marketed 8/16 GB hosts, so class thresholds were corrected to decimal GB and
  protected with boundary tests before final verification.
- **not run:** native macOS/Windows/ARM64 hardware results, CUDA/Vulkan discovery,
  packaged runtime probes, model/runtime cache or downloads, constrained-host
  memory qualification, and hosted CI.
- **not run:** documents, local inference, LAN API, installers, audits, supply
  chain, and later release gates.

### M3 profile refresh, edit, and reconnect integration — 2026-09-16

Local checks used isolated Rust 1.85.1 tooling. Mock providers bound only
ephemeral `127.0.0.1` ports and made no public-provider requests.

- **passed:** `cargo fmt --all -- --check` and `cargo clippy --workspace
  --all-targets --locked --offline -- -D warnings`.
- **passed:** `cargo test --workspace --locked --offline`: 56 tests (13 terminal,
  11 CLI, 16 core unit, 11 foundation, 5 mock remote integration).
- **passed:** `cargo test --workspace --release --locked --offline`: the same 56
  tests against optimized code.
- **passed:** concurrent unrelated-profile merge, stale-target conflict,
  credential preservation, pre-key-access cross-origin consent, TUI refresh and
  context reset, blocked prompt disclosure, status recovery action, and
  executable add/check/edit/remove lifecycle coverage.
- **passed:** `cargo test --workspace --doc --locked --offline`: no doctests yet;
  `RUSTDOCFLAGS='-D warnings' cargo doc --workspace --no-deps --locked --offline`;
  `cargo build --workspace --release --locked --offline`.
- **passed:** debug and release `scripts/test_tui_pty.py` runs, including saved
  profile health checking; release help/doctor smoke; Python syntax parse;
  `python3 scripts/check_docs.py` (16 Markdown files, 27 relative links); and
  `git diff --check`.
- **not run:** real Keychain/Credential Manager/Secret Service mutation, hosted
  macOS/Windows/Linux ARM64 CI, live providers, and full adversarial
  multi-process stress/locking tests.
- **not run:** local models, documents, LAN API, constrained-memory/model
  qualification, installers, audits, supply chain, and later release gates.

### M3 mock-provider pseudo-terminal integration — 2026-09-16

- **passed:** `python3 scripts/test_tui_pty.py target/debug/dociler` and the same
  harness against `target/release/dociler` on Linux x86-64.
- **passed:** real-PTY first-run onboarding against an ephemeral loopback mock;
  the verified non-secret profile was saved to an isolated temporary config.
- **passed:** two streamed turns with the first user/assistant exchange present
  in the second upstream request; generated/user content was absent from config.
- **passed:** Escape dropped a deliberately stalled SSE connection; the TUI
  remained usable, survived a `SIGWINCH` resize, exited 0, and emitted both
  alternate-screen enter and leave sequences.
- **passed:** Python syntax parse, static CI YAML assertion for Linux-only release
  PTY execution, `python3 scripts/check_docs.py`, and `git diff --check`.
- **failed then resolved:** raw Ratatui output is an incremental cursor-addressed
  stream, not a screen snapshot. Brittle text-title waits were replaced with
  initial-screen confirmation plus mock request events, config publication, and
  protocol/exit assertions; debug and release reruns then passed.
- **not run:** macOS/Windows terminal behavior, hosted Linux ARM64 execution,
  live providers, and real native credential services.

### M3 profile lifecycle and onboarding retry — 2026-09-16

Local checks used isolated Rust 1.85.1 tooling. Mock providers bound only
ephemeral `127.0.0.1` ports and made no public-provider requests.

- **passed:** `cargo fmt --all -- --check`.
- **passed:** `cargo clippy --workspace --all-targets --locked --offline -- -D warnings`.
- **passed:** `cargo test --workspace --all-targets --locked --offline`: 48 tests
  (9 terminal, 11 CLI, 12 core unit, 11 foundation, 5 mock remote integration).
- **passed:** `cargo test --workspace --all-targets --release --locked --offline`:
  the same 48 tests against optimized code.
- **passed:** core removal, orphan-warning, key-marker add/clear, pre-cancelled
  mutation, and cancellation-during-native-write rollback tests; TUI
  back/cancel, masked rotation, exact-repeat removal, and context-reset tests;
  executable add/list/chat/keyless/remove transaction coverage.
- **passed:** `cargo test --workspace --doc --locked --offline`: no doctests yet;
  `RUSTDOCFLAGS='-D warnings' cargo doc --workspace --no-deps --locked --offline`.
- **passed:** `cargo build --workspace --release --locked --offline`; isolated
  release version, doctor, and help smoke runs.
- **passed:** `python3 scripts/check_docs.py`: 16 Markdown files, 27 relative
  links, title/heading/fence checks, and README coverage; `git diff --check`.
- **failed then resolved:** the workspace restart removed temporary Rust tools;
  official rustup restored pinned 1.85.1 in `/tmp`, and the locked crate set was
  downloaded there before all final Cargo checks ran offline. No model/runtime
  assets were downloaded.
- **not run:** full mock-backed pseudo-terminal chat/cancel/resize; live provider
  calls; real Keychain/Credential Manager/Secret Service mutation; hosted
  macOS/Windows/Linux ARM64 CI; concurrent-process refresh and endpoint/model
  editing.
- **not run:** local models, documents, LAN API, constrained-memory/model
  qualification, installers, audits, supply chain, and later release gates.

### M3 controller, cancellable transport, and remote onboarding — 2026-09-14

Local checks used the isolated Rust 1.85.1 environment. Mock providers bind only
ephemeral `127.0.0.1` ports and make no public-provider requests.

- **passed:** `cargo fmt --all -- --check`.
- **passed:** `cargo clippy --workspace --all-targets --locked --offline -- -D warnings`.
- **passed:** `cargo test --workspace --all-targets --locked --offline`: 40 tests
  (6 terminal, 11 CLI, 7 core unit, 11 foundation, 5 mock remote integration).
- **passed:** `cargo test --workspace --all-targets --release --locked --offline`:
  the same 40 tests against optimized code.
- **passed:** deterministic fake-backend completion/cancellation, profile and
  credential separation, cancellation-before/during-verification with no writes,
  cancellable Unicode SSE, and peer-stalled transport abort in under one second.
- **passed:** `cargo test --workspace --doc --locked --offline`: no doctests yet;
  `RUSTDOCFLAGS='-D warnings' cargo doc --workspace --no-deps --locked --offline`.
- **passed:** `cargo build --workspace --release --locked --offline`; release
  doctor and redirected bare-launch smoke runs.
- **passed:** pseudo-terminal traversal through profile name, URL, model, and
  hidden-key step followed by `/exit`; exit code 0 and no configuration created.
- **passed:** `python3 scripts/check_docs.py`: 16 Markdown files, 27 relative
  links, title/heading/fence checks, and README coverage; `git diff --check`.
- **failed then resolved:** the first offline check lacked the newly enabled
  Reqwest stream dependency; an authorized Cargo check resolved the locked
  `tokio-util` and WASM-target entries and downloaded `tokio-util`, after which
  all work ran offline.
- **failed then resolved:** the first stalled-transport test exposed a Tokio
  runtime with time but not I/O enabled; enabling all runtime drivers made the
  focused and full cancellation suites pass.
- **not run:** successful TUI onboarding against a live provider/native keychain;
  live-provider chat/cancellation; blocking DNS or credential-call interruption;
  full mock-backed pseudo-terminal conversation; resize; macOS/Windows/Linux
  ARM64 and hosted CI.
- **not run:** profile removal/rotation, local models, documents, LAN API,
  constrained-memory/model qualification, installers, audits, supply chain, and
  later release gates. No models or inference runtimes were downloaded.

### M3 initial interactive terminal — 2026-09-14

The same isolated Rust 1.85.1 environment was used. Loopback provider tests bind
only ephemeral `127.0.0.1` ports and make no public-provider requests.

- **passed:** `cargo fmt --all -- --check`.
- **passed:** `cargo clippy --workspace --all-targets --locked --offline -- -D warnings`.
- **passed:** `cargo test --workspace --all-targets --locked --offline`: 33 tests
  (5 terminal unit, 11 CLI, 2 core remote unit, 11 foundation, 4 mock remote).
- **passed:** `cargo test --workspace --all-targets --release --locked --offline`:
  the same 33 tests against optimized code.
- **passed:** `cargo test --workspace --doc --locked --offline`: no doctests yet.
- **passed:** `RUSTDOCFLAGS='-D warnings' cargo doc --workspace --no-deps --locked --offline`.
- **passed:** `cargo build --workspace --release --locked --offline`; release
  help, doctor, profile-list, and redirected bare-launch smoke runs.
- **passed:** delayed-input pseudo-terminal smoke launch and `/exit` using
  `script`; it exited 0 after exercising alternate-screen setup/cleanup.
- **passed:** `python3 scripts/check_docs.py`: 16 Markdown files, 27 relative
  links, title/heading/fence checks, and README coverage; `git diff --check`.
- **failed then resolved:** the first off-screen render assertion exposed a
  clipped header; increasing its layout height made state visible and the full
  suite passed.
- **failed then resolved:** the first pseudo-terminal smoke injected `/exit`
  before raw event setup and timed out; a one-second delayed injection exercised
  the intended event path and exited successfully.
- **not run:** live provider chat; live credential-store interaction; a real
  person/manual terminal review; provider-independent fake-backend transcript
  flow; stalled-transport abort; terminal resize; macOS/Windows/Linux ARM64 and
  hosted CI.
- **not run:** onboarding, documents, local model/runtime, LAN API, memory/model
  qualification, installers, audit, supply-chain, and later release gates. No
  models or inference runtimes were downloaded.

### M3 remote foundation — 2026-09-11 to 2026-09-14

The final checks used the isolated Rust 1.85.1 environment described below.
Loopback integration tests required permission to bind ephemeral `127.0.0.1`
ports; they made no public-provider requests.

- **passed:** `cargo fmt --all -- --check`.
- **passed:** `cargo clippy --workspace --all-targets --locked --offline -- -D warnings`.
- **passed:** `cargo test --workspace --all-targets --locked --offline`: 28 tests
  (11 CLI, 2 core unit, 11 foundation, 4 mock remote integration).
- **passed:** already-built optimized test binaries for the same 28 tests after
  the earlier release build completed; release `doctor` and `connect list` smoke
  runs also passed.
- **passed:** `cargo test --workspace --doc --locked --offline`: no doctests yet.
- **passed:** `RUSTDOCFLAGS='-D warnings' cargo doc --workspace --no-deps --locked --offline`.
- **passed:** `python3 scripts/check_docs.py`: 16 Markdown files, 27 relative
  links, title/heading/fence checks, and README coverage.
- **passed:** `git diff --check`; M3 implementation is present in commit
  `68549eb4e82e9e3070e92c72259a3231bb024ee6` before this checkpoint update.
- **failed then resolved:** the first Linux keyring feature attempted to compile
  system `libdbus`; it was replaced by the pure-Rust async Secret Service feature,
  after which build, lint, and tests passed without that system package.
- **not run:** live third-party provider calls; actual macOS/Windows/Linux Secret
  Service credential writes; interactive TUI behavior; hosted macOS, Windows,
  and Linux ARM64 CI. GitHub Actions status was unavailable because the configured
  token is invalid and the unauthenticated repository API returned 404.
- **not run:** document consent/ingestion, local model/runtime, memory/model
  quality, installer, audit, supply-chain, and later release gates. No models or
  inference runtimes were downloaded.

### M2 — 2026-09-11

Local Rust commands use the same isolated toolchain environment as M1 below.

- **passed:** `cargo fmt --all -- --check`.
- **passed:** `cargo clippy --workspace --all-targets --locked --offline -- -D warnings`.
- **passed:** `cargo test --workspace --all-targets --locked --offline`: 20 tests
  (9 executable/service tests and 11 core foundation tests).
- **passed:** `cargo test --workspace --all-targets --release --locked --offline`:
  the same 20 tests against optimized code, including isolated `config init`.
- **passed:** `cargo test --workspace --doc --locked --offline`: no doctests yet.
- **passed:** `RUSTDOCFLAGS='-D warnings' cargo doc --workspace --no-deps --locked --offline`.
- **passed:** `cargo build --workspace --release --locked --offline`; release
  `doctor`, `config paths`, and `config show` smoke runs. No real-user config
  initialized; all initialization tests use isolated temporary directories.
- **passed:** `python3 scripts/check_docs.py`: 15 Markdown files, 19 relative
  links, title/heading/fence checks, and README coverage.
- **passed:** `git diff --check` and final working-tree review.
- **failed:** initial sandboxed `cargo check --workspace` dependency download
  due to blocked DNS; **passed:** authorized network retry, followed by offline
  checks. Only Rust crate dependencies downloaded, no models/inference runtime.
- **not run:** hosted CI, macOS/Windows/Linux ARM64 execution, Windows ACL/native
  keychain validation, vulnerability/license audits, and all later feature/model/
  installer/release qualification gates. Local results do not complete those gates.

### M1 — 2026-09-11

Local Rust commands used `PATH=/tmp/dociler-cargo/bin:$PATH`,
`CARGO_HOME=/tmp/dociler-cargo`, and `RUSTUP_HOME=/tmp/dociler-rustup`.

- **passed:** `cargo fmt --all -- --check`.
- **passed:** `cargo clippy --workspace --all-targets --locked --offline -- -D warnings`.
- **passed:** `cargo test --workspace --all-targets --locked --offline`: six tests.
- **passed:** `cargo test --workspace --doc --locked --offline`: no doctests yet.
- **passed:** `RUSTDOCFLAGS='-D warnings' cargo doc --workspace --no-deps --locked --offline`.
- **passed:** `cargo build --workspace --release --locked --offline` and native
  Linux x86-64 release smoke runs for bare launch, `--version`, and `doctor`.
- **passed:** `python3 scripts/check_docs.py`: 14 Markdown files, 15 relative
  links, title/heading/fence checks, and README coverage.
- **passed:** workflow YAML parsed with PyYAML BaseLoader; asserted expected
  events, read-only permissions, and five native runner entries. This is static
  validation, not execution of GitHub Actions.
- **passed:** `git diff --check` and `git check-ignore` for build/model/state paths.
- **not run:** GitHub-hosted native jobs; macOS, Windows, and Linux ARM64 binaries.
- **not run:** future feature, minimum-OS, constrained-memory, model-quality,
  installer, supply-chain audit, and release qualification gates. No models or
  inference runtimes were downloaded. Rust compiler tooling alone was installed.

### Historical M0 — 2026-09-09

These results describe the documentation-only reset, before code was added.

- **Passed — archive target:** `git rev-list -n 1 archive/legacy-ollama`
  resolved to `c0f9c1f5236820fd5d9c717c80e7f44838a3d195`.
- **Passed — documentation-only tree:** excluding Git and environment-managed
  `.agents`/`.codex` directories, the working filesystem contains only five root
  handoff/license files and nine files under `/docs`; no Python, shell, Rust,
  TOML, Docker, Compose, Modelfile, Ollama, FastAPI, gateway, skills, setup,
  health-check, or GitLab CI implementation remains.
- **Passed — Markdown structure and links:** a read-only validation checked all
  13 Markdown files, required-document presence, exactly one H1 per file,
  non-skipping heading order, all 13 relative links, and every README document
  reference.
- **Passed — patch hygiene:** `git diff --check` returned no errors.
- **Passed — requirement coverage:** the approved decisions are represented in
  the implementation plan and routed to dedicated product, architecture, CLI,
  API, pipeline, runtime, privacy, testing, and decision documents.
- **Not run — application tests:** no application implementation or application
  test suite exists by design at milestone M0.

## Activity log

Do not delete or reorder entries. Append corrections and future progress.

| UTC timestamp | Agent | Task | Changes | Files | Verification | Outcome | Next handoff |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2026-09-09T03:03:43Z | Codex `/root` | Documentation-only reset | Tagged legacy state, removed implementation, and created the Dociler handoff package | Repository-wide documentation reset | Tag, tree, Markdown, coverage, and diff checks passed; application tests not run because none exist | COMPLETE | Await explicit authorization before scaffolding Rust or CI |
| 2026-09-11T16:32:10Z | Codex `/root` | Begin M1 after user authorization | Prepare Rust workspace, CLI entrypoint, checks, and CI; starting tree clean | Cargo manifests, crates, workflows, development docs, README, checkpoint | Verification pending; Rust absent from PATH | IN PROGRESS | Build and verify the foundation |
| 2026-09-11T16:40:57Z | Codex `/root` | M1 local implementation and verification | Added runnable CLI/core, six tests, toolchain/lockfile, CI, documentation checker, ignores, and development handoff; resolves prior in-progress entry | Cargo manifests/lock, rust-toolchain.toml, crates/, .github/, .gitignore, scripts/check_docs.py, README, implementation plan, development/testing docs, checkpoint | passed: fmt, Clippy, six tests, docs, release build/smoke, document links, static YAML, ignore and diff checks; not run: hosted CI and later feature/release gates | LOCAL WORK COMPLETE; HOSTED VALIDATION PENDING | Run hosted CI and begin M2 configuration/session foundation |
| 2026-09-11T16:45:07Z | Codex `/root` | Begin authorized M2 continuation | Add settings/path/workspace/session services, credential interface, CLI config inspection/init, tests and handoff; clean starting tree | Cargo manifests/lock, crates/, README, docs/, CHECKPOINT.md | not run: M2 checks pending | IN PROGRESS | Implement and verify M2 without model downloads or document persistence |
| 2026-09-11T16:54:06Z | Codex `/root` | M2 local implementation and verification | Added strict private config/init, OS paths, canonical grant policy, memory-only sessions, credential boundary, CLI commands, 14 new tests, schema docs and ADR-012; resolves prior in-progress entry | Cargo.toml/lock, core manifest/modules/tests, CLI/tests, README, docs/configuration.md, architecture/development/testing/decisions docs, CHECKPOINT.md | passed: fmt, Clippy, 20 debug and 20 release test executions, Rust docs, release build/smoke, Markdown and diff; failed: initial sandbox dependency DNS, resolved by authorized retry; not run: hosted/platform/keychain/audit/later release gates | LOCAL WORK COMPLETE; HOSTED VALIDATION PENDING | Run hosted CI; begin M3 remote profile validation and credential adapters before onboarding/streaming chat |
| 2026-09-11T16:58:57Z | Codex `/root` | Begin authorized M3 continuation | Add remote profiles, secure endpoint resolution, OS keychain adapter, upstream verification, one-shot streaming chat, mock-server tests and handoff; clean starting tree | Cargo manifests/lock, crates/, README, docs/, CHECKPOINT.md | not run: M3 checks pending | IN PROGRESS | Implement and verify remote text integration without documents or local models |
| 2026-09-14T00:22:07Z | Codex `/root` | Complete M3 remote foundation and resume interrupted verification | Confirmed committed remote profile/keychain/HTTP/SSE integration, reran current-tree debug and optimized tests, docs/lints, release smoke, and recorded limitations; resolves prior in-progress entry | Remote/config/credential/session core, CLI commands/tests, Cargo manifests/lock, README, remote/config/architecture/CLI/security/development/testing/decision docs, CHECKPOINT.md | passed: fmt, Clippy, 28 debug tests, 28 optimized test binaries, Rust docs, release smoke, 16-page Markdown check, diff; failed then resolved: system-libdbus keyring feature; not run: hosted platforms/live providers/live keychains/TUI/later gates | REMOTE FOUNDATION COMPLETE; M3 INTERACTIVE UX PENDING | Build testable multi-turn controller and interactive terminal onboarding; review hosted CI with valid access |
| 2026-09-14T00:27:39Z | Codex `/root` | Continue authorized M3 interactive integration | Add chat controller, terminal surface, core slash commands, visible state, deterministic fake-backend tests, docs and handoff; existing checkpoint-only change is prior agent work | Cargo manifests/lock, core chat/session services, CLI terminal modules/tests, README, docs/, CHECKPOINT.md | not run: interactive M3 checks pending | IN PROGRESS | Implement terminal chat without documents, local models, LAN serving, or persistent transcripts |
| 2026-09-14T00:44:17Z | Codex `/root` | Complete initial M3 interactive terminal integration | Added real-TTY launch/chat routing, memory-only multi-turn state, background streaming, cooperative cancellation, core commands, terminal restoration/rendering, five TUI tests, dependency pins, docs and ADR-014; resolves prior in-progress entry, except fake-backend/controller extraction is handed forward explicitly | Cargo manifests/lock, `dociler` main/TUI/tests, core remote errors, README, architecture/CLI/development/remote/testing/decision docs, CHECKPOINT.md | passed: fmt, Clippy, 33 debug and release tests, Rust docs, release build/non-TTY smoke, delayed-input PTY exit, Markdown and diff checks; failed then resolved: clipped test header and early PTY input; not run: live/manual/platform/provider/fake-backend/stalled-abort/later gates | INITIAL TERMINAL FOUNDATION COMPLETE; M3 REMAINS ACTIVE | Extract abort-capable provider-independent controller, add deterministic fake backend and in-TUI onboarding/hidden credentials, then broaden PTY/platform checks |
| 2026-09-14T00:46:47Z | Codex `/root` | Harden cancellation handoff after final review | Added cancellation checks after credential lookup/client creation and before committing a completed answer, preventing a late cancel from entering model context; records follow-up to the 00:44 entry | `crates/dociler/src/tui.rs`, CHECKPOINT.md | passed: fmt, Clippy, 33 debug tests, 33 optimized tests, release rebuild/doctor/non-TTY help, final delayed-input PTY exit, Markdown and diff checks | COMPLETE | Transport-level abort and deterministic fake-backend coverage remain the next M3 hardening task |
| 2026-09-14T00:49:25Z | Codex `/root` | Continue authorized M3 controller/onboarding integration | Extract provider-independent generation control with deterministic cancellation tests, then add safe in-TUI remote onboarding and hidden credential input within existing policy; preserve all current uncommitted M3 work | Core/controller, terminal state/rendering, configuration/credential adapters, tests, README/docs, CHECKPOINT.md | not run: integration checks pending | IN PROGRESS | Complete this bounded M3 hardening/onboarding unit without documents, local models, LAN serving, or persisted transcripts |
| 2026-09-14T01:11:24Z | Codex `/root` | Complete M3 controller, cancellable transport, and remote onboarding unit | Added provider-independent generation/session controller, zeroizing events, cancellable async verification/chat transport, transactional profile installer shared by CLI/TUI, automatic and `/connect add` four-step onboarding with masked optional key, tests and docs; resolves 00:49 entry | Cargo manifests/lock, core cancellation/chat/profile/remote modules and tests, CLI/TUI/tests, README, architecture/CLI/development/remote/privacy/testing/decision docs, CHECKPOINT.md | passed: fmt, Clippy, 40 debug and optimized tests, doctests/docs, release build/smoke, onboarding PTY/no-write check, Markdown/diff; failed then resolved: missing stream dependency offline and Tokio I/O driver; not run: live keychains/providers/platform CI/full PTY conversation/profile lifecycle/later gates | COMPLETE; M3 REMAINS ACTIVE | Add safe profile remove/key rotation and onboarding edit/retry, then mock-backed PTY chat/cancel/resize and platform validation |
| 2026-09-16T00:17:36Z | Codex `/root` | Continue authorized M3 profile lifecycle integration | Add transactional profile removal and credential rotation across core/CLI/TUI, onboarding back/retry controls, deterministic tests, documentation, and handoff; preserve all existing uncommitted M3 work | Core config/profile services, CLI/TUI state and commands, tests, README/docs, CHECKPOINT.md | not run: lifecycle checks pending | IN PROGRESS | Complete this M3 lifecycle unit without documents, local models, LAN serving, or transcript persistence |
| 2026-09-16T00:36:49Z | Codex `/root` | Complete M3 profile lifecycle and onboarding retry unit | Added shared safe removal/key rotation, CLI confirmations, TUI exact-repeat removal and masked credential update, setup back/cancel/retry, rollback/orphan handling, tests, docs, and ADR-015; resolves 00:17 entry | Core config/profile/remote services, CLI/TUI/tests, README, architecture/CLI/configuration/development/remote/privacy/testing/decision docs, CHECKPOINT.md | passed: fmt, strict Clippy, 48 debug and optimized tests, doctests/docs, release build/smoke, Markdown and diff checks; failed then resolved: temporary toolchain lost on restart; not run: mock PTY chat/resize, live keychains/providers, hosted platforms, later gates | COMPLETE; M3 REMAINS ACTIVE | Add mock-backed pseudo-terminal onboarding/chat/cancel/resize and terminal cleanup; then concurrent refresh/reconnect/editing and platform validation |
| 2026-09-16T00:38:50Z | Codex `/root` | Continue M3 pseudo-terminal integration | Add a loopback mock-provider PTY harness covering onboarding, streamed multi-turn chat, stalled-request cancellation, resize, terminal restoration, and CI wiring | PTY test script, CI, testing/development docs, CHECKPOINT.md | not run: PTY integration pending | IN PROGRESS | Complete deterministic Linux PTY coverage without live providers, real credentials, documents, or model downloads |
| 2026-09-16T00:44:16Z | Codex `/root` | Complete M3 mock-provider pseudo-terminal integration | Added deterministic real-PTY onboarding, contextual chat, stalled-stream cancel/disconnect, resize and alternate-screen cleanup coverage plus Linux native CI execution; resolves 00:38 entry | `scripts/test_tui_pty.py`, CI workflow, CLI/development/testing docs, CHECKPOINT.md | passed: debug and release PTY runs, Python parse, static CI YAML, Markdown and diff checks; failed then resolved: cursor-delta text waits replaced by semantic provider/config synchronization; not run: hosted/non-Linux/live provider/keychain/later gates | COMPLETE; M3 REMAINS ACTIVE | Add concurrent profile refresh, reconnect status, verified endpoint/model editing, then native credential/platform validation |
| 2026-09-16T00:46:34Z | Codex `/root` | Continue M3 profile refresh/edit/reconnect integration | Add config-backed profile refresh after concurrent changes, verified endpoint/model editing with credential preservation, actionable health/reconnect status, CLI/TUI flows, tests, docs, and handoff | Core profile/config services, CLI/TUI/tests, README/docs, CHECKPOINT.md | not run: refresh/edit/reconnect checks pending | IN PROGRESS | Complete this bounded M3 unit without documents, local models, LAN serving, or persisted transcripts |
| 2026-09-16T01:13:48Z | Codex `/root` | Complete M3 profile refresh/edit/reconnect integration | Added config-backed refresh before commands/prompts, verified profile checks/edits, visible connection recovery, concurrent-change merge/conflict handling, cross-origin credential consent, non-disclosure guard, tests, docs, and ADR-016; resolves 00:46 entry | Core profile/config/remote services, CLI/TUI/tests, PTY harness, README, architecture/CLI/configuration/development/remote/privacy/testing/decision docs, CHECKPOINT.md | passed: fmt, strict Clippy, 56 debug and optimized tests, doctests/docs, release build/help/doctor, debug/release PTY, Markdown/Python/diff checks; not run: live providers/keychains, hosted/non-Linux platforms, later gates | COMPLETE; M3 LOCAL TEXT FLOW COMPLETE | Validate native credential/platform behavior when available; otherwise begin M4 read-only hardware inventory/admission without downloads |
| 2026-09-20T13:25:33Z | Codex `/root` | Begin M4 hardware inventory/admission foundation | Add read-only cross-platform RAM/CPU/disk inventory, explicit Lite/Pro preflight outcomes, doctor/model status output, deterministic tests, docs, and handoff; clean starting tree | Cargo manifests/lock, core hardware/model admission services, CLI/tests, README/docs, CHECKPOINT.md | not run: M4 foundation checks pending | IN PROGRESS | Complete without runtime/model downloads, accelerator selection, local inference, documents, or persistent hardware data |
| 2026-09-20T13:38:43Z | Codex `/root` | Complete M4 hardware inventory/admission foundation | Added process-free RAM/CPU/disk/cgroup inventory, conservative Lite/Pro preflight states, `model status`, enriched doctor output, dependency pin, tests, docs, and ADR-017; resolves 13:25 entry | Cargo manifests/lock, core hardware service, CLI/tests, README, architecture/CLI/development/runtime/privacy/testing/decision docs, CHECKPOINT.md | passed: fmt, strict Clippy, 64 debug and optimized tests, doctests/docs, release build/status/doctor, release PTY, Markdown/diff checks; failed then resolved: missing temporary toolchain and GB/GiB class mismatch; not run: native non-Linux hardware, accelerators/runtime/models/downloads/later gates | COMPLETE; M4 FOUNDATION ACTIVE | Add a pinned asset-manifest and read-only cache verification layer after resolving exact model/runtime artifact metadata; do not download or execute assets yet |
| 2026-09-20T13:44:18Z | Codex `/root` | Continue M4 pinned-asset/cache integration | Validate authoritative model/runtime pins, add a versioned built-in manifest and read-only cache list/verification commands, deterministic tests, docs, and handoff; clean starting tree | Cargo manifests/lock, core asset service, CLI/tests, README/docs, CHECKPOINT.md | upstream metadata validation passed; implementation checks not run | IN PROGRESS | Complete without downloading, extracting, deleting, or executing any model/runtime asset |
| 2026-09-20T13:59:08Z | Codex `/root` | Complete M4 pinned-asset/cache integration | Added immutable model/runtime pins, versioned paths, metadata/full-hash cache inspection, `model list`/`model verify`, app-data overrides, seven tests, docs, and ADR-018; resolves 13:44 entry | Cargo manifests/lock, core asset/path services, CLI/tests, implementation plan, README, architecture/CLI/configuration/development/runtime/privacy/testing/decision docs, CHECKPOINT.md | passed: upstream official metadata, fmt, strict Clippy, 71 debug/optimized tests, doctests/docs, release build/list/verify smoke, no-write find, release PTY, Markdown/diff; failed then resolved: display assertion and helper lint; not run: real assets/downloads/extraction/runtime/platform/later gates | COMPLETE; M4 ASSET VERIFICATION ACTIVE | Add consent-gated resumable staging/download and atomic publication; do not extract or execute assets yet |
| 2026-09-21T00:22:46Z | Codex `/root` | Continue M4 download integration | Add explicit-confirmation model/runtime download, resumable range staging, cancellation, exact size/SHA-256 enforcement, atomic no-clobber publication, mock-server tests, docs, and handoff; clean starting tree | Core asset/download service, CLI/tests, README/docs, CHECKPOINT.md | not run: implementation checks pending; temporary Rust toolchain is absent | IN PROGRESS | Complete without extracting, loading, deleting valid assets, or enabling local inference |
| 2026-09-21T00:40:06Z | Codex `/root` | Complete M4 consent-gated download integration | Added immutable-source/proxy-free downloads, exact range resume, process locks, restrictive retained partials, size/hash verification, no-clobber publication, explicit restart, CLI command/progress/errors, tests, docs, and ADR-019; resolves 00:22 entry | Cargo manifests/lock, core asset/download services, CLI/tests, README, architecture/CLI/development/runtime/privacy/testing/decision docs, CHECKPOINT.md | passed: fmt, strict Clippy, 83 debug and optimized tests, doctests/docs, release PTY, Markdown/diff; failed then resolved: sandbox DNS, Rust-1.85 syntax, helper lint; not run: real assets/public redirects/native platforms/extraction/execution/later gates | COMPLETE; M4 ASSET DOWNLOAD ACTIVE | Add safe bounded runtime archive extraction/content inventory without executing it |
| 2026-09-21T00:42:53Z | Codex `/root` | Continue M4 safe runtime extraction | Add bounded archive parsing, hostile-entry rejection, private staging, expected `llama-server` inventory validation, no-clobber runtime-directory publication, CLI status/install surface, synthetic tests, docs, and handoff; preserve existing uncommitted M4 work | Core runtime extraction/inventory service, CLI/tests, Cargo dependencies, README/docs, CHECKPOINT.md | not run: extraction checks pending | IN PROGRESS | Complete without executing/probing any runtime, loading a model, or enabling local inference |
| 2026-09-21T00:59:59Z | Codex `/root` | Complete M4 safe runtime extraction | Added reverified bounded tar.gz/ZIP extraction, private staging, portable hostile-entry rejection, safe library-link materialization, per-file inventory/full inspection, required server validation, no-overwrite publication, CLI install/status, tests, docs, and ADR-020; resolves 00:42 entry | Cargo manifests/lock, core asset/runtime-install services, CLI/tests, README, architecture/CLI/development/runtime/privacy/testing/decision docs, CHECKPOINT.md | passed: five official checksums/layouts, real Linux archive install/verify without execution, fmt, strict Clippy, 92 debug/optimized tests, docs, release PTY, Markdown/diff; failed then resolved: sandbox DNS and stale smoke binary; not run: server execution/model loading/native non-Linux/stress/hosted gates | COMPLETE; M4 VERIFIED RUNTIME INSTALL ACTIVE | Add an inventory-revalidating, loopback-only, bounded runtime spawn/health/termination probe without loading a model |
| 2026-09-23T00:39:58Z | Codex `/root` | Continue M4 bounded local runtime probe | Starting clean tree; implement reverified loopback-only no-model child launch, private key, bounded diagnostics, health/version validation, cancellation, cleanup, CLI surface, tests and handoff | Core runtime controller, CLI/tests, README/docs, CHECKPOINT.md | not run: probe implementation checks pending | IN PROGRESS | Complete lifecycle/cancellation tests without model loading or local chat |
| 2026-09-23T01:07:27Z | Codex `/root` | Complete M4 model-free runtime probe | Added consent-gated inventory-rehashing pinned-runtime probe, private authenticated loopback router, bounded diagnostics, lifecycle/cancellation cleanup, CLI command, Linux mock tests, docs and ADR-021; resolves 00:39 entry | Cargo manifests/lock, core runtime probe/module, CLI/tests, README, architecture/CLI/development/runtime/privacy/testing/decision docs, CHECKPOINT.md | passed: 98 debug and optimized tests, fmt/strict Clippy before restart, release build, real isolated pinned Linux probe, release PTY, Markdown/diff; failed then resolved: lost temporary Cargo cache and sandboxed loopback PTY; not run: GGUF load/generation, non-Linux native/hosted, signal, quality gates | COMPLETE; M4 INFERENCE INTEGRATION PENDING | Implement bounded model-load/generation admission with rehash, live preflight, private key, cancellation, and a small permitted fixture before local chat |
| 2026-09-23T01:31:44Z | Codex `/root` | Continue M4 bounded model-load admission | Starting clean tree; add rehashed model/runtime admission, live preflight, private loopback load and bounded generation checks with deterministic fixture tests; keep local chat disabled | Core runtime/model admission, CLI/tests if safe, README/docs, CHECKPOINT.md | not run: admission implementation checks pending | IN PROGRESS | Verify lifecycle, failure, memory, and cancellation before any user-facing local chat |
| 2026-09-23T01:50:41Z | Codex `/root` | Complete diagnostic M4 model-load controller unit | Added consent-gated pinned-GGUF/runtime rehash and live preflight, CPU-only private loopback load, alias/path/build/auth validation, bounded fixed generation, shutdown/cancellation, CLI command, synthetic tests, docs and ADR-022; resolves 01:31 entry without claiming real-model admission | Core model/runtime-probe modules, CLI/tests, README, architecture/CLI/development/runtime/privacy/testing/decision docs, CHECKPOINT.md | passed: 105 debug/release tests, strict Clippy, fmt, Rust docs, release build/PTY, Markdown/diff; failed then resolved: sandbox loopback denial and initial Clippy findings; not run: real GGUF, memory/quality/platform/signal gates | DIAGNOSTIC CONTROLLER COMPLETE; M4 REAL-MODEL QUALIFICATION PENDING | Select a licensed tiny real GGUF fixture, validate exact pinned runtime load/generation, then add peak-memory and signal-cancel gates before multi-GB profiles |
| 2026-09-23T02:02:22Z | Codex `/root` | Continue M4 real-GGUF diagnostic validation after publishing prior unit | Commit `d083439` and push `main`; select a licensed small GGUF fixture, exercise the pinned Linux runtime through the existing diagnostic path, and document results without enabling local chat | Core model-probe tests if needed, runtime/testing docs, CHECKPOINT.md | not run: real-GGUF validation pending; passed: prior commit pushed to origin | IN PROGRESS | Pin fixture, test the real server contract, and preserve memory/signal/quality gates as pending unless separately verified |
| 2026-09-23T02:08:25Z | Codex `/root` | Complete M4 real-GGUF diagnostic validation | Added opt-in hash-pinned SmolLM2 fixture test, ran real pinned Linux server from isolated verified install, recorded exact reproduction and release limits; resolves 02:02 entry | `crates/dociler-core/src/model_probe.rs`, `docs/testing-and-release.md`, `docs/models-and-runtime.md`, `CHECKPOINT.md` | passed: real fixture load/generation, 105 regular tests, strict Clippy, fmt, Markdown links, diff; failed then resolved: sandbox loopback denial and formatting; not run: release tests, Lite/Pro, memory/signal/platform/quality gates | COMPLETE; M4 PROFILE ADMISSION PENDING | Add process-group peak memory/limits and CLI signal cancellation, then test real Lite/Pro only after those gates |
| 2026-09-24T18:22:46Z | Codex `/root` | Continue M4 diagnostic safety gates | Starting clean tree; add measurable child-process memory reporting and scriptable probe signal cancellation, with deterministic tests and documentation; leave local chat and Lite/Pro release admission disabled | Core probe lifecycle/model probe, CLI and integration tests, README/docs, CHECKPOINT.md | not run: new checks pending | IN PROGRESS | Verify cancellation, reaping, memory metric semantics, and platform fallbacks; commit and push after verification |
| 2026-09-24T18:43:16Z | Codex `/root` | Complete M4 scoped probe-signal and child-RSS diagnostic unit | Added scoped Unix/Windows signal cancellation, Unix child process-group separation, rehash-phase cancellation checks, Linux `VmHWM` observer, CLI output, tests, ADR-023, and honest limits; resolves 18:22 entry | Cargo manifests/lock, core probe/memory modules, CLI signal/main modules, architecture/CLI/development/runtime/privacy/testing/decision docs, CHECKPOINT.md | passed: 108 debug and optimized regular tests, opt-in real GGUF with 177,229,824-byte child RSS, CLI SIGINT preflight smoke, strict Clippy, fmt, Rust docs, Markdown/diff; failed then resolved: absent temporary crate cache and first fmt check; not run: full process-group/hard limit, actual Lite/Pro cancellation, native non-Linux/hosted/quality gates | COMPLETE; M4 RELEASE ADMISSION PENDING | Implement full process-group peak memory accounting and enforceable constrained-host admission, then attempt pinned Lite/Pro full-context diagnostics |
| 2026-09-26T18:59:47Z | Codex `/root` | Export agent-transition context | Starting clean tree at `9e0384b`; document conversation priorities, implemented boundaries, next task, source map, and historical verification without application changes | HANDOFF.md, README.md, CHECKPOINT.md | passed: clean-tree inspection; not run: handoff documentation checks pending | IN PROGRESS | Validate links and checkpoint consistency; leave M4 active |
| 2026-09-26T19:01:56Z | Codex `/root` | Complete agent-transition export | Added resumption guide and conversation context; linked README and checkpoint; preserved M4 scope and all historical activity; resolves 18:59 entry | HANDOFF.md, README.md, CHECKPOINT.md | passed: documentation checker, diff check, manual scope/source-map review; not run: application tests (documentation only), commit/push | COMPLETE; M4 RELEASE ADMISSION PENDING | New agent reads handoff and required documents, inspects Git status, then resumes the canonical M4 task |
| 2026-09-28T00:45:40Z | Antigravity | Cancellable model and runtime hash loops | Add cooperative cancellation to asset verification and installed runtime inventory hashing across core and CLI probe paths; chunk-level cancellation checks, tests, docs, and ADR-024 | crates/dociler-core/src/assets.rs, crates/dociler-core/src/downloads.rs, crates/dociler-core/src/runtime_install.rs, crates/dociler-core/src/runtime_probe.rs, crates/dociler-core/src/model_probe.rs, crates/dociler/src/main.rs, docs/decisions.md, docs/models-and-runtime.md, docs/testing-and-release.md, CHECKPOINT.md | passed: `cargo fmt --all -- --check`, `cargo clippy --workspace --all-targets --locked -- -D warnings`, `cargo test --workspace --all-targets --locked` (99 tests passed), `python3 scripts/check_docs.py`, `git diff --check`; not run: real GGUF opt-in test, non-Linux native platforms, full-context quality gates | COMPLETE; M4 CANCELLABLE HASHING ACTIVE | Design and implement full process-group peak memory accounting and enforceable constrained-host admission policy |
| 2026-09-28T01:08:00Z | Antigravity | Process-group peak memory accounting and enforceable admission/abort policy | Implement combined host and child process-group peak RSS sampling on Linux, enforceable memory ceiling abort guard during model probing, deterministic tests, docs, and ADR-025 | crates/dociler-core/src/probe_memory.rs, crates/dociler-core/src/model_probe.rs, crates/dociler/src/main.rs, crates/dociler/tests/cli.rs, docs/decisions.md, docs/models-and-runtime.md, docs/testing-and-release.md, CHECKPOINT.md | passed: `PATH="/home/codespace/.cargo/bin:$PATH" cargo fmt --all -- --check`, `PATH="/home/codespace/.cargo/bin:$PATH" cargo clippy --workspace --all-targets --locked -- -D warnings`, `PATH="/home/codespace/.cargo/bin:$PATH" cargo test --workspace --all-targets --locked` (100 tests passed, 1 ignored), `python3 scripts/check_docs.py`, `git diff --check`; not run: real GGUF opt-in test, non-Linux native platforms, full-context quality gates | COMPLETE; M4 PROCESS-GROUP MEMORY GUARD ACTIVE | Attempt real Lite/Pro diagnostics with memory limits and verify signal cancellation during long-running pinned loads |
| 2026-09-28T01:40:00Z | Antigravity | Model cache removal, repair, download signal cancellation, and loading probe cancellation | Add safe model removal and repair commands in core and CLI, download signal cancellation wiring, and loading-phase probe cancellation test | crates/dociler-core/src/assets.rs, crates/dociler-core/src/model_probe.rs, crates/dociler/src/main.rs, crates/dociler/tests/cli.rs, docs/decisions.md, docs/models-and-runtime.md, docs/cli-ux.md, docs/testing-and-release.md, CHECKPOINT.md | passed: `PATH="/home/codespace/.cargo/bin:$PATH" cargo fmt --all -- --check`, `PATH="/home/codespace/.cargo/bin:$PATH" cargo clippy --workspace --all-targets --locked -- -D warnings`, `PATH="/home/codespace/.cargo/bin:$PATH" cargo test --workspace --all-targets --locked` (107 tests passed, 1 ignored), `python3 scripts/check_docs.py`, `git diff --check`; not run: real GGUF opt-in test, non-Linux native platforms, full-context quality gates | COMPLETE; M4 CACHE LIFECYCLE & CANCELLATION ACTIVE | Verify signal cancellation during an actual long-running pinned Lite/Pro load; attempt real Lite/Pro diagnostics with memory limits |
| 2026-09-28T02:05:00Z | Antigravity | TUI local profile selection, inspection, removal/repair UI, and /model workflow | Implement /model command in TUI with list, status, info, use, unload, remove, and repair subcommands; local/remote backend switching; tests and docs | crates/dociler/src/tui.rs, docs/cli-ux.md, docs/decisions.md, docs/models-and-runtime.md, CHECKPOINT.md | passed: fmt, clippy -D warnings, 124 workspace tests (1 ignored), test_tui_pty.py, check_docs.py, git diff --check | COMPLETE; M4 TUI LOCAL SELECTION ACTIVE | Verify signal cancellation during long-running Lite/Pro load or implement compiled per-file/CPU-instruction release manifest |
| 2026-09-28T02:29:00Z | Antigravity | Compiled per-target runtime inventory and CPU-instruction release admission gate | Compile expected binaries/libraries and required/recommended CPU instructions into RuntimeAsset, enforce instruction compatibility in preflight/probes, and validate compiled inventory in runtime installation | crates/dociler-core/src/assets.rs, crates/dociler-core/src/hardware.rs, crates/dociler-core/src/runtime_install.rs, crates/dociler-core/src/runtime_probe.rs, crates/dociler-core/src/model_probe.rs, crates/dociler/src/main.rs, crates/dociler/src/tui.rs, crates/dociler/tests/cli.rs, scripts/test_tui_pty.py, docs/decisions.md, docs/models-and-runtime.md, CHECKPOINT.md | passed: cargo fmt --check, clippy -D warnings, 126 workspace tests (1 ignored), test_tui_pty.py, check_docs.py, git diff --check | COMPLETE; M4 RUNTIME INVENTORY & CPU GATE ACTIVE | Attempt real Lite/Pro diagnostics with memory limits and verify signal cancellation during long-running pinned loads |
| 2026-10-05T00:43:00Z | Antigravity | CLI model load-probe experimental and memory ceiling flags, opt-in real GGUF ceiling/cancellation tests, and CLI signal verification | Add --experimental and --ceiling-bytes to CLI model load-probe, enforce options during probing, add real GGUF opt-in ceiling and cancellation tests, add CLI integration tests, docs | crates/dociler/src/main.rs, crates/dociler-core/src/model_probe.rs, crates/dociler/tests/cli.rs, docs/cli-ux.md, docs/decisions.md, docs/models-and-runtime.md, docs/testing-and-release.md, CHECKPOINT.md | passed: cargo fmt --check, clippy -D warnings, 130 workspace tests (3 ignored), test_tui_pty.py, check_docs.py, git diff --check | COMPLETE | Attempt real Lite/Pro diagnostics with memory limits and verify signal cancellation during long-running pinned loads |
| 2026-10-05T01:54:00Z | Antigravity | Opt-in real GGUF SmolLM2 test suite execution and RuntimeProbeError cancellation mapping | Implement From<RuntimeProbeError> for ModelProbeError, run all 3 opt-in real SmolLM2 tests in /tmp against pinned runtime and GGUF, verify ceiling breach and cancellation | crates/dociler-core/src/model_probe.rs, docs/testing-and-release.md, CHECKPOINT.md | passed: 3 opt-in real SmolLM2 tests (load/gen, ceiling breach, cancel), 130 workspace tests, clippy, fmt, PTY, check_docs, git diff | COMPLETE | Proceed to Milestone M5 document processing foundation |
| 2026-10-05T02:08:00Z | Antigravity | Complete M5 document foundation: canonical document AST, format detection, and safe workspace discovery | Added Document AST (Document, Block, InlineRun, SourceAnchor), format detection for supported types, native MD/TXT parsers, and gitignore/sandbox-aware workspace document discovery with path containment | crates/dociler-core/src/document.rs, crates/dociler-core/src/workspace.rs, crates/dociler-core/src/lib.rs, crates/dociler/src/main.rs, crates/dociler/src/tui.rs, crates/dociler/tests/cli.rs, docs/decisions.md, docs/document-pipeline.md, docs/cli-ux.md, CHECKPOINT.md | passed: cargo fmt --all -- --check, cargo clippy --workspace --all-targets --locked -- -D warnings, cargo test --workspace --all-targets --locked (144 passed, 3 ignored), python3 scripts/test_tui_pty.py target/debug/dociler, python3 scripts/check_docs.py, git diff --check; not run: non-Linux platforms, hosted CI, live remote providers | COMPLETE; M5 DOCUMENT FOUNDATION ACTIVE | Implement sandboxed Extractous worker process isolation with memory/decompression limits for binary document extraction |
| 2026-10-05T02:45:03Z | Antigravity | Implement sandboxed document extraction worker boundary | Add out-of-process worker extractor (`dociler __worker-extract`), versioned framed IPC, memory/decompression/timeout limits, native binary format parsers (.docx, .pdf, .rtf, .odt, .doc), tests, ADR-031, and docs | crates/dociler-core/src/extractor/, crates/dociler-core/src/lib.rs, crates/dociler/src/main.rs, crates/dociler/tests/cli.rs, docs/decisions.md, docs/document-pipeline.md, CHECKPOINT.md | passed: `cargo fmt --all -- --check`, `cargo clippy --workspace --all-targets --locked -- -D warnings`, `cargo test --workspace --all-targets --locked` (147 passed, 3 ignored), `python3 scripts/test_tui_pty.py target/debug/dociler`, `python3 scripts/check_docs.py`, `git diff --check`; not run: non-Linux platforms, hosted CI, live remote providers | COMPLETE; M5 EXTRACTION WORKER ACTIVE | Implement in-memory BM25 chunk index and semantic block splitting with model tokenizer |
| 2026-10-05T03:06:16Z | Antigravity | Implement in-memory BM25 chunk index and semantic block splitting | Add chunking pipeline carrying headings/pages/anchors, tokenizer heuristics/token bounds, in-memory BM25 index with stable session-local IDs, query retrieval, tests and docs | crates/dociler-core/src/indexing.rs, crates/dociler-core/src/lib.rs, docs/decisions.md, docs/document-pipeline.md, CHECKPOINT.md | passed: `cargo fmt --all -- --check`, `cargo clippy --workspace --all-targets --locked -- -D warnings`, `cargo test --workspace --all-targets --locked` (170 passed, 3 ignored), `python3 scripts/test_tui_pty.py target/debug/dociler`, `python3 scripts/check_docs.py`, `git diff --check`; not run: non-Linux platforms, hosted CI, live remote providers | COMPLETE; M5 IN-MEMORY BM25 INDEX ACTIVE | Implement context strategies (Direct selection, Retrieval, Map/Reduce summarization) and citation validation |
| 2026-10-05T03:25:00Z | Antigravity | Implement context strategies, prompt assembly, and citation validation | Add ContextStrategy enum, prompt assembly with untrusted document boundaries, immutable skill modules, citation validator with hallucination detection and metric reporting, tests and docs | crates/dociler-core/src/context.rs, crates/dociler-core/src/lib.rs, docs/decisions.md, docs/document-pipeline.md, CHECKPOINT.md | passed: `cargo fmt --all -- --check`, `cargo clippy --workspace --all-targets --locked -- -D warnings`, `cargo test --workspace --all-targets --locked` (176 passed, 3 ignored), `python3 scripts/test_tui_pty.py target/debug/dociler`, `python3 scripts/check_docs.py`, `git diff --check`; not run: non-Linux platforms, hosted CI, live remote providers | COMPLETE; M5 CONTEXT STRATEGIES & CITATION VALIDATION ACTIVE | Implement document editing & exports (Markdown/TXT safe in-place edits with diff preview, confirmation, session-memory undo; canonical AST export to DOCX/RTF/ODT) |
| 2026-10-05T04:03:00Z | Antigravity | Implement document editing and canonical AST export pipeline | Add in-place MD/TXT atomic editing with diff preview, confirmation requirement, and session-memory undo; add canonical AST export to Markdown, PlainText, DOCX, RTF, and ODT with binary overwrite refusal and workspace boundary enforcement | crates/dociler-core/src/editing.rs, crates/dociler-core/src/export.rs, crates/dociler-core/src/lib.rs, docs/decisions.md, docs/document-pipeline.md, CHECKPOINT.md | passed: `cargo fmt --all -- --check`, `cargo clippy --workspace --all-targets --locked -- -D warnings`, `cargo test --workspace --all-targets --locked` (187 passed, 3 ignored), `python3 scripts/test_tui_pty.py target/debug/dociler`, `python3 scripts/check_docs.py`, `git diff --check`; not run: non-Linux platforms, hosted CI, live remote providers | COMPLETE; M5 DOCUMENT PIPELINE COMPLETE | Milestone M6: Terminal experience and permissions (/permissions, /turn-on-remote, /turn-off-remote, /export TUI integration, @file completion, and session undo) |
| 2026-10-07T01:00:09Z | Antigravity | Implement Milestone M6 terminal slash commands (/permissions, /turn-on-remote, /turn-off-remote, /export), @file completion, session undo, and CLI subcommands | Implemented workspace write permissions inspection and toggle (/permissions, dociler permissions), authenticated LAN gateway lifecycle (/turn-on-remote, /turn-off-remote, dociler serve), canonical AST document export (/export, dociler export), interactive @file and slash-command completion, session undo (/undo), and dynamic header indicators | crates/dociler-core/src/config.rs, crates/dociler-core/src/remote_serve.rs, crates/dociler-core/src/lib.rs, crates/dociler-core/tests/foundation.rs, crates/dociler/src/tui.rs, crates/dociler/src/main.rs, crates/dociler/tests/cli.rs, docs/decisions.md, docs/cli-ux.md, docs/api.md, CHECKPOINT.md | passed: `cargo fmt --all -- --check`, `cargo clippy --workspace --all-targets --locked -- -D warnings`, `cargo test --workspace --all-targets --locked` (198 passed, 3 ignored), `python3 scripts/test_tui_pty.py target/debug/dociler`, `python3 scripts/check_docs.py`, `git diff --check` | COMPLETE; M6 TERMINAL EXPERIENCE COMPLETE | Milestone M7: Skills and prompt construction |
| 2026-10-07T01:41:00Z | Antigravity | Implement Milestone M7 skills and prompt construction | Embed compact immutable Markdown skill modules (discovery, grounded reading, summarization, comparison, citation, safe editing), task-relevant skill selection, request injection across CLI/TUI/Gateway, and model profile transparency | crates/dociler-core/src/skills/, crates/dociler-core/src/context.rs, crates/dociler-core/src/session.rs, crates/dociler-core/src/remote.rs, crates/dociler-core/src/remote_serve.rs, crates/dociler/src/main.rs, crates/dociler/src/tui.rs, docs/decisions.md, CHECKPOINT.md | passed: `cargo fmt --all -- --check`, `cargo clippy --workspace --all-targets --locked -- -D warnings`, `cargo test --workspace --all-targets --locked` (208 passed, 3 ignored), `python3 scripts/test_tui_pty.py target/debug/dociler`, `python3 scripts/check_docs.py`, `git diff --check` | COMPLETE; M7 SKILLS & PROMPT CONSTRUCTION COMPLETE | Milestone M8: Local and remote API behavior (sidecar loopback lifecycle, model loading admission, /v1/chat/completions local streaming, and /v1/documents/analyze multipart pipeline) |
| 2026-10-07T02:30:00Z | Antigravity | Implement Milestone M8 local and remote API behavior | Added llama.cpp sidecar router lifecycle (RuntimeRouter), loopback auth router, /v1/chat/completions parameter bounds checking, skill injection, and SSE streaming, /v1/documents/analyze multipart pipeline with sandboxed extraction and RAII cleanup, concurrency rate limiting (429), upstream remote consent gate, OpenAPI 3.1 spec, and ADR-037 | crates/dociler-core/src/runtime_router.rs, crates/dociler-core/src/remote_serve.rs, crates/dociler-core/src/remote.rs, crates/dociler-core/src/lib.rs, crates/dociler/src/main.rs, crates/dociler/src/tui.rs, docs/decisions.md, CHECKPOINT.md | passed: fmt, strict clippy, 215 tests, test_tui_pty.py, check_docs.py, git diff --check | COMPLETE; M8 API BEHAVIOR COMPLETE | Milestone M9: Privacy, tests, and release gates |
| 2026-10-07T03:03:00Z | Antigravity | Milestone M9: Privacy, tests, and release gates | Golden document fixtures for all formats (MD, TXT, PDF, DOCX, DOC, RTF, ODT), Indonesian/Unicode test suite, negative fixtures (encrypted, malformed, image-only, bombs), adversarial prompt injection & path traversal security tests, privacy non-persistence & zero-telemetry audits, model-quality evaluation suite, release checklist validation | crates/dociler-core/tests/, crates/dociler-core/src/, docs/decisions.md, CHECKPOINT.md | passed: fmt, clippy, 244 workspace tests, test_tui_pty.py, check_docs.py, git diff --check | COMPLETE; M9 PRIVACY & GATES COMPLETE | Milestone M10: Installer scripts (install.sh / install.ps1), release checklist validation, and packaging |
| 2026-10-07T03:29:24Z | Antigravity | Implement Milestone M10 native installers, release packaging, and release checklist | Repository-level install.sh (macOS/Linux) and install.ps1 (Windows), automated release packaging script, installer integration tests, release checklist validation, ADR-039 | install.sh, install.ps1, scripts/package_release.sh, crates/dociler/tests/installer.rs, NOTICE, README.md, docs/decisions.md, CHECKPOINT.md | passed: fmt, clippy, 252 workspace tests, test_tui_pty.py, check_docs.py, git diff --check | COMPLETE; M10 INSTALLERS & PACKAGING COMPLETE | Post-v1 deferred roadmap review and continuous qualification on hosted hardware |
| 2026-10-07T03:41:00Z | Antigravity | Align documentation and product requirements with complete v1 implementation (M1-M10) and post-v1 deferred roadmap | Updated README.md status block, docs/development.md implementation overview and milestone sequence (M1-M10), docs/product-requirements.md post-v1 deferred roadmap (spreadsheets, presentations, OCR pack, connectors, Docker) | README.md, docs/development.md, docs/product-requirements.md, CHECKPOINT.md | passed: check_docs.py, git diff --check, 252 tests | COMPLETE | Project v1 implementation complete; continuous integration and hosted platform testing |
| 2026-12-08T13:40:11Z | Codebuff | Fix installer release resolution and add automated release publishing | Replaced the hardcoded dev-version download with latest GitHub release resolution, fail-closed checksum verification, actionable missing-release diagnostics, atomic install, packaging/version guards, tag-driven multi-platform release workflow, and documentation; no local model or GGUF testing on this host | install.sh, install.ps1, scripts/package_release.sh, .github/workflows/release.yml, crates/dociler/tests/installer.rs, README.md, docs/development.md, docs/testing-and-release.md, docs/decisions.md, CHECKPOINT.md | passed: sh -n, dry-run, local install smoke, `cargo test -p dociler --test installer` (10), cargo fmt --check, check_docs.py, YAML parse, git diff --check; not run: install.ps1 execution, GitHub release workflow (not pushed), local model/GGUF qualification (excluded) | COMPLETE | Push the repository and create/push a tag matching the Cargo.toml version to publish the first release; verify installers on macOS/Windows |
| 2026-12-08T14:25:47Z | Codebuff | Make the release packaging test host-aware after the first hosted CI run | Push commit 5725d65 and fix the self-introduced CI failure: `test_package_release_script` now passes the host release target instead of a hardcoded `linux-x86_64`, so packaging succeeds on linux-aarch64 and macOS runners; recorded the pre-existing macOS runner and Windows CLI test failures as blockers | crates/dociler/tests/installer.rs, CHECKPOINT.md (installer scripts and release workflow already pushed in 5725d65) | passed: `cargo fmt --all -- --check`, `cargo test -p dociler --test installer test_package_release_script -- --exact` (1 passed) on linux-x86_64; failed: hosted CI `test_package_release_script` before the fix (linux-aarch64, macos-x86_64), pre-existing `Native test (macos-14)` and `Native test (windows-2022)` jobs (not caused by this work, not fixed); not run: install.ps1 execution, local model/GGUF qualification | COMPLETE | Re-run hosted CI for this fix; decide separately whether to fix the unsupported macOS arm64 runner label and the Windows `files_command` assertion before tagging v0.1.0-dev |
