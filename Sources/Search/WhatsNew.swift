import SwiftUI

// What's new, once, after an update.
//
// The first time a newer version opens, a small calm card says how many
// new features and changes and how many fixes it brought, with one button
// to Settings › What's New and a Close (27 Nov 2026: a list of switches
// to decide on was stressful, a reply on X). Every new setting keeps its
// default, so nobody has to decide anything. Closed, it doesn't come back
// for that version. Not after a fresh install: the welcome is for that.
// Every version's notes are in Settings › About › What's New…
//
// Settings › What's New, at the top of its sections, lists the settings
// the last update added or changed, each its live row, and a short line
// for each notable change with no setting; a dot on it until it's opened.
//
// A release edits `releases` (its counts from CHANGELOG, its SettingsIndex
// ids and lines; WhatsNewTests checks them) and `notes` (what it brought).
// `toggles` is the older record of every switch that came off by default,
// version by version; the card no longer shows it.

enum WhatsNew {
    /// A switch the card offers: the same setting as in Settings.
    struct Toggle {
        let title: String
        let detail: String
        /// The version it came in.
        let since: String
        let get: @MainActor (Preferences) -> Bool
        let set: @MainActor (Preferences, Bool) -> Void
        /// Whether it can do anything now: a switch that needs another one
        /// on stays off the card until it is.
        var shown: @MainActor (Preferences) -> Bool = { _ in true }
        /// First on every card while it is off, whatever its version.
        var lead = false
        /// Its row in Settings (SettingsIndex), for What's New's Worth a look.
        var settingsID: String? = nil
    }

    /// A version that has a card.
    struct Release {
        let version: String
        /// Its CHANGELOG section's lines under Added and Changed, and under
        /// Fixed: the card's one sentence (WhatsNewTests holds them to the
        /// CHANGELOG). Nil until the version has its section.
        var changes: Int? = nil
        var fixes: Int? = nil
        /// Settings › What's New: the SettingsIndex rows it added or
        /// changed, each drawn as its live row, in this order.
        var settings: [String] = []
        /// And a short line for each notable change with no setting.
        var lines: [String] = []
        /// What the card and Settings › What's New open with: four to six
        /// things the person will notice, each a symbol, a short title and
        /// one plain sentence (WhatsNewTests holds the count and the symbols).
        var highlights: [Highlight] = []
    }

    /// One thing a release changed, in the user's words.
    struct Highlight: Equatable {
        let symbol: String
        let title: String
        let text: String
    }

