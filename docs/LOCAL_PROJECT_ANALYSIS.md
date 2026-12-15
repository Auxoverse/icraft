# Local project analysis

Date: 2026-11-19. Scope: the approved five-stage workflow, starting with a local
source and configuration inspection. This is an architecture-level scan, not an
exhaustive correctness, security, or licensing audit of every source file.
Follow-up dependency localization and updater verification: 2026-11-20.

## Stage status

- [x] Stage 1: inspect the project structure, manifests, configuration, integration
  entry points, instructions, and documented limitations.
- [x] Stage 2: repository remotes require no removal; shared libraries and all
  locked registry dependencies are local. Upstream app updates are disabled.
- [x] Stage 3: report the scan, localization changes, verification, and remaining
  external connections without claiming complete offline independence.
- [ ] Stage 4: requested providers are OpenRouter, Gemini, OpenAI, OpenCode Zen,
  and Mistral, with free models only, multiple saved models, and `openrouter/free`
  included. Free-tier eligibility and any required Zen CLI integration still need
  clarification before the provider changes.
- [x] Stage 5: branding identity supplied by the user on 2026-12-08 and applied
  ahead of Stage 4 at the user's direction: display name **iCraft** and the supplied
  logo as the app icon. Machine names (crates, binaries, bundle id, settings paths)
  are unchanged, so no identifier migration is needed; see the Stage 5 section.

The initial scan changed no application source, dependencies, provider configuration,
credentials, branding, or Git metadata. Subsequent approved work localizes build
dependencies and disables upstream application updates as detailed below.
No Git repository was initialized.
The user's explicit local-only workflow takes precedence over upstream instructions
to publish a roadmap claim, branch, or pull request. No remote actions were taken.

## Verified project structure

The workspace is version 0.6.1 and uses Rust edition 2024. Cargo's manifest-only
metadata resolved 17 workspace packages: 13 library crates, the desktop application,
the CLI, the browser viewer, and the xtask development utility. The library source
tree contains 790 Rust files.

| Area | Responsibility |
| --- | --- |
| evidence, formats | Evidence contracts and standalone parsers |
| disasm, js | Native-code and JavaScript analysis |
| analysis, platform | Analysis orchestration, processes, storage, synchronization |
| engines | Optional external analysis engines and services |
| engine | Sessions, projects, settings, consent, shared tools |
| ai | Provider adapters, model configuration, credentials, agents, rebuild loop |
| mcp, setup | Agent-facing server and integrations |
| ui-egui | Native egui interface |
| testkit | Synthetic samples and development helpers |
| apps | Desktop, CLI, and browser-viewer entry points |

Capabilities are intended to be headless first, with UI/CLI/MCP clients sharing
engine APIs. The instructions require bounded hostile-input handling, safe Rust,
honest evidence and effects, and managed external processes. These are project
requirements; this scan does not certify compliance throughout the codebase.

## Stage 2: GitHub status

### Repository connection

There is no `.git` directory or file at the root, and the recursive scan found no
nested `.git` markers. Git status, branch, remote, and repository-root queries all
reported that this folder is not a Git repository. There are consequently no local
remotes to remove, no branch to modify, and no local Git history available to
preserve in this folder. This is consistent with an extracted source snapshot;
its download origin was not verified. No history was deleted by this task.

### Approved local library download

The user requested that hosted libraries be downloaded locally. Eighteen direct
dependencies and one indirect dependency (`craft-codepage`) now use local sources
under `vendor/craft-libs/`, retaining all eight previously pinned revisions.
Three additional revision-specific development helper copies are included because
those library manifests refer to `craft-testkit`: 22 package copies in total.

The root manifest and UI manifest now use local paths. The lockfile's 19 shared
Git package source entries were removed, with registry package versions and
checksums retained. The application's 17 workspace members are unchanged; the
dependency workspaces are explicitly excluded from app membership.

Library source and package manifests were verified against the downloaded archives.
Included upstream license notices are preserved. `vendor/craft-libs/sources.json`
records revision and archive/file hash provenance; its companion README explains
the reduced local workspace manifests. That initial localization preserved the
updater; the subsequently approved updater change is described below.

