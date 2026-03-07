# SyntaxHighlightQuickLook

A macOS QuickLook Preview Extension that renders source code with syntax highlighting. Press spacebar on any source file in Finder to see it with highlight.js styling, line numbers, and automatic light/dark theme switching that follows your macOS appearance.

## Install

### Homebrew

```
brew install jakebromberg/tap/syntax-highlight-quick-look
```

### GitHub Release

Download the latest `.zip` from [Releases](https://github.com/jakebromberg/SyntaxHighlightQuickLook/releases), unzip, and move `SyntaxHighlightQuickLook.app` to `/Applications`.

### After installing

Launch the app once to register the QuickLook extension. Then select any source file in Finder and press spacebar.

## Build from Source

### Prerequisites

- macOS 12.0+
- Xcode 14+
- [xcodegen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`)
- An Apple Developer account (free or paid)

### Setup

1. Copy `.env.example` to `.env` and fill in your Apple Development Team ID:

   ```
   cp .env.example .env
   ```

   Find your Team ID at https://developer.apple.com/account (Membership details).

2. Download the highlight.js resources:

   ```
   scripts/download-highlightjs.sh
   ```

3. Build:

   ```
   make build
   ```

4. Install: copy the built app to `/Applications` and launch it once to register the extension.

5. Test with Finder (select a source file and press spacebar) or from the terminal:

   ```
   qlmanage -p /path/to/file.swift
   ```

### Make targets

| Target | Description |
|--------|-------------|
| `make build` | Build debug configuration |
| `make test` | Run unit tests |
| `make package` | Build release, sign, and create distributable zip |
| `make release` | Create a GitHub release with the zip |
| `make notarize` | Notarize with Apple (requires `NOTARIZE_PROFILE`) |
| `make clean` | Remove build artifacts |

## Supported Languages

The extension uses the highlight.js common bundle, which includes automatic detection for 35+ languages:

bash, c, cpp, csharp, css, diff, go, graphql, ini, java, javascript, json, kotlin, less, lua, makefile, markdown, objectivec, perl, php, php-template, plaintext, python, python-repl, r, ruby, rust, scss, shell, sql, swift, typescript, vbnet, wasm, xml, yaml