    /// Every switch worth meeting, the leading ones first, then oldest
    /// last. The card shows the leading ones still off, this version's, and
    /// the older ones still off. Only switches that are off unless turned
    /// on: the ones on for everyone who never touched them since 25 Nov 2026
    /// (HTTPS first, video keys, smooth wheel, the loading line, unread
    /// counts, swipe back closes, Home tiles, site styles, commands, Capture,
    /// pin folders) left the card then, so turning one off isn't asked about
    /// again.
    static let toggles: [Toggle] = [
        // Leading, in this order (see the top of this file).
        Toggle(title: "使用 iCloud 同步", detail: "你的标签页、固定项和空间会同步到你的 iPhone 和其他 Mac，全程端到端加密。",
               since: "1.0.16", get: { _ in ICloudSync.shared.on },
               set: { _, on in on ? ICloudSync.shared.turnOnOrWait() : ICloudSync.shared.turnOff() },
               lead: true, settingsID: "icloud"),
        Toggle(title: "接力到你的 iPhone", detail: "正在看的页面会出现在你 iPhone 和 iPad 的 App 切换器里。",
               since: "1.0.16", get: { $0.handoff }, set: { $0.handoff = $1 }, lead: true, settingsID: "handoff"),
    ] + (AI.shipped ? [
        Toggle(title: "页面上的 AI", detail: "总结一个页面，或者就它提问。在哪里运行，请到「设置 › AI」里选。",
               since: "1.0.5", get: { $0.ai }, set: { $0.ai = $1 }),
    ] : []) + [
        Toggle(title: "⌘T 也会在当前之后打开", detail: "新建标签页位置设为「当前之后」时，⌘T 开的新标签页就紧跟在当前标签页右边。",
               since: "1.0.27", get: { $0.newTabAfterCurrent }, set: { $0.newTabAfterCurrent = $1 },
               shown: { $0.newTabPlace == .next }, settingsID: "tabs.newAfterCurrent"),

        Toggle(title: "全屏时标签页旁的窗口按钮", detail: "关闭并退出全屏，指针不用再跑到屏幕顶端。",
               since: "1.0.25", get: { $0.lightsInFullScreen }, set: { $0.lightsInFullScreen = $1 }, settingsID: "window.lightsFullScreen"),

        Toggle(title: "将隐藏的列悬浮为卡片", detail: "贴边时，侧栏会以圆角卡片的形式浮在页面之上。",
               since: "1.0.25", get: { $0.floatingColumn }, set: { $0.floatingColumn = $1 },
               shown: { $0.sidebar && !$0.cards }, settingsID: "sidebar.floating"),

        Toggle(title: "固定行离开页面时显示斜线", detail: "先按图标，再打 /，然后是当前页面，和 Arc 一样。",
               since: "1.0.25", get: { $0.pinSlash }, set: { $0.pinSlash = $1 },
               shown: { $0.sidebar && $0.listsPins }, settingsID: "pins.slash"),

        Toggle(title: "悬停时预览所有标签页", detail: "侧栏里的任何标签页，也能显示卡片式固定项。",
               since: "1.0.25", get: { $0.tabPreviews }, set: { $0.tabPreviews = $1 },
               shown: { $0.sidebar }, settingsID: "tabs.preview"),

        Toggle(title: "清除时保留当前标签页", detail: "第一次点击会保住当前标签页，以及你已经挑中的那些标签页。",
               since: "1.0.25", get: { $0.clearKeepsFront }, set: { $0.clearKeepsFront = $1 }, settingsID: "tabs.clearKeepsFront"),

        Toggle(title: "⌘T 始终打开新标签页", detail: "就算已经开着一个空白的新标签页也一样，和 Safari 一样。",
               since: "1.0.25", get: { $0.newTabEveryTime }, set: { $0.newTabEveryTime = $1 }),

        Toggle(title: "Esc 停止正在加载的页面", detail: "等没有别的东西可让 Escape 收走时，再按就收走这一层，和 Safari 一样。",
               since: "1.0.25", get: { $0.escapeStopsLoading }, set: { $0.escapeStopsLoading = $1 }),

        Toggle(title: "Tab 键高亮页面上的每一项", detail: "Tab 键也会走到每个链接，不只是输入框和按钮，和 Safari 一样。",
               since: "1.0.25", get: { $0.tabHighlightsLinks }, set: { $0.tabHighlightsLinks = $1 }),

        Toggle(title: "保存在 Search 中的卡片和地址", detail: "通过 Touch ID 后，自动填进结算页的输入框。安全码从不保存。",
               since: "1.0.25", get: { $0.fillsCards }, set: { prefs, on in if !on || CardKeeper.usable { prefs.fillsCards = on } },
               settingsID: "cards.fill"),

        Toggle(title: "媒体键作用于已暂停的标签页", detail: "播放键和 AirPods 会留在你暂停的那个标签页上，Search 在后台待着。",
               since: "1.0.25", get: { $0.keepsMediaKeys }, set: { $0.keepsMediaKeys = $1 }, settingsID: "media.keepKeys"),

        Toggle(title: "让可自行保存的页面休眠", detail: "Google Docs、Sheets 和 Slides 也像其他标签页一样休眠，即使里面已经输入了内容。",
               since: "1.0.25", get: { $0.sleepsSelfSaving }, set: { $0.sleepsSelfSaving = $1 }),

        Toggle(title: "图标中央的关闭按钮", detail: "只显示图标时，指针一移上去，当前标签页上就出现一个大 ×。",
               since: "1.0.25", get: { $0.iconCrossInMiddle }, set: { $0.iconCrossInMiddle = $1 },
               shown: { $0.sidebar && $0.sideIcons }, settingsID: "sidebar.icons.crossMiddle"),

        Toggle(title: "从任何应用中使用地址栏，Search 也支持", detail: "用你的快捷键，Search 在前台时也能唤出同一个浮动输入框。",
               since: "1.0.25", get: { $0.launcherInSearch }, set: { $0.launcherInSearch = $1 },
               shown: { $0.launcher && $0.launcherKey != nil }, settingsID: "launcher.inSearch"),

        Toggle(title: "页面上方的地址栏", detail: "标签页排到侧边时，地址栏单独占一行，横在页面顶端，和 Chrome 一样。",
               since: "1.0.23", get: { $0.addressPlace == .page }, set: { $0.addressPlace = $1 ? .page : .side },
               shown: { $0.addressLine && $0.sidebar }),

        Toggle(title: "快速查看折叠的文件夹", detail: "指针停在折叠的固定文件夹上会列出里面的页面；点一下就打开。",
               since: "1.0.23", get: { $0.pinFolderPeek }, set: { $0.pinFolderPeek = $1 },
               shown: { $0.sidebar && $0.listsPins && $0.pinFolders }),

        Toggle(title: "固定行上的叉号可删除固定项", detail: "点一下叉号就删掉固定项和它的页面；⇧⌘T 能把页面找回来。",
               since: "1.0.23", get: { $0.pinCrossDeletes }, set: { $0.pinCrossDeletes = $1 },
               shown: { $0.sidebar && $0.listsPins }),

        Toggle(title: "双击标签页旁的区域可拖动窗口", detail: "按 macOS 的设置缩放、最小化或什么都不做，而不是新开一个标签页。",
               since: "1.0.23", get: { $0.tabRowDoubleClickLikeTitleBar }, set: { $0.tabRowDoubleClickLikeTitleBar = $1 }),

        Toggle(title: "页面顶部的加载进度条", detail: "一条细线显示页面的加载进度。",
               since: "1.0.23", get: { $0.showsLoadingLine }, set: { $0.showsLoadingLine = $1 }),

        Toggle(title: "新标签页上的网站磁贴", detail: "地址栏下面排着你的常用网站小方块；在那里就能添加、编辑和挪动。",
               since: "1.0.22", get: { $0.homeTiles }, set: { $0.homeTiles = $1 }),

        Toggle(title: "截图保存在“下载”中", detail: "你截的图会出现在下载列表顶部，可以直接拖到页面上。",
               since: "1.0.22", get: { $0.screenshotsInDownloads }, set: { $0.screenshotsInDownloads = $1 }),

        Toggle(title: "仅复制截图", detail: "「截图…」把图放进剪贴板，不在下载文件夹里留 PNG。",
               since: "1.0.22", get: { $0.copiesCapturesOnly }, set: { $0.copiesCapturesOnly = $1 }),

        Toggle(title: "使用“隐藏元素”移动和调整大小", detail: "拖动描边部分可以移动，拖右边或下边可以改大小，按网站记住。",
               since: "1.0.22", get: { $0.hidingShapes }, set: { $0.hidingShapes = $1 }),

        Toggle(title: "分屏中页面上的控制项", detail: "指针下的页面上有一个小胶囊：左右移动、移出来，或者关掉。",
               since: "1.0.22", get: { $0.splitControls }, set: { $0.splitControls = $1 }),

        Toggle(title: "下载动画", detail: "新的下载会滑进下载按钮，下完显示一个对勾。",
               since: "1.0.22", get: { $0.animatesDownloads }, set: { $0.animatesDownloads = $1 }),

        Toggle(title: "双击重命名", detail: "点当前标签页就能给它改名，效果和菜单里的「重命名」一样，而不是去改它的网址。",
               since: "1.0.22", get: { $0.tabClickRenames }, set: { $0.tabClickRenames = $1 },
               shown: { !$0.iconColumn }),

        Toggle(title: "退格键返回", detail: "不在输入框里打字时，⌫ 后退一页，⇧⌫ 前进一页。",
               since: "1.0.21", get: { $0.backspaceGoesBack }, set: { $0.backspaceGoesBack = $1 }),

        Toggle(title: "回车选择第一条建议", detail: "打字过程中按 Return，会跳到输入框列表的顶项，和 Arc 的命令栏一样；按 ↑ 就松开它。",
               since: "1.0.21", get: { $0.returnTakesTop }, set: { $0.returnTakesTop = $1 }),

        Toggle(title: "固定项中的链接在新标签页中打开", detail: "在固定标签页里点开的链接会单独开一个标签页，固定项仍留在它自己的页面上。",
               since: "1.0.20", get: { $0.pinLinksOpenTabs }, set: { $0.pinLinksOpenTabs = $1 }),

        Toggle(title: "最后一个标签页关闭时保留窗口", detail: "在最后一个空白标签页上按 ⌘W 会把它留着，和 Arc 一样；⇧⌘W 仍然关窗口。",
               since: "1.0.20", get: { $0.keepWindowAfterLast }, set: { $0.keepWindowAfterLast = $1 }),

        Toggle(title: "点击当前标签页可保留其名称", detail: "地址栏常驻显示时，就在那里或按 ⌘L 改地址。",
               since: "1.0.20", get: { $0.tabClickKeepsName }, set: { $0.tabClickKeepsName = $1 },
               shown: { $0.addressLine && !$0.iconColumn && !$0.tabClickRenames }),

        Toggle(title: "滚动条淡出", detail: "页面滚起来时顶端浮出细条，停下来就淡出，用鼠标也一样。",
               since: "1.0.20", get: { $0.scrollbarsFade }, set: { $0.scrollbarsFade = $1 }),

        Toggle(title: "仅在新标签页显示书签栏", detail: "书签栏只在新标签页上方出现，页面一打开就收起，和 Chrome、Edge 一样。",
               since: "1.0.20", get: { $0.bookmarksNewTabOnly }, set: { $0.bookmarksNewTabOnly = $1 },
               shown: { $0.bookmarksBar && !$0.sideBookmarks }),

        Toggle(title: "边栏中的书签栏", detail: "书签栏在侧栏顶部，每个空间都有，文件夹在行内展开。",
               since: "1.0.19", get: { $0.bookmarksInSidebar }, set: { $0.bookmarksInSidebar = $1 }),
        Toggle(title: "窗口中央的输入框", detail: "⌘T 和 ⌘L 的输入框居中偏上，和 Arc 一样。",
               since: "1.0.19", get: { $0.fieldOnWindow }, set: { $0.fieldOnWindow = $1 }),
        Toggle(title: "填充密码前使用 Touch ID", detail: "保存的密码填进页面之前，先过 Touch ID 或你的 Mac 密码。",
               since: "1.0.19", get: { $0.asksBeforeFilling }, set: { $0.asksBeforeFilling = $1 }),
        Toggle(title: "书签栏仅显示图标", detail: "每个书签显示网站图标，悬停时显示名字。文件夹保留自己的名字。",
               since: "1.0.19", get: { $0.bookmarksIconsOnly }, set: { $0.bookmarksIconsOnly = $1 },
               shown: { $0.bookmarksBar }),

        Toggle(title: "边栏按钮", detail: "就在窗口按钮旁边，效果和 ⌘S 一样把侧栏藏起来。",
               since: "1.0.18", get: { $0.foldButton }, set: { $0.foldButton = $1 }),
        Toggle(title: "⌘T 查找已打开的标签页", detail: "在 ⌘T 的输入框里打字时，匹配的已开标签页或固定项排在最前面。",
               since: "1.0.17", get: { $0.arcTabPopup }, set: { $0.arcTabPopup = $1 },
               shown: { $0.floatingNewTab }),
        Toggle(title: "每个空间一个按钮", detail: "每个空间都排在书签旁边，点一下就切过去。",
               since: "1.0.17", get: { $0.spaceButtons }, set: { $0.spaceButtons = $1 },
               shown: { $0.usesSpaces }),

        Toggle(title: "始终显示地址栏", detail: "页面的完整地址一直看得见，随时能改。",
               since: "1.0.16", get: { $0.addressLine }, set: { $0.addressLine = $1 }),
        Toggle(title: "玻璃质感窗口", detail: "侧栏和窗口边缘像磨砂玻璃，透出你的桌面。",
               since: "1.0.16", get: { $0.glass }, set: { $0.glass = $1 }),
        Toggle(title: "顶部按钮", detail: "侧栏底部的按钮就在后退、前进和刷新旁边。",
               since: "1.0.16", get: { $0.doorsUp }, set: { $0.doorsUp = $1 }),
        Toggle(title: "询问链接在哪个空间打开", detail: "用来打开其他 App 里的链接。",
               since: "1.0.16", get: { $0.asksSpaceForLinks }, set: { $0.asksSpaceForLinks = $1 }),
        Toggle(title: "使休眠标签页变暗", detail: "休眠的标签页会变淡，直到你回到它。",
               since: "1.0.16", get: { $0.dimsSleepingTabs }, set: { $0.dimsSleepingTabs = $1 }),
        Toggle(title: "高对比度标签页文字", detail: "标签页标题用纯黑或纯白。",
               since: "1.0.16", get: { $0.highContrastText }, set: { $0.highContrastText = $1 }),

        Toggle(title: "⌘1–⌘9 切换空间", detail: "和 Arc 一样：标签页挪到 ⌃1–⌃9。",
               since: "1.0.15", get: { $0.spacesOnCommand }, set: { $0.spacesOnCommand = $1 },
               shown: { $0.usesSpaces }),
        Toggle(title: "所有窗口使用相同标签页", detail: "每个窗口列出的都是同一批已开标签页，和 Arc 的侧栏一样。",
               since: "1.0.15", get: { $0.mirrorsTabs }, set: { $0.mirrorsTabs = $1 }),
        Toggle(title: "⌥-点击链接可在分屏中打开", detail: "就排在正在读的页面旁边。",
               since: "1.0.15", get: { $0.optionClickSplits }, set: { $0.optionClickSplits = $1 }),
        Toggle(title: "滑入和滑出列", detail: "⌘S 和收起侧栏时有一段缓动滑出。",
               since: "1.0.15", get: { $0.slidesColumn }, set: { $0.slidesColumn = $1 }),

        Toggle(title: "全屏时保留卡片", detail: "窗口铺满屏幕时，页面仍保留自己的边距和圆角。",
               since: "1.0.14", get: { $0.cardsInFullScreen }, set: { $0.cardsInFullScreen = $1 },
               shown: { $0.sidebar && $0.cards }),
        Toggle(title: "⌘-点击固定项可打开新标签页", detail: "和 Arc 一样，也能把跑偏的页面收回松散标签页里。",
               since: "1.0.14", get: { $0.pinCommandOpensTab }, set: { $0.pinCommandOpensTab = $1 }),

        Toggle(title: "将链接发送到空间", detail: "指向你选的网站的链接会在它自己的空间里打开，带上那个空间的登录状态，和 Arc 一样。",
               since: "1.0.11", get: { $0.sendsLinksToSpaces }, set: { $0.sendsLinksToSpaces = $1 },
               shown: { $0.usesSpaces }),

        Toggle(title: "一个窗口中的多个配置文件", detail: "另一个身份资料的空间会在同一个窗口里打开，带上那个身份的登录状态，和 Arc 一样。",
               since: "1.0.9", get: { $0.profilesInOneWindow }, set: { $0.profilesInOneWindow = $1 }),

        Toggle(title: "关闭后返回", detail: "关掉当前标签页后，回到它之前那个，就像按 ⌃Tab 一样。",
               since: "1.0.8", get: { $0.closeGoesBack }, set: { $0.closeGoesBack = $1 }),

        Toggle(title: "你的 Apple 密码", detail: "登录框下面会列出 Apple「密码」App 里的账号，用你 Mac 上的验证码。",
               since: "1.0.7", get: { $0.applePasswords }, set: { $0.applePasswords = $1 }),
        Toggle(title: "退出前询问", detail: "按 ⌘Q 会先问一句，手滑不会关掉所有窗口。",
               since: "1.0.7", get: { $0.confirmsQuit }, set: { $0.confirmsQuit = $1 }),
        Toggle(title: "按住 ⌘ 时显示标签页编号", detail: "看看 ⌘1–⌘9 会跳到哪个标签页。",
               since: "1.0.7", get: { $0.showsTabShortcuts }, set: { $0.showsTabShortcuts = $1 }),
        Toggle(title: "仅图标的一列", detail: "标签页以图标形式排在侧边，指针移上去也不会撑开。",
               since: "1.0.7", get: { $0.sideIcons }, set: { $0.sideIcons = $1 }),
        Toggle(title: "按两次 Esc 退出全屏", detail: "第一次 Escape 留给页面，第二次才退出全屏。",
               since: "1.0.7", get: { $0.escapeTwice }, set: { $0.escapeTwice = $1 }),

        Toggle(title: "来自搜索引擎的建议", detail: "打字时给出搜索建议。你输入的内容会发给搜索引擎；隐私窗口里从不发送。",
               since: "1.0.6", get: { $0.engineSuggests }, set: { $0.engineSuggests = $1 }),
        Toggle(title: "暗化浅色页面", detail: "Search 处于深色时，没有自带深色样式的页面也会被压暗。",
               since: "1.0.6", get: { $0.darkensPages }, set: { $0.darkensPages = $1 }),
        Toggle(title: "更宽松的标签页", detail: "侧栏里更高的行、更大的标题和更大的固定方块。",
               since: "1.0.6", get: { $0.roomyTabs }, set: { $0.roomyTabs = $1 }),
        Toggle(title: "在浮动输入框中新建标签页", detail: "⌘T 把地址框提到你正在看的页面之上，和 Arc 一样。",
               since: "1.0.6", get: { $0.floatingNewTab }, set: { $0.floatingNewTab = $1 }),

        Toggle(title: "固定行", detail: "固定项变成带名字的行，排在方块下面，和 Arc 一样。右键标签页可以把它固定成一行。",
               since: "1.0.5", get: { $0.listsPins }, set: { $0.listsPins = $1 }),
        Toggle(title: "以新窗口启动", detail: "你固定的标签页、标签页组和命名标签页，上次那些别的一个都不带。",
               since: "1.0.5", get: { $0.startsFresh }, set: { $0.startsFresh = $1 }),

        Toggle(title: "边栏在右侧", detail: "标签页排在窗口右边缘。",
               since: "1.0.4", get: { $0.sidebar && $0.sidePosition == .right },
               set: { prefs, on in
                   if on { prefs.sidebar = true }
                   prefs.sidePosition = on ? .right : .left
               }),
        Toggle(title: "视频需点击后才播放", detail: "视频不会自己开始播放，即使没有声音。",
               since: "1.0.4", get: { $0.waitsForPlay }, set: { $0.waitsForPlay = $1 }),
        Toggle(title: "始终显示下载按钮", detail: "你的下载就在旁边，一级点击可达，和别的按钮排在一起。",
               since: "1.0.4", get: { $0.alwaysShowsDownloads }, set: { $0.alwaysShowsDownloads = $1 }),

        Toggle(title: "空间", detail: "各自独立的标签页集合，各有各的登录状态。⌃1–⌃9 切换。",
               since: "1.0.1", get: { $0.usesSpaces }, set: { $0.usesSpaces = $1 }),
        Toggle(title: "可隐藏的边栏", detail: "页面占满整个窗口；标签页从边缘出来。",
               since: "1.0.1", get: { $0.sidebar && $0.sideHides },
               set: { prefs, on in
                   if on { prefs.sidebar = true }
                   prefs.sideHides = on
               }),
        Toggle(title: "书签栏", detail: "你的书签排成一行放在页面上方。",
               since: "1.0.2", get: { $0.bookmarksBar }, set: { $0.bookmarksBar = $1 }),
        Toggle(title: "切换应用时悬浮视频", detail: "正在播的视频能跟着你弹出成一个小窗口。",
               since: "1.0.2", get: { $0.floatsAway }, set: { prefs, on in if on { prefs.floatOwn = .tabsOrApps } else { prefs.floatsAway = false } }),
        Toggle(title: "页面以 120 Hz 刷新", detail: "支持的屏幕上滚动和动画更顺滑。会更费电。",
               since: "1.0.2", get: { $0.fastPages != .never }, set: { $0.fastPages = $1 ? .onPower : .never }),
        Toggle(title: "使用鼠标中键滚动", detail: "点一下滚轮，然后移动鼠标滚动，和在 Windows 上一样。",
               since: "1.0.3", get: { $0.autoScroll }, set: { $0.autoScroll = $1 }),
    ]

