# Search-ZH — Search 浏览器的简体中文汉化版

这是 [driceroland/Search](https://github.com/driceroland/Search) 的**非官方简体中文汉化 fork**，与原作者 Office Commun 无关联、未经其背书。

## 本 fork 做了什么

基于上游 v1.0.28 源码：

1. **简体中文汉化**：源码中现存中文界面文案 **3770 条**，覆盖 **132 个 Swift 文件**（设置、菜单、书签、下载、扩展、AI 面板、快捷键命令名、欢迎页、「新功能」页历史说明等）。统计口径为源码字符串字面量中含中文的条目数。翻译对照见 `翻译对照表.md`。
2. **禁用自动更新**：`Updater.swift` 不再启动后台每小时检查，更新源指向回环地址——汉化版不主动连原作者服务器，也不会被官方新版覆盖。
3. **关闭 AI 在线登录**：`AISignIn.swift` 的 OpenRouter 登录已禁用（其回跳地址指向原作者域名）；需要 AI 功能时请在设置里手动粘贴自己的 API Key。
4. **工具链兼容修复**：为在本机 CommandLineTools（Swift 6.2，无完整 Xcode）下编译，手工展开了 `@Entry` 宏并修了若干类型推断问题；改动不改变运行行为。

## 与原版的区别

| 项目 | 上游 Search | Search-ZH |
|---|---|---|
| 界面语言 | 英文 | 简体中文 |
| 自动更新 | 每小时检查官方源 | 已禁用 |
| AI 在线登录 | OpenRouter OAuth | 已关闭，可手动填 Key |
| bundle id | `com.officecommun.search` | `com.searchzh.app` |
| App 名 | Search | Search-ZH |
| App 图标 | 白底黑胶囊 + 字母 S | 蓝底白胶囊 + **左端的反 S**（S 自身镜像、留在胶囊左侧）（`Search-ZH-icon.png` / 生成脚本 `汉化补丁/make_s_capsule.py`）|

## 目录说明

- `Sources/`、`Package.swift`、`build.sh` 等：上游源码，其中 132 个 Swift 文件做了汉化/修改。
- `LICENSE`：上游 MIT 许可证（Copyright 2026 Office Commun），原文保留。
- `THIRD_PARTY_NOTICES.md`：上游第三方组件声明，原文保留。
- `翻译对照表.md`：全部中英对照。
- `汉化补丁/`：一键汉化脚本、词典与签名脚本，上游更新后可重新套用：
  - `套用补丁.py` + `翻译词典.py`：在全新上游源码上一键复现全部汉化、禁更新、关 AI 登录。
  - `SignAndNotarize.sh`：有 Apple Developer 账号时，把 ad-hoc 签名换成 Developer ID 签名并完成 Apple 公证，让别人下载后双击即可打开。用法见脚本头部注释。
  - `编译环境修复说明.md`：本机工具链兼容改动清单。
- `GitHub发布合规说明.md`、`开源协议审计单.md`：合规梳理（不构成法律意见）。

## 下载与安装

| 文件 | 架构 | 适用机型 |
|---|---|---|
| `Search-ZH_v1.0-universal.dmg` / `.zip` | 通用二进制（x86_64 + arm64） | Intel Mac 与 Apple 芯片（M1/M2/M3/M4）通吃 |
| `Search-ZH_v1.0.dmg` / `.zip` | 仅 x86_64 | 仅 Intel Mac |

两个包内容相同（同一份汉化代码），只是 `-universal` 版把两种架构的二进制合并成了一体，体积更大。均为 ad-hoc 签名，首次打开需右键 → 打开。

## 构建

上游构建方式不变（需完整 Xcode 16+）：

```bash
./build.sh release dmg
```

在本机只有 CommandLineTools 的环境里，需加 `--disable-sandbox` 并改用 debug 配置，详见 `汉化补丁/编译环境修复说明.md`。

### 开发者签名（可选，免"右键打开"）

Release 里的 `Search-ZH_v1.0.zip` 是 ad-hoc 签名，首次打开需右键 → 打开。要用自己的开发者账号重签并公证（双击即可打开）：

```bash
bash 汉化补丁/SignAndNotarize.sh
```

前置条件（脚本会逐步校验）：加入 Apple Developer Program → 安装 Developer ID Application 证书 → 生成 App 专用密码 → `xcrun notarytool store-credentials searchzh ...`。详见脚本头部注释。注意**不要**直接跑上游 `./build.sh release ship`，它会把 bundle id 改回 `com.officecommun.search`。

## 许可证

上游代码为 MIT，见 `LICENSE`。本 fork 的汉化与改动同样按 MIT 提供。
"Search" 名称与原图标归 Office Commun 所有（见上游 README）；本 fork 已改用 Search-ZH 名称与独立 bundle id。图标（`Search-ZH-icon.png`，生成脚本 `汉化补丁/make_s_capsule.py`）基于上游 MIT 许可的 S 胶囊 mark（`Icon/icon.swift` / Drice 的 Subtract.svg）改编：将原白底黑 mark 改为饱和蓝底 + 白色胶囊，并把内嵌的 S 子路径自身做**水平镜像**（正 S → 反 S `Ƨ`），但仍保留在白色胶囊**左端**（胶囊本身不动），以区别于原版。该改编属 MIT 许可范围（保留原版权与许可声明，见 `LICENSE`、`THIRD_PARTY_NOTICES.md`），未采用 Firefox 火狐的橙红渐变、地球环绕等元素。已打包进 App 的 `AppIcon.icns`。

> 本说明为技术性说明，不构成法律意见。
