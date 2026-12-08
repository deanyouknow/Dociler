#!/usr/bin/env bash
# Dociler Release Packaging Script
# Generates release tarball/zip bundles and a SHA256SUMS manifest.
#
# Usage:
#   scripts/package_release.sh [TARGET]
#
# TARGET defaults to the detected host target. Packaging a target that does not
# match the host is refused so an artifact is never mislabeled.
#
# Environment:
#   DOCILER_RELEASE_TAG   Optional release tag; when set it must equal v<VERSION>.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

cd "$REPO_ROOT"

# Extract the workspace version from Cargo.toml
VERSION="$(sed -n 's/^version[[:space:]]*=[[:space:]]*"\([^"]*\)".*/\1/p' Cargo.toml | head -n 1)"

if [ -z "$VERSION" ]; then
  echo "Error: Failed to determine version from Cargo.toml" >&2
  exit 1
fi

if [ -n "${DOCILER_RELEASE_TAG:-}" ] && [ "$DOCILER_RELEASE_TAG" != "v$VERSION" ]; then
  echo "Error: Release tag '$DOCILER_RELEASE_TAG' does not match Cargo.toml version '$VERSION'." >&2
  echo "Expected tag: v$VERSION" >&2
  exit 1
fi

# Detect host target
OS="$(uname -s)"
ARCH="$(uname -m)"

case "$OS" in
  Linux)
    case "$ARCH" in
      x86_64|amd64) HOST_TARGET="linux-x86_64" ;;
      aarch64|arm64) HOST_TARGET="linux-aarch64" ;;
      *) echo "Unsupported Linux architecture $ARCH" >&2; exit 1 ;;
    esac
    ;;
  Darwin)
    case "$ARCH" in
      arm64|aarch64) HOST_TARGET="macos-arm64" ;;
      x86_64|amd64) HOST_TARGET="macos-x86_64" ;;
      *) echo "Unsupported macOS architecture $ARCH" >&2; exit 1 ;;
    esac
    ;;
  MINGW*|MSYS*|CYGWIN*)
    HOST_TARGET="windows-x86_64"
    ;;
  *)
    echo "Unsupported operating system $OS" >&2
    exit 1
    ;;
esac

TARGET="${1:-$HOST_TARGET}"

if [ "$TARGET" != "$HOST_TARGET" ]; then
  echo "Error: Cannot package '$TARGET' on a '$HOST_TARGET' host." >&2
  echo "Release artifacts must be built on their native target runner." >&2
  exit 1
fi

echo "Packaging Dociler v${VERSION} for ${TARGET}..."

# Build release binary if not present
if [ ! -f "target/release/dociler" ] && [ ! -f "target/release/dociler.exe" ]; then
  echo "Building release binary..."
  cargo build --workspace --release --locked
fi

DIST_DIR="$REPO_ROOT/target/dist"
STAGING_DIR="$DIST_DIR/staging"
rm -rf "$STAGING_DIR"
mkdir -p "$STAGING_DIR" "$DIST_DIR"

if [[ "$TARGET" == *"windows"* ]]; then
  EXE_NAME="dociler.exe"
  BUNDLE_NAME="dociler-v${VERSION}-${TARGET}.zip"
else
  EXE_NAME="dociler"
  BUNDLE_NAME="dociler-v${VERSION}-${TARGET}.tar.gz"
fi

BINARY_PATH="$REPO_ROOT/target/release/$EXE_NAME"
if [ ! -f "$BINARY_PATH" ]; then
  echo "Error: Binary not found at $BINARY_PATH" >&2
  exit 1
fi

# Copy release files
cp "$BINARY_PATH" "$STAGING_DIR/"
cp "$REPO_ROOT/LICENSE" "$STAGING_DIR/"
cp "$REPO_ROOT/NOTICE" "$STAGING_DIR/"
cp "$REPO_ROOT/README.md" "$STAGING_DIR/"

# Never leave a stale bundle for the same target
rm -f "$DIST_DIR/$BUNDLE_NAME"

if [[ "$TARGET" == *"windows"* ]]; then
  if command -v zip >/dev/null 2>&1; then
    (cd "$STAGING_DIR" && zip -q -9 -r "$DIST_DIR/$BUNDLE_NAME" .)
  else
    STAGING_ARG="$STAGING_DIR"
    DEST_ARG="$DIST_DIR/$BUNDLE_NAME"
    if command -v cygpath >/dev/null 2>&1; then
      STAGING_ARG="$(cygpath -w "$STAGING_DIR")"
      DEST_ARG="$(cygpath -w "$DIST_DIR/$BUNDLE_NAME")"
    fi
    if command -v powershell.exe >/dev/null 2>&1; then
      POWERSHELL="powershell.exe"
    elif command -v pwsh >/dev/null 2>&1; then
      POWERSHELL="pwsh"
    else
      echo "Error: No zip utility found (zip, powershell.exe, or pwsh required)." >&2
      exit 1
    fi
    "$POWERSHELL" -NoProfile -NonInteractive -Command \
      "Compress-Archive -Path '$STAGING_ARG\\*' -DestinationPath '$DEST_ARG' -Force"
  fi
else
  tar -czf "$DIST_DIR/$BUNDLE_NAME" -C "$STAGING_DIR" .
fi

if [ ! -f "$DIST_DIR/$BUNDLE_NAME" ]; then
  echo "Error: Failed to create $DIST_DIR/$BUNDLE_NAME" >&2
  exit 1
fi

# Generate or update SHA256SUMS for every bundle in the dist directory
(
  cd "$DIST_DIR"
  rm -f SHA256SUMS
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum dociler-* > SHA256SUMS
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 dociler-* > SHA256SUMS
  else
    echo "Error: No SHA-256 utility found (sha256sum or shasum required)." >&2
    exit 1
  fi
)

echo "Release package created: $DIST_DIR/$BUNDLE_NAME"
echo "Checksum manifest: $DIST_DIR/SHA256SUMS"
cat "$DIST_DIR/SHA256SUMS"