    /// Newest first. A release fills in its counts, settings and lines.
    static let releases: [Release] = [
        Release(version: "1.0.28", changes: 5, fixes: 3,
                settings: ["tabs.closeGroupedTabs"],
                lines: [
                    "Search 在 macOS 14 Sonoma 上重新可以打开。",
                    "在 ⌘T 的输入框中按 ⌘Return，会打开你输入的原样内容。",
                    "「显示 › 清除网站数据并重新加载…」会在询问后清除当前网站的数据。",
                    "最后一个空间按钮后面的 + 可以关闭了。",
                ],
                highlights: [
                    Highlight(symbol: "checkmark.shield", title: "重回 macOS 14",
                              text: "Search 在 macOS 14 Sonoma 上重新可以打开；1.0.25 至 1.0.27 此前会在启动时卡住。"),
                    Highlight(symbol: "arrow.clockwise", title: "清除网站数据并重新加载",
                              text: "在「显示」菜单中：询问后清除该网站的 Cookie、存储与缓存。"),
                    Highlight(symbol: "return", title: "原样打开你输入的内容",
                              text: "在 ⌘T 的输入框中按 ⌘Return，会在新标签页中按你输入的原样打开地址或搜索。"),
                    Highlight(symbol: "square.stack", title: "一次 ⌘W 关闭整组",
                              text: "默认关闭，可在「设置 › 标签页」中开启：⌘W 一次关闭同组的标签页。"),
                ]),
        Release(version: "1.0.27", changes: 34, fixes: 47,
                settings: ["address.siteOnly", "address.paneToolbars", "address.floatingOnCommand", "address.floatingOnClick",
                           "tabs.newAfterCurrent", "tabs.livePages", "spaces.heading", "spaces.wrap", "motion.snappySpaces",
                           "keys.singleNavigation", "tabs.pullRequestStatus", "markdown.local"],
                lines: [
                    "分屏视图也能上下堆叠页面，任意组合最多四个，和 Arc 一样。",
                    "「显示 › 显示工具栏」把地址放到页面之上。",
                    "最后一个空间的按钮后面有个 + 可以新建空间；空间建好之后也能改它的登录状态。",
                    "自动播放提供 Safari 的那三个选项；开启「拦截广告与追踪器」后，弹窗式广告一律拒绝。",
                    "「文件 › 导出历史记录…」，以及按时间范围「清除历史记录…」。",
                ],
                highlights: [
                    Highlight(symbol: "rectangle.split.2x2", title: "和 Arc 一样的分屏视图",
                              text: "把标签页拖到页面的上边缘或下边缘就能堆叠，任意组合最多四个页面。"),
                    Highlight(symbol: "menubar.rectangle", title: "页面之上的地址栏",
                              text: "「显示 › 显示工具栏」；愿意的话只显示网站名，分屏里每页留一条工具栏。"),
                    Highlight(symbol: "play.rectangle", title: "和 Safari 一样的自动播放",
                              text: "「设置 › 通用」里可以选「全部允许」「遇到有声媒体就停」或「从不」。"),
                    Highlight(symbol: "hand.raised", title: "不再有弹窗式广告",
                              text: "开启「拦截广告与追踪器」后，第一次点击不再在新标签页打开广告。"),
                    Highlight(symbol: "puzzlepiece.extension", title: "扩展跟得上",
                              text: "LastPass 和 Proton Pass 保持登录；「所有网站」也不再重复跑很多遍脚本。"),
                ]),
        Release(version: "1.0.26", changes: 8, fixes: 16,
                settings: ["spaces.dots", "tabs.sleep.dimWaitingPins"],
                lines: [
                    "下载按身份资料各自独立，每个身份资料都有自己的「保存到」文件夹。",
                    "按住 ⌥⇧ 点后台标签页，可以让它休眠而不打开。",
                    "拖动空间的按钮沿着一行移动，就能调换空间的顺序。",
                    "在「打开 App」的询问里，可以选始终允许会议网站打开它的 App。",
                    "一个圆环显示要滑多远才算新建空间。",
                ],
                highlights: [
                    Highlight(symbol: "checkmark.shield", title: "在 macOS 15 上不再退出",
                              text: "在 macOS 15 上，打开、切换或关闭标签页都不再让 Search 退出。"),
                    Highlight(symbol: "arrow.down.circle", title: "按身份资料分开的下载",
                              text: "每个身份资料有自己的下载列表和自己的「保存到」文件夹。"),
                    Highlight(symbol: "circle.grid.2x1", title: "空间显示成小圆点",
                              text: "其他空间显示成侧栏底部的小圆点；拖动空间的按钮可以调换顺序。"),
                    Highlight(symbol: "moon.zzz", title: "让标签页不打开就休眠",
                              text: "按住 ⌥⇧ 点后台的标签页，可以让它休眠。"),
                    Highlight(symbol: "puzzlepiece.extension", title: "扩展跟得上",
                              text: "固定项很多时切换空间不再卡住；装了「隐藏我的邮件」，iCloud.com 也能保持登录。"),
                ]),
        Release(version: "1.0.25", changes: 44, fixes: 85,
                settings: ["window.menuBarOver", "window.lightsFullScreen", "sidebar.floating", "tabs.preview",
                           "keys.tabLinks", "swipe.taps", "keys.escapeStops", "tabs.newEveryTime", "tabs.newPrivate",
                           "newtab.high", "tabs.clearKeepsFront", "tabs.keysLeaveOutPins", "pins.slash", "pins.colours",
                           "pins.sameTab", "spaces.spreadPages", "sidebar.icons.crossMiddle", "tabs.liquid.pins",
                           "tabs.sleep.selfSaving", "downloads.icons", "media.keepKeys", "launcher.inSearch",
                           "cards.fill", "passwords.apple.keep", "sites.scripts"],
                lines: [
                    "把词拖到标签页上，会新开一个标签页用你的默认引擎搜索它。",
                    "在历史记录里 ⌘ 点击页面会在后台打开，⇧⌘ 点击会在前台打开。",
                    "在书签页上就地编辑书签的名字和地址。",
                    "「标签页」菜单里的「关闭上方和下方标签页」，以及「窗口 › 窗口置顶」。",
                    "⌘D 会把标签页的后退和前进历史一起带过来。",
                ],
                highlights: [
                    Highlight(symbol: "arrow.up.left.and.arrow.down.right", title: "全屏会缩放",
                              text: "窗口放大进入全屏、再缩回来，取代原来的交叉淡入。"),
                    Highlight(symbol: "sidebar.left", title: "更窄的侧栏",
                              text: "把侧栏边缘往里拉到 120 点，标题仍然保留。"),
                    Highlight(symbol: "mic", title: "通话标在标签页上",
                              text: "通话中的标签页会标上摄像头和麦克风；点一下就能暂停。"),
                    Highlight(symbol: "doc.richtext", title: "整页导出 PDF",
                              text: "像银行账单那样在框里滚动的页面，现在能完整导出。"),
                    Highlight(symbol: "puzzlepiece.extension", title: "扩展保持轻量",
                              text: "1Password 的助手不再堆一堆副本；「部分网站」也不再占用好几个 GB。"),
                ]),
        Release(version: "1.0.24", changes: 35, fixes: 70,
                settings: ["tabs.privateWindow", "spaces.spread", "tabs.closeWindowWithPage", "tabs.keysLeaveOutPins",
                           "tabs.dropOnto", "extensions.atAddress", "sidebar.foldStays", "window.squareFolded",
                           "bookmarks.fromMenu", "general.exportBookmarks", "sidebar.narrowIcons"],
                lines: [
                    "从页面右键菜单可以「前往所选地址」；标签页可以「共享…」。",
                    "「历史记录 › 清除…」可以清除过去一小时、今天，或者全部。",
                    "小窗口会写明它在哪个空间里打开，还能把它的页面发到别处。",
                    "⌃Tab 切换器的卡片上有个 ×，通话中的标签页会有红点标记。",
                    "「收窄为图标」的开关回来了，在「高级」里。",
                ],
                highlights: [
                    Highlight(symbol: "eye.slash", title: "私密标签页有自己的窗口",
                              text: "在「设置 › 标签页」里打开它，每个私密标签页都会进同一个私密窗口。"),
                    Highlight(symbol: "rectangle.split.3x1", title: "并排显示所有空间",
                              text: "侧栏底部有个按钮，把所有空间铺成面板。"),
                    Highlight(symbol: "music.note", title: "音乐继续播",
                              text: "在另一个标签页后面的歌会接着播下一首，暂停的也会留在原处。"),
                    Highlight(symbol: "video", title: "通话不中断",
                              text: "别的 App 盖住 Search 时，Google Meet 不再冻住。"),
                    Highlight(symbol: "xmark.octagon", title: "⌘W 不再崩溃",
                              text: "关掉还在加载的标签页又安全了。"),
                ]),
        Release(version: "1.0.23", changes: 27, fixes: 62,
                settings: ["sidebar.roomy", "fold.loadingLine", "address.place", "pins.folderPeek", "pins.crossDeletes",
                           "tabs.doubleClickTitleBar", "sites.keep", "news.note"],
                lines: [
                    "「查找设置」仍然能找到每一个，并打开「高级」把它显示出来。",
                    "移除的内容：标签页里的阅读填充、按下时标签页会缩、阅读模式里的 Markdown 副本、把页面藏在 ⌘T 输入框后面、点标签页只改地址，以及页面回弹。",
                    "首页背景保留「关闭」「纯色」「渐变」和「图片」；设成墙绘或贴纸时，现在视为关闭。",
                ],
                highlights: [
                    Highlight(symbol: "slider.horizontal.3", title: "设置短了一半",
                              text: "大多数开关现在都是内置的，少见的那些放在每页底部的「高级」里等着。"),
                    Highlight(symbol: "person.crop.circle.badge.checkmark", title: "登录了就一直是登录状态",
                              text: "像银行这样的网站，不会每次你重新打开 Search 就把你登出。"),
                    Highlight(symbol: "network", title: "家庭网络的名字直接能用",
                              text: "像 umbrel.local、.lan 或 .home 这样的地址会直接打开。"),
                    Highlight(symbol: "eye.slash", title: "更干净的私密窗口",
                              text: "没有窗口时按 ⇧⌘N，会从一个私密标签页开始，前面不带空白页。"),
                    Highlight(symbol: "icloud", title: "大书签库也能同步",
                              text: "从 Zen 或 Arc 导入的几千个书签，现在能通过 iCloud 传到你的 iPhone。"),
                    Highlight(symbol: "rectangle.topthird.inset.filled", title: "加载线变成可选项",
                              text: "页面顶端那条细线又默认关闭了；它的开关在「设置 › 外观」里。"),
                ]),
        Release(version: "1.0.22", changes: 26, fixes: 63,
                settings: ["meet.pip", "home.tiles", "pins.preview", "glyph", "downloads.screenshots",
                           "pages.capture.copyOnly", "hiding.shapes", "split.controls", "motion.downloads",
                           "tabs.clickRenames", "developer.local", "profiles"],
                lines: [
                    "「把东西搬过来」会带进 Dia、Ardia 和 Yab 的空间，连同它们的固定项和文件夹。",
                    "「文件 › 导出空间…」会把每个空间存成一个文件。",
                    "右键点地址框有「粘贴并前往」。",
                    "页面在发声的固定方块上会显示喇叭；点一下就静音。",
                    "「隐藏元素」：按住 ⌥ 可以隐藏所有和你指的那个一样的元素。",
                    "几百个标签页依然轻，Search 静置时约占 42 MB。",
                ]),
        Release(version: "1.0.21"),
        Release(version: "1.0.20"),
        Release(version: "1.0.19"),
        Release(version: "1.0.18"),
        Release(version: "1.0.17"),
        Release(version: "1.0.16"),
        Release(version: "1.0.15"),
        Release(version: "1.0.14"),
        Release(version: "1.0.13"),
        Release(version: "1.0.12"),
        Release(version: "1.0.11"),
        Release(version: "1.0.10"),
        Release(version: "1.0.9"),
        Release(version: "1.0.8"),
        Release(version: "1.0.7"),
        Release(version: "1.0.6"),
        Release(version: "1.0.5"),
        Release(version: "1.0.4"),
    ]

    /// What a card opened now lists: first the leading switches still off,
    /// then the version's own; under their caption, the earlier ones still
    /// off.
    @MainActor static func rows(for release: Release, prefs: Preferences) -> (leading: [Toggle], own: [Toggle], earlier: [Toggle]) {
        (toggles.filter { $0.lead && !$0.get(prefs) && $0.shown(prefs) },
         toggles.filter { !$0.lead && $0.since == release.version && $0.shown(prefs) },
         toggles.filter { !$0.lead && older($0.since, than: release.version) && !$0.get(prefs) && $0.shown(prefs) })
    }

    /// This version's card, when it has one.
    static var current: Release? { releases.first { $0.version == Updater.version } }

