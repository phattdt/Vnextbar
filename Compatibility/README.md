# macOS 13 / Swift 5.9 compatibility

DevSpirit keeps the upstream CodexBar provider runtime while targeting macOS 13. The compatibility
baseline is Swift 5.9, because Swift 5.8 cannot parse the `if` and `switch` expressions used throughout
the current provider code.

The Linux container validates `CodexBarCore` and `CodexBarCLI` without requiring a newer macOS host:

```bash
docker build -f Compatibility/Swift59.Dockerfile -t devspirit-swift59 .
docker run --rm \
  -v "$PWD:/workspace" \
  -w /workspace \
  devspirit-swift59 \
  swift build --product CodexBarCLI
```

The native AppKit/SwiftUI target still requires Xcode 15.2 on macOS 13 for compilation and runtime
validation. Linux validation does not cover Keychain, WebKit, menu-bar, or browser-cookie behavior.
The main app has a macOS 13 deployment target; the optional AppIntent-based widget remains macOS 14.

After Xcode 15.2 is selected, build and launch the app with one command:

```bash
./Scripts/devspirit_run.sh
```
