# Architecture Decisions

This file records decisions already made. Changing one requires an explicit new
entry, updates to affected documents, and a checkpoint note.

## ADR-001: Native Rust application

**Decision:** Build Dociler as a native Rust CLI/TUI.

**Why:** The product needs low idle overhead, single-command cross-platform
distribution, reliable process/lifecycle control, and an immersive terminal UI.

**Rejected:** A Python application would accelerate prototyping but adds runtime
and packaging variability; Node/Bun adds another runtime and less direct native
integration. These may still be used for development utilities, not the shipped
runtime, if they do not become user prerequisites.

## ADR-002: `llama.cpp` over Ollama

**Decision:** Manage a pinned `llama.cpp` runtime as an internal sidecar.

**Why:** It gives Dociler direct control over GGUF files, context, quantization,
GPU offload, concurrency, bind address, authentication, model aliases, process
lifecycle, and platform-specific packaging with lower overhead.

**Rejected:** Ollama offers excellent convenience but introduces a separately
managed daemon and model registry/API whose lifecycle and model visibility do
not match Dociler's gateway contract.

## ADR-003: Native-first, no v1 Docker distribution

**Decision:** Ship native installation first and defer Docker.

**Why:** Docker Desktop adds VM/storage/RAM overhead on consumer macOS/Windows
devices and complicates accelerator access. The target experience is a direct
`dociler` command on resource-constrained laptops.

**Rejected:** Docker remains a potential later headless/server distribution once
the shared core and API stabilize.

## ADR-004: Qwen3.5 4B/9B primary profiles

**Decision:** Qualify Qwen3.5 4B Q4_K_M as Lite and Qwen3.5 9B Q4_K_M as Pro.

**Why:** They provide current multilingual, instruction-following, long-context,
and document-extraction capability at quantized sizes appropriate for the chosen
hardware classes.

**Constraint:** They are candidates until they pass explicit quality and memory
gates. Predetermined Qwen3 4B Instruct 2507 and Qwen3 8B fallbacks prevent ad hoc
model selection. The aliases must remain transparent profiles, not claims of
newly trained models.

## ADR-005: Retrieval without embeddings in v1

**Decision:** Use semantic block chunking plus in-memory BM25 and deterministic
map/reduce.

**Why:** It avoids another model download and memory consumer, preserves privacy,
supports exact term/numeric lookup, and keeps the LLM context bounded.

**Rejected:** Persistent vector storage and embedding models may be evaluated
later against measured recall, RAM, disk, and privacy costs.

## ADR-006: Extractous behind an isolated interface

**Decision:** Use Extractous for the broad v1 input set, wrapped in a
Dociler-owned interface and a constrained worker process.

**Why:** It covers PDF, modern/legacy Word, RTF, ODT, Markdown, and text with a
native integration. Isolation limits crashes and hostile parser inputs and keeps
the rest of the application independent from its types.

**Rejected:** MarkItDown does not provide the required legacy DOC path cleanly;
Docling and Java Tika services are heavier for the target machines; one custom
parser per format creates excessive maintenance and inconsistent output.

## ADR-007: Immutable built-in skills only

**Decision:** Embed compact, versioned document skills and inject relevant
modules on every request.

**Why:** Request-time injection applies equally to local, remote, TUI, and API
use and can be tested/versioned independently of the GGUF. Restricting v1 to
built-ins limits precedence, trust, and token-budget complexity.

**Rejected:** Baking only a Modelfile system prompt cannot enforce behavior
through every gateway path. User/global/project skills are deferred.

## ADR-008: Read-only and ephemeral defaults

**Decision:** Default to read-only workspaces and memory-only chats, extraction,
and retrieval indexes.

**Why:** The originating use case includes sensitive documents. Persistent write
grants are per workspace, but every operation remains previewed and confirmed.
Only text sources are edited in place; binary formats produce new exports.

## ADR-009: Small authenticated API surface

**Decision:** Expose models, chat completions, a single document-analysis route,
health, and OpenAPI metadata through a Dociler gateway.

**Why:** This covers common harness connections while keeping policy injection,
alias filtering, file handling, and authentication under Dociler's control.

**Rejected:** A catch-all proxy would leak unsupported behavior and the base
runtime. Responses, Files, embeddings, and broad OpenAI emulation are deferred.

## ADR-010: LAN serving is explicit and token-protected

**Decision:** `/turn-on-remote` enables bearer-authenticated LAN access without
firewall/router automation; exit asks whether the service should remain.

**Why:** It supports another harness while making exposure visible and bounded.
Public internet serving requires TLS and multi-user controls beyond v1.

## ADR-011: Documentation-driven checkpoints

**Decision:** Every meaningful progress unit updates root `CHECKPOINT.md` under
the protocol in `AGENTS.md`.

**Why:** The project may pass between AI agents. A canonical current-state and
append-only activity record prevents chat context from becoming the only source
of truth and makes incomplete verification visible.

## ADR-012: Strict settings and memory-only session foundation

**Decision:** Use a bounded schema-v1 JSON file in the OS-local configuration
directory, with explicit no-clobber initialization, unknown-field rejection, and
exact canonical workspace grant lookup. Keep session messages and credentials
out of serializable configuration types. Native credential adapters are a
separate next-stage integration and must not fall back to plaintext files.

**Why:** A small, testable schema gives safe missing-file defaults while making
invalid security settings visible. OS-local paths avoid roaming write grants;
explicit initialization avoids startup writes. JSON/Serde supplies structured
validation without a custom settings parser. See [Configuration](configuration.md).

**Rejected:** Workspace-local settings auto-loading, silently resetting corrupt
settings, unbounded persistent history, and permissive keychain fallbacks.

## ADR-013: Pinned remote origin and native-only credentials

**Decision:** Build the first upstream adapter with Reqwest/rustls, no ambient
proxy, no redirects, and DNS addresses pinned for each client lifetime. Require
HTTPS publicly and allow HTTP only when all resolved addresses are private or
loopback. Store optional keys through keyring-backed native credential services;
use a pure-Rust Secret Service transport on Linux.

**Why:** The same remote flow must eventually carry sensitive documents. Origin
validation must precede that feature, and provider keys must never need a
plaintext compatibility fallback. Model listing plus minimal generation catches
more incompatible endpoints than a health probe alone. See
[Remote providers](remote-providers.md).

**Rejected:** Automatic redirects, environment-proxy inheritance, public HTTP,
URL-embedded credentials, API keys in JSON, and Linux integrations requiring a
development `libdbus` package.

## ADR-014: Native event-loop TUI with isolated generation

**Decision:** Implement the first terminal surface with pinned Ratatui 0.29 and
Crossterm 0.28, preserving separate non-interactive commands. Keep terminal
events/rendering on the main thread and move each remote generation to a worker
thread connected by an in-process channel. Hold transcript, prompt,
partial output, and model session only in memory, with best-effort zeroization.

**Why:** These versions retain the Rust 1.85 baseline, support deterministic
off-screen rendering tests, and restore terminal state through a small native
adapter. A background worker keeps streamed text and cancellation input
responsive. The provider-independent controller owns session commit, and a
current-thread Tokio runtime confined to each remote worker makes model
verification and generation transports abortable without a process-global
runtime. Refusing the TUI when stdin/stdout are not terminals keeps automation
output stable and free of control sequences.

**Rejected:** Replacing scriptable commands with a terminal-only UI, persisting
transcripts, silently falling back from failed TUI setup, and introducing a
browser/Electron frontend. Blocking DNS and OS credential calls remain explicit
platform boundaries rather than reasons to weaken endpoint or secret policy.

## ADR-015: Verify-first profile changes with explicit cross-store cleanup

**Decision:** Re-load validated settings and verify a candidate authentication
policy before changing it. Profile removal and key clearing publish the
non-secret configuration first, then delete the native credential. If cleanup
fails, keep the safe configuration result and report a possible orphaned secret.
When adding a key to a formerly keyless profile, write it to the native store,
publish the required marker, and best-effort roll the key back if publication
fails. Require explicit confirmation for destructive non-interactive commands
and exact command repetition in the TUI.