### Registry dependencies and offline resolution

All 857 registry packages in `Cargo.lock` are now stored in `vendor/registry/`
using Cargo's locked, versioned-directory vendoring. Platform-specific and
development packages are included. Package license files are retained.
All 43,031 package files (948,900,732 bytes) passed SHA-256 verification against
Cargo checksum metadata, and every package archive checksum matches the lockfile.
`vendor/registry-provenance.json` records package versions and checksums.

`.cargo/config.toml` replaces the registry with this local directory and enables
Cargo offline mode. Full `cargo metadata --frozen --format-version 1` succeeded:
839 packages resolve for the current feature graph, including 802 registry
packages, zero Git dependencies, and the same 17 application workspace members.
All-feature frozen metadata also succeeds: 894 packages, including all 857
registry packages. Resolution with an empty Cargo cache passed as well.
Neither the package versions nor the existing registry checksum values were
changed. See `LOCAL_BUILD.md` for local build and maintenance instructions.

### Upstream application updates disabled

`crates/ui-egui/src/updates.rs` no longer calls the update library. Its check action
only opens a local status window explaining that this build must be updated
manually. Help menu labels say "App updates". The module contains no network,
filesystem, release-link, download, installation, worker, or restart code. Startup
and shutdown preserve their public interfaces as no-ops. Old `--finish-update`
helper launches return an error before the application's file-opening path runs.
The Linux packaging script omits AppImage upstream update information and delta
update generation; shell syntax verification passed. No package script was run.

Existing user settings, update records, and installed application bundles were
not modified. Previously downloaded update-library source remains byte-identical
and retained for provenance. Two focused helper argument-handling checks were
added to source but were not executed, because testing remains user-led. New
status text is listed in the project's translation-awaiting file and falls back
to English until translated.

### Connections that remain

- Shared and registry library sources no longer require a remote download for
  dependency resolution. A Rust compiler and platform SDK/build tools are still
  required separately. No sibling shared-library checkout is required.
- Application release checks and installations are disabled. Generic documentation,
  help links, and the browser viewer's desktop-app download link remain separate
  user-initiated links; they are not a running update service.
- `.github/` contains six workflow files, Dependabot configuration, and contribution
  templates. These are inactive files in this local folder; deleting them is not
  necessary to remove a Git remote. They were retained.
- Some packaging scripts download tools from GitHub. Documentation, package
  metadata, help links, and the OpenRouter application referer also retain
  upstream URLs. A referer string or documentation link is not a Git remote.
- Other network integrations, including AI services, model endpoints, asset
  providers, SSH, and optional external engines, remain available by design.

Cargo dependency resolution is verified offline. This does not establish offline
operation of provider APIs, optional engines, every platform's packaging tools,
or the whole application's runtime behavior.

## AI architecture identified for Stage 4

| Concern | Owning source and observed behavior |
| --- | --- |
| Backend types and construction | `crates/ai/src/lib.rs`: Anthropic, OpenAI, OpenRouter, Gemini, OpenAI-compatible servers, and agent CLIs |
| Provider catalogue | `crates/ai/src/providers.rs`: additional hosted providers including Moonshot, DeepSeek, xAI, Groq, Mistral, Together, Fireworks, and DeepInfra |
| Endpoints | `BackendConfig.base_url`, native Anthropic adapter, and `crates/ai/src/openai.rs`; local server defaults include Ollama, LM Studio, llama.cpp, and vLLM |
| Persisted configuration | `crates/ai/src/config.rs` and `crates/engine/src/settings.rs`: backend entries, roles, fallback chain, and options in `config.toml` |
| Secrets | `crates/ai/src/keys.rs`: OS keychain, owner-only fallback `ai-keys.toml`, and conventional environment variables; the keychain service uses the existing application identity |
| Model discovery | Hub model-listing methods, backend adapters, and `crates/ai/src/model_tools.rs`; the latter's current tool path requires an agent adapter with a live catalogue |
| Context and reasoning | `crates/ai/src/window.rs`, `model_options.rs`, and `config.rs`; API conversation budgets, model/server window discovery, reasoning effort, and adapter-specific CLI context tiers |
| Other options | Tool-list selection, request rate limits, timeouts, turn limits, ReAct fallback, CLI arguments, alternate CLI configuration folders, and SSH host selection |
| Cost display | `crates/ai/src/price.rs`: a built-in price table with per-model configuration overrides; current public pricing was not checked |
| Interface | `crates/ui-egui/src/settings_ui.rs`, backed by the AI and engine layers |

