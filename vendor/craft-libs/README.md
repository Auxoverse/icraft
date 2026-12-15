# Local shared libraries

These are local copies of the exact `craft-libs` revisions previously selected by
the application's manifests and lockfile. The application's 18 direct Git
dependencies and its indirect `craft-codepage` dependency now resolve from this
directory. Three revision-specific copies of `craft-testkit` are also retained
because the downloaded library manifests refer to them for development.

## Layout and provenance

Each full revision directory is a separate, reduced Cargo workspace. Its `crates/`
directory contains the required packages, and its root retains the upstream license
files, available root attribution/notice documentation, and original rustfmt
configuration. Library files, including their package manifests, are unchanged.

`sources.json` records the source repository, full revisions, downloaded archive
URLs and SHA-256 hashes, package paths, and SHA-256 hashes for every copied library
file. The archive hashes record what was downloaded over HTTPS; they are not an
independent signature verification.

Each revision's root `Cargo.toml` is generated for this local layout: only the
required workspace members and their inherited dependency/package/lint settings
are retained. Unrelated upstream patches and profiles are omitted; Cargo did not
apply a Git dependency workspace's patches or profiles to the app either.
The application workspace explicitly excludes these package directories so they
inherit settings from their own revision's workspace.

## Maintenance

Keep the revision directories and `sources.json` with the project when copying it.
Preserve the included license and attribution files. Updating a library requires
an intentional revision change and renewed compatibility checks; these copies do
not update automatically.

Registry dependencies are also retained in the adjacent `../registry/` directory;
see `../README.md` and `../../docs/LOCAL_BUILD.md`. The application's upstream
updater is disabled in application source; the updater library copied here remains
unchanged. Optional engine downloads, provider APIs, Rust toolchains, and platform
build tools are separate requirements.