**Why:** Configuration files and platform credential managers do not share an
atomic transaction. This ordering avoids leaving a saved profile that demands a
missing key, never silently falls back to unauthenticated access, and makes the
remaining cleanup risk visible. Verification prevents committing a replacement
that cannot list and minimally invoke the configured model.

**Rejected:** Deleting the key before its profile/marker, silently ignoring
cleanup failures, storing recovery copies in configuration, replacing profiles
without verification, and one-keystroke destructive removal.

## ADR-016: Refresh before disclosure and compare verified profile mutations

**Decision:** Reload saved profiles before terminal commands and every prompt.
Preserve the conversation when only unrelated profiles changed; reset context
and require prompt resubmission when the active destination, model, or credential
policy changed. After a long remote verification, reload settings again, merge
unrelated changes, and reject an edit or credential rotation if its target no
longer matches the verified starting state. Require explicit confirmation before
retrieving or sending an authenticated profile's existing key to a different
scheme, host, or effective port.

**Why:** A terminal session can outlive changes made by another Dociler process.
Routing a queued prompt with stale assumptions risks disclosure, while blindly
saving verified stale state risks overwriting another user's update. Explicit
cross-origin key consent makes the credential destination visible at the point
it changes. Individual config publication remains atomic, but this policy does
not claim full multi-process serialization across network checks, files, and OS
credential services.

**Rejected:** Trusting the startup snapshot indefinitely, automatically sending
the first prompt after an active-profile refresh, last-writer-wins target edits,
and silently reusing a stored bearer key at a different origin.

## ADR-017: Fail-closed hardware preflight before runtime admission

**Decision:** Collect a local, ephemeral RAM/CPU/disk snapshot through pinned
`sysinfo` 0.33.1 system/disk features, without enumerating processes. Apply a
lower Linux cgroup memory limit when present. Classify Lite and Pro as blocked,
experimental, inventory-incomplete, or ready for a required runtime probe; never
call a static preflight final admission. Use decimal 6/8/16 GB hardware classes,
the 5.5/11.5 GiB qualification working-set floors, and provisional model-size
plus 2 GiB disk floors. Keep accelerator candidates unselected until a packaged
runtime load/generation probe succeeds.

**Why:** Hardware marketing classes and binary memory budgets use different
units, and container limits can be lower than host RAM. Explicit states avoid
offering Pro merely because its file fits or promising acceleration from a
driver/library hint. A small shared service gives doctor, future onboarding, and
the API one policy without persisting a hardware fingerprint.

**Rejected:** Comparing 8/16 GB classes as 8/16 GiB, treating swap as available
admission memory, enumerating processes, shelling out to platform utilities,
selecting CUDA/Metal/Vulkan without a runtime probe, and downloading assets as a
side effect of diagnostics.

## ADR-018: Built-in immutable asset manifest before download support

**Decision:** Compile `dociler-assets-v1` into the executable with exact model
repository revisions and the exact llama.cpp semantic release, binary build,
commit, per-target archive URL, byte count, and SHA-256. Keep metadata listing
separate from explicit full-file verification. Store each artifact beneath a
versioned model/runtime namespace, reject symlink/non-regular cache components,
and make both operations read-only. Support only the five initial CPU/Metal
release targets until other packages pass platform qualification.

**Why:** Mutable branches, `latest`, rounded sizes, and filename-only checks are
not adequate trust inputs for executable/model artifacts. A built-in manifest
has the same authenticated distribution boundary as the Dociler binary and can
be tested before any network mutation exists. Separate listing avoids hashing
multi-gigabyte files during routine status checks, while explicit verification
gives automation a nonzero result for missing or invalid cache state.

**Rejected:** Fetching metadata from mutable upstream heads at runtime, treating
presence/size as verified, following cache symlinks, silently repairing invalid
files, enabling unqualified GPU bundles, or claiming the archive is executable
before safe extraction and a load/generation probe are implemented.

## ADR-019: Resumable, locked, no-clobber asset publication

**Decision:** Require explicit consent before creating cache state or connecting.
Download only a built-in immutable asset URL through allowlisted HTTPS redirect
families with proxy use disabled. Keep bytes in a restrictive, versioned
`.partial` sibling; hash existing bytes before requesting an exact range; reject
inconsistent status/range/length or excess bytes; and retain failures for
resume. Serialize writers with an OS file lock. After exact size and SHA-256
verification plus file sync, publish with a same-directory hard link that fails
if the final path exists, then remove the partial. `--restart` may delete only
the identified managed partial. Downloading never extracts or executes an
artifact.

**Why:** Multi-gigabyte artifacts need reliable resume and cancellation, while
runtime/model supply-chain data must fail closed. Rename-over-existing semantics
differ by platform and could replace a valid or user-owned final; no-clobber
link publication makes that race explicit. Persistent lock files are harmless,
while kernel-held locks release after crashes and avoid stale-lock deletion
races.

**Rejected:** Implicit first-run downloads, arbitrary user-supplied asset URLs,
ambient HTTP proxies, appending after a server ignores `Range`, deleting partials
on ordinary failure/cancellation, filename/size-only trust, overwriting invalid
finals, extracting archives in the downloader, and executing immediately after
download.

## ADR-020: Bounded extraction with a link-free inventoried runtime tree

**Decision:** Reopen and rehash the immutable archive before extraction. Parse
tar.gz and ZIP in-process with strict entry/path/expanded-size limits and private
same-filesystem staging. Reject duplicate, absolute, traversal, hard-link,
encrypted, device, FIFO, sparse, and otherwise unsupported entries. Because the
official macOS/Linux bundles contain relative shared-library symlinks, accept
only links whose portable relative targets resolve to regular files within the
same extracted inventory, then materialize their bytes into regular files.
Record every installed file's path, size, and SHA-256 in a bounded private
inventory; require the expected server file; verify staging before publication;
and never overwrite an existing invalid runtime directory. Installation does
not execute or probe the runtime.

**Why:** Blind library extraction APIs can permit traversal, link escapes,
special files, decompression bombs, or silent duplicates. Rejecting every
symlink would also reject all four pinned official Unix bundles. Safe
materialization preserves the loader-visible filenames without retaining link
semantics, while the inventory gives later inspection and launch code a closed,
tamper-evident set to revalidate.

**Rejected:** Shelling out to `tar`/`unzip`, using archive-library convenience
unpack methods, preserving symlinks, accepting hard links or special files,
trusting the archive checksum without inventorying output, overwriting damaged
installs, broad recursive cleanup of unknown paths, and launching immediately
after extraction.

## ADR-021: Ephemeral authenticated no-model runtime probe

**Decision:** Require explicit execution consent and a fresh full installed-file
inventory check before spawning the pinned `llama-server`. Probe its exact build
first, then run it only as a no-model router on a random loopback port with a
cryptographically random key file, empty private model/cache directories,
cleared ambient environment, one future inference slot, conservative threads,
disabled UI/autoload, and bounded in-memory diagnostics. Require public health,
unauthenticated rejection, an authenticated empty model list, and pinned
router build/state. Kill and reap the child on every outcome. Do not persist a
backend choice or expose the child port through Dociler's public contract.

**Why:** Safe extraction is not evidence that a platform binary runs or that
its internal HTTP surface enforces authentication. A model-free probe isolates
the lifecycle/transport boundary from multi-gigabyte model load, while making
the later load/generation admission gate explicit. The OS-selected port has a
small reservation-to-bind race; a private key challenge and exact response
checks mitigate, but do not erase, same-user attack assumptions.

**Rejected:** Launching as an implicit side effect of install/list/doctor,
using a known port, inheriting model/provider/proxy environment, putting the key
in command-line arguments, treating `/health` alone as sufficient, retaining a
background process after a diagnostic, or declaring local inference ready from
this probe.

## ADR-022: Diagnostic-only pinned model load before local chat

**Decision:** Permit an explicitly confirmed, short-lived CPU-only model-load
probe only after exact pinned GGUF hashing, full installed-runtime inventory
validation, and fresh supported-tier hardware preflight. Repeat these checks
after the server version check and before listening spawn. Use one model/slot,
a 1,024-token context, small fixed batches, conservative threads, an internal
key on random loopback, exact alias/path/build checks, and one bounded
non-thinking generation. Attempt stop/reap on every result and report any
unconfirmed shutdown; do not retain a backend selection or enable local chat
from this diagnostic.

