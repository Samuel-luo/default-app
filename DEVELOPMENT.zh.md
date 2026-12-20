[English](./DEVELOPMENT.md) | 中文

- [本地开发](#本地开发)
- [打包 DMG](#打包-dmg)
- [Pull request](#pull-request)
- [发布 GitHub Release](#发布-github-release)
- [总结](#总结)

```mermaid
flowchart TD
  A[打开 DefaultApp.xcodeproj] --> B[构建并运行 DefaultApp scheme]
  B --> C[打开 pull request]
  C --> D[PR CI alls-green]
  D --> E[Squash 合并到 main]
  E --> F[推送 v*.*.* tag]
  F --> G[Release 工作流上传 ad-hoc DMG]
```

这是原生 macOS 应用。Xcode 工程已提交。没有单独的测试 target。

## 本地开发

需要 macOS 14+ 和 Xcode 15+。

1. 打开 `DefaultApp.xcodeproj`。
2. 选择 `DefaultApp` scheme 和 Mac 运行目标。
3. 构建并运行。

## 打包 DMG

默认本地包使用 ad-hoc 签名：

```bash
./Scripts/build-dmg.sh
```

产物是 `build/DefaultApp.dmg`。不要提交 `build/`。下载后的 ad-hoc 包仍需在系统设置里选择 **仍要打开**。

Developer ID 签名并公证的包：

```bash
DEVELOPMENT_TEAM=YOUR_TEAM_ID \
SIGNING_IDENTITY="Developer ID Application: Your Name (YOUR_TEAM_ID)" \
NOTARY_PROFILE=your-notary-profile-name \
./Scripts/build-dmg.sh --release
```

## Pull request

打开 pull request 后，[`.github/workflows/pr-ci.yml`](.github/workflows/pr-ci.yml) 会在 macOS 上构建 `DefaultApp` scheme，并由 `alls-green` 汇总。必须通过的检查是 `alls-green`。

## 发布 GitHub Release

合并到 `main` 不会自动发包。确认要发布的版本后，推送 tag，例如 `v1.0.0`。

[`.github/workflows/release.yml`](.github/workflows/release.yml) 会打出 ad-hoc DMG，并创建 GitHub Release。每个 Release 上传两个文件：

- `DefaultApp-1.0.0.dmg`：这一版的归档包
- `DefaultApp.dmg`：固定文件名，给最新下载链接用

最新下载地址：

```text
https://github.com/Samuel-luo/default-app/releases/latest/download/DefaultApp.dmg
```

## 总结

用已提交的 Xcode 工程开发。每次改动都开 pull request，等 `alls-green` 通过后再 squash 合并到 `main`。需要对外提供下载时，推送版本 tag，由 Release 工作流上传 ad-hoc DMG。