Source support does not establish successful connection, available account models,
or correct behavior with a particular service. Provider model defaults and listed
capabilities have not been checked against current service documentation. No user
credential stores or private settings were opened.

Stage 4 needs the desired providers, endpoint requirements, models, default/fallback
choices, credential-storage behavior, and requested parameter changes. Existing
integrations will remain intact unless the user specifies otherwise. The connection
and model-configuration checks requested for Stage 4 await the specified services
and configuration; no live requests were made. Other functional testing remains
with the user unless separately delegated.

## Issues and readiness

1. **Missing shared instructions:** `../craftrules` is absent. The local `AGENTS.md`
   references mandatory standards there, so those additional documents could not
   be inspected. The local instructions and `docs/pitfalls.md` were consulted.
2. **Initially unavailable dependencies, now localized:** the initial checks
   stopped at `craft-sniff` and then `regex`. Shared libraries and all locked
   registry sources are now present, and full offline resolution succeeds.
3. **Toolchain discrepancy confirmed:** the installed default compiler is 1.96.1,
   but the locked Oxc dependencies require Rust 1.97.0. An initial frozen
   compilation attempt correctly refused the older compiler. A matching compiler
   was installed separately, and `rust-toolchain.toml` selects it for this project
   without changing the global default or dependency versions; see verification results below.
4. **No local history:** this folder cannot supply the original commit history,
   roadmap claims, or branch state. Restoring original history would require a
   separate source of that history; none was fetched or invented.
5. **Upstream updates resolved:** release checking, installation and restart paths
   are disabled. Other help and documentation links remain outside this change.
6. **Previously documented limitations:** `docs/STATUS.md`, `docs/ROADMAP.md`, and
   `docs/tool-status.md` contain remaining approval differences between agent
   integrations, incomplete runtime inspection paths, and live checks still owed.
   They are upstream reports, not results reproduced during this task.
7. **Branding and data continuity:** the macOS bundle identifier, keychain service,
   settings paths, packaged assets, and update identity require coordinated review
   in Stage 5. Changing identifiers without a migration could affect access to
   existing settings or credentials.
8. **Brand-asset conditions:** `docs/brand/LICENSE-brand.txt` specifies replacement
   or removal of the ArtCraft marks for distributed modified versions. Preserve
   source-license and attribution notices while applying the supplied replacement
   identity in Stage 5.

Readiness: shared/registry dependency localization and updater changes are complete,
and workspace compilation checks pass offline with Rust 1.97.0. The free-model
eligibility rules remain decisions for subsequent AI work. Runtime behavior is
pending user testing. No app bundle or DMG was built or replaced.

## Stage 5: iCraft branding (2026-12-08)

The user supplied the branding identity — display name **iCraft** — and the logo/app
icon artwork (`Screenshot 2026-09-22 at 00.41.54.png`, 1276x1170, white mark on black),
at their direction ahead of Stage 4. Scope agreed before editing: **display name +
icon only**.