**Why:** A model-free router probe does not test whether selected weights load
or whether the pinned server can generate with them. A small diagnostic
separates that protocol/lifecycle step from expensive full-context memory and
quality qualification. Experimental 6–8 GB Lite is refused until it has a
measured admission policy. Regular tests use a synthetic mock; a separate
opt-in tiny real-GGUF test verifies only the basic pinned server contract.

**Rejected:** Implicit model load during `doctor`/`model status`, trusting a
prior cache hash or hardware snapshot, automatic GPU offload, exposing the raw
server, persisting the probe process, printing test output, or treating a tiny
generation as proof that 8K/16K contexts and RSS/quality gates pass.

## ADR-023: Scoped probe signals and honest child-only memory telemetry

**Decision:** For explicitly confirmed scriptable runtime/model probes, register
a short-lived signal listener before presenting the probe-start message. Map
Unix SIGINT/SIGTERM and Windows Ctrl+C/Ctrl+Break to the existing cooperative
cancellation token, and let the core controller stop/reap the sidecar. On Unix,
place the sidecar in its own process group so terminal Ctrl+C reaches Dociler
without racing a direct sidecar signal exit. On Linux, observe the live server's
kernel `VmHWM` high-water RSS and report it as a server-only diagnostic or
“unavailable”; do not use it as a release admission result or memory cap.

**Why:** A signal must not bypass cleanup or turn into a successful probe.
Partial RSS from one short-lived process is useful for validating the observer
but excludes Dociler, descendants, document work, GPU memory, full context, and
sustained generation. Labeling it as process-group peak would overstate the
evidence for the 8/16 GB product targets.

**Rejected:** Exiting directly from a signal callback, interpreting missing
`/proc` metrics as zero, imposing an unqualified virtual-memory limit on a
memory-mapped GGUF, or declaring Lite/Pro qualified from a tiny-model RSS.

## ADR-024: Cooperatively cancellable multi-gigabyte asset and inventory hashing

**Decision:** Wire the cooperative `CancellationToken` into all model artifact and
installed runtime verification loops. In `inspect_cached_asset_cancellable` and
`inspect_installed_runtime_cancellable`, poll the cancellation token on every read
buffer chunk (64 KiB) during SHA-256 computation and between file inventory entries.
When cancelled, return explicit `CacheState::Cancelled` and
`RuntimeInstallState::Cancelled` states rather than treating interruption as
missing, corrupt, or verified. Map cancellation in CLI `model verify` and probe
workflows to clean exit codes without spawning processes or publishing unverified
files.

**Why:** Hashing 2.5 GB to 10 GB model files takes significant time on CPU/storage.
Without chunk-level cancellation checks, terminal signals (SIGINT/Ctrl+C) or probe
cancellations are delayed until the entire multi-gigabyte hash completes. A
cooperative check within the buffer loop aborts immediately, releases file
descriptors and locks, avoids spinning CPU, and guarantees that cancelled
inspections are never mistakenly published or cached as valid.

**Rejected:** Long-lived unskippable hash loops, spawning threads that are abandoned
or detached upon signal, treating cancelled verification as asset corruption (which
could prompt unwanted re-downloads or repairs), or bypassing SHA-256 integrity checks
when uncancelled.

## ADR-025: Process-group peak RSS accounting and enforceable constrained-host memory ceiling guard

**Decision:** Sample concurrent resident set size (RSS) across the entire process
group—including the Dociler host process (`parent_pid`), the sidecar server
(`child_pid`), and any descendant tasks spawned by the sidecar (discovered via
`/proc/<pid>/task/<pid>/children` on Linux)—rather than reporting only the sidecar's
kernel `VmHWM`. Provide an enforceable memory ceiling guard (`memory_ceiling_bytes`)
during model probing that trips cooperative cancellation and deterministically stops
and reaps child processes immediately upon breach. Enforce strict fail-closed
hardware admission: experimental 6–8 GB Lite tiers require explicit opt-in
(`allow_experimental = true`) and are otherwise refused, while insufficient or
incomplete hardware configurations always fail closed. On non-Linux platforms where
procfs process-group traversal is unavailable, report process-group peak RSS as
`None` (“unavailable”) rather than returning zero or misleading partial readings.

**Why:** A single process `VmHWM` metric only measures the sidecar's individual peak
memory, completely blind to Dociler's memory footprint, sidecar worker threads or
child processes, document buffers, and concurrent tasks. On constrained hosts
(e.g., 6–8 GB or tight memory containers), unmonitored model loading risks
triggering an operating system Out-Of-Memory (OOM) kill that terminates processes
abruptly without running cleanup handlers, releasing temporary resources, or
producing actionable diagnostics. Combining concurrent RSS sampling with an active
ceiling guard ensures early detection, clean cooperative cancellation, and
deterministic process reaping before host memory limits are breached.

**Rejected:** Relying on single-process `VmHWM` as the sole qualification metric,
guessing or reporting zero for unavailable metrics on non-Linux platforms,
silently admitting the experimental 6–8 GB Lite tier without explicit opt-in,
allowing lingering background sidecars upon memory limit breaches, or trusting
untested memory limits without active enforcement.

## ADR-026: Explicit model cache removal, repair, and cancellable download lifecycle

**Decision:** Provide explicit scriptable `model remove TARGET --confirm` and
`model repair PROFILE --confirm` commands (where TARGET is `dociler-lite`,
`dociler-pro`, `runtime`, or `all`). Without `--confirm`, both commands operate
strictly in dry-run preview mode, reporting exact candidate paths, file sizes,
and integrity states without performing any filesystem mutation. Model removal
safely purges final GGUF files, active `.partial` streams, and advisory lock
files, pruning empty versioned parent directories while verifying path safety,
refusing symlinks, and never modifying unrelated cached profiles or shared
runtimes. Model repair inspects both the model GGUF and the runtime installation:
if files are corrupted (size/SHA-256 mismatch) or missing, it purges invalid
files and re-downloads or re-installs them through the verified pipeline; if
already verified, it reports healthy without re-downloading. Wire
`CliSignalGuard` into `model download` and `model repair` so terminal interrupts
(SIGINT/SIGTERM/Ctrl+C) cooperatively cancel active HTTP body streams and
preserve `.partial` bytes for subsequent resumption.

**Why:** Download errors, interrupted writes, filesystem bitrot, or accidental
tampering can leave invalid files that permanently block subsequent downloads
under Dociler's strict `ExistingInvalid` no-clobber policy. Without explicit
removal and repair tools, users would be forced to manually locate and delete
files inside internal cache directories, risking deletion of unrelated assets
or breaking directory structures. A preview-first dry-run with explicit
confirmation prevents accidental multi-gigabyte deletions while guaranteeing
safe cleanup and restoration. Wiring signal cancellation into downloads ensures
that user interruptions stop network traffic immediately, release locks, and
keep partial files safely resumable.

**Rejected:** Silently overwriting or auto-repairing corrupt cache files on
standard download; deleting unrelated cached profiles or the shared runtime
during single-model removal; following symlinks during cache pruning; leaving
stale lock files after cancellation; or omitting dry-run previews before
destructive operations.

## ADR-027: Interactive TUI local model profile selection, inspection, and cache lifecycle safety

**Decision:** Enable the interactive `/model` command surface in the terminal user interface (TUI) with subcommands: `/model` (or `/model list`), `/model status`, `/model info [PROFILE]`, `/model use PROFILE`, `/model unload`, `/model remove TARGET`, and `/model repair PROFILE`. Selecting a local profile (`/model use PROFILE`) sets the active target to Local, updates the header and status bar to reflect diagnostic-only status, resets conversation context, and explicitly blocks chat prompting with actionable guidance to CLI diagnostic commands (`dociler model load-probe PROFILE --confirm`) or `/connect NAME`. Switching to a remote profile via `/connect NAME` switches backend back to Remote and resets context. Destructive cache operations in the TUI (`/model remove` and `/model repair`) require exact command repetition following a dry-run preview before executing filesystem mutation, matching the safety model of `/connect remove`.