    /// What Settings › What's New shows: this version's release, or the
    /// newest one before it (a build between releases).
    static var latest: Release? { latest(for: Updater.version) }

    static func latest(for version: String) -> Release? {
        releases.first { !older(version, than: $0.version) } ?? releases.first
    }

    /// The card's one sentence: "26 new features and changes, 63 fixes in
    /// 1.0.22", or plainer while the counts aren't in.
    static func summary(_ release: Release) -> String {
        let parts = [release.changes.map { "\($0) 项新功能与变更" },
                     release.fixes.map { "\($0) 项修复" }].compactMap { $0 }
        guard !parts.isEmpty else { return "\(release.version) 的新变化" }
        return parts.joined(separator: "，") + "（版本 \(release.version)）"
    }

    /// The rows Settings › What's New lists for a release: its ids, in its
    /// order, that SettingsIndex still has.
    static func items(_ release: Release) -> [SettingsItem] {
        release.settings.compactMap { id in SettingsIndex.items.first { $0.id == id } }
    }

    /// Settings › What's New › Worth a look: the leading switches (Sync with
    /// iCloud, Handoff), on for a new install, as their usual rows for whoever
    /// had Search before and has them off, until they have been seen there
    /// once. No card asks any more (27 Nov 2026).
    static let worthSeenKey = "whatsnew.worth.seen"

    @MainActor static func worthALook(_ prefs: Preferences, _ store: UserDefaults = Store.settings) -> [String] {
        let seen = Set(store.stringArray(forKey: worthSeenKey) ?? [])
        return toggles
            .filter { $0.lead && !$0.get(prefs) && $0.shown(prefs) }
            .compactMap(\.settingsID)
            .filter { !seen.contains($0) && SettingsIndex.item($0) != nil }
    }

    /// Shown once: not offered again, whatever they are left at.
    static func sawWorth(_ ids: [String], _ store: UserDefaults = Store.settings) {
        guard !ids.isEmpty else { return }
        let seen = store.stringArray(forKey: worthSeenKey) ?? []
        store.set(seen + ids.filter { !seen.contains($0) }, forKey: worthSeenKey)
    }

    /// Settings › What's New wears a dot until it's opened once after an
    /// update: set as the card comes (due), never on a fresh install.
    static let dotKey = "whatsnew.dot"

    static func unopened(_ store: UserDefaults = Store.settings) -> Bool {
        guard let latest, let dot = store.string(forKey: dotKey) else { return false }
        return dot == latest.version
    }

    static func opened(_ store: UserDefaults = Store.settings) {
        store.removeObject(forKey: dotKey)
    }

    /// Version strings in order: 1.0.10 after 1.0.9.
    static func older(_ one: String, than other: String) -> Bool {
        let a = one.split(separator: ".").compactMap { Int($0) }
        let b = other.split(separator: ".").compactMap { Int($0) }
        for i in 0..<max(a.count, b.count) {
            let x = i < a.count ? a[i] : 0, y = i < b.count ? b[i] : 0
            if x != y { return x < y }
        }
        return false
    }

    private static let seenKey = "whatsnew.seen"

    /// At launch, once: whether the card is due. Not on a fresh install (the
    /// welcome is up, and this version counts as seen), nor in a test world
    /// unless the bench asks; otherwise once per version that has a card.
    /// With the note switched off (Settings, or the card's own line) the
    /// version still counts as seen and Settings › What's New still gets its
    /// dot, but nothing is shown.
    @MainActor static func due(prefs: Preferences, welcoming: Bool, store: UserDefaults = Store.settings,
                               release: Release? = WhatsNew.current, testing: Bool = Store.testing) -> Bool {
        guard let current = release, !testing else { return false }
        if welcoming {
            store.set(current.version, forKey: seenKey)
            return false
        }
        guard store.string(forKey: seenKey) != current.version else { return false }
        // A card seen since the iPhone block came onto it (1.0.18) already
        // offered it, or the welcome did: not offered again (OptIn.shownKey).
        if let before = store.string(forKey: seenKey), !older(before, than: OptIn.shownSince) { OptIn.markShown(store) }
        store.set(current.version, forKey: seenKey)
        store.set(current.version, forKey: dotKey)
        return prefs.updateNote
    }

    /// Search › What's New… and the About window's button (idea 968): this
    /// version's card again, exactly as after an update, switches and all.
    /// Nothing is marked: the card was already seen once.
    @MainActor static func showAgain(in browser: Browser) {
        guard current != nil else { return }
        browser.newsShowing = true
    }

    // MARK: - every version's notes

    /// What a version brought, for Settings › About › What's New…
    struct Notes {
        let version: String
        let date: String
        /// A sentence or two: what the version is about.
        let headline: String
        let new: [String]
        let better: [String]
        let fixed: [String]
    }

