#!/usr/bin/env bash
# Build the Linux app + CLI (debug by default; --release for an optimized build).
#
#   ./build-linux.sh                 # debug  -> target/linux/debug/
#   ./build-linux.sh --release       # release -> target/linux/release/
#   ./build-linux.sh --run           # build, then launch the app
#
# Needs: Rust (cargo). The GUI also needs the usual Linux graphics/audio libraries
# (see docs/LOCAL_BUILD.md). For distro packages (AppImage/.deb/.rpm), use the full
# release packager instead: packaging/linux/package.sh
set -euo pipefail
cd "$(dirname "$0")"

PROFILE="debug"
RUN=0
for arg in "$@"; do
  case "$arg" in
    --release) PROFILE="release" ;;
    --run) RUN=1 ;;
    -h|--help) sed -n '2,10p' "$0"; exit 0 ;;
    *) echo "unknown argument: $arg" >&2; exit 2 ;;
  esac
done

export CARGO_TARGET_DIR="$PWD/target/linux"
export CARGO_INCREMENTAL=0
export CARGO_PROFILE_DEV_DEBUG=0

echo "==> cargo build -p craft-anything -p craft-anything-cli ($PROFILE)"
args=(build -p craft-anything -p craft-anything-cli --frozen)
[[ "$PROFILE" == "release" ]] && args+=(--release)
cargo "${args[@]}"

BIN="$CARGO_TARGET_DIR/$PROFILE/craft-anything"
CLI="$CARGO_TARGET_DIR/$PROFILE/craft-anything-cli"
ls -lh "$BIN" "$CLI"
echo "app: $BIN"
echo "cli: $CLI"
"$CLI" --version || true

if [[ "$RUN" == 1 ]]; then
  echo "==> launching $BIN"
  exec "$BIN"
fi