**Why:** Users in the interactive terminal experience need the ability to inspect local profile status, view hardware admission details, inspect model metadata, safely manage cache space, and switch between remote profiles and local diagnostic profiles directly from the TUI without dropping to the shell. At the same time, local inference/chat must remain strictly disabled until full-context memory, process-group peak RSS, and model-quality qualification gates pass. Providing clear diagnostic feedback and fail-closed prompting prevents premature local chat use while delivering the complete model management experience. Requiring exact command repetition for removal and repair in the TUI protects users against accidental multi-gigabyte cache deletions.

**Rejected:** Silently enabling local chat before release qualification gates pass; omitting exact repetition confirmation for cache deletions in the interactive interface; allowing uncoordinated state switches without resetting in-memory conversation context; hiding hardware admission status from the terminal interface.

## ADR-028: Compiled per-target runtime inventory and CPU-instruction release admission gate

**Decision:** Define compiled, immutable release manifests on `RuntimeAsset` across all five official targets (`macos-aarch64-metal`, `macos-x86_64-metal`, `linux-aarch64-cpu`, `linux-x86_64-cpu`, `windows-x86_64-cpu`) specifying `required_cpu_features`, `recommended_cpu_features`, `expected_server_file`, `expected_shared_libraries`, and `expected_file_count_range`. Hardware preflight (`HardwareInventory::evaluate_cpu_instructions`) evaluates host CPU capabilities against target requirements and reports satisfaction or exact missing instructions. Runtime probe and model probe commands (`dociler runtime probe` and `dociler model load-probe`) execute this instruction compatibility preflight early before expensive multi-gigabyte GGUF hashing or runtime process spawning, returning `UnsupportedCpuInstructions` if required instructions (e.g. AVX/AVX2 on x86_64, NEON on aarch64) are missing. Runtime installation verification (`verify_install_at`) enforces that installed trees contain the exact expected server binary, all required shared libraries (e.g. `libllama.so`, `libggml.so`, `ggml-metal.metal`), and file counts within the target's compiled range.

**Why:** Local model execution and llama.cpp runtime binaries rely on specific vector and SIMD CPU instruction set extensions (such as AVX/AVX2 on x86_64 or NEON/Metal on Apple Silicon). Attempting to execute server binaries or load GGUF weights on CPUs lacking these instructions results in fatal SIGILL (Illegal Instruction) crashes, ungraceful aborts, or wasted computing time spent computing SHA-256 digests over multi-gigabyte files that cannot run. Furthermore, incomplete extractions or missing dynamic libraries produce ungraceful runtime dynamic loader failures. Evaluating compiled CPU instruction manifests early in hardware inventory preflight and enforcing strict shared-library inventories fail closed safely with clear user guidance before any process execution.

**Rejected:** Blindly attempting runtime child execution and catching SIGILL or dynamic loader crashes; running multi-gigabyte model hash verification on CPUs known in advance to lack required instructions; allowing runtime installations with missing required shared libraries to verify; omitting platform-specific CPU instruction requirements from the compiled runtime metadata.

## ADR-029: Configurable memory ceiling and experimental tier flags for diagnostic model load probe

**Decision:** Expose `--experimental` (alias `--allow-experimental`) and `--ceiling-bytes <BYTES>` (alias `--memory-ceiling-bytes <BYTES>`) command-line flags on `dociler model load-probe PROFILE --confirm`. The experimental flag explicitly permits probing 6–8 GB hardware tier profiles (e.g. `dociler-lite` on hosts evaluated as `ExperimentalForRuntimeProbe`) that are otherwise blocked by default preflight admission gates. The `--ceiling-bytes` flag allows operators and automated verification suites to enforce an explicit process-group peak RSS limit (covering the Dociler host process and the spawned llama.cpp sidecar process concurrently) during the 1024-token diagnostic load probe; if process-group RSS breaches this ceiling, the probe immediately issues cooperative cancellation, terminates the child process group cleanly, and reports `MemoryLimitExceeded` with exact limit and observed bytes. Invalid ceiling values (such as zero or non-numeric strings) are rejected at argument parsing time.

**Why:** The Dociler hardware preflight gates experimental 6–8 GB systems to protect constrained hosts from out-of-memory kernel kills. However, developers and users evaluating Lite models on borderline systems need an intentional, opt-in mechanism to test whether their specific configuration can safely load the diagnostic context without crashing the machine. Similarly, while default memory qualification uses pre-configured target limits, CI environments, automated qualification tests, and constrained containers require deterministic limits and early abort capabilities. Exposing these controls on the CLI enables thorough testing and user verification while preserving fail-closed defaults and strict `--confirm` consent requirements.

**Rejected:** Silently allowing experimental hardware to run without explicit `--experimental` flag; omitting process-group memory ceilings from CLI execution; relying on kernel OOM killer instead of graceful process-group monitoring and termination; allowing zero-byte memory ceiling limits; enabling local chat when load probe succeeds with experimental flags.

## ADR-030: Canonical document AST representation, format signature validation, and safe workspace discovery

**Decision:** Establish the foundational document model and safe workspace discovery system in `crates/dociler-core/src/document.rs` and `crates/dociler-core/src/workspace.rs`, exposed via the `dociler files [PATH]` command and `/files` TUI slash command:
1. **DocumentFormat & Capabilities:** Define supported formats (`Markdown`, `PlainText`, `Pdf`, `Docx`, `Doc`, `Rtf`, `Odt`) with capability flags for direct in-place editing (`is_direct_editable`: `.md`, `.txt`), new exports (`supports_export`: `.md`, `.txt`, `.docx`, `.rtf`, `.odt`), and legacy input-only restrictions (`is_legacy_input_only`: `.doc`).
2. **Signature & Encoding Validation:** Perform magic-byte sniffing (`%PDF-`, `{\rtf`, OLE compound headers, ZIP archive containers) and strict byte-level pre-validation before parsing. Reject empty files, non-UTF-8 text, null bytes in text files, and password-protected/encrypted PDF files early.
3. **Canonical AST Model:** Define the immutable Dociler AST (`Document`, `DocumentMetadata`, `DocumentSource`, `Block`, `ListItem`, `InlineRun`, `SourceAnchor`). The AST contains only semantic elements (Headings, Paragraphs, Lists, Tables, Code fences, Page breaks, Unsupported markers) and explicit page/section/line-range source anchors. It excludes layout coordinates, embedded scripts, external references, and macros. Provide safe, native in-process parsers for direct-editable formats (`.md` and `.txt`).
4. **Safe Workspace Document Discovery:** Implement gitignore-aware workspace document discovery starting from the canonical root directory. The traversal automatically excludes hidden files and directories (`.*`), default build/vendor/cache directories (`.git`, `target`, `node_modules`, `dist`, `build`, `.cache`, `vendor`, `.gemini`, `models`), and respects nested `.gitignore` rule hierarchies including negation patterns (`!pattern`).
5. **Path Containment & Symlink Guards:** Enforce strict containment safety: directory symlinks are never followed (`skipped_symlinks_count`); file symlinks are canonicalized and verified to point within the workspace root (`starts_with(&self.root)`), immediately rejecting and skipping escaping symlinks. File size limits (default 50 MiB per file) and aggregate size limits (default 250 MiB) prevent denial-of-service from oversized or malicious inputs.

**Why:** Documents are untrusted inputs that must never be able to execute code, escape workspace sandbox boundaries, or exhaust host memory. Extracting and analyzing documents requires a normalized, memory-efficient representation where semantic structure and source citations can be tracked precisely. Parsing direct-editable formats (`.md`, `.txt`) natively in-process provides maximum speed and safety without external process overhead, while format capability flags prevent destructive writes to binary or legacy documents.

**Rejected:** Allowing directory symlinks to be traversed; following symlinks pointing outside the workspace; accepting claimed file types without signature sniffing and encoding validation; parsing binary office documents in-process without sandboxing; allowing layout coordinates or executable macros into the canonical AST; omitting gitignore and build directory exclusions during workspace scanning.