    /// Newest first.
    static let notes: [Notes] = [
        Notes(
            version: "1.0.28", date: "2026年12月9日",
            headline: "Search 在 macOS 14 Sonoma 上重新可以打开，以及你反馈的问题修复。",
            new: [
                "在 ⌘T 的输入框中按 ⌘Return 会打开你输入的原样内容；空的浮动 ⌘T 菜单从「打开空白标签页」开始。",
                "「显示 › 清除网站数据并重新加载…」会在询问后清除你当前所在网站的数据。",
                "⌘W 一次关闭同组标签页，默认关闭，开启后才生效。",
            ],
            better: [
                "最后一个空间按钮后面的 + 可以关闭了。",
            ],
            fixed: [
                "自 1.0.25 起在 macOS 14 Sonoma 上启动即卡住的问题。",
                "⇧⌘B 会把 ⌘T 输入框下的页面加入书签，而不是输入框中的地址。",
                "截图时标签页编号会盖住固定项图标的问题。",
            ]
        ),
        Notes(
            version: "1.0.27", date: "9 December 2026",
            headline: "分屏视图按 Arc 的样子排布，页面之上有地址栏，还有你反馈的修复。",
            new: [
                "分屏视图也能上下堆叠页面，任意组合最多四个。",
                "「显示 › 显示工具栏」把地址放到页面之上；愿意的话，分屏里每个页面只留网站名和一条工具栏。",
                "A + after the last space's button makes a new space, and a space's sign-ins can change after it is made.",
                "Auto-play offers Safari's three choices, and pop-unders are refused with Block Ads and Trackers on.",
                "「文件 › 导出历史记录…」、按时间范围「清除历史记录…」、「为所有标签页添加书签…」，以及为你输入的地址「新建书签…」。",
                "⌘T 在当前标签页之后打开、一个页面跨窗口共用、空间循环切换、单键导航等等，每一项都要你打开才生效。",
            ],
            better: [
                "「重新加载页面」会重新加载你挑中的每个标签页；Google Meet 的小窗口里有「回到标签页」。",
                "多个编码代理可以同时使用 Search。",
                "窗口缩放或进入全屏时不再卡顿；空间之间滑动时，颜色也跟着走。",
            ],
            fixed: [
                "打开书签列表会把书签名字清空的问题。",
                "设为「所有网站」的扩展会把脚本重复跑很多遍的问题。",
                "LastPass 和 Proton Pass 掉登录状态的问题。",
                "开发者工具在遇到极大的数字时会整个退出 Search；扩展的快捷键会让 Search 在启动时停住。",
                "广告被去掉的地方，YouTube 会留一块黑。",
                "开着「压暗页面」时，Google Sheets 拒绝编辑。",
                "iCloud 同步会删掉在另一台 Mac 上建的空间。",
                "固定的 Gmail 显示成另一个身份资料的未读数。",
            ]
        ),
        Notes(
            version: "1.0.26", date: "2026年12月6日",
            headline: "在 macOS 15 上不再退出，以及你反馈的修复。",
            new: [
                "Downloads are each profile's own, with a Save to folder for each profile.",
                "⌥⇧-click a tab in the background to put it to sleep without opening it.",
                "Always allow a meeting site to open its app, on the Open app question.",
                "拖动空间的按钮沿着一行移动，就能调换空间的顺序。",
                "其他空间显示为小圆点，启动后没打开过的固定项变淡，每一项都要你打开才生效。",
            ],
            better: [
                "一个圆环显示在侧栏里滑动多远才算新建空间。",
                "新空间的卡片会把它的各个部分依次带进来。",
            ],
            fixed: [
                "在 macOS 15 上，标签页打开、切换、输入地址，或者关掉最后一个标签页时，Search 会退出。",
                "装了扩展、标签页或固定项很多时，切换空间会卡住。",
                "通过文件夹同步时，改动之后窗口会停住。",
                "装了「隐藏我的邮件」扩展时，iCloud.com 会把你登出。",
                "扩展每次打开都会重新申请麦克风或摄像头权限。",
                "侧栏用图标显示时，固定的扩展会看不见；Liquid Glass 标签页的边框也有问题。",
                "在标签页自己的地址里按 ⌘Return；在新标签页上按 Escape 会打开你已经关掉的固定项。",
                "深色页面旁边，侧栏边缘会多出一条亮线。",
            ]
        ),
        Notes(
            version: "1.0.25", date: "2026年12月5日",
            headline: "会缩放的全屏、更窄的侧栏、通话标在标签页上，以及你反馈的修复。",
            new: [
                "侧栏可以收窄到 120 点，标题仍然保留。",
                "通话中的标签页上会显示摄像头和麦克风；点其中任一个就暂停。",
                "把词拖到标签页上就会搜索它；把一行拖出侧栏，会在独立窗口里打开。",
                "历史记录里支持 ⌘ 点击和 ⇧⌘ 点击；书签的名字和地址可以就地编辑。",
                "「关闭上方标签页」和「关闭下方标签页」、「窗口置顶」，以及添加密码时旁边的眼睛图标。",
                "全屏时页面之上的菜单栏、悬停时每个标签页的预览、私密的新标签页、你自己的页面脚本，每一项都要你打开才生效。",
            ],
            better: [
                "窗口会缩放进入全屏再缩放出来，取代原来的交叉淡入。",
                "⌘D brings the tab's Back and Forward history along.",
                "每个并排的空间，托盘里都有历史记录和归档。",
                "「新建标签页位置」设为「顶部」时，新建标签页那一行就排在最上面。",
            ],
            fixed: [
                "扩展通话的 App（包括 1Password）会留下副本一直运行，直到 Search 崩溃。",
                "设为「部分网站」的扩展会占用好几个 GB。",
                "对在框里滚动的页面，「导出为 PDF」会在窗口高度处截断。",
                "你的过滤器漏掉某个网站的子域名；针对 …/docs/* 的用户脚本漏掉 …/docs/。",
                "双击小窗口的标题栏；标签页排在顶部时，分屏视图的关闭按钮有问题。",
                "在同一个窗口里切换身份资料；窗口中间的输入框没有居中。",
                "密码已经显示出来之后，登录不再提示保存；Apple「密码」的账号被归到某个域名下面。",
                "从 Zen 导入永远完不成。",
            ]
        ),
        Notes(
            version: "1.0.24", date: "2026年12月1日",
            headline: "私密窗口、所有空间并排，以及你反馈的修复。",
            new: [
                "私密标签页放在独立窗口里；程序坞菜单里有「新建私密标签页」。",
                "所有空间并排显示，每个都是独立的面板。",
                "右键菜单里可以「前往所选地址」；标签页可以「共享…」；历史记录 ›「清除…」支持按时间范围。",
                "「文件 › 导出书签…」；侧栏书签里的文件夹就地展开；右键菜单里有「为此页面添加书签」。",
                "固定的扩展可以按你自己的顺序排，也可以像 Arc 那样排在地址处。",
                "⌘W 关掉窗口里最后一个页面时一并关掉窗口；标签页快捷键会跳过固定标签页；把标签页拖到另一个上可以分屏，每一项都要你打开才生效。",
                "Shield 支持你自己的过滤规则和网站例外；可以用 AppleScript 切换身份资料。",
            ],
            better: [
                "A small window names the space it opens in, and can send its page to another.",
                "⌃Tab 切换器的卡片上有个 ×，通话中的标签页也会标出来。",
                "Feed 和其他 XML 文件会画成树状。",
                "Narrow to icons has its switch back, under Advanced.",
            ],
            fixed: [
                "用 ⌘W 关掉仍在加载的标签页会崩溃。",
                "在另一个标签页后面的音乐会在两首歌之间停住；暂停的播放器会丢掉播放位置。",
                "窗口被遮住时，Google Meet 的小窗口和通话会卡住。",
                "标签页唤醒后变成登出状态；关掉最后一个窗口之后声音还在响。",
                "在 Threads 上用中文或日文输入时，按 Return 会把消息发出去。",
                "小窗口会把你从全屏 App 里拉出来；固定图标周围有边框。",
                "在要求 attestation 的网站上添加通行密钥；Bitwarden 的弹窗被截断。",
                "装不上的更新每小时都会重新下载。",
            ]
        ),
        Notes(
            version: "1.0.23", date: "2026年11月29日",
            headline: "重新启动后仍保持登录，空间和固定项在 iCloud 里更安全，滚动更轻，代理快得多。",
            new: [
                "在「设置 › 外观」里，标签页排在侧边时也能把地址栏放到页面之上，和 Chrome 一样。",
                "窥视折叠的固定文件夹、固定行上的叉号直接删掉固定项、双击标签页旁边当作标题栏、页面顶端的加载线，每一项都要你打开才生效。",
                "编码代理一次调用就能做完整个任务，只等页面真正需要的时间，消耗的 token 少得多。",
                "「用 iCloud 同步」和「通过文件夹同步 Mac」可以同时开着，由一台 Mac 桥接两边。",
                "固定项的浅色或深色图标会垫在一个小底板上，在方块上更显眼；像 X 这样的图标保留自己的方块样式。",
                "按住 ⌃ 会显示每个空间的编号；单独打开的图片会衬在深灰底上。",
            ],
            better: [
                "设置短了一半。大多数开关现在都是内置的：大家想要的直接可用，没有开关要开。少见的那些放在每页底部的「高级」里，而「查找设置」仍然能找到每一个，并打开「高级」把它显示出来。",
                "移除的内容：当前标签页上的阅读填充、按下时标签页会缩、读取网站的 Markdown 副本、把页面藏在 ⌘T 输入框后面、点标签页只改地址、页面回弹，以及首页背景的「墙绘」和「贴纸」（设成这两项时为关闭；纯色、渐变和图片仍然保留）。",
                "滚动更省：只在横向滑动时监听滚轮，滚动位置每秒记十次，玻璃效果不再对页面背后做模糊。",
                "网站的证书在主线程之外校验，所以 Gmail 和 YouTube 加载时不再让窗口卡住。",
                "「阻止追踪器跨站跟踪你」默认关闭，除非你打开，和 Chrome 一样；私密标签页保持开启。",
                "建议以页面标题开头；分组里的标签页一次点击就能关掉。",
            ],
            fixed: [
                "把登录状态存成会话 Cookie 的网站，每次重启都会把你登出。",
                "从另一台设备收到空列表或不完整列表后，「用 iCloud 同步」会清空这台 Mac 的固定项或空间；空间、固定项和标签页现在也会保存在备份里。",
                "关掉空间后，「用 iCloud 同步」带不过来固定项。",
                "全屏视频在滑动、点它的标签页或按 ⌘1–⌘9 之后回不来。",
                "开着 Shield 时 YouTube 的「赞助」卡片和横幅；YouMath 和 Chimica-online 的广告拦截墙；RaiPlay 上的广告已经被拦掉。",
                "Coupert 或其他扩展打开的标签页被固定后，会混进你自己的固定项里。",
                "大批量导入的书签传不到 iPhone。",
                "在你始终允许的网站上，Google Meet 找不到摄像头和麦克风。",
                "暂停之后按播放键会打开「音乐」；MetaMask 卡在加载中。",
                "在「查找设置」里打字会卡；设置里的输入框按 ⌘V 有问题。",
            ]
        ),
        Notes(
            version: "1.0.22", date: "2026年11月27日",
            headline: "几百个标签页也轻，静置时也轻。",
            new: [
                "离开通话所在的标签页时，Google Meet 自己的小窗口会跟着你，和 Chrome 一样，摄像头、麦克风和背景模糊仍然可用。默认开启；「设置 › 视频」可以关掉。",
                "「把东西搬过来」可以带入 Dia、Ardia 和 Yab 的空间，连同它们的固定项、文件夹和身份资料。",
                "在「设置 › 标签页」里，新标签页地址栏下方会有网站小方块，在那里就能添加、编辑和挪动。",
                "悬停时预览固定标签页；页面正在发声的固定方块上会显示喇叭。",
                "下载里的截图、只复制到剪贴板的截图、「隐藏元素」的移动和改大小、分屏视图里覆盖页面的控件、下载动画、点一下给当前标签页改名，每一项都要你打开才生效。",
                "面向本地网站的开发者模式；「隐藏元素」会像你指的那样选中所有同类元素；「文件 › 导出空间…」和「粘贴并前往」。",
            ],
            better: [
                "400 个标签页依然轻快：关一个、开一个、挑固定项、切空间都只要原来零头的时间，侧栏滚动也不卡。",
                "静置时 Search 以一个进程运行，约 42 MB；1.0.21 是 3 个进程 66 MB。标签页多时占用也更少。",
                "标签页和固定项默认显示网站图标，而不是首字母。",
                "你没在看的标签页会分批加载，所以重新加载很多个也不会让窗口停住。",
                "标签页很多时，点链接或提交表单对窗口的负担更小。",
                "「用 iCloud 同步」总会说明为什么没在同步。",
            ],
            fixed: [
                "「压暗页面」会把页面压到接近全黑、边框消除；页面又按自己的颜色来压暗了。",
                "因为 Wi-Fi 切换或 VPN 起来，网站有一瞬间找不到：现在会重试并自己加载。",
                "ClickUp Brain 起不来；用 Fabric 剪藏时页面会循环重新加载。",
                "macOS 不让 Search 访问的下载文件夹会让每次下载都失败；现在 Search 会问一次存到哪里。",
                "只显示图标时，点当前标签页会把它关掉。",
                "OneDrive 和 SharePoint 的「在桌面 App 中打开」打不开 Word 或 Excel。",
                "从 iPhone 接力过来的页面会关掉窗口里的标签页。",
                "Discord、Zoom 和 Meet 的屏幕共享选择器里找不到全屏视频。",
                "在用重定向返回的网站上，「通过 Apple 登录」会关掉它自己的标签页。",
                "沿左边缘拖动时，隐藏的侧栏会半路冒出来。",
                "有多个标签页在后台播放时，「正在播放」只显示最新的那个。",
                "删除一个从未打开过其空间的身份资料会让 Search 崩溃。",
            ]
        ),
        Notes(
            version: "1.0.21", date: "2026年11月21日",
            headline: "你反馈的修复，从 NordPass 到 YouTube 的登录。",
            new: [
                "不在打字时，退格键可以后退一页，⇧⌫ 前进一页，在「设置 › 键盘与鼠标」里。",
                "在「设置 › 空间与固定项」里，可以把页面藏在 ⌘T 和 ⌘L 的输入框后面，衬在一块素色底上。",
                "在「设置 › 浏览」里，打字时按 Return 可以取用第一条建议，和 Arc 的命令栏一样。",
            ],
            better: [
                "「隐藏元素」现在精确记下你选的那一个，所以之后访问时只隐藏那一个，而不是所有长得像的；它还会在该网站每个打开的页面上立刻生效。",
                "休眠的标签页会回到你原来在页面里的位置，即使页面在自己内部滚动（比如很长的 Google Doc）。",
                "用 ⌘S 收起的侧栏，在指针甩过窗口侧边时会出来。",
                "Zen 打开的标签页会按 Zen 空间的名字进入对应空间；即使 Zen 只把它们存在自己的文件里，现在也能带过来。",
                "「压暗页面」会让用 SVG 画的图片保持原样，也放过 Google Docs、Sheets 和 Slides。",
                "请求 chrome.identity.AccountStatus 的扩展现在能拿到它，就像 Fathom AI Note Taker 每次请求前那样。",
                "一直没有数据进来的下载会显示「停滞」；下载列表会把每行的按钮留在文字下面，滚动后头部会淡出。",
                "在顶部连续关闭标签页时：下一个标签页的叉号会移到上一个原来的位置。",
                "Apple「密码」再次要求验证码时，日志会说明上一次配对是怎么结束的；扩展与 Mac 上 App 的连接断开时，日志也会说明原因。",
            ],
            fixed: [
                "NordPass 会卡死，弹窗是一个空的深色方块。",
                "主要只是看视频时，YouTube 每几周会把你登出：浮动视频和侧栏播放器的控件现在也算作在使用该网站。",
                "网站的定尺寸弹窗里（比如 Gmail 的「添加其他账号」）看不到已保存的密码和通行密钥。",
                "在把每个框都标成「新建」的登录页里（有些船员门户就是这样），不再提示已保存的密码。",
                "页面在小窗口里把自己关掉后，窗口仍然留着。",
                "Search 在后台时，等待你确认的扩展更新会被丢掉；现在它会显示在「设置 › 扩展」里。",
                "固定标签页的「网站信息…」对你当前所在的固定项没反应；用 ⌘W 放下的固定项、启动后回来的固定项，以及图标模式的侧栏里也一样。",
                "带过来的 Arc 空间一直是空的，除非把「空间」关掉再打开。",
                "在同一个窗口里用多个身份资料时，几乎每次切换都会弹出空间名字。",
                "用「迁移助理」从一台 Mac 搬到另一台时，两台共用一个同步 ID，会互相把对方的标签页当成自己的。",
                "浮动视频的返回箭头会调到另一个窗口，而不是它自己那个。",
                "用 Liquid Glass 时，标签页旁边的按钮和标签页上的字母会透出窗口背后的东西；侧栏滚动时玻璃也不跟着标签页走。",
                "扩展的新标签页会开成空白页而不是 ⌘T 的空白标签页；首页背景会画到窗口圆角之外。",
                "用大写输入的 LOCALHOST 和其他本地名字不会通过 HTTP 打开。",
            ]
        ),
        Notes(
            version: "1.0.20", date: "2026年11月24日",
            headline: "你反馈的修复，从程序坞到扩展弹窗。",
            new: [
                "「用 iCloud 同步」会把标签页组和已打开的标签页一起带走：在另一台 Mac 上，「历史记录 › 其他设备上的标签页」会按组列出，并带「在标签页组中全部打开」。",
                "在「设置 › 空间与固定项」里，从固定标签页点开的链接可以单独开一个标签页。",
                "最后一个标签页关掉时保留窗口：在「设置 › 标签页」里，⌘W 关掉最后一个空白标签页会把它留着，和 Arc 一样。",
                "显示地址栏时，点当前标签页可以保住它的名字，在「设置 › 标签页」里。",
                "被拿离页面的固定行，点它的图标就能回去，和 Arc 一样。",
                "同时选中的几个标签页可以一起移进固定文件夹或标签页组；⌘Z 一步就能撤回。",
                "正在使用 Search 的编码代理会以卡片形式显示在侧栏底部并带「停止」，就像「更新已就绪」那样。",
                "滚动条在停止滚动后淡出，用鼠标也一样，在「设置 › 外观 › 窗口」里。",
                "可以把下载好的文件从下载列表里拖出来，拖到页面上或访达里。",
                "把链接发给某个空间：其他 App 里不符合你任何网站的链接，可以进你指定的空间。",
                "窥视窗口可以共享屏幕，所以在固定的日历或 Gmail 里也能用 Google Meet 的「立即演示」。",
                "在输入框里输入 vnc://、ssh:// 以及其他 App 的地址，会在对应的 App 里打开。",
                "在「设置 › 视频」里，空格键和方向键可以播放、暂停和拖动点开的视频。",
                "更新就绪时，侧栏底部会显示「更新已就绪」和「重新启动」，或者显示成标签页旁边的小胶囊。默认开启，在「设置 › 关于」里。",
                "开发者工具精简版（Lighthouse、录制器、设备工具栏）和完整版（Chrome 风格面板，停在页面旁边）：在「设置 › 关于 › 开发者」里按需下载。默认仍然是网页检查器。",
                "固定标签页的右键菜单里有「网站信息…」，所以固定网站的广告拦截和其他设置都能改。",
                "书签栏可以只在新标签页显示，在「设置 › 外观 › 标签页」里。",
                "自定义搜索引擎可以配一个建议地址，在「设置 › 浏览 › 用以下方式搜索」里。",
            ],
            better: [
                "设置更好找了：「同步与其他设备」「关闭与切换」各自成组，两种同步也会说明差别在哪。",
                "⌘S 让页面变成卡片：页面、侧栏和窗口按钮一起滑动；收起后页面和侧板贴边；侧栏浮在其上时呈圆角卡片。",
                "「前往有这个页面的标签页」在没有小窗口时也能用。",
                "「在页面上查找」能找到页面自己组件里的文字，比如 Reddit 和 MSN 上。",
                "扩展弹窗会按内容尺寸显示，并跟着内容放大缩小。",
                "用 AdGuard 时，Search 不再每次启动都编译两遍规则。",
                "更多登录页的邮箱框里会提示已保存的密码。",
                "「在此网站上隐藏…」可以让恢复出来的行立刻消失，而且它可以移动。",
                "空间的「颜色…」会按窗口实际呈现的样子预览颜色。",
            ],
            fixed: [
                "书签按钮隐藏时，⇧⌘B 现在会提示「已加书签」或「已经是书签」。",
                "从任何 App 的地址框打开的小窗口，会跑到你原来那个 App 后面。",
                "浮动视频还在时程序坞图标没反应；「窗口」菜单里少了第一个窗口。",
                "加载失败的页面会在输入框里显示它正要离开的那个页面：现在会显示并复制失败的那个地址。",
                "用 Dvorak – QWERTY ⌘ 布局时，⌘T、⌘W、⌘L 和其他 ⌘ 快捷键会跟着 Dvorak 的字母走。",
                "窗口中间的 ⌘T 和 ⌘L 输入框收不到按键。",
                "在 macOS 27 上，⌘T 和 ⌘L 的输入框在开完的瞬间会丢按键。",
                "⌘W 会在固定项和新标签页之间来回打转；关掉固定项后不回到它前面那个。",
                "关掉的标签页会留下一个页面进程，把一个核跑满。",
                "扩展弹窗发出时没带窗口的登录状态；扩展页面跑在怪异模式里；扩展列表一打开就关掉。",
                "页面边缘的菜单会在收起的侧栏下面打开；沿隐藏的侧栏拖动标签页会打开分屏视图。",
                "窄窗口里的「设置 › 主题」、Search 自己页面上的滚动条、侧栏底部按钮和过长的标签页标题。",
            ]
        ),
        Notes(
            version: "1.0.19", date: "2026年11月23日",
            headline: "你反馈的修复，以及更多 Arc 的做法。",
            new: [
                "「按 Arc 的方式设置」也会打开 Arc 较新的习惯，在欢迎页和导入 Arc 之后都会提供。",
                "「Search › 新功能…」可以把这个卡片找回来。",
                "「文件 › 打开文件…」、「粘贴并匹配样式」、「在私密标签页中打开链接」、「在分屏视图中打开图片」和「在组中新建标签页」。",
                "书签栏末尾有个 » 收纳放不下的，也可以只显示图标；中键点击或 ⌘ 点击文件夹会把它全部打开。",
                "在「设置 › 密码」里，填充已保存的密码前要先过 Touch ID。",
                "固定标签页上显示未读数；每个网站的摄像头、麦克风、位置和通知选择都列在「设置 › 隐私」里。",
                "在「设置 › 键盘与鼠标 › 快捷键」里，可以给下一个/上一个空间和每个身份资料设置自己的按键。",
                "在「设置 › 外观」里，可以逐个隐藏后退、前进、刷新和侧栏下面的按钮。",
                "随 App 一起进来的 Safari 扩展会出现在「设置 › 扩展」里，默认关闭，需要你打开。",
            ],
            better: [
                "uBlock Origin Lite 启动后第一秒就生效。",
                "从 Chrome 应用店装的扩展会拿到和新安装一样的更新；检查失败会在一小时内重试。",
                "更多登录页会提示已保存的密码，填充也更安全。",
                "窗口全屏时按 Escape 会传给页面，和 Safari 一样。",
                "开着「切换 App 时让视频浮动」时，视频会等到窗口离开视线才浮起。",
                "「仍然继续」只信任你看到的那张证书。",
                "扩展管理器能看到你安装的扩展（chrome.management）。",
            ],
            fixed: [
                "uBlock Origin 的弹窗、Readwise Highlighter、Raindrop.io 的登录、Zotero Connector 和 Claude 的侧板。",
                "在 Google Sheets 里横向滑动或快速滚动会后退一页的问题。",
                "分屏模式下出现两排窗口按钮；全屏时的顶栏比 Safari 的高。",
                "留在全屏里的视频回来会变白；YouTube 会开成下载。",
                "浅色模式下 Liquid Glass 标签页很难看清；侧板会闪一下白。",
                "标签页很多时，地址框拿到键盘焦点会让窗口转菊花。",
                "Enhancer for YouTube 的按钮显示四遍；扩展列表会在屏幕角落立刻关掉。",
                "画中画的返回按钮会跨空间；收窄侧栏的行；标签页改名后标题粘住。",
            ]
        ),
        Notes(
            version: "1.0.18", date: "2026年11月22日",
            headline: "一开始就开着同步、邮件订阅消息，以及你的修复。",
            new: [
                "全新安装时「用 iCloud 同步」和接力默认开启，两个开关都在欢迎页第一页。",
                "邮件订阅消息和 Search for iPhone 内测：在这张卡片、欢迎页或「设置 › 关于」里留下你的邮箱。",
                "窗口按钮旁边多了侧栏按钮，侧栏也能收窄成图标。「设置 › 外观 › 标签页」。",
            ],
            better: [
                "有多个空间、侧栏设成只显示图标时，⌘S 又顺滑了。",
                "标签页排在顶部时，打开的组会标出它从哪里开始、到哪里结束。",
                "按钮会显示你在「设置 › 快捷键」里为它设的按键。",
            ],
            fixed: [
                "全屏时，菜单栏不再落下来盖住标签页。",
                "在页面最顶部的输入框里选文字；固定方块上的「重命名」。",
                "会为一个谁都没输入过的密码提示保存；YouTube 预览会浮成视频。",
                "窗口会重复回来两次；.local 名字的网站；标签页只显示一个 \u{2026}。",
            ]
        ),
        Notes(
            version: "1.0.17", date: "22026年11月2日",
            headline: "从 Zen 带来的空间、更多可导入的浏览器，以及你的修复。",
            new: [
                "「从 Zen 迁移」会带进它的空间、固定项和文件夹；Firefox 和 Zen 的已打开标签页也能带过来。",
                "又多了十一个可导入的浏览器；macOS 允许时还能直接导入 Safari。",
                "空白标签页的主题、把首页书签做成方块、⌘T 能找到你打开的标签页。「设置 › 主题」和「设置 › 标签页」。",
                "分屏可以按分屏的形式固定、每个空间一个按钮，以及「优先尝试 HTTPS」。「设置 › 空间与固定项」和「设置 › 隐私」。",
            ],
            better: [
                "⌘S 又能顺滑地滑出侧栏了，恢复成 1.0.15 的样子。",
                "任何空间都能删，包括第一个；身份资料可以按任意顺序排。",
                "有几千个书签的文件夹会一次打开。",
            ],
            fixed: [
                "固定行的文件夹能在 Mac 之间同步；登出状态下空间的历史记录。",
                "YouTube 视频会卡在 0:00；YouTube Music 的浮动播放器；Reddit 的推广帖。",
                "公司登录用的客户端证书；关掉通行密钥后的安全密钥；游戏锁定指针。",
                "Stylus、Monarch Money、Floccus、Similarweb 和 Brandsearch。",
            ]
        ),
        Notes(
            version: "1.0.16", date: "2026年11月20日",
            headline: "和你的 iPhone 同步、接力，以及两天里你反馈的修复。",
            new: [
                "「用 iCloud 同步」：已打开标签页、固定项、空间和书签能和 iPhone 上的 Search 同步，公测中。「设置 › 通用」。",
                "把正在看的页面接力到你的 iPhone 和 iPad。「设置 › 通用」。",
                "地址栏常驻可见、玻璃窗口、按钮放在顶部。「设置 › 外观」。",
                "选择其他 App 的链接在哪个空间打开。「设置 › 空间与固定项」。",
            ],
            better: [
                "标签页很多时，切换空间大约快三倍。",
                "登录框下面的账号列表可以用 ↓、↑ 和 Return 操作。",
                "在 Google Sheets 里横向滚动会滚动表格，而不是后退。",
            ],
            fixed: [
                "Swish 和其他窗口管理器移动窗口；⌃⌘F。",
                "Teams 的「共享」标签页、不再能缩放的 PDF、Zotero Connector。",
                "⌘S 会忘掉已隐藏的侧栏；关掉自动更正后仍会纠正拼写。",
                "在 macOS 27.2 上会崩溃。",
            ]
        ),
        Notes(
            version: "1.0.15", date: "2026年11月18日",
            headline: "空间渐变、真正能用的扩展、编码代理，以及一天的修复。",
            new: [
                "给空间用渐变或更浓的颜色。空间菜单 ›「颜色…」。",
                "每个窗口显示同样的标签页。「设置 › 标签页」。",
                "⌘1–⌘9 切换空间，和 Arc 一样。「设置 › 空间与固定项」。",
                "邮件链接用 Gmail、Outlook.com、Fastmail 或 Proton Mail 打开。「设置 › 通用」。",
                "选择每个扩展在哪里运行：所有网站、部分网站，或点击时。「设置 › 扩展」。",
                "Claude Code 或 Codex 可以在自己的标签页里浏览，你在旁边看着。「设置 › 关于 › 开发者」。",
            ],
            better: [
                "开着扩展时页面加载更快。",
                "在窥视窗口上两指张开，可以把它作为标签页打开。",
                "在标签页栏的任意位置右键都会出菜单。",
            ],
            fixed: [
                "Eagle、Cosmos、Raindrop.io、Language Reactor 和 Voice-over-Translation。",
                "关掉通行密钥后登录 X；1Password 的通行密钥。",
                "Claude 的侧板，登录后可用。",
                "扩展每次启动都会重新打开它的欢迎标签页。",
            ]
        ),
        Notes(
            version: "1.0.14", date: "2026年11月17日",
            headline: "实时文件夹、给网站写自己的样式、窗口上的空间颜色，以及你的修复。",
            new: [
                "实时文件夹：固定在行里的文件夹，会从 Feed 自动填充。右键固定行 ›「新建实时文件夹…」。",
                "像 Arc 的 Boost 那样，给网站写自己的 CSS。在「设置 › 浏览」里打开。",
                "全屏时也把页面保留成卡片。「设置 › 外观 › 窗口」。",
                "⌘ 点击固定项会新开一个标签页，和 Arc 一样。「设置 › 空间与固定项」。",
            ],
            better: [
                "有颜色的空间会让窗口染上一层淡淡的颜色。",
            ],
            fixed: [
                "⌘1–⌘9 会把组里已关闭的标签页也算进去。",
                "按 ⌫ 会离开你正在打字的页面。",
                "会自己打开的扩展弹窗，比如 Inoreader 的。",
            ]
        ),
        Notes(
            version: "1.0.13", date: "17 November 2026",
            headline: "固定行里的文件夹、四页分屏、Mac 之间同步，以及你的修复。",
            new: [
                "通过一个共享文件夹，在你的 Mac 之间同步空间、固定项、书签和部分设置。「设置 › 通用」。",
                "固定行里的文件夹，和 Arc 一样。「设置 › 空间与固定项」。",
                "「显示」菜单里的「截图…」：截页面的一部分，或者整个页面。",
                "地址框里的命令，就像 Arc 的命令栏。",
                "「历史记录 › 已归档标签页」：Search 自己关掉的标签页，保留 30 天。",
                "从空间菜单里给每个空间选个颜色。",
                "用你自己的按键，从任何 App 唤出地址框。「设置 › 键盘与鼠标」。",
            ],
            better: [
                "分屏视图最多放四个页面。",
                "切换标签页时页面出现得更快。",
                "全新安装默认把标签页排在侧边，其他 App 的链接在小窗口里打开。",
            ],
            fixed: [
                "⌘T 会把它的页面开进组里，从留在那里的空白标签页开始。",
                "用 ⌘N 打开的窗口，菜单对它不起作用。",
                "Control Panel for YouTube 的开关存不住。",
                "浮动视频回到标签页里会变小。",
                "从其他 App 点链接，会把浏览器的主窗口和小窗口一起带出来。",
            ]
        ),
        Notes(
            version: "1.0.12", date: "2026年11月9日",
            headline: "表单里填你的联系信息、标签页又能拖到顶部，以及你的修复。",
            new: [
                "在「通讯录」里，你的卡片可以填在姓名、邮箱、电话或地址框下面，和 Safari 一样。在「设置 › 密码」里打开。",
                "书签菜单里每个文件夹底部都有「在新标签页中全部打开」。",
            ],
            better: [
                "标签页被拖出它所在的行或列时，会跟着指针走。",
                "帧很多的页面，在装了 1Password 这类扩展时加载更快。",
            ],
            fixed: [
                "开着「按下时标签页会缩」时，顶部的标签页拖不动，反而把窗口移动了。",
            ]
        ),
        Notes(
            version: "1.0.11", date: "9 November 2026",
            headline: "把链接发给空间、整个浏览器走代理、标签页多时窗口更快，以及你的修复。",
            new: [
                "和 Arc 一样把链接发给空间：你选的网站在自己的空间里打开。在「设置 › 空间与固定项」或标签页右键菜单里设置。",
                "在「设置 › 隐私」里，给整个浏览器配 HTTP 或 SOCKS5 代理。",
                "「把东西搬过来」可以带入 Helium、Chrome 或其他 Chromium 浏览器打开的标签页，连同它们的组。",
                "⌥ 点击标签页，把它放到分屏视图里页面旁边。",
                "从固定项的右键菜单里，用它显示的页面替换它的页面。",
            ],
            better: [
                "标签页开得很多时，在地址框打字和在空间之间滑动都保持流畅。",
                "打字时会给出你的网站快捷方式，和内置网站一样。",
                "标签页栏没有滚动条，顶部的标签页也一样。",
                "「显示读过多少」默认关闭，除非你打开。",
                "通行密钥和已保存密码的处理更谨慎；你登录过的网站不会进 Mac 的日志。",
            ],
            fixed: [
                "在有些商店里，⌘ 点击会在同一标签页打开链接。",
                "浮动视频从页面弹出时会闪。",
                "用完窗口马上关掉，会把它那个空间的固定项一起带走。",
                "还有更多，来自你的消息和 pull request。",
            ]
        ),
        Notes(
            version: "1.0.10", date: "2026年11月8日",
            headline: "网站卡片里的网站权限、Claude in Chrome 能在 Search 里操作、⇧⌘T 按原样恢复标签页，以及你的修复。",
            new: [
                "网站卡片里的「网站权限」：摄像头、麦克风、位置和通知，每项都可以「询问」「允许」或「阻止」。",
                "在要求验证码的输入框下面，会用 Apple「密码」App 里的验证码。",
                "在「设置 › 浏览」里选择页面翻译成哪种语言。",
                "在「设置 › 浏览」里选定第二个引擎后，Shift-Return 可以用它搜索。",
                "下载的右键菜单里有「复制地址」。",
                "用 Tab 把网站填进地址框后，会显示你之前在那里搜过的内容，只从这台 Mac 读取。",
            ],
            better: [
                "地址框会说明 Return 会去哪里，唤出它的那个键也能把它收回去。",
                "⇧⌘T 会把标签页连同后退和前进历史一起恢复，也会把设置、历史记录和 Search 的其他页面带回来。",
                "给单个网站关掉拦截器，是它卡片里的一个开关。",
                "「标签页显示」设为「字母」时，标签页的字母就在标题旁边。",
                "⌘S 立刻滑出侧栏；标签页很多时，保存书签也不会让窗口停住。",
                "拖动选中的几个标签页之一，会把它们一起带走。",
                "空间的下载文件夹是它菜单里的一个「下载」子菜单。",
            ],
            fixed: [
                "Claude in Chrome 的操作，之前全都失败在「没有可成组的标签页」上。",
                "侧栏展开时重新加载 Discord 会被登出。",
                "当你在本屏的另一个 App 里工作时，电视或第二显示器上的视频会浮出来。",
                "标签页被拖过另一个标签页或一对分屏时，会飘离指针。",
                "已关闭标签页的视频或音乐还在后台继续播。",
                "uBlock Origin Lite 会让 GitLab 一类的页面只画一半。",
                "唤醒的标签页会显示成放大状态；视频退出全屏后窗口会卡住。",
                "还有很多，大多来自你的消息和 pull request。",
            ]
        ),
        Notes(
            version: "1.0.9", date: "2026年11月4日",
            headline: "侧板里的 Claude、一个窗口里的多个身份资料，以及你的修复。",
            new: [
                "和 Arc 一样，把身份资料放进一个窗口，前提是你在「设置 › 空间与固定项」里打开。",
                "下载可以点它的按钮浮出来，或者在侧板里看。",
                "固定项的右键菜单里有「删除」。",
            ],
            better: [
                "你的标签页登录之后，Claude in Chrome 的侧板也是登录状态。",
                "地址建议会匹配页面标题里任意位置的词，还能容忍拼写错。",
                "⌘R 会重新加载窥视窗口里的页面；链接菜单的第一条是「在新标签页中打开链接」。",
                "开着自动浮起时，切换空间会让视频浮出来。",
            ],
            fixed: [
                "「复制图片」立刻复制，而之前遇到大图要等上整整一分钟。",
                "在 macOS 26.3 及更早版本上，Google Docs 和 Sheets 显示清晰。",
                "固定项不会卡在拖动中途；后退滑动之后页面也不会一直偏着。",
                "一直崩溃的页面会停止自我重载，并说明情况。",
                "And many more, most from your messages and pull requests.",
            ]
        ),
        Notes(
            version: "1.0.8", date: "2 November 2026",
            headline: "一打你反馈的修复，以及几件小事。",
            new: [
                "链接的右键菜单里有「在分屏视图中打开链接」。",
                "「关闭下方标签页」就排在「关闭其他标签页」旁边。",
                "「文件 › 将页面存储为…」会把页面存成一个网页归档。",
                "如果你打开它，关掉标签页可以带你回到之前那个。",
            ],
            better: [
                "打字时地址框里会列书签，按名字或网址匹配。",
                "在后台打开的链接会按你点击的顺序排在页面之后。",
                "⌘W 会关掉侧栏里挑中的所有标签页；组里的标签页是收起来而不是关掉。",
                "关掉最后一个窗口会让它的页面休眠，和 Safari、Chrome 一样。",
            ],
            fixed: [
                "在新标签页里打字，不会打几个字母就「嗒」一声停住。",
                "窥视窗口下面的页面不再对指针有反应。",
                "在 macOS 15 上 1Password 不再让 Search 退出；Claude 和 ChatGPT 的侧板、Vimium C 也能用了。",
                "画中画的按钮能带你回到视频；暂停的全屏视频也能响应点击。",
                "And many more, most from your messages and pull requests.",
            ]
        ),
        Notes(
            version: "1.0.7", date: "2026年10月25日",
            headline: "设置变成页面、身份资料、页面翻译、Apple「密码」，以及没有广告的 YouTube。",
            new: [
                "设置、历史记录、下载、书签和密码都在自己的标签页里作为页面打开；设置分成了几段，⌘F 可以找设置项。",
                "身份资料：各自保留自己的空间、登录状态、历史记录和书签，一个窗口一个。",
                "在 Mac 上翻译页面，从右键菜单里；内容不会发到任何地方。",
                "登录框下面会列出 Apple「密码」App 里的密码。",
                "Shield 会拦掉 YouTube 的广告。",
                "当前标签页会显示它所在的网站；普通 http 和长得很像的名字一定会显示出来。",
                "侧板里的网站、只显示图标的侧栏、退出前先询问、按住 ⌘ 时显示标签页编号。",
                "复制干净链接、折叠所有组、把组移到空间、用自己的按键触发 ⌃Tab、在分屏视图中打开 2 个标签页。",
            ],
            better: [
                "更少的开关：分屏视图、标签页组等等直接就有；固定项默认保留它的网站。",
                "可以把标签页拖到固定项上，也能把固定项拖回标签页之间；调整大小的边缘上加了小把手。",
                "切换标签页时，通话会保留摄像头和声音。",
                "阅读模式会保留图片和图表，并跟随浅色和深色。",
            ],
            fixed: [
                "已保存的账号又重新显示在登录框下面了，而且只在真正的登录框里显示。",
                "你允许的网站能拿到你的位置；其他文件夹里文件的链接也能打开。",
                "Norma 和其他扩展的拦截页能正常显示了；扩展的规则不再让页面变空白。",
                "And many more, most from your messages and pull requests.",
            ]
        ),
        Notes(
            version: "1.0.6", date: "2026年10月24日",
            headline: "侧板、可以打开的已拦截弹窗，以及一个月的修复。「新功能」默认关闭，需要你打开；更新后的卡片会提供这个选项。",
            new: [
                "扩展的侧板，和 Chrome 一样：Claude、ChatGPT 或 Sider 的侧板会开在页面旁边，而不是占一个标签页。",
                "因为没有任何点击请求而被拒绝的弹窗，会在标签页标题旁说明，并带「打开」和「始终允许」，和 Safari 一样。",
                "打字时给出搜索引擎的建议，隐私标签页里从不给。",
                "隐私标签页里也能用扩展，每个扩展在「设置 › 扩展」里有自己的开关。",
                "固定项能回到家并保留它的网站，别处的链接在窥视窗口里打开；固定项可以排在所有空间之上。",
                "标签页可以过一会儿自己关掉，你选定的网站可以保持不休眠。",
                "⇧⌘W 关窗口，鼠标侧键切换空间，媒体键能传到页面上。",
                "新标签页在顶部或底部、浮动的 ⌘T、更宽松的标签页，以及深色模式下被压暗的浅色页面。",
                "用 ⌘ 或 ⇧ 点击多选标签页、把页面导出成 PDF，以及从访达里「打开方式」。",
            ],
            better: [
                "页面卡片可以关掉，全屏会铺到边缘。",
                "退出视频全屏现在一步就能完成。",
                "你不在的那些空间里的固定项会休眠，把内存还回来。",
                "书签会在自己的标签页里打开，绝不顶掉固定项的位置。",
                "Claude in Chrome 能登录，并且每次 Search 启动时都会悄悄再登一次。",
                "Stylus 和 Vimium C 能用了。",
            ],
            fixed: [
                "被打开它的页面改写过的弹窗，不再会拿到该网站已保存的密码。",
                "你允许知道位置的网站，现在能拿到位置。",
                "「以全新窗口开始」会保留你的标签页组和命名标签页。",
                "Gmail 的链接只会开一个标签页，不是两个。",
                "当作页面打开的视频文件能播放了。",
                "你 Mac 上文件之间的链接能打开，AI 聊天回答里的链接也可以。",
                "开着分屏视图时，已保存的账号也能显示。",
                "把标签页拖过顶部时，动的是标签页，不是窗口。",
                "And many more, most from your messages and pull requests.",
            ]
        ),
        Notes(
            version: "1.0.5", date: "2026年10月14日",
            headline: "分屏视图、固定行、通知和录屏。「新功能」默认关闭，需要你打开；更新后的卡片会提供这个选项。",
            new: [
                "标签页排在侧边时，页面像一张卡片落在窗口里，和侧栏稍微分开一点。",
                "分屏视图：两个标签页并排。把标签页拖到页面的左边缘或右边缘，在它的菜单里选「在分屏视图中打开」，或者按 ⌥⌘N。",
                "固定行，和 Arc 一样：固定项可以是一行带名字的，落在方块下面，「清除」会关掉它下面的标签页。",
                "网站可以发通知、可以问你的位置，和 Safari 一样，一个网站一个网站地管。",
                "Loom 和其他录屏工具能用了：macOS 每次都会问要共享什么，一个胶囊会说明谁在录制，并带「停止」。",
                "像 Arc 一样，直接从地址框搜某个网站：输入它的名字，再按 Tab。",
                "通行密钥会列在登录框下面，就在已保存密码旁边。",
                "先问你名字、或者只要密码的登录页，现在也会提示你保存的账号。",
                "你 Mac 上的文本替换在页面里也能用，「编辑 › 替换」可以开关它、智能引号和智能破折号。",
                "查找会显示「第 3 项，共 17 项」，标出每一处匹配，还能区分大小写或全词匹配。",
                "下载可以暂停和继续。",
                "「在新标签页中打开链接」会让你留在原地；按住 ⌥ 就会跳过去。",
                "Search 可以以全新窗口开始：保留你的固定标签页、标签页组和命名标签页，上次那些别的一个都不带。",
                "Intel Mac 有自己的安装包。",
            ],
            better: [
                "Search 是按体积来做的，所以这些全都能装进 6.8 MB；像聊天里不断写答案这种一直在变的页面，也能保持流畅。",
                "扩展的弹出窗口会作为小窗口打开，和 Chrome 一样：密码管理器的保险库、一个登录页。",
                "Esc 会关掉你还没用过的新标签页；在新标签页里打的字会等你回来。",
                "Tampermonkey 能从链接装脚本了，SingleFile 又能保存页面了。",
                "标签页组菜单里有「关闭组」，一次 ⇧⌘T 能把整组找回来。",
                "网站卡片里有「在此不浮动视频」。",
                "把 Arc 搬过来会保留它的形状：固定的页面变成固定行，它的文件夹变成命名标签页组。",
                "固定的扩展太多时，不再把侧栏挤出屏幕。",
                "把书签名字清空，它在书签栏上就只剩图标。",
            ],
            fixed: [
                "X 和其他地方的直播视频，不再每隔几秒跳一下。",
                "网站图标会跟着页面走：GitHub 在深色下、聊天的未读数，以及 localhost 的每个端口各自区分。",
                "从 Arc 搬过来的固定项会立刻带上自己的图标。",
                "视频退出全屏后，标签页会回来。",
                "书签列表里的文件夹会整个展开。",
                "在 GitHub 上用通行密钥登录又能用了。",
                "Bitwarden 的通行密钥窗口、它的同步，以及它很窄的弹窗。",
                "游戏里的按键不会再让 Mac 发出「嘟」声。",
                "历史记录会把 localhost:3000 和 localhost:4000 分开。",
                "「复制图片」在 WhatsApp Web 的照片上能用了。",
                "登录 Claude 的扩展能在 claude.ai 上完成。",
                "标签页标题一直在变时，书签菜单里的书签仍然在。",
                "在 macOS 15 上，浮出菜单保留圆角。",
                "第三份认真负责的私下报告带来的安全加固，以及许多更小的修复。",
            ]
        ),
        Notes(
            version: "1.0.4", date: "2026年9月27日",
            headline: "多个窗口，还有很多可探索的。大部分新东西默认关闭，需要你打开；更新后的卡片会提供这个选项。",
            new: [
                "多个窗口。⌘N 会开一个带自己标签页的窗口；把标签页拖出那一行，或者用菜单里的「移到窗口」，它会带着页面按原样搬过去。固定的标签页在每个窗口里都一样。",
                "标签页组，以及右侧的侧栏。",
                "⌃Tab 会把最近的标签页以图片形式列出，最新的在前：快速按一下 ⌃Tab 就回到你刚才那个。",
                "在「设置 › 快捷键」里写你自己的快捷键。",
                "下载进行时会显示出来：其他按钮旁边有个小圆圈在填满，访达和程序坞也会显示进度。那个按钮可以一直留着。",
                "从 Firefox、Zen、Helium、Comet、Opera、Chrome 的其他频道和 Arc 搬东西过来，包括它的空间和固定标签页；也可以从导出的文件导入。",
                "网站快捷方式：搜索前加一个你自己的词，就会送到那个网站，比如 yt cats 送到 YouTube。",
                "书签按你排的顺序显示、可以建自己的文件夹，添加书签时有卡片可以给它命名。",
                "视频可以等你点一下再播，每个网站可以按你定的缩放比例打开。",
                "双击固定的标签页，会带它回到当初固定的那个页面。",
                "按住后退或前进的滑动，可以从历史记录里挑一页。",
            ],
            better: [
                "滚动对窗口的负担小得多，还在加载的标签页也不再一直占着 Mac。",
                "链接去哪、「⇧ 点击」窥视链接、把浮动视频甩到角落，现在都默认开着。",
                "标签页管理器和其他扩展能看到每个窗口里的每个标签页。",
                "「窗口 › 移动与调整大小」和 Mac 的平铺能和 Search 的窗口配合。",
                "⌘K 总是会打开你的标签页列表，不管当前是什么页面。",
            ],
            fixed: [
                "⌘← 和 ⌘→ 又能后退和前进了。",
                "从 Notion 和其他 App 点链接，会把 Search 提到最前面。",
                "开发服务器打印出来的地址，比如 0.0.0.0:3000，能打开。",
                "你退出时有哪些标签页，回来就是哪些。",
                "用 ⌘S 收起标签页栏之后，× 也能关掉标签页。",
                "1Password、Bitwarden、NordPass、Passbolt、iCloud 密码和 Claude 扩展各自的修复。",
                "以及许多更小的修复。",
            ]
        ),
        Notes(
            version: "1.0.3", date: "2026年9月24日",
            headline: "安全，以及鼠标滚轮。",
            new: [
                "复制已保存的密码需要 Touch ID。",
            ],
            better: [
                "在 x.com 一类页面上，鼠标滚轮又能顺滑滚动了。",
                "历史记录立刻打开。",
                "切换空间时音乐继续播。",
                "弹窗需要点击才能打开。",
            ],
            fixed: [
                "这周审查里发现的漏洞：扩展能读它自己文件夹之外的文件；页面或广告能不询问就打开另一个 App。",
                "Bitwarden 能登录自建服务器；扩展弹窗能听到它们开着时发生的变化。",
                "从「邮件」点链接会把 Search 提到最前面；全屏视频不再变黑。",
                "你的扩展在下次更新时，可能各自会再申请一次权限。",
            ]
        ),
        Notes(
            version: "1.0.2", date: "24 September 2026",
            headline: "通行密钥、密码管理器和 Google。",
            new: [
                "网站的通行密钥按钮会唤起 Mac 自己的通行密钥面板：Touch ID、你的 iPhone、安全密钥。",
                "Search 可以当 Mac 的默认浏览器。",
                "每一项都要你在设置里打开才生效：书签栏、「⇧ 点击」窥视链接、跟着你换 App 的视频、120 Hz 的页面，以及链接去哪里。",
                "静音标签页、共享页面、把链接复制成 Markdown、鼠标的前进后退键，以及顶部横栏里的空间。",
            ],
            better: [
                "打开更快，新标签页大约 10 毫秒。",
                "页面看不到 Safari 不会给它们看的任何东西；已保存的密码只在它自己的网站上提示。",
            ],
            fixed: [
                "1Password、Bitwarden 和 Proton Pass。",
                "如果更新后通行密钥仍然失败，把 Mac 重启一次。",
            ]
        ),
        Notes(
            version: "1.0.1", date: "2026年9月23日",
            headline: "第一次更新，由一天里你的回复和 pull request 组成。",
            new: [
                "每一项都要你在设置里打开才生效：空间、指针触到边缘才出现的侧栏，以及你选的搜索引擎。",
                "⌘S 把侧栏收起来，中键点击关掉标签页，标签页可以改名，网页检查器在「显示」菜单里。",
            ],
            better: [],
            fixed: [
                "Search 在 macOS 14 上又能打开了。",
                "装了 iCloud 密码之后，登录 Google 不再一遍遍重新加载页面。",
                "每种键盘布局下的 ⌘1–⌘9、表单字段之间用 Tab、拖动标签页、沿顶部双击铺满屏幕，以及打字时 Mac 的「嘟」声。",
            ]
        ),
        Notes(
            version: "1.0", date: "23 September 2026",
            headline: "第一个版本。一个不挡路的 Mac 浏览器。",
            new: [
                "标签页可以排成一行或排在侧边，固定的标签页会留在原位，地址和搜索共用一个输入框。",
                "广告在加载前就被拦掉；密码和通行密钥放在你的钥匙串里。",
                "页面上的任何东西都能隐藏；文章能在阅读模式里打开，视频能浮动。",
                "从 Chrome 应用店装的 Chrome 扩展，需要 macOS 15.4 或更新版本。",
                "半小时没看的标签页会休眠，把内存还回来。",
                "它跑在 macOS 自带的引擎上，只有 2.9 MB。",
            ],
            better: [],
            fixed: []
        ),
    ]
}

