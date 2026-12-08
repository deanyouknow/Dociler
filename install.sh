#!/usr/bin/env sh
# Dociler Installer for macOS and Linux
# https://github.com/deanyouknow/Dociler
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/deanyouknow/Dociler/main/install.sh | sh
#
# Options (via flags or environment variables):
#   -v, --version <VER>    Version tag to install, or 'latest' (default: latest release)
#   -d, --dir <DIR>        Installation directory (default: ~/.local/bin or DOCILER_INSTALL_DIR)
#   -t, --target <TARGET>  Platform target override (e.g. linux-x86_64, macos-arm64)
#   -f, --file <PATH>      Install from local archive or binary directly
#   -c, --checksum <HASH>  Verify expected SHA-256 hash of the archive
#   --dry-run              Display installation plan without downloading or modifying files
#   -h, --help             Show this help message

set -eu

DEFAULT_REPO="deanyouknow/Dociler"
DEFAULT_API_URL="https://api.github.com"
REPO="${DOCILER_REPO:-$DEFAULT_REPO}"
API_URL="${DOCILER_API_URL:-$DEFAULT_API_URL}"
VERSION="${DOCILER_VERSION:-}"
INSTALL_DIR="${DOCILER_INSTALL_DIR:-}"
TARGET="${DOCILER_TARGET:-}"
LOCAL_FILE="${DOCILER_FILE:-}"
EXPECTED_CHECKSUM="${DOCILER_CHECKSUM:-}"
DRY_RUN=0

print_help() {
  cat <<'EOF'
Dociler Installer for macOS and Linux

Usage:
  install.sh [options]

Options:
  -v, --version <VER>     Version tag to install (e.g., v0.1.0), or 'latest'
  -d, --dir <DIR>         Installation directory (default: ~/.local/bin)
  -t, --target <TARGET>   Target platform (linux-x86_64, linux-aarch64, macos-arm64, macos-x86_64)
  -f, --file <PATH>       Install directly from local archive or binary
  -c, --checksum <HASH>   Verify SHA-256 checksum of archive
  --dry-run               Show detected platform and target path without making changes
  -h, --help              Show this help message

Environment variables:
  DOCILER_VERSION         Version tag to install, or 'latest'
  DOCILER_INSTALL_DIR     Destination directory for the dociler binary
  DOCILER_REPO            GitHub repository (default: deanyouknow/Dociler)
  DOCILER_API_URL         GitHub API base URL used to resolve the latest release
  DOCILER_TARGET          Target platform override
  DOCILER_FILE            Local archive path override
  DOCILER_CHECKSUM        Expected SHA-256 checksum

Release installs are downloaded from the published GitHub release and verified
against its SHA256SUMS manifest. Installation aborts if no checksum is available.

Safety note:
  Dociler is a standalone, local-first application. This installer copies a single
  binary to your user directory. It does NOT install Docker, Python, Ollama, model
  weights, background daemons, or system-wide services.
EOF
}

print_source_fallback() {
  echo "If no release has been published yet, build and install from source:" >&2
  echo "  git clone https://github.com/$REPO.git" >&2
  echo "  cd Dociler && cargo build --release --locked" >&2
  echo "  ./install.sh --file target/release/dociler" >&2
}

# Parse command-line flags
while [ $# -gt 0 ]; do
  case "$1" in
    -v|--version)
      if [ $# -lt 2 ] || [ -z "${2:-}" ]; then
        echo "Error: $1 requires a value." >&2
        exit 1
      fi
      VERSION="$2"
      shift 2
      ;;
    -d|--dir)
      if [ $# -lt 2 ] || [ -z "${2:-}" ]; then
        echo "Error: $1 requires a value." >&2
        exit 1
      fi
      INSTALL_DIR="$2"
      shift 2
      ;;
    -t|--target)
      if [ $# -lt 2 ] || [ -z "${2:-}" ]; then
        echo "Error: $1 requires a value." >&2
        exit 1
      fi
      TARGET="$2"
      shift 2
      ;;
    -f|--file)
      if [ $# -lt 2 ] || [ -z "${2:-}" ]; then
        echo "Error: $1 requires a value." >&2
        exit 1
      fi
      LOCAL_FILE="$2"
      shift 2
      ;;
    -c|--checksum)
      if [ $# -lt 2 ] || [ -z "${2:-}" ]; then
        echo "Error: $1 requires a value." >&2
        exit 1
      fi
      EXPECTED_CHECKSUM="$2"
      shift 2
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    -h|--help)
      print_help
      exit 0
      ;;
    *)
      echo "Error: Unknown argument: $1" >&2
      echo "Run with --help for usage." >&2
      exit 1
      ;;
  esac