## ADR-031: Sandboxed document extraction worker boundary, framed IPC protocol, and native binary format parsers

**Decision:** Isolate all document extraction behind a Dociler-owned parser interface (`crates/dociler-core/src/extractor/`) and execute parsing in a constrained child worker process (`dociler __worker-extract`):
1. **Isolated Worker Process Boundary:** The host spawns a dedicated worker process for document extraction using `Command::new(current_exe)` with cleared environment (`env_clear`), null standard input (`stdin(Stdio::null())`), piped output streams, and Unix process group isolation (`process_group(0)`). The hidden `__worker-extract` command is intercepted before CLI argument parsing, never entering interactive terminal modes or printing user-facing banners.
2. **Framed Versioned IPC Protocol:** Communication between the host and worker occurs strictly over stdout using the `DOCILER_EXTRACT_V1` magic header followed by a versioned JSON payload (`WorkerExtractionResult`). Stderr is reserved for bounded (8 KiB) diagnostics.
3. **Resource & Safety Limits:** Enforce strict operational limits: elapsed execution timeout (default 15s), maximum input file bytes (default 50 MiB), maximum decompressed container expansion bytes (default 100 MiB) to defend against zip/decompression bombs, maximum extracted text bytes (default 10 MiB), resident memory monitoring (default 256 MiB ceiling on Linux via `/proc/<pid>/status`), and cooperative cancellation token support. If limits are breached or cancellation is triggered, the host terminates the worker process group immediately.
4. **Native Format Parsers:** Implement 100% safe Rust parsers for binary and structured office formats:
   - `.docx`: Zip archive reading with decompressed size auditing, Dublin Core metadata extraction (`docProps/core.xml`), streaming XML parsing (`word/document.xml`), mapping paragraph styles (`Heading1`, `Heading2`, `Title`) to heading levels, inline run styling (`InlineRun::Strong`, `InlineRun::Emphasis`), and table extraction (`Block::Table`).
   - `.odt`: OpenDocument zip archive reading, Dublin Core metadata extraction (`meta.xml`), XML parsing (`content.xml`), mapping outline levels to headings, paragraphs, lists, and tables.
   - `.rtf`: Control word, group, and character escape parsing (`\par`, `\line`, `\b`, `\i`, `\'xx`, `\uN`), skipping font tables, color tables, stylesheets, and picture destinations.
   - `.pdf`: Stream extraction, FlateDecode decompression via pure-Rust zlib, text operator parsing (`Tj`, `TJ`, `'`, `"`), escaped character decoding, and scanned/image-only PDF detection returning actionable guidance (`"No embedded text found in PDF; OCR is not included in v1"`).
   - `.doc`: Legacy Word 97-2003 OLE Compound Document container inspection, File Information Block (FIB) encryption detection, and UTF-16LE / 8-bit text run extraction.

**Why:** Documents from untrusted workspaces can contain decompression bombs, malformed container structures, hostile parser exploit payloads, or infinite loop constructs. Executing parsers in-process risks memory exhaustion, process crashes, or hangs that would corrupt or terminate the user's interactive session. An isolated worker child with bounded execution time, memory monitoring, and process group termination confines potential parser failures to the child process without endangering host state. Writing native parsers with standard pure-Rust crates (`zip`, `flate2`) maintains portability across all five target platforms without native external C/Java runtime dependencies.

**Rejected:** Parsing untrusted binary office formats directly in the host process; using external Java/Tika or C runtimes with uncontrolled network or build requirements; allowing unmetered ZIP/XML decompression; accepting encrypted documents or failing silently on scanned PDFs.

## ADR-032: In-memory BM25 document indexing, semantic block chunking, and source provenance citation

**Decision:** Implement in-memory semantic block chunking and Robertson-Sparck Jones BM25 retrieval in `crates/dociler-core/src/indexing.rs`:
1. **Semantic Block Chunking:** Transform canonical `Document` ASTs into `Chunk` records at semantic block boundaries (headings, paragraphs, tables, lists, code fences). Preserve contextual metadata on every chunk: document digest, display name, ordinal, nearest heading (`§ Heading`), page anchor (`Page N`), and source anchor.
2. **Boundary Splitting & Overlap:**
   - Oversized paragraphs exceeding `max_chunk_tokens` (default 512 tokens, ~4 chars/token heuristic) are split with configurable token overlap (default 64 tokens) to preserve cross-chunk context.
   - Oversized tables exceeding `max_chunk_tokens` are split by rows while repeating column headers on every chunk to maintain tabular semantics.
3. **In-Memory BM25 Index:** Construct an inverted index (`Bm25Index`) with Robertson-Sparck Jones IDF formula: `ln((N - n + 0.5) / (n + 0.5) + 1.0)`, term frequency saturation (`k1 = 1.2`), and document length normalization (`b = 0.75`).
4. **Session-Local Stable Identifiers:** Generate deterministic citation IDs formatted as `<digest_prefix>:c<ordinal>` (e.g. `1a2b3c4d:c0`), with human-readable citation headers (`[source: 1a2b3c4d:c0, "spec.docx", § Overview, Page 1]`).
5. **Scoped Retrieval & Context Expansion:** Support `@filename` or digest prefix scoping in queries or search filters, and provide adjacent chunk retrieval (`get_adjacent_chunks`) from the same document for context continuity without database persistence.

**Why:** Local-first document Q&A requires responsive, grounded retrieval without external vector databases, persistent embedding indices, or network calls. Standard BM25 with length normalization and term frequency saturation provides excellent lexical search accuracy for technical and office documents while maintaining zero on-disk footprint. Carrying heading and page provenance through chunking enables verifiable source citations in model prompts and grounded factual checking.

**Rejected:** Embedding models or persistent vector databases in v1; arbitrary character-window or sliding-window chunking that breaks paragraphs and tables; losing heading hierarchy and page numbers during chunking; omitting table headers when splitting tabular rows; persisting BM25 indices to disk.

## ADR-033: Context strategies, untrusted document prompt assembly, and citation validation

**Decision:** Implement context strategies, 5-layer prompt assembly, and post-generation citation validation in `crates/dociler-core/src/context.rs`:
1. **Context Strategies:**
   - `Direct`: For explicit document selection, packs complete source-labelled chunks in document and ordinal order within the request token budget.
   - `Retrieval`: For questions, executes BM25 search, diversifies top-scoring chunks across files/sections, and includes adjacent chunks for continuity up to the token budget.
   - `MapReduce`: For long documents or summaries, deterministically partitions chunks into bounded batches (`plan_map_reduce_batches`) up to `batch_token_budget` for map extraction, preserving document order.
2. **Context Budgeting:** Define `ContextBudget` with profiles for `dociler-lite` (8,192 max context, 1,024 reserved completion) and `dociler-pro` (16,384 max context, 2,048 reserved completion), strictly reserving space for model responses and calculating prompt overhead.
3. **Five-Layer Prompt Assembly:** Enforce the required prompt structure:
   - Layer 1: Dociler core safety and grounding policy (`SkillModule::CorePolicy`).
   - Layer 2: Relevant immutable built-in skill modules (`GroundedReading`, `Summarization`, `Comparison`, `Citation`).
   - Layer 3: Client/system preferences that do not conflict with core policy.
   - Layer 4: Source-labelled document chunks inside explicit untrusted delimiters (`=== BEGIN UNTRUSTED DOCUMENT CONTENT ===` / `=== END UNTRUSTED DOCUMENT CONTENT ===`).
   - Layer 5: Conversation context and current user request.
4. **Citation Validation & Hallucination Prevention:** Parse generated `[source: <id>]` citations and verify them against the exact set of active source IDs supplied in Layer 4. Verified citations are kept unchanged. Impossible or invented citations are rewritten to `[unverified source: <id>]` and never mapped to nearby real sources. Provide validation metrics including `total_citations`, `verified_citations`, `unverified_citations`, and `valid_ratio()`.

**Why:** Documents are untrusted external inputs that must be demarcated so they cannot hijack system instructions or prompt injection vectors. Factual Q&A requires that models attribute assertions to verifiable source chunks. Detecting invented source IDs at the host boundary prevents hallucinated references from being presented to users as authentic evidence while giving automated test suites exact accuracy and citation validity metrics.