/// The card after an update, as simple as it can be (Drice, 28 Nov 2026:
/// it must not list what is new, the details live in Settings › What's
/// New): that Search was updated, one line, and the email box, in plain
/// view, for whoever hasn't left an email yet. Close, and a quiet way to
/// Settings › What's New.
struct WhatsNewCard: View {
    let release: WhatsNew.Release
    let close: () -> Void
    /// Settings › What's New.
    let settings: () -> Void
    /// A link from the card (the privacy page), opened in a tab.
    var open: (URL) -> Void = { NSWorkspace.shared.open($0) }
    /// For pictures: the email block's state, and whether it is offered
    /// whatever this Mac remembers.
    var optInStart: OptInForm.Phase = .idle
    var optInEmail = ""
    var optInForced: Bool? = nil
    /// Where "Don't show this after updates" is kept.
    @ObservedObject var prefs: Preferences = Shared.prefs

    /// The words on the card, short on purpose (WhatsNewTests holds them).
    static let title = "Search 已是最新版本"
    static let stopLabel = "更新后不再显示"
    static let lines = ["A few small improvements and fixes.", "New: addresses like umbrel.local now open."]

    /// The email block (OptIn.swift), read once as the card opens: offered
    /// on one card only (OptIn.cardOffers), and kept after an email is
    /// given, for its thanks.
    @State private var offering: Bool?
    @ObservedObject private var reach = OptIn.Reach.shared