done

# Detect operating system and architecture if target not explicitly provided
if [ -z "$TARGET" ]; then
  OS="$(uname -s)"
  ARCH="$(uname -m)"

  case "$OS" in
    Linux)
      case "$ARCH" in
        x86_64|amd64)
          TARGET="linux-x86_64"
          ;;
        aarch64|arm64)
          TARGET="linux-aarch64"
          ;;
        *)
          echo "Error: Unsupported architecture '$ARCH' on Linux." >&2
          echo "Dociler v1 supports Linux x86_64 and aarch64." >&2
          exit 1
          ;;
      esac
      ;;
    Darwin)
      case "$ARCH" in
        arm64|aarch64)
          TARGET="macos-arm64"
          ;;
        x86_64|amd64)
          TARGET="macos-x86_64"
          ;;
        *)
          echo "Error: Unsupported architecture '$ARCH' on macOS." >&2
          echo "Dociler v1 supports Apple Silicon (arm64) and Intel (x86_64)." >&2
          exit 1
          ;;
      esac
      ;;
    CYGWIN*|MINGW*|MSYS*)
      echo "Error: Windows shell detected. Please use install.ps1 in PowerShell instead:" >&2
      echo "  irm https://raw.githubusercontent.com/$REPO/main/install.ps1 | iex" >&2
      exit 1
      ;;
    *)
      echo "Error: Unsupported operating system '$OS'." >&2
      echo "Dociler v1 supports Linux, macOS, and Windows." >&2
      exit 1
      ;;
  esac
fi

# Determine default user-local install directory
if [ -z "$INSTALL_DIR" ]; then
  if [ -n "${XDG_BIN_HOME:-}" ]; then
    INSTALL_DIR="$XDG_BIN_HOME"
  else
    INSTALL_DIR="$HOME/.local/bin"
  fi
fi

if [ "$DRY_RUN" -eq 1 ]; then
  if [ -n "$LOCAL_FILE" ]; then
    DISPLAY_VERSION="${VERSION:-local file}"
  else
    DISPLAY_VERSION="${VERSION:-latest (resolved during install)}"
  fi
  echo "Dociler Installer"
  echo "================="
  echo "Target Platform : $TARGET"
  echo "Version         : $DISPLAY_VERSION"
  echo "Install Dir     : $INSTALL_DIR"
  echo ""
  echo "Dry run enabled. No files will be downloaded or modified."
  exit 0
fi

# Create staging temporary directory with restricted permissions
TMP_DIR="$(mktemp -d 2>/dev/null || mktemp -d -t 'dociler-install')"
chmod 0700 "$TMP_DIR"
STAGED_BINARY=""
cleanup() {
  rm -rf "$TMP_DIR"
  if [ -n "$STAGED_BINARY" ]; then
    rm -f "$STAGED_BINARY"
  fi
}
trap cleanup EXIT INT TERM

# Hash calculation helper
calculate_sha256() {
  file_to_hash="$1"
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$file_to_hash" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$file_to_hash" | awk '{print $1}'
  elif command -v openssl >/dev/null 2>&1; then
    openssl dgst -sha256 "$file_to_hash" | awk '{print $NF}'
  else
    echo "Error: No SHA-256 utility found (sha256sum, shasum, or openssl required)." >&2
    exit 1
  fi
}