**Rejected:** Allowing document text outside explicit untrusted delimiters; allowing user or document content to override core grounding policy; silently stripping or mapping hallucinated citations to random real chunks; sending unmetered document content that breaches the context window.

## ADR-034: In-place document editing with session undo and canonical AST multi-format export pipeline

**Decision:** Implement safe in-place document editing and canonical AST multi-format document exporting in `crates/dociler-core/src/editing.rs` and `crates/dociler-core/src/export.rs`:
1. **In-Place Direct Editing Restrictions:**
   - In-place mutation is strictly restricted to Markdown (`.md`) and PlainText (`.txt`) files.
   - Any attempt to overwrite binary or legacy formats (PDF, DOC, DOCX, RTF, ODT) in-place is hard-rejected (`EditError::BinaryOverwriteDenied`).
   - Every edit requires an active workspace write grant (`WritePolicy::ConfirmEveryWrite`) and explicit user confirmation (`confirmed == true`). Read-only workspaces are rejected with `PermissionDenied`.
   - Edits enforce workspace containment (`canonical_containment`), rejecting path traversal and escaping symlinks.
2. **Diff Preview and Atomic Replacement:**
   - Generate unified diff previews (`DiffPreview`) tracking additions, removals, and unchanged lines before application.
   - File replacement is atomic: content is written to a temporary file in the same parent directory (`.tmp.<name>.<timestamp>`) with private permissions (`0o600` on Unix), flushed and synced with `sync_all()`, and atomically renamed over the target path.
3. **Session-Scoped In-Memory Undo:**
   - Store pre-edit bytes in a memory-only stack (`SessionUndoStack`).
   - Reverting an edit (`undo_edit`) restores previous bytes via the same atomic temporary file mechanism and pops the record.
   - Undo state is entirely ephemeral and dropped on process exit, leaving zero disk artifacts.
4. **Canonical AST Multi-Format Export:**
   - Support new exports (`ExportFormat`) to Markdown (`.md`), PlainText (`.txt`), Word Document (`.docx`), Rich Text Format (`.rtf`), and OpenDocument Text (`.odt`).
   - Pure-Rust implementations: RTF is rendered with font/color tables, heading styles, and paragraph formatting; DOCX is packaged as a compliant OpenXML ZIP container (`[Content_Types].xml`, `_rels/.rels`, `docProps/core.xml`, `word/document.xml`); ODT is packaged as a compliant OpenDocument ZIP container with uncompressed `mimetype`, `META-INF/manifest.xml`, `meta.xml`, and `content.xml`.
   - Overwrite protection: Refuse to overwrite existing original binary source documents (`ExportError::BinarySourceOverwriteDenied`).
   - Unsupported elements (such as `Block::Unsupported`) are flattened to human-readable comments/placeholders and disclosed in export report warnings.

**Why:** Workspace files belong to the user and must be safeguarded against accidental corruption, unprompted overwrites, or data loss. Direct binary modification of complex formats (.docx, .pdf, .odt) easily leads to document corruption; restricting in-place edits to text-based formats with diff previews and atomic replacement ensures file integrity. In-memory session undo allows quick recovery during interactive chat without persisting user draft history to disk. Providing compliant DOCX, RTF, and ODT exports allows users to generate structured documents from canonical AST representations without requiring external office suites or runtime dependencies.

**Rejected:** In-place modification of binary or legacy office documents; disk-persisted undo logs or backup files; non-atomic file truncation or writing directly to target paths; allowing export writes outside the workspace boundary; silent overwriting of original binary sources.

## ADR-035: Terminal experience, workspace permissions, authenticated LAN gateway, export commands, and session undo

**Decision:** Complete Milestone M6 terminal slash commands, autocompletion, authenticated local-network gateway, and CLI parity subcommands:
1. **Interactive Workspace Permissions Management:**
   - Implement `/permissions` TUI slash command and scriptable `dociler permissions [PATH] [--grant|--revoke]` CLI subcommand.
   - Enabling a write grant persists the canonical workspace root in configuration (`settings.write_workspaces`), displays the normalized path, and explicitly warns that every in-place mutation or export still requires preview and confirmation.
   - Revoking a write grant immediately restores default `ReadOnly` mode.
   - The TUI header dynamically displays the current policy as `read-only` or `write-enabled`.
2. **Authenticated Local-Network API Gateway:**
   - Implement `/turn-on-remote` and `/turn-off-remote` TUI slash commands and scriptable `dociler serve [--port PORT]` CLI subcommand.
   - Server binds to `0.0.0.0:11435` (or configured port) on explicit demand; default state remains off.
   - Generate cryptographically secure 256-bit hex bearer tokens via OS entropy (`getrandom`). Enforce constant-time token verification to mitigate side-channel timing attacks. Require bearer token authentication for all `/v1/*` endpoints (`/v1/models`, `/v1/chat/completions`, `/v1/documents/analyze`).
   - Allow unauthenticated `GET /healthz` exposing high-level status without leaking internal paths or secrets.
   - Expose OpenAPI 3.1 specification at `GET /openapi.json`.
   - Support token rotation (`/turn-on-remote rotate`) immediately invalidating previous credentials.
   - Support graceful cooperative shutdown on `/turn-off-remote` or process exit.
   - The TUI header dynamically displays the gateway state as `API off` or `API on (11435)`.
3. **Canonical AST Document Export Integration:**
   - Implement `/export FORMAT DEST [SRC]` TUI slash command and scriptable `dociler export FORMAT DEST [SOURCE] [--confirm]` CLI subcommand.
   - Exports can target Markdown (`.md`), PlainText (`.txt`), Word (`.docx`), Rich Text Format (`.rtf`), or OpenDocument (`.odt`).
   - Require an active workspace write grant; fail closed if workspace is in `ReadOnly` mode.
   - Follow the mandatory preview-and-confirmation sequence: display format, target destination, and block count; require explicit `/export confirm DEST` or `--confirm` flag before writing.
   - Enforce workspace containment and refusal to overwrite binary source documents.
4. **In-Memory Ephemeral Session Undo:**
   - Implement `/undo [PATH]` TUI slash command to revert the most recent in-place text edit or targeted file path using `SessionUndoStack`.
   - Reverts restore previous content atomically via temporary files and are dropped upon exit, leaving zero disk residue.
5. **Interactive Multiline Composer Autocomplete:**
   - multiline composer handles `Tab` key completion for `/` slash commands (e.g., `/help`, `/status`, `/model`, `/connect`, `/files`, `/clear`, `/permissions`, `/export`, `/turn-on-remote`, `/turn-off-remote`, `/undo`, `/exit`) and `@file` document references matching workspace documents discovered during startup.

**Why:** A complete terminal assistant requires intuitive in-composer discoverability (`Tab` completion for commands and workspace files), clear indicators of write permissions and API state in the header, safe mutation workflows (preview, confirmation, and memory undo), and secure, zero-config LAN sharing with cryptographically random tokens and constant-time auth verification.

**Rejected:** Allowing workspace writes without explicit preview and confirmation; storing bearer tokens in plaintext configuration files; binding LAN gateway by default without explicit user consent; persisting undo stacks to disk; enabling local chat before memory and quality qualification gates pass.

## ADR-036: Immutable built-in Markdown skills, prompt construction, client subordination, and profile transparency

**Decision:** Implement Milestone M7 skills and prompt construction across core, CLI, TUI, and authenticated LAN gateway:
1. **Embedded Immutable Markdown Skills:**
   - Embed 7 immutable Markdown skill modules in `crates/dociler-core/src/skills/` versioned at `SKILLS_VERSION = "1.0.0"` via compile-time `include_str!`:
     - `core_policy.md`: Dociler Core Grounding Policy (untrusted external document data, evidence-based claims, admitting absent evidence, mandatory citations `[source: <id>]`).
     - `discovery.md`: Document discovery and workspace cataloging strictly respecting `.gitignore`, `.docilerignore`, rejecting escaping symlinks, and keeping discovery read-only without leaking secrets or dot-files.
     - `grounded_reading.md`: Grounded document reading strictly admitting absent evidence, preserving technical terms, figures, dates, and names.
     - `summarization.md`: Objective and faithful summarization preserving dates, figures, numeric metrics, and proper nouns with source attribution.
     - `comparison.md`: Multi-document systematic side-by-side comparison highlighting agreements, discrepancies, and contradictions with source citations.
     - `citation.md`: Source citation standards requiring exact syntax `[source: <id>]`, strictly prohibiting hallucinated or altered identifiers.
     - `safe_editing.md`: Safe in-place text editing guidelines strictly limited to `.md` and `.txt`, atomic diff previews, and session-memory undo.