    /// Left off while the Mac is offline, where a press could only fail.
    private var showsOptIn: Bool { (optInForced ?? offering ?? OptIn.cardOffers()) && (optInForced != nil || reach.online) }

    var body: some View {
        Plate(Self.title, width: 420, close: close) {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(Self.lines, id: \.self) { line in
                        Text(line)
                            .font(.system(size: 13))
                            .foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                if showsOptIn {
                    OptInBlock(source: .whatsNew, open: open, start: optInStart, startEmail: optInEmail)
                }
            }
        } foot: {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    Button("查看更新内容", action: settings)
                        .buttonStyle(.plain)
                        .font(.system(size: 12))
                        .foregroundStyle(Palette.muted)
                        .accessibilityLabel("在设置中查看更改内容")
                    Spacer()
                    Pill("关闭", filled: true, action: close)
                        .keyboardShortcut(.defaultAction)
                        .accessibilityLabel("关闭")
                }
                Button { prefs.updateNote.toggle() } label: {
                    HStack(spacing: 6) {
                        Image(systemName: prefs.updateNote ? "square" : "checkmark.square.fill")
                            .font(.system(size: 12))
                        Text(Self.stopLabel)
                            .font(.system(size: 11.5))
                    }
                    .foregroundStyle(Palette.muted)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Self.stopLabel)
                .accessibilityValue(prefs.updateNote ? "关" : "开")
                .accessibilityAddTraits(.isButton)
            }
        }
        .onExitCommand(perform: close)
        .onAppear {
            if offering == nil { offering = OptIn.cardOffers() }
            // Seen once is enough: the next version's card leaves it out.
            if optInForced == nil, showsOptIn { OptIn.markShown() }
        }
    }
}

