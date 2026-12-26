#!/bin/sh
set -eu

REPOSITORY="https://github.com/etieppo/qmlfmt"
VERSION="${QMLFMT_VERSION:-latest}"
VERSION="${VERSION#v}"
BIN_DIR="${QMLFMT_BIN:-$HOME/.local/bin}"
TEMP_DIR=""

say() { printf '%s\n' "$*"; }

die() {
  printf 'qmlfmt install: %s\n' "$*" >&2
  exit 1
}

clean_up() { [ -z "$TEMP_DIR" ] || rm -rf "$TEMP_DIR"; }

require_command() { command -v "$1" >/dev/null 2>&1 || die "$1 is required"; }

detect_platform() {
  case "$(uname -s)" in
    Darwin) system="macos" ;;
    Linux) system="linux" ;;
    *) die "unsupported system: $(uname -s)" ;;
  esac
  case "$(uname -m)" in
    arm64 | aarch64) machine="arm64" ;;
    x86_64 | amd64) machine="x86_64" ;;
    *) die "unsupported machine: $(uname -m)" ;;
  esac
  PLATFORM="$system-$machine"
}

sha256_of() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | cut -d ' ' -f 1
  else
    shasum -a 256 "$1" | cut -d ' ' -f 1
  fi
}

download() { curl -fsSL "$1" -o "$2"; }

fetch_prebuilt() {
  archive="qmlfmt-$PLATFORM.tar.gz"
  if [ "$VERSION" = "latest" ]; then
    release="$REPOSITORY/releases/latest/download"
  else
    release="$REPOSITORY/releases/download/v$VERSION"
  fi
  say "Downloading qmlfmt ($VERSION, $PLATFORM)"
  download "$release/$archive" "$TEMP_DIR/$archive" 2>/dev/null || return 1
  download "$release/SHA256SUMS.txt" "$TEMP_DIR/SHA256SUMS.txt" || die "could not download SHA256SUMS.txt"
  expected=$(awk -v name="$archive" '$2 == name { print $1 }' "$TEMP_DIR/SHA256SUMS.txt")
  [ -n "$expected" ] || die "no checksum published for $archive"
  [ "$expected" = "$(sha256_of "$TEMP_DIR/$archive")" ] || die "checksum mismatch for $archive, nothing was installed"
  tar -xzf "$TEMP_DIR/$archive" -C "$TEMP_DIR" qmlfmt
  "$TEMP_DIR/qmlfmt" --help >/dev/null 2>&1
}

build_from_source() {
  command -v blood >/dev/null 2>&1 || PATH="$HOME/.blood/bin:$PATH"
  command -v blood >/dev/null 2>&1 || die "building from source needs Blood: https://github.com/anomalyco/blood"
  if [ "$VERSION" = "latest" ]; then
    source_url="$REPOSITORY/archive/HEAD.tar.gz"
  else
    source_url="$REPOSITORY/archive/refs/tags/v$VERSION.tar.gz"
  fi
  mkdir "$TEMP_DIR/source"
  download "$source_url" "$TEMP_DIR/source.tar.gz" || die "could not download $source_url"
  tar -xzf "$TEMP_DIR/source.tar.gz" -C "$TEMP_DIR/source" --strip-components 1
  say "Building from source"
  (cd "$TEMP_DIR/source" && blood pkg fetch >/dev/null && blood build qmlfmt.main --release -o "$TEMP_DIR/qmlfmt" >/dev/null) || die "the build failed"
  "$TEMP_DIR/qmlfmt" --help >/dev/null 2>&1 || die "the built qmlfmt does not run on this machine"
}

install_binary() {
  mkdir -p "$BIN_DIR"
  cp "$TEMP_DIR/qmlfmt" "$BIN_DIR/.qmlfmt.new"
  chmod 755 "$BIN_DIR/.qmlfmt.new"
  mv -f "$BIN_DIR/.qmlfmt.new" "$BIN_DIR/qmlfmt"
  say "Installed $BIN_DIR/qmlfmt"
  case ":$PATH:" in
    *":$BIN_DIR:"*) ;;
    *) say "Add this to your shell rc: export PATH=\"$BIN_DIR:\$PATH\"" ;;
  esac
}

main() {
  require_command curl
  require_command tar
  detect_platform
  trap clean_up EXIT
  trap 'exit 1' HUP INT TERM
  TEMP_DIR=$(mktemp -d "${TMPDIR:-/tmp}/qmlfmt.XXXXXX")
  if ! fetch_prebuilt; then
    say "No prebuilt qmlfmt runs on $PLATFORM"
    build_from_source
  fi
  install_binary
}

main
