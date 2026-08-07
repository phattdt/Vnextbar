#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

fail() {
  printf 'ERROR: %s\n' "$*" >&2
  exit 1
}

if [[ "$(uname -s)" != "Darwin" ]]; then
  fail "The DevSpirit menu-bar app must be built and run on macOS."
fi

if [[ -d /Applications/Xcode.app ]] && ! xcodebuild -version >/dev/null 2>&1; then
  export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
fi

if ! xcodebuild -version >/dev/null 2>&1; then
  fail "Xcode 15.2 or newer is required. Command Line Tools alone cannot build the AppKit menu-bar app."
fi

swift_output="$(swift --version 2>&1 || true)"
if [[ ! "$swift_output" =~ (Apple[[:space:]]+)?Swift[[:space:]]+version[[:space:]]+([0-9]+)\.([0-9]+) ]]; then
  fail "Swift 5.9 is required. Install Xcode 15.2, then run: sudo xcode-select -s /Applications/Xcode.app/Contents/Developer"
fi

swift_major="${BASH_REMATCH[2]}"
swift_minor="${BASH_REMATCH[3]}"
if [[ "$swift_major" -lt 5 ]] || { [[ "$swift_major" -eq 5 ]] && [[ "$swift_minor" -lt 9 ]]; }; then
  printf '%s\n' "Detected: $swift_output" >&2
  fail "This CodexBar baseline cannot compile with Swift 5.8. Install/select Xcode 15.2 (Swift 5.9)."
fi

printf '%s\n' "==> Building and launching DevSpirit from the CodexBar native fork"
exec "$ROOT_DIR/Scripts/compile_and_run.sh" "$@"