- Icon: the supplied PNG is kept as `assets/app-icon/icraft-source.png`; the full icon
  set (1024 PNG, hicolor 16-512 + scalable SVG, `.icns`, `.ico`) was regenerated from it
  (black square tile, macOS tile padded to Apple's 824/1024 grid). The SVG master was
  traced from the source with vtracer (`assets/app-icon/trace.py`); `packaging/icons.sh`
  remains the canonical regeneration path from that SVG. This replaces the ArtCraft
  raven, which `assets/app-icon/LICENSE.txt` and `docs/brand/LICENSE-brand.txt` require
  forks/modified versions to replace. Rendered 1024 and SVG outputs were visually
  checked; no packaged app bundle was built.
- Name: "Craft Anything" became "iCraft" in user-visible strings, crate descriptions,
  packaging display titles (`.desktop` Name, AppStream `<name>`, macOS bundle display
  name, Windows product/installer names), the web viewer title, READMEs (all languages),
  and the local build docs — about 1,410 occurrences in 193 files, including the ui-egui
  i18n catalogs (`crates/ui-egui/src/i18n/*.tsv`, `awaiting.txt`) so keys stay matched.
- Unchanged, deliberately: crate/binary names (`craft-anything`, `craft-anything-cli`),
  bundle id `ai.storyteller.craft-anything`, settings/config paths, MCP server name,
  project formats, upstream URLs, `NOTICE`, and the historical records
  (`docs/ROADMAP.md`, `docs/STATUS.md`, `docs/pitfalls.md`,
  `docs/roadmap-history.md`, screenshots in `docs/images/`). Because identifiers did
  not change, the Stage 5 data-continuity concern in "Issues and readiness" item 7
  needs no migration. Remaining "Craft Anything" mentions in the renamed files are
  the based-on/upstream attributions themselves.
- READMEs: ArtCraft logo/mark images were removed (brand license: modified versions
  must not present the marks); the footer now credits, in plain text, "based on Craft
  Anything by the ArtCraft team and community." Translated READMEs received the name
  change, mark removal and new icon alt text; their remaining brand-licence paragraph
  was not retranslated.
- Stage 4 (AI providers) is still open and was not touched.

## Verification performed

| Check | Result |
| --- | --- |
| Local source/instruction/configuration inspection | Completed at the scope described above |
| Git repository and remote inspection | No repository or history present |
| `cargo metadata --offline --locked --no-deps --format-version 1` | Passed; manifest-only metadata, not full dependency resolution |
| Local dependency path inspection | Passed; 18 direct dependencies use local paths; 17 application workspace members retained |
| Copied library integrity | Passed; all 259 library files match downloaded source hashes; licenses retained for all eight revisions |
| Lockfile source inspection | Passed; no Git-sourced package entries remain; registry versions/checksums preserved |
| `cargo fmt --all -- --check` | Passed after retaining each library revision's original rustfmt configuration |
| Registry source integrity | Passed; 857 packages, 43,031 files; archive checksums match the lockfile |
| Full offline dependency resolution | Passed: `cargo metadata --frozen --format-version 1`, including with an empty Cargo cache; no Git dependencies |
| All-feature offline dependency resolution | Passed: `cargo metadata --all-features --frozen --format-version 1`; all 857 registry packages resolve locally |
| Updater source review | Passed; application module has no network, filesystem, installer, release-link, or restart calls |
| `cargo check --workspace --frozen` with default Rust 1.96.1 | Blocked: locked Oxc dependencies require Rust 1.97.0 |
| Workspace compilation check with selected Rust 1.97.0 | Passed offline with two jobs, no incremental/debug artifacts, and a temporary dependency optimization override of zero |
| Strict UI static analysis | Passed: Clippy for `craft-anything-ui-egui --all-targets`, with warnings denied; test source was compiled, not executed |
| Linux packaging shell syntax | Passed: `bash -n packaging/linux/package.sh`; ShellCheck is unavailable |
| Build/package/signature verification | Not run; no release artifacts created |
| Automated tests, application launch, UI and live API checks | Not run |
| User manual testing | Pending user testing |

The successful check used `cargo check --workspace --frozen --config
'profile.dev.package."*".opt-level=0'` with `CARGO_BUILD_JOBS=2`,
`CARGO_PROFILE_DEV_DEBUG=0`, `CARGO_INCREMENTAL=0`, and a task-specific temporary
target directory. These verification overrides reduced memory/disk pressure;
the project's development and release optimization settings were not changed.

After a successful build, the user should check normal file inspection and AI
settings access, confirm Help → App updates only shows disabled status, and confirm
old update-helper invocations are refused. No app should download or install a
release or schedule an update restart. After the requested AI configuration and branding changes, checks should
cover provider save/reload, model discovery/selection, intended reasoning/context
options, failure messages, existing integrations, and identity/data continuity.
