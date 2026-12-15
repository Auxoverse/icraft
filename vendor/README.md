# Local build dependencies

- `craft-libs/`: exact pinned shared-library revisions and their licenses;
  see its README and `sources.json` for provenance.
- `registry/`: all 857 Rust registry packages recorded in the application lockfile,
  copied with Cargo's vendoring command, including target-specific and development
  dependencies. Included license and checksum files are retained.
- `registry-provenance.json`: package versions, archive checksums from the lockfile,
  and the result of verifying all 43,031 copied package files (948,900,732 bytes)
  against their `.cargo-checksum.json` SHA-256 values.
- `wgpu-hal/`: the project's pre-existing graphics dependency patch, retained.

The application uses `.cargo/config.toml` to resolve registry packages here with
Cargo networking disabled. Do not edit registry package sources or checksum files.
Copy the whole vendor directory with the project. A Rust toolchain and platform
build tools are separate requirements; see `docs/LOCAL_BUILD.md`.

Vendoring preserves dependencies and their license files; it does not change their
licenses. The updater library's source is retained for provenance, but the
application's updater module contains only local status UI and refuses old updater
helper launches. It does not call the retained library to check or install releases.
