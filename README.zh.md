[English](./README.md) | 中文

- [下载](#下载)
- [功能](#功能)
- [技术栈](#技术栈)
- [工程结构](#工程结构)
- [构建与运行](#构建与运行)
- [开发与贡献](#开发与贡献)
- [许可证](#许可证)

DefaultApp 是一个原生 macOS 应用，用来查看和修改各类文件扩展名的默认打开方式。

## 下载

最新 ad-hoc 安装包：

```text
https://github.com/Samuel-luo/default-app/releases/latest/download/DefaultApp.dmg
```

下载后把应用拖到「应用程序」。首次打开时，到 **系统设置 → 隐私与安全性** 选择 **仍要打开**。

## 功能

- 用 Liquid Glass 风格界面管理默认应用
- 通过 `NSWorkspace` 和 Uniform Type Identifiers 查询、修改常见和自定义扩展名的默认打开应用
- 扫描本机已安装应用，读取 `Info.plist` 里的 `UTExportedTypeDeclarations` 和 `UTImportedTypeDeclarations`，提取支持的扩展名
- 手动添加和管理预置列表之外的扩展名
- 列表、按钮和分段选择器在悬停时显示手型光标
- 点击搜索栏外部或空白区域时取消搜索焦点
- 标题栏控件与窗口交通灯整合在一起
- 单窗口运行，关闭主窗口后退出应用

## 技术栈

- SwiftUI
- AppKit：`NSWorkspace`、`UTType`，以及光标和焦点处理
- Swift 5.9+ / Observation
- macOS 14.0 及以上；macOS 15.0 及以上使用原生 `pointerStyle`，更早系统回退到 AppKit

## 工程结构

```
DefaultApp/
├── DefaultApp.swift                  # 应用入口和生命周期
├── DefaultApp.entitlements           # 安全配置（未启用沙盒）
├── Models/
│   ├── FileTypeItem.swift            # 扩展名及其 UTI
│   ├── FileTypeSource.swift          # 常见扩展名 / 自定义扩展名
│   └── CommonExtensions.swift        # 预置常见扩展名
├── Services/
│   ├── DefaultAppService.swift       # 基于 NSWorkspace 读写默认应用
│   ├── FileTypeCatalog.swift         # 扫描并保存扩展名
│   └── InstalledAppExtensionScanner.swift # 从已安装应用提取 UTI
├── Views/
│   ├── ContentView.swift             # 分栏根视图
│   ├── FileTypeListView.swift        # 侧边栏列表
│   ├── AppPickerView.swift           # 选择默认应用
│   ├── AddExtensionSheet.swift       # 添加自定义扩展名
│   ├── LiquidGlassStyle.swift        # 玻璃面板和手型光标
│   ├── SidebarToggle.swift           # 侧边栏开关
│   └── FileTypeListTab.swift         # 常见 / 自定义分页
└── Assets.xcassets/                  # 图标和强调色
```

## 构建与运行

需要 macOS 14.0 或更高版本，以及 Xcode 15.0 或更高版本。

在 Xcode 中运行：

1. Clone 本仓库。
2. 用 Xcode 打开 `DefaultApp.xcodeproj`。
3. 选择 `DefaultApp` scheme 和 Mac 运行目标。
4. 按 `Cmd + R` 构建并运行。

本地 ad-hoc 打包 DMG：

```bash
./Scripts/build-dmg.sh
```

产物是 `build/DefaultApp.dmg`。应用和 DMG 使用 ad-hoc 签名，Apple silicon 可以启动。下载后的副本仍需在系统设置中批准后才能打开。

安装 ad-hoc DMG：

1. 双击 `DefaultApp.dmg`。
2. 把 `DefaultApp.app` 拖到 `/Applications`。
3. 打开 **系统设置** → **隐私与安全性**。
4. 对 DefaultApp 选择 **仍要打开** 并确认。

也可以清除隔离标记：

```bash
xattr -cr /Applications/DefaultApp.app
```

Developer ID 签名并公证的发布包：

```bash
DEVELOPMENT_TEAM=YOUR_TEAM_ID \
SIGNING_IDENTITY="Developer ID Application: Your Name (YOUR_TEAM_ID)" \
NOTARY_PROFILE=your-notary-profile-name \
./Scripts/build-dmg.sh --release
```

## 开发与贡献

本地开发见 [DEVELOPMENT.zh.md](./DEVELOPMENT.zh.md)。贡献方式见 [CONTRIBUTING.zh.md](./CONTRIBUTING.zh.md)。提问和想法走 Discussions。缺陷和功能需求走 Issue。代码改动走 pull request。Issue 可选。

## 许可证

本项目使用 MIT 许可证。详见 [LICENSE](LICENSE)。

DefaultApp 用于管理文件扩展名的默认打开应用。本地开发用 Xcode 运行；需要安装包时用脚本打出 DMG。
