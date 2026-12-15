# Building with local dependencies

The project keeps shared library sources in `vendor/craft-libs/` and Rust registry
packages in `vendor/registry/`. Copy both directories, `.cargo/config.toml`, and
`Cargo.lock` with the source project. Do not omit the included license files or
Cargo checksum files.

The Cargo configuration replaces the package registry with the local directory
and enables offline mode. Dependency versions stay selected by `Cargo.lock`.
`rust-toolchain.toml` selects Rust 1.97.0 for this project without changing the
machine's global default. Install that toolchain before an offline build; Rustup
may otherwise need to download it independently of Cargo's offline setting.
Normal builds should use `--frozen` so missing files or a required lockfile change
produce an error instead of a download or an implicit dependency update.

```sh
cargo metadata --frozen --format-version 1
cargo check --workspace --frozen
cargo build -p craft-anything -p craft-anything-cli --frozen
```

`cargo metadata` resolves packages without compiling or launching the app. The
build commands compile binaries; they do not test their runtime behavior. See
`LOCAL_PROJECT_ANALYSIS.md` for the checks actually completed on this copy.

## Build tools and supported platforms

The local dependency directories contain package source, not a Rust installation,
operating-system SDKs, compilers, or packaging programs. A compatible Rust toolchain
and the selected platform's build tools are still required. Sources for target
platform packages are retained even when this Mac cannot compile that platform.
Optional external analysis engines, font collections, and provider services are
separate integrations, not made offline by Cargo source replacement.

Development formatting/static-analysis commands also need the corresponding
Rust 1.97.0 rustfmt and Clippy components installed. They are not runtime app
dependencies or part of the registry vendor directory.

## Dependency maintenance

Intentional dependency updates require a fresh package download and an updated
lockfile, vendor directory, and verification record. The checked-in offline source
configuration must be explicitly bypassed in a separate temporary configuration
when preparing those downloads. Preserve licenses and use Cargo's vendoring
support so checksum metadata stays valid. Do not hand-edit the registry package
sources or their checksum files.

## Application updates

This local build does not check, download, or install upstream application
releases. Help → App updates opens an informational window explaining that a new
local build must be installed manually. There are no release links, check-again
buttons, install buttons, restart scheduling, or background update workers in this
window. Startup and shutdown do not consume or resume old update records.

The Linux packaging script also omits the AppImage upstream update channel and
delta-update description. Its shell syntax was checked; no Linux package was
built or launched in this task. Platform package managers remain controlled by
their own independently configured repositories.

Legacy `--finish-update` launches are rejected before the application processes
any supplied paths. Existing user settings, update records, and installed app
bundles are not deleted or modified by this change. Already installed older
binaries retain their own behavior until replaced with a newly built version.

## Branding

This local build is branded **iCraft**: the display name in the UI, packaging titles
and docs, and the supplied hammer-and-"i" logo as the app icon (`assets/app-icon/`;
see `docs/LOCAL_PROJECT_ANALYSIS.md` Stage 5). Machine names are unchanged —
`craft-anything-*` crates and binaries, the `ai.storyteller.craft-anything` bundle id,
settings paths and the MCP server name all stay as they were, so existing projects and
settings keep working. Upstream URLs (homepage, bug tracker) were not changed.

## Manual checks after a successful build

1. Open the app normally and confirm existing projects and settings remain present.
2. Open Help → App updates in the native menu and title-bar help menu where available.
   Expect the disabled-update message with no download/install controls or release links.
3. Close the informational window and continue normal file inspection and AI settings
   work. No installation or restart should interrupt the session.

Application tests and live integration checks remain for the user unless explicitly
delegated for the current task.
