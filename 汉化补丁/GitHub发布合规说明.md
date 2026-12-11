# Search 汉化版 · GitHub 发布合规说明

> 结论先行：**可以发，MIT 许可证允许汉化后分发，甚至允许商用**。
> 真正要注意的不是"版权纠纷"，而是 ① 履行 MIT 的唯一硬性义务、② 别暗示官方背书、
> ③ 关掉指向原作者服务器的更新源。本文基于本仓库实际文件逐条核对，不凭感觉。

---

## 一、法律事实（已核对仓库实际文件）

| 项目 | 实际情况 |
|---|---|
| 主许可证 | MIT License，`Copyright (c) 2026 Office Commun` |
| 仓库内许可证文件 | 仅 `LICENSE` 一个 |
| MIT 授予的权利 | use / copy / **modify** / merge / **publish** / **distribute** / sublicense / **sell** |
| MIT 的唯一条件 | 所有副本或实质部分**保留版权声明与许可声明** |
| 第三方组件 | 见 `THIRD_PARTY_NOTICES.md`（393 行）：GitHub Octicons(MIT)、Google Lighthouse(Apache 2.0)、Speedline(MIT)、Chromium DevTools(BSD 3-Clause)、色觉矩阵 |
| 主程序实际用到 | Octicons 的 4 个 SVG（MIT）；Lighthouse/Chromium 等在"按需下载、汉化版不带"的可选 DevTools 包里 |

**判断**：汉化 = modify，发 GitHub = distribute，二者 MIT 都明确允许。这是开源里最宽松的许可证之一，
没有 copyleft 传染性，不要求你开源自己的改动（但你本来就公开，无妨），也不限制商用。

---

## 二、必须履行的义务（硬性，做不到才算侵权）

1. **保留 `LICENSE` 原文**——不能删改版权人 `Office Commun` 和 MIT 全文。
   - ✅ 源码仓库根目录已有；
   - ✅ 本次独立 App 已复制到 `Contents/Resources/LICENSE`。
2. **保留 `THIRD_PARTY_NOTICES.md`**——里面是各组件的原始许可声明，一并带上。
   - ✅ 本次独立 App 已复制到 `Contents/Resources/THIRD_PARTY_NOTICES.md`。
3. **你自己新增的改动可注明来源**：在 README 写清"基于 driceroland/Search，做了简体中文汉化"，
   列出你改了什么（翻译 + 工具链兼容修复），这既是礼貌也是规避"冒充原作"的最佳实践。

做到以上三条，MIT 层面就没有纠纷空间。

---

## 三、真正的风险点（按严重程度排序）

### 🔴 高：自动更新会把汉化覆盖掉 / 隐私疑问

源码里硬编码了两处指向原作者服务器的地址：

| 位置 | 地址 | 影响 |
|---|---|---|
| `Sources/Search/Updater.swift:47/49` | `https://officecommun.com/search/appcast.json` | 后台 Timer **每 60 分钟自动连官方源**检查更新（非手动触发）；一旦拉取官方包替换，汉化丢失 |
| `Sources/Search/AISignIn.swift:21` | `https://officecommun.com/search/ai/callback` | AI 登录回跳到官方域名，用户可能误以为是官方服务 |

**建议**：发布前把更新源指向你自己的 fork（或禁掉自动更新），并在 README 声明"本汉化版不与官方服务器通信"。
这一步不是法律义务，但既保护你的汉化成果，也避免用户隐私误会。需要的话我可以直接改掉重新打包。

### 🟠 中：商标与"官方背书"暗示

- 项目名 `Search` 是通用词，但 `Office Commun` 是原作者署名，**不能删**（MIT 要求）。
- 本次独立版已把 `CFBundleDisplayName` 改为"Search 汉化版"，版权声明改为
  "原版权 © Office Commun · Search；简体中文翻译为社区非官方汉化，与原作者无关"——方向正确。
- **GitHub 仓库 README 顶部务必写明**："非官方社区汉化版 / Unofficial Chinese localization fork，
  与原作者 Office Commun 无关联、未经其背书"。别用官方截图或 logo 暗示合作关系。
- 不要声称是自己原创的浏览器——那是把 MIT 的"保留署名"义务踩了。

### 🟡 低：分发形式的技术提示（非法律）

- **不能上架 App Store**：MIT 允许，但 ad-hoc 签名的包过不了 Apple 审核，且 `Search` 名称可能撞车。
  GitHub Release 直接发 zip 完全没问题。
- **ad-hoc 签名的 Gatekeeper 提示**：别人下载后首次打开会报"来自身份不明的开发者"。
  README 写一句解决法即可：`右键 → 打开`，或终端执行 `xattr -cr Search汉化版.app`。
  要彻底免提示需开发者账号签名（$99/年），非必需。
- **别把 `.build/` 缓存、原始源码里的测试脚本一起打包**——本次 zip 已做干净，只含 App bundle。

---

## 四、GitHub 发布操作清单（照做即可）

1. 仓库描述写清：`Unofficial Chinese localization of driceroland/Search` + 上游链接。
2. README 顶部放"非官方、与原作者无关"声明，附 MIT 与汉化改动说明。
3. 仓库保留上游 `LICENSE` 和 `THIRD_PARTY_NOTICES.md`。
4. Release 上传 `Search汉化版_v1.0.zip`，附校验值（SHA256）和"右键打开"提示。
5. （可选但推荐）按第三节🔴条处理更新源后再发。
6. 在 `汉化补丁/` 目录保留 `套用补丁.py` + `翻译词典.py`，方便上游更新时重新套用汉化——
   这也是给社区贡献的最佳姿态，降低"只是拿现成汉化"的观感。

---

## 五、本次独立版已做的合规处理（验收记录）

| 处理项 | 状态 |
|---|---|
| 独立 bundle id `com.officecommun.search.zh`（可与原版共存） | ✅ |
| 显示名改"Search 汉化版"、版权声明标注非官方 | ✅ |
| `LICENSE` + `THIRD_PARTY_NOTICES.md` 随包 | ✅ |
| ad-hoc 重签，`codesign --verify --deep --strict` 通过 | ✅ |
| zip 无 `._` AppleDouble 隐藏文件，中文名解压正常 | ✅ |
| 启动验证无崩溃、原版未受影响 | ✅ |
| 更新源尚未处理（见🔴条，需你决定） | ⚠️ 待定 |

---

*说明：以上为基于 MIT 许可证条款与仓库实际文件的技术性合规梳理，不构成正式法律意见。
若你要做商业分发或有更高合规要求，建议咨询专业律师或使用版权合规评估服务交叉复核。*