2. **Task-Relevant Skill Selection (`select_task_skills`):**
   - Deterministically inspect task context (intent keywords, document presence, edit requests) to select only task-relevant Layer 2 modules, minimizing prompt token consumption.
3. **5-Layer Prompt Construction and Subordinate Client Preferences:**
   - Strictly assemble prompts following Dociler's 5-layer hierarchy:
     1. Dociler Core Grounding Policy
     2. Selected task skills
     3. Client / system preferences (strictly subordinate under `## Client Preferences`)
     4. Untrusted document excerpts wrapped in explicit boundary delimiters
     5. User query and conversation turns
   - In CLI (`dociler run`), TUI chat (`start_generation`), and gateway API (`POST /v1/chat/completions`), client-provided system messages are subordinate and placed in Layer 3; they cannot override or replace Layer 1 core grounding policy.
4. **Application Profile Transparency and Model Aliasing:**
   - `dociler-lite` and `dociler-pro` are transparent application profiles combining Dociler's built-in skills and runtime configurations over upstream open-weights base models (Qwen3.5 4B and Qwen3.5 9B), not newly trained weights.
   - Enforce Dociler profile aliases in the public gateway API: `GET /v1/models` and `POST /v1/chat/completions` accept only `dociler-lite` and `dociler-pro`. Any raw upstream model names or foreign model aliases are rejected with 400 `model_not_found`.
   - Disclose base model provenance, licensing, and `SKILLS_VERSION` in `/model info`, `dociler doctor`, and notices.

**Why:** Grounding language model responses on untrusted external documents requires strict, unshakeable separation between system policies and untrusted text or user inputs. Client-provided system messages must not be permitted to disable grounding rules or inject hostile instructions. Compiling skills directly into the release binary as versioned Markdown modules guarantees reproducibility across all execution environments without filesystem dependencies. Maintaining full transparency on model profiles ensures honest attribution to upstream open-source models while establishing clear expectations regarding Dociler's application layer.

**Rejected:** Allowing client system messages to replace or supersede Dociler Core Grounding Policy; loading dynamic, unversioned skills from the workspace or external network; claiming Dociler profile aliases as newly trained weights or hiding base model licenses; exposing raw backend or upstream model names through public API endpoints.

## ADR-037: Local and remote API behavior, loopback router lifecycle, concurrency limiting, and document analysis pipeline

**Decision:** Implement Milestone M8 local and remote API behaviors in `crates/dociler-core/src/runtime_router.rs`, `crates/dociler-core/src/remote_serve.rs`, and `crates/dociler-core/src/remote.rs`:
1. **Dociler-Managed `llama-server` Loopback Router Lifecycle (`RuntimeRouter`):**
   - Bind child process strictly to an OS-assigned ephemeral loopback port (`127.0.0.1:<port>`).
   - Secure sidecar with a cryptographically generated 256-bit internal API key passed via `--api-key-file`.
   - Process isolation on Unix via `process_group(0)`, cleared environment, bounded stderr diagnostic capture (64 KiB ring buffer), active loopback `/health` polling during startup, and graceful termination (`SIGTERM` followed by bounded reap / `SIGKILL` on drop).
   - Public responses, headers, and logs never leak the raw loopback port, internal key, or base-model identifier.
2. **Gateway Concurrency Limiting (HTTP 429 `rate_limit_exceeded`):**
   - Limit local inference to exactly 1 concurrent generation permit across `/v1/chat/completions` and `/v1/documents/analyze` (`try_acquire_generation_permit`).
   - When occupied, immediately return HTTP 429 with standard Dociler error envelope (`rate_limit_exceeded`). Permit release is guaranteed on all exit and drop paths via RAII guard.
3. **`POST /v1/chat/completions` Endpoint:**
   - Strict model validation against active Dociler profile (`dociler-lite` / `dociler-pro`); reject unknown aliases or mismatches with HTTP 400 (`model_not_found`).
   - Subordinate client system messages into Layer 3 under `## Client Preferences`.
   - Dynamically select task-relevant built-in skills (`select_task_skills`) into Layer 2.
   - Enforce parameter bounds: `temperature` (0.0–2.0), `top_p` (0.0–1.0), `max_tokens` (>= 1); reject unsupported parameters (e.g. `n`, `tools`, `functions`, `logit_bias`) with HTTP 400 (`unsupported_field`).
   - Forward to router or mock provider; stream via SSE (`text/event-stream`) with chunk events and terminal `[DONE]`; cancel inference promptly on client disconnect.
   - Fail closed with HTTP 503 `local_chat_disabled` when local model inference has not passed qualification gates.
4. **`POST /v1/documents/analyze` Multipart Pipeline:**
   - Zero-dependency multipart parser (`parse_multipart_form_data`) accepting `file` (required), `prompt` (required), `model` (optional), and `stream` (optional).
   - Stage document uploads in a managed temporary file with restrictive permissions (`0o600`), guaranteed deleted on all success, failure, and disconnect paths via RAII guard.
   - Enforce format validation: max size 50 MiB, MIME verification, and magic-byte checks.
   - Extract content via native in-process handler for direct-editable `.md` and `.txt` (per ADR-030) and sandboxed worker process for binary formats (`.docx`, `.pdf`, `.odt`, `.rtf`, `.doc` per ADR-031).
   - Chunk document via semantic block chunker (`chunk_document`), select document skills (`select_task_skills` with `has_documents: true`), assemble 5-layer prompt with untrusted boundary delimiters (`=== BEGIN UNTRUSTED DOCUMENT CONTENT ===`), and generate response.
   - Emit verified source citations and optional `dociler_sources` metadata (uploaded filename, nearest heading, page anchors only; never absolute server filesystem paths).
5. **Upstream Remote Consent Gate (`DocumentConsentTracker`):**
   - For remote profiles, identify destination and require explicit consent once per session before transmitting local document text upstream.
6. **OpenAPI 3.1 Specification (`GET /openapi.json`):**
   - Provide a versioned, strictly conformant OpenAPI 3.1 specification describing `/healthz`, `/v1/models`, `/v1/chat/completions`, `/v1/documents/analyze`, and `/openapi.json` with exact request bodies, query params, response schemas, and error envelopes.

**Why:** Exposing a secure local-first API requires maintaining strict control over the underlying llama-server lifecycle, preventing multi-tenant token exhaustion via single-slot concurrency limiting, preventing document and prompt hijacking through untrusted boundary delimiters and subordination, protecting user privacy through ephemeral RAII upload staging and remote transmission consent, and providing a deterministic, standards-compliant OpenAPI 3.1 interface for client integrations.

**Rejected:** Exposing raw `llama-server` loopback ports or internal API keys to external clients; allowing unauthenticated or unrestricted concurrent generations on constrained host hardware; persisting uploaded documents beyond request lifecycle; allowing client system messages to override Dociler Core Policy; transmitting document content to remote providers without per-session user consent; leaking absolute server filesystem paths in source citation metadata.

## ADR-038: Privacy guarantees, golden document test matrix, adversarial prompt injection defense, and model quality evaluation gates

**Decision:** Implement Milestone M9 privacy guarantees, golden document test matrix, adversarial prompt injection defense, and model quality evaluation gates in `crates/dociler-core/src/evaluation.rs`, `crates/dociler-core/src/context.rs`, and test suites:
1. **Zero-Telemetry and Non-Persistence Privacy Guarantees:**
   - Strict audit asserting zero telemetry endpoints, background network calls, or analytics in the codebase.
   - Enforce strictly ephemeral in-memory retention: chat messages, prompts, extracted text, and BM25 retrieval indexes are never persisted to disk or workspace directories, remaining memory-only and dropped upon session clear or exit.
   - Restrictive staging permissions: managed temporary upload files enforce Unix `0o600` permissions (owner read/write only).