/// The highlights, one per row: a small symbol, a bold title and one
/// sentence. The card and Settings › What's New draw the same list.
struct HighlightList: View {
    let highlights: [WhatsNew.Highlight]

    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            ForEach(highlights, id: \.title) { item in
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: item.symbol)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundStyle(Palette.muted)
                        .frame(width: 22, height: 22)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.title)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Palette.ink)
                        Text(item.text)
                            .font(.system(size: 12))
                            .foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("\(item.title). \(item.text)")
            }
        }
    }
}

/// Every version's notes, newest first: Settings › About › What's New…
struct ReleaseNotesPanel: View {
    let close: () -> Void

    var body: some View {
        Plate("新功能", width: 560, close: close) {
            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    Text("以下为原版 Search 各版本的更新说明，正文保留英文原文。")
                        .font(.system(size: 11.5))
                        .foregroundStyle(Palette.muted)
                    ForEach(WhatsNew.notes, id: \.version) { note in
                        version(note)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .textSelection(.enabled)
            }
            .listHeight(480)
        }
    }

    private func version(_ note: WhatsNew.Notes) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("Search \(note.version)")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Palette.ink)
                if !note.date.isEmpty {
                    Text(note.date)
                        .font(.system(size: 12))
                        .foregroundStyle(Palette.faint)
                }
            }
            Text(note.headline)
                .font(.system(size: 13))
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            list("新增", note.new)
            list("改进", note.better)
            list("修复", note.fixed)
        }
    }

    @ViewBuilder
    private func list(_ title: String, _ lines: [String]) -> some View {
        if !lines.isEmpty {
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(Palette.muted)
                ForEach(lines, id: \.self) { line in
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text("•").foregroundStyle(Palette.faint)
                        Text(line)
                            .foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .font(.system(size: 12.5))
                }
            }
        }
    }
}