# Download helper
download() {
  url="$1"
  dest="$2"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL --proto '=https' --tlsv1.2 -o "$dest" "$url"
  elif command -v wget >/dev/null 2>&1; then
    wget -q --https-only -O "$dest" "$url"
  else
    echo "Error: Neither curl nor wget was found. Please install curl or wget." >&2
    exit 1
  fi
}

# Resolve the latest published release tag.
# Uses the GitHub releases API; a repository with no releases returns 404.
resolve_latest_version() {
  LATEST_RELEASE_URL="$API_URL/repos/$REPO/releases/latest"
  LATEST_JSON="$TMP_DIR/latest-release.json"

  echo "Resolving latest Dociler release..."
  if ! download "$LATEST_RELEASE_URL" "$LATEST_JSON"; then
    echo "Error: Could not determine the latest Dociler release." >&2
    echo "Looked up: $LATEST_RELEASE_URL" >&2
    echo "See published releases: https://github.com/$REPO/releases" >&2
    print_source_fallback
    exit 1
  fi

  VERSION="$(sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"[:space:]]*\)".*/\1/p' "$LATEST_JSON" | head -n 1)"
  if [ -z "$VERSION" ]; then
    echo "Error: The latest Dociler release did not report a usable tag name." >&2
    echo "Looked up: $LATEST_RELEASE_URL" >&2
    print_source_fallback
    exit 1
  fi
  echo "Resolved latest release: $VERSION"
}

if [ -z "$LOCAL_FILE" ] && { [ -z "$VERSION" ] || [ "$VERSION" = "latest" ]; }; then
  resolve_latest_version
fi

if [ -z "$VERSION" ] && [ -n "$LOCAL_FILE" ]; then
  VERSION="local"
fi

# Ensure version has 'v' prefix for release tag URL formatting
if [ "$VERSION" != "local" ]; then
  case "$VERSION" in
    v*) ;;
    *) VERSION="v$VERSION" ;;
  esac
fi

echo "Dociler Installer"
echo "================="
echo "Target Platform : $TARGET"
echo "Version         : $VERSION"
echo "Install Dir     : $INSTALL_DIR"

# Ensure user-local install directory exists
mkdir -p "$INSTALL_DIR"

ARCHIVE_NAME="dociler-${VERSION}-${TARGET}.tar.gz"
STAGING_ARCHIVE="$TMP_DIR/$ARCHIVE_NAME"
SOURCE_BINARY=""

if [ -n "$LOCAL_FILE" ]; then
  echo "Using local file: $LOCAL_FILE"
  if [ -d "$LOCAL_FILE" ]; then
    echo "Error: Local file path is a directory: $LOCAL_FILE" >&2
    exit 1
  fi
  case "$LOCAL_FILE" in
    *.tar.gz|*.tgz)
      cp "$LOCAL_FILE" "$STAGING_ARCHIVE"
      ;;
    *)
      # Assume raw executable binary
      cp "$LOCAL_FILE" "$TMP_DIR/dociler"
      chmod 0755 "$TMP_DIR/dociler"
      ;;
  esac
else
  RELEASE_BASE_URL="https://github.com/$REPO/releases/download/$VERSION"
  ARCHIVE_URL="$RELEASE_BASE_URL/$ARCHIVE_NAME"
  CHECKSUM_URL="$RELEASE_BASE_URL/SHA256SUMS"

  echo "Downloading $ARCHIVE_NAME..."
  if ! download "$ARCHIVE_URL" "$STAGING_ARCHIVE"; then
    echo "Error: Failed to download $ARCHIVE_URL" >&2
    echo "The release '$VERSION' may not exist, or it may not publish an asset for target '$TARGET'." >&2
    echo "See published releases: https://github.com/$REPO/releases" >&2
    print_source_fallback
    exit 1
  fi

  # Remote installs fail closed: an unverified archive is never installed.
  if [ -z "$EXPECTED_CHECKSUM" ]; then
    CHECKSUM_FILE="$TMP_DIR/SHA256SUMS"
    if ! download "$CHECKSUM_URL" "$CHECKSUM_FILE"; then
      echo "Error: Could not download the SHA256SUMS manifest for $VERSION." >&2
      echo "Refusing to install an unverified archive." >&2
      echo "Re-run with --checksum <SHA256>, or install from a trusted local file with --file." >&2
      exit 1
    fi
    EXPECTED_CHECKSUM="$(grep "[[:space:]]$ARCHIVE_NAME\$" "$CHECKSUM_FILE" 2>/dev/null | awk '{print $1}' | head -n 1 || true)"
    if [ -z "$EXPECTED_CHECKSUM" ]; then
      echo "Error: SHA256SUMS for $VERSION has no entry for $ARCHIVE_NAME." >&2
      echo "Refusing to install an unverified archive." >&2
      echo "Re-run with --checksum <SHA256>, or install from a trusted local file with --file." >&2
      exit 1
    fi
  fi
