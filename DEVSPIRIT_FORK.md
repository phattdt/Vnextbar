# DevSpirit — a CodexBar UI fork

This workspace customizes [steipete/CodexBar](https://github.com/steipete/CodexBar) directly. The
upstream source was cloned at commit `5bd5878` and remains covered by the included MIT license.

## Architecture contract

- `CodexBarCore` remains the provider runtime. Its 67 first-party provider descriptors, authentication
  paths, refresh scheduling, quota parsing, account handling, status checks, CLI and persistence are
  reused rather than reimplemented in another backend.
- The native CodexBar menu-bar process remains the application host. DevSpirit is not a Docker or web
  dashboard wrapped around a partial provider bridge.
- DevSpirit customizes the presentation layer: the primary provider cards become a pet Habitat, while
  the original quota details, provider switcher, connection settings and provider actions remain
  reachable.
- Pet state belongs to the provider/account identity that produced the usage data. It must not merge
  progress across unrelated provider accounts.
- Upstream provider code should stay easy to merge. DevSpirit-specific state and SwiftUI views live in
  focused files and are injected at existing menu/view seams.

The Rust/React/Docker prototype in the parent workspace is retained only as historical work. It is not
the production runtime for the native fork.

## DevSpirit work in progress

- Keep the existing **Providers** settings and all connection flows from CodexBar.
- Replace the quota-dashboard-first menu card with a pet-first Habitat card.
- Persist per-provider/account pet species, XP, level and evolution stage locally.
- Map verified provider activity and quota signals to versioned pet progression rules.
- Bundle the user-approved multi-stage pet assets in the native app resources.
- Keep detailed quota, spend, reset, status and account actions available below or behind the Habitat
  presentation instead of deleting CodexBar capabilities.

## Build requirements

The DevSpirit fork targets macOS 13.0 and uses Swift 5.9. Swift 5.8 cannot parse the `if` and
`switch` expressions used throughout the current 67-provider CodexBar runtime. On macOS 13.6.7,
install Xcode 15.2 and select it once:

```bash
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
```

Then the local development loop is one command:

```bash
./Scripts/devspirit_run.sh
```

This packages and opens the native menu-bar app. Docker validates the provider Core/CLI only; it
cannot host the AppKit menu bar, Keychain or browser-session integrations.

The main menu-bar app runs on macOS 13. The optional WidgetKit extension keeps a macOS 14 deployment
target because its AppIntent configuration is unavailable on macOS 13; macOS 13 simply runs the main
app without exposing that widget.
