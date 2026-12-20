English | [中文](./DEVELOPMENT.zh.md)

- [Local development](#local-development)
- [Package a DMG](#package-a-dmg)
- [Pull request](#pull-request)
- [Publish a GitHub Release](#publish-a-github-release)
- [Summary](#summary)

```mermaid
flowchart TD
  A[Open DefaultApp.xcodeproj] --> B[Build and run the DefaultApp scheme]
  B --> C[Open a pull request]
  C --> D[PR CI alls-green]
  D --> E[Squash merge to main]
  E --> F[Push a v*.*.* tag]
  F --> G[Release workflow uploads the ad-hoc DMG]
```

This is a native macOS app. The Xcode project is committed. There is no separate test target.

## Local development

Need macOS 14+ and Xcode 15+.

1. Open `DefaultApp.xcodeproj`.
2. Select the `DefaultApp` scheme and a Mac destination.
3. Build and run.

## Package a DMG

Default local package, ad-hoc signed:

```bash
./Scripts/build-dmg.sh
```

The output is `build/DefaultApp.dmg`. Do not commit `build/`. A downloaded ad-hoc build still needs **Open Anyway** in System Settings.

Developer ID signed and notarized package:

```bash
DEVELOPMENT_TEAM=YOUR_TEAM_ID \
SIGNING_IDENTITY="Developer ID Application: Your Name (YOUR_TEAM_ID)" \
NOTARY_PROFILE=your-notary-profile-name \
./Scripts/build-dmg.sh --release
```

## Pull request

After you open a pull request, [`.github/workflows/pr-ci.yml`](.github/workflows/pr-ci.yml) builds the `DefaultApp` scheme on macOS. `alls-green` aggregates the results. The required check is `alls-green`.

## Publish a GitHub Release

Merging to `main` does not publish a package. After the version to ship is ready, push a tag such as `v1.0.0`.

[`.github/workflows/release.yml`](.github/workflows/release.yml) builds an ad-hoc DMG and creates a GitHub Release. Each release uploads two files:

- `DefaultApp-1.0.0.dmg`: the archive for that version
- `DefaultApp.dmg`: the fixed filename used by the latest download link

Latest download URL:

```text
https://github.com/Samuel-luo/default-app/releases/latest/download/DefaultApp.dmg
```

## Summary

Develop in Xcode with the committed project. Open a pull request for every change, wait for `alls-green`, then squash merge to `main`. Push a version tag when you want a GitHub Release with the ad-hoc DMG.