fi

# Verify checksum if an archive was staged and a checksum is known
if [ -f "$STAGING_ARCHIVE" ]; then
  ACTUAL_CHECKSUM="$(calculate_sha256 "$STAGING_ARCHIVE")"
  if [ -n "$EXPECTED_CHECKSUM" ]; then
    echo "Verifying SHA-256 checksum..."
    # Normalize to lowercase
    EXP_LOWER="$(echo "$EXPECTED_CHECKSUM" | tr '[:upper:]' '[:lower:]')"
    ACT_LOWER="$(echo "$ACTUAL_CHECKSUM" | tr '[:upper:]' '[:lower:]')"
    if [ "$EXP_LOWER" != "$ACT_LOWER" ]; then
      echo "Error: Checksum verification failed!" >&2
      echo "  Expected: $EXP_LOWER" >&2
      echo "  Actual  : $ACT_LOWER" >&2
      exit 1
    fi
    echo "Checksum verified: $ACT_LOWER"
  fi

  # Extract into a dedicated directory so archive contents stay contained
  EXTRACT_DIR="$TMP_DIR/extract"
  mkdir -p "$EXTRACT_DIR"
  if ! tar -xzf "$STAGING_ARCHIVE" -C "$EXTRACT_DIR"; then
    echo "Error: Failed to extract $ARCHIVE_NAME." >&2
    exit 1
  fi
  SOURCE_BINARY="$EXTRACT_DIR/dociler"
else
  SOURCE_BINARY="$TMP_DIR/dociler"
fi

if [ -L "$SOURCE_BINARY" ] || [ ! -f "$SOURCE_BINARY" ]; then
  echo "Error: Failed to find a regular 'dociler' executable in the installed payload." >&2
  exit 1
fi

chmod 0755 "$SOURCE_BINARY"

# Atomically publish into the destination directory without partial binaries
DEST_BINARY="$INSTALL_DIR/dociler"
STAGED_BINARY="$INSTALL_DIR/.dociler.$$.tmp"
cp "$SOURCE_BINARY" "$STAGED_BINARY"
chmod 0755 "$STAGED_BINARY"
mv -f "$STAGED_BINARY" "$DEST_BINARY"
STAGED_BINARY=""

echo ""
echo "Installation complete!"
echo "Installed executable: $DEST_BINARY"
echo ""
echo "Note: Dociler is a standalone, local-first tool."
echo "No Docker, Python, Ollama, model weights, or system services were installed."
echo ""

# Check whether INSTALL_DIR is in user's PATH
PATH_FOUND=0
case ":$PATH:" in
  *":$INSTALL_DIR:"*) PATH_FOUND=1 ;;
  *) PATH_FOUND=0 ;;
esac

if [ "$PATH_FOUND" -eq 0 ]; then
  echo "Notice: '$INSTALL_DIR' is not currently in your PATH."
  echo "To use 'dociler' from any terminal, add the directory to your shell profile:"
  echo ""
  echo "  export PATH=\"$INSTALL_DIR:\$PATH\""
  echo ""
  echo "For example, append it to ~/.bashrc or ~/.zshrc:"
  echo "  echo 'export PATH=\"$INSTALL_DIR:\$PATH\"' >> ~/.bashrc"
else
  echo "Run 'dociler --version' or 'dociler doctor' to verify your installation."
fi