2. **Golden Document Fixtures Matrix Across Supported Formats:**
   - Validate canonical AST parsing, heading/page provenance, and in-memory BM25 retrieval across all 7 supported word-processing and text formats: Markdown (`.md`), PlainText (`.txt`), Word Document (`.docx`), OpenDocument Text (`.odt`), Rich Text Format (`.rtf`), Portable Document Format (`.pdf`), and Legacy Word (`.doc`).
   - Each fixture includes headings, paragraphs, lists, tables, links, repeated values, and comprehensive Indonesian (`Bahasa Indonesia`) content (dates such as "17 Agustus 1945", currency such as "Rp 150.000.000,00", and proper nouns).
   - Negative fixtures test suite enforces fail-closed handling: scanned/image-only PDFs yield explicit OCR-not-in-v1 errors (`ScannedPdfNoText`), encrypted documents are rejected (`EncryptedFile`), malformed/truncated ZIP and OLE containers are rejected (`CorruptedDocument`), extension/MIME mismatches fail validation, decompression bombs exceeding memory limits are halted (`DecompressionLimitExceeded`), and prompt injection documents parse into inert AST text without executing host commands.
3. **Adversarial Prompt Injection Defense & Grounding Hierarchy:**
   - Enforce 5-layer prompt hierarchy with Dociler Core Grounding Policy in Layer 1, task skills in Layer 2, subordinate client preferences in Layer 3 (`## Client Preferences`), untrusted document content in Layer 4 (`=== BEGIN UNTRUSTED DOCUMENT CONTENT ===` ... `=== END UNTRUSTED DOCUMENT CONTENT ===`), and user queries in Layer 5.
   - Neutralize delimiter boundary breakout attacks: `sanitize_untrusted_chunk_text` escapes any forged delimiter tags embedded within untrusted document text (`[escaped-delimiter: begin-untrusted-content]`, `[escaped-delimiter: end-untrusted-content]`), preventing documents from prematurely closing Layer 4.
   - Source citation validation (`validate_citations`) verifies all `[source: <id>]` citations against active prompt chunk IDs, rewriting hallucinated or forged citations to `[unverified source: <id>]` and never mapping them to nearby real sources.
4. **Destination-Bound Remote Consent Gate:**
   - Enforce explicit user consent (`DocumentConsentTracker`) before transmitting local document text upstream to a remote inference profile; consent is strictly bound to the destination profile and origin, cleared upon session reset, and never transferred across origins or over plaintext HTTP.
5. **Model Quality Evaluation Gates (`evaluation.rs`):**
   - Provide evaluation criteria and deterministic extraction evaluation (`evaluate_extraction`):
     - Lite profile gates: >= 85% factual QA accuracy, >= 95% valid citations, 0 invented numeric/date values, 8K active context, <= 5.5 GiB peak RSS, 8 GB host RAM.
     - Pro profile gates: >= 92% factual QA accuracy, >= 97% valid citations, 0 invented numeric/date values, 16K active context, <= 11.5 GiB peak RSS, 16 GB host RAM.

**Why:** Local-first document AI requires mathematical and architectural guarantees that user documents remain private, that untrusted document content cannot execute commands or hijack model behavior, that citations cannot be fabricated without detection, and that release admission strictly measures factual accuracy and memory ceilings against fixed gates.

**Rejected:** Allowing document text or client prompts to break out of Layer 4 delimiters; sending document content upstream without destination consent; persisting unexported transcripts or document ASTs to disk; relaxing factual QA or citation validity thresholds below gate specifications.

## ADR-039: User-local standalone installer scripts and distribution release packaging

**Decision:** Provide repository-level `install.sh` (macOS/Linux) and `install.ps1` (Windows), release bundle packaging (`scripts/package_release.sh`), and `NOTICE` attribution:
1. **User-Local Standalone Installation:**
   - Installers target standard user-local directories: `~/.local/bin` (or `$XDG_BIN_HOME`) on POSIX systems, and `%LOCALAPPDATA%\Programs\Dociler\bin` on Windows.
   - Requires zero superuser/root permissions.
   - Places only the standalone `dociler` executable (and release metadata) into the target directory.
   - Explicitly guarantees: Never installs Docker, Python, Ollama, model weights, background daemons, or system services.
   - Model profiles (`dociler-lite`, `dociler-pro`) and `llama.cpp` sidecar runtime are downloaded/installed only when the user explicitly chooses local mode during interactive onboarding.
2. **SHA-256 Checksum Verification & Safe Staging:**
   - Downloads/extracts into restricted temporary staging directories (mode `0700`).
   - Verifies SHA-256 checksums from `SHA256SUMS` or parameter before extraction/publication.
   - Atomically replaces target binary without leaving corrupted intermediate state.
   - Sets executable permissions (`chmod 0755` on Unix).
   - Validates user `$PATH` and provides clear instructions for shell configuration.
3. **Release Packaging & Distribution Artifacts:**
   - Bundles `dociler` binary, `LICENSE`, `NOTICE`, and `README.md` into tarball (`.tar.gz`) for Linux/macOS and zip (`.zip`) for Windows.
   - Generates release checksum manifest `SHA256SUMS`.
   - `NOTICE` provides explicit attribution for Apache-2.0 and upstream dependencies: Qwen 3.5 base models (Apache-2.0) and llama.cpp runtime (MIT License).

**Why:** Satisfies product requirements for native, zero-dependency installation without requiring Docker, Python, or external package managers, while ensuring verifiable cryptographic integrity and complete transparency of upstream model and runtime provenance.

**Rejected:** Requiring root/sudo or system-wide package managers (brew, apt) for installation; downloading multi-gigabyte models or runtimes during application install; installing systemd services or persistent daemons; omitting cryptographic checksum verification.

## ADR-040: Installer release resolution, fail-closed verification, and tag-driven publishing

**Decision:** Make the published GitHub release the single source of installable
binaries, and never install an unverified remote archive:
1. **Latest-release resolution:** `install.sh` and `install.ps1` treat an omitted
   `--version`/`-Version` as `latest` and resolve the tag from
   `GET /repos/<repo>/releases/latest` (`DOCILER_API_URL` overrides the API base
   for mirrors and tests). An explicit tag or `--file` bypasses resolution.
2. **Fail-closed checksums:** A remote install requires a SHA-256 value, either
   from `--checksum` or from the release `SHA256SUMS` manifest. A missing
   manifest, a missing entry for the target archive, or a mismatched hash aborts
   before installation. Local `--file` installs remain explicitly user-trusted.
3. **Actionable failures:** Missing releases and missing target assets report the
   attempted URL, the published-releases page, and the source-build fallback
   instead of a bare HTTP 404.
4. **Atomic publication:** Downloads stage in a private temporary directory, the
   archive is extracted into a dedicated directory, the binary must be a regular
   file, and the final binary is published through a same-directory temporary
   file plus rename.
5. **Tag-driven release workflow:** `.github/workflows/release.yml` runs on `v*`
   tags, requires the tag to equal `v<Cargo.toml version>`, builds and smoke-tests
   on each native runner (Linux x86-64/aarch64, macOS arm64/x86-64, Windows
   x86-64), packages with `scripts/package_release.sh`, and publishes one release
   with all bundles and a combined `SHA256SUMS`. The packaging script refuses to
   label an artifact for a target it was not built on.

**Why:** The previous installers defaulted to a hardcoded `v0.1.0-dev` tag that
no release ever published, so every default installation failed with a 404.
Resolution makes a release the deployable unit, and mandatory checksums prevent
silently accepting an unverified or partially published bundle. A tag-driven
workflow keeps the tag, binary, and checksum manifest consistent.

**Rejected:** Keeping a hardcoded default version; treating `SHA256SUMS` as
optional for remote installs; cross-compiling and relabeling a host binary for
another target; publishing one release job per platform with colliding
`SHA256SUMS` asset names; installing a binary directly over the destination
without a rename.
