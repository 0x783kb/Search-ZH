import SwiftUI

// Every line of Settings, written down once.
//
// Settings › each section draws its groups from this list, and the ⌘F
// "查找设置" field filters the same list, so a setting can't be on a
// page and missing from the search, or the other way round. Each line says
// which keys it reads and writes (the bench's `settings` verb answers with
// them, see Tests/settings_layout.py). The controls themselves are drawn in
// Settings.swift; what a merged control does to the old keys is here, on
// Preferences, so the switch and the bench write the same thing.

/// A titled group inside a section: a small heading with its icon, then
/// its rows in one card.
struct SettingsGroup: Identifiable {
    let id: String
    let page: SettingsPanel.Page
    let title: String
    let icon: String
}

/// One row of Settings.
struct SettingsItem: Identifiable {
    enum Kind {
        /// A control on the right of the row.
        case control
        /// A control wide enough to go under the words (pictures, long
        /// segmented choices).
        case wide
        /// No control: a feature that is always there, said so plainly.
        /// Only shown by the find field.
        case note
    }

    let id: String
    let group: String
    let icon: String
    let title: String
    /// One short line, under ~90 characters.
    let detail: String
    /// The rest of the story, behind the (i).
    var more: String? = nil
    /// The defaults keys the row reads and writes.
    var keys: [String] = []
    /// Other words someone might type for it.
    var words: [String] = []
    var kind: Kind = .control
    /// The row that makes this one count. It stands at the same level as
    /// every other row, and is only there while that one makes it count
    /// (see SettingsIndex.applies).
    var parent: String? = nil
    /// Only the find field shows it (moved to a menu, or always on).
    var findOnly = false
    /// Under its page's Advanced, folded away until opened (idea 1259):
    /// a rare power-user switch, kept but out of the way.
    var advanced = false
    /// One of the lines of a row that holds several (Settings draws it
    /// there, with its own control, not as a row of its own). The find
    /// field still shows it alone.
    var within: String? = nil

    var page: SettingsPanel.Page { SettingsIndex.group(group)?.page ?? .general }
}

enum SettingsIndex {
    // MARK: - groups

    static let groups: [SettingsGroup] = [
        .init(id: "browser", page: .general, title: "你的浏览器", icon: "globe.desk"),
        .init(id: "devices", page: .general, title: "同步与其他设备", icon: "icloud"),
        .init(id: "downloads", page: .general, title: "下载", icon: "arrow.down.circle"),

        .init(id: "theme", page: .appearance, title: "浅色与深色", icon: "circle.lefthalf.filled"),
        .init(id: "window", page: .appearance, title: "窗口", icon: "macwindow"),
        .init(id: "tablook", page: .appearance, title: "标签页", icon: "textformat.size"),
        .init(id: "motion", page: .appearance, title: "动态效果", icon: "wind"),

        .init(id: "themes", page: .themes, title: "起始页背景", icon: "photo.artframe"),

        .init(id: "newtabs", page: .tabs, title: "新标签页", icon: "plus.square"),
        .init(id: "closing", page: .tabs, title: "关闭与切换", icon: "xmark.square"),
        .init(id: "memory", page: .tabs, title: "内存", icon: "moon.zzz"),
        .init(id: "tabbar", page: .tabs, title: "标签栏中", icon: "number"),
        .init(id: "tabwindows", page: .tabs, title: "窗口", icon: "macwindow.on.rectangle"),

        .init(id: "search", page: .browsing, title: "搜索", icon: "magnifyingglass"),
        .init(id: "links", page: .browsing, title: "链接", icon: "link"),
        .init(id: "reading", page: .browsing, title: "阅读模式", icon: "doc.plaintext"),
        .init(id: "video", page: .browsing, title: "视频", icon: "play.rectangle"),
        .init(id: "pages", page: .browsing, title: "页面", icon: "doc.richtext"),

        .init(id: "arc", page: .spaces, title: "从 Arc 迁移？", icon: "arrow.down.forward.square"),
        .init(id: "spaces", page: .spaces, title: "空间与配置文件", icon: "rectangle.3.group"),
        .init(id: "pins", page: .spaces, title: "固定项", icon: "pin"),
        .init(id: "opening", page: .spaces, title: "打开与启动", icon: "command"),

        .init(id: "passwords", page: .passwords, title: "你的密码", icon: "key"),
        .init(id: "apple", page: .passwords, title: "Apple 密码", icon: "lock.rectangle.stack"),
        .init(id: "forms", page: .passwords, title: "填写表单", icon: "character.cursor.ibeam"),

        .init(id: "blocking", page: .privacy, title: "拦截", icon: "shield"),
        .init(id: "permissions", page: .privacy, title: "网站权限", icon: "checkmark.shield"),
        .init(id: "clear", page: .privacy, title: "清除", icon: "trash"),

        .init(id: "shortcuts", page: .keyboard, title: "快捷键", icon: "command"),
        .init(id: "mouse", page: .keyboard, title: "鼠标与触控板", icon: "computermouse"),
        .init(id: "anywhere", page: .keyboard, title: "任意应用中", icon: "macwindow.on.rectangle"),

        .init(id: "updates", page: .about, title: "更新", icon: "arrow.triangle.2.circlepath"),
        .init(id: "news", page: .about, title: "邮件资讯", icon: "envelope.open"),
        .init(id: "developer", page: .about, title: "开发者", icon: "hammer"),

        // Drawn by ExtensionsPage itself; here so the find field reaches it.
        .init(id: "extensions", page: .extensions, title: "已安装", icon: "puzzlepiece.extension"),
    ]

    static func group(_ id: String) -> SettingsGroup? { groups.first { $0.id == id } }
    static func groups(of page: SettingsPanel.Page) -> [SettingsGroup] { groups.filter { $0.page == page } }
    static func items(in group: String) -> [SettingsItem] {
        items.filter { $0.group == group && !$0.findOnly && !$0.advanced && $0.within == nil }
    }
    /// The rows under a page's Advanced, in the order of its groups.
    static func advanced(of page: SettingsPanel.Page) -> [SettingsItem] {
        groups(of: page).flatMap { group in
            items.filter { $0.group == group.id && $0.advanced && !$0.findOnly && $0.within == nil }
        }
    }
    /// The lines of a row that holds several.
    static func lines(of row: String) -> [SettingsItem] { items.filter { $0.within == row } }
    /// The find field's results with no line drawn twice. A line whose row
    /// was found too is left out, since the row shows it underneath. The
    /// exception is a line that doesn't apply right now: its row hides it,
    /// so it stays in the results on its own, dimmed.
    @MainActor static func drawnOnce(_ found: [SettingsItem], _ prefs: Preferences) -> [SettingsItem] {
        let ids = Set(found.map(\.id))
        return found.filter { line in
            guard let row = line.within, ids.contains(row) else { return true }
            return !applies(line, prefs)
        }
    }
    /// Every row a page draws, Advanced included: what the cut in half
    /// of 27 Nov 2026 counted.
    static var drawn: [SettingsItem] { items.filter { !$0.findOnly && $0.within == nil } }

    // MARK: - rows

    static let items: [SettingsItem] = ([
        // General
        .init(id: "general.default", group: "browser", icon: "link.badge.plus",
              title: "打开来自其他应用的链接", detail: "让邮件、Slack 等应用把链接发给 Search 打开",
              words: ["default browser"]),
        .init(id: "mail.webmail", group: "browser", icon: "envelope",
              title: "邮件链接打开方式", detail: "在标签页里用 Gmail 或其他网页邮箱写信，而不是打开邮件应用",
              more: "在页面里点开的邮件（mailto:）链接，会在旁边的新标签页中打开网页邮箱的写信窗口，并已填好收件人、主题和正文。从无痕标签页点开也一样，会转到你已登录的普通标签页。一旦让 Search 接管邮件链接，其他应用发来的链接和「发送反馈」也会走这里。",
              keys: ["mail.webmail"], words: ["email", "mailto", "gmail", "mail", "outlook", "fastmail", "proton", "webmail", "compose"]),
        .init(id: "mail.default", group: "browser", icon: "envelope.badge",
              title: "让 Search 打开邮件链接", detail: "这样其他应用发来的链接也会打开你的网页邮箱",
              more: "macOS 会向你确认。想恢复原样，在「邮件 › 设置 › 通用 › 默认邮件阅读器」里另选一个应用即可。",
              words: ["email", "mailto", "gmail", "mail", "default email", "handler"], parent: "mail.webmail"),
        .init(id: "general.import", group: "browser", icon: "square.and.arrow.down.on.square",
              title: "迁移数据", detail: "从其他浏览器导入书签、历史记录、密码和扩展",
              more: "可从这台 Mac 上的其他浏览器导入，也可从它导出的文件导入。所有数据都不会离开你的 Mac。",
              words: ["import", "chrome", "safari", "arc", "migrate"]),
        .init(id: "general.exportSpaces", group: "browser", icon: "square.and.arrow.up.on.square",
              title: "导出空间", detail: "把每个空间及其固定项、文件夹和打开的标签页导出为文件",
              more: "可导出任何浏览器都能导入的书签文件——每个空间一个文件夹，里面有它的固定项、文件夹，打开过的标签页则单独放一个文件夹；也可导出 Search 自己的空间文件，它保留颜色和图标，日后可通过「迁移数据 › 文件…」导回。也可在「文件 › 导出空间…」中操作。",
              words: ["export", "backup", "spaces", "pins", "bookmarks", "html", "save", "leave", "moving"], findOnly: true),
        .init(id: "general.exportBookmarks", group: "browser", icon: "square.and.arrow.up",
              title: "导出书签", detail: "把某个配置文件的同书签导出为任何浏览器都能导入的文件",
              more: "导出为所有浏览器都能导入的书签文件（.html），内容取自当前窗口的配置文件，一个配置文件一个文件。用其他工具整理后，可通过「迁移数据 › 文件…」再导回，旁边还有「替换书签…」可覆盖原书签。也可在「文件 › 导出书签…」中操作。",
              words: ["export", "backup", "bookmarks", "html", "netscape", "save", "leave", "moving"], findOnly: true),
        .init(id: "icloud", group: "devices", icon: "icloud",
              title: "通过 iCloud 同步", detail: "让你的 iPhone 和其他 Mac 上的标签页、固定项、空间和书签保持一致",
              more: "通过你自己的 iCloud 传输，端到端加密：你 iPhone 和其他 Mac 上的 Search 能看到这台 Mac 打开的标签页（在历史记录里、在地址栏里，显示为「你其他设备上的标签页」），并共享它的固定项、空间、书签、搜索引擎和外观。无痕标签页永远不会同步，历史记录、密码、Cookie 和登录状态也不会。新建的 Search 在离开欢迎页后默认开启（开关就在欢迎页上，可先关掉）；此前就在用的 Search 则默认关闭，直到你手动打开。关闭期间不会有任何数据离开这台 Mac。这是与 iPhone 同步的正路。如果同时开着「通过文件夹同步 Mac」，这台 Mac 会在两者之间转递固定项、空间、书签和设置：这样，你的 iPhone 和另一台登录不同 iCloud 账号的 Mac 也能借此共享。",
              keys: ["icloud.sync"], words: ["sync", "icloud", "iphone", "ios", "cloudkit", "other devices", "devices", "icloud tabs", "tabs on other devices", "handoff", "cloudkit sync", "iphone sync"]),
        .init(id: "icloud.erase", group: "devices", icon: "trash",
              title: "从 iCloud 删除 Search 的数据", detail: "对所有设备生效。各设备上已有的内容会保留，此处的同步会关闭",
              words: ["icloud", "delete", "erase", "remove", "sync"], parent: "icloud"),
        .init(id: "handoff", group: "devices", icon: "iphone.and.arrow.forward",
              title: "接力到你的 iPhone 和 iPad", detail: "当前页面会像 Safari 那样出现在它们的应用切换器里",
              more: "也会出现在你其他 Mac 的 Dock 末端。macOS 会把地址送到登录了你 Apple 账号、且开启了接力的设备上（在 Mac 上设置于「系统设置 › 通用 › 隔空投送与接力」）。无痕标签页，以及已退出其他同步的空间，永远不会参与。当 Search 是默认浏览器时，从 iPhone 接力过来的页面会在这里打开。",
              keys: ["handoff"], words: ["handoff", "continuity", "iphone", "ipad", "devices", "app switcher", "multitasking"]),
        .init(id: "sync", group: "devices", icon: "folder.badge.gearshape",
              title: "通过文件夹同步 Mac", detail: "用你选定的文件夹让其他 Mac 保持一致。仅限 Mac",
              more: "这是「通过 iCloud 同步」之前的老办法：不涉及 iPhone，也不同步打开的标签页，但也不需要 iCloud，而且涵盖每一个配置文件，不只「个人」。选一个你的 Mac 之间共享的文件夹（比如 Dropbox 或 iCloud 云盘里的），在每台 Mac 的 Search 里用同一个文件夹打开它。历史记录、密码、Cookie、登录状态和打开的标签页永远不会同步。不需要账号也不需要服务器：只有那个文件夹里的几个小文件。若同时开着「通过 iCloud 同步」，这台 Mac 会在两者之间转递固定项、空间、书签和设置，这样登录另一个 iCloud 账号的 Mac 也能借它联系上你的 iPhone（打开的标签页仍由 iCloud 负责）。",
              keys: ["sync.folder"], words: ["sync", "folder", "dropbox", "icloud drive", "other mac", "devices", "mac", "profiles", "legacy", "older"], advanced: true),
        .init(id: "quit.confirm", group: "browser", icon: "power",
              title: "退出前确认", detail: "在 ⌘Q 或「退出 Search」关闭浏览器之前先询问",
              keys: ["quit.confirm"], words: ["quit", "cmd q"], advanced: true),
        .init(id: "downloads.folder", group: "downloads", icon: "folder",
              title: "保存位置", detail: "", keys: ["downloads"], words: ["download folder", "profile"]),
        .init(id: "downloads.ask", group: "downloads", icon: "questionmark.folder",
              title: "每次询问保存位置", detail: "每个下载都弹出保存面板",
              keys: ["downloads.ask"]),
        .init(id: "downloads.extras", group: "downloads", icon: "arrow.down.to.line",
              title: "下载与本地文件", detail: "下载按钮、截图和 Markdown 预览",
              kind: .wide, advanced: true),
        .init(id: "markdown.local", group: "downloads", icon: "doc.plaintext",
              title: "预览并编辑 Markdown 文件", detail: "在文档标签页里打开本地的 .md 和 .markdown 文件",
              more: "编辑内容会留在标签页里，直到你保存。关闭此项后，从下一个打开或重新载入的文件生效。",
              keys: ["markdown.local"], words: ["markdown", "editor", "local files", "preview"], advanced: true, within: "downloads.extras"),
        .init(id: "downloads.button", group: "downloads", icon: "arrow.down.to.line",
              title: "始终显示下载按钮", detail: "关闭时只在有文件下载时显示",
              keys: ["downloads.button"], advanced: true, within: "downloads.extras"),
        .init(id: "downloads.screenshots", group: "downloads", icon: "camera.viewfinder",
              title: "在下载列表中显示截图", detail: "用 ⇧⌘3、⇧⌘4 或 ⇧⌘5 截的图会出现在列表里，可直接拖到页面上",
              more: "Search 会监视你 Mac 保存截图的文件夹（默认是桌面，除非你在 ⇧⌘5 › 选项 里另选了），每张新截图保存后都会列出。已有的旧文件不会列出，文件始终留在原位，也不会有任何数据离开你的 Mac。macOS 可能会询问一次是否允许 Search 查看该文件夹。",
              keys: [Screenshots.key],
              words: ["screenshot", "screen shot", "capture", "library", "arc", "desktop", "drag", "upload", "image"], advanced: true, within: "downloads.extras"),
        .init(id: "downloads.icons", group: "downloads", icon: "folder",
              title: "下载按钮使用图标", detail: "「在访达中显示」「继续」和「移除」分别显示为文件夹、▶ 和红色 ✕",
              keys: ["downloads.icons"], words: ["show in finder", "resume", "play", "remove", "icon", "icons", "x", "cross", "delete", "buttons", "symbols"], advanced: true, within: "downloads.extras"),
        .init(id: "downloads.open", group: "downloads", icon: "tray.and.arrow.down",
              title: "打开下载列表", detail: "可从下载按钮、⇧⌘J 和「历史记录 › 下载」打开",
              more: "可开在标签页里，也可作为侧边面板的卡片浮在下载按钮旁，或显示在页面旁边的侧边面板中。",
              keys: ["downloads.open"], words: ["downloads window", "popover", "side panel"], advanced: true),

        // Themes
        .init(id: "home.theme", group: "themes", icon: "photo.artframe",
              title: "起始页背景", detail: "给空白标签页上色：纯色、渐变或你自己的图片",
              more: "默认关闭。只绘制一次并缓存，浏览时几乎不耗资源，且只在空白标签页显示。你选的图片会复制到 Search 内部；不会有任何数据离开你的 Mac。",
              keys: ["home.theme", "home.theme.image", "home.tuning", "home.theme.behindSidebar"],
              words: ["themes", "wallpaper", "background", "gradient", "colour", "color", "solid", "new tab", "image", "picture", "photo", "sidebar", "behind", "tab bar", "translucent"],
              kind: .wide),

        // Appearance
        .init(id: "look", group: "theme", icon: "circle.lefthalf.filled",
              title: "外观", detail: "浅色、深色，或跟随 Mac 当前的设置。网页也会跟着变",
              keys: ["look"], words: ["dark mode", "light mode", "theme", "system"], kind: .wide),
        .init(id: "pages.dusk", group: "theme", icon: "moon",
              title: "把仍为浅色的网页也变暗", detail: "没有自带深色外观的网页也会一并变暗",
              more: "本身就有深色外观的网站会自然跟随。⇧⌘D 切换当前网站，⌥⇧⌘D 在全局暂停。",
              keys: ["pages.dusk"], words: ["dark", "dusk", "night"], parent: "look"),
        .init(id: "inspector.colors", group: "theme", icon: "hammer",
              title: "网页检查器", detail: "采用与 Chrome 相同的配色，即使 Search 是浅色也保持深色",
              kind: .wide, advanced: true),
        .init(id: "inspector.chrome", group: "theme", icon: "paintpalette",
              title: "网页检查器使用 Chrome 配色",
              detail: "扁平的标签条，行与代码也用 DevTools 的配色",
              more: "关闭后，检查器保持它原本的样子。各面板与工具仍是网页检查器自己的。",
              keys: ["inspector.chrome"], words: ["devtools", "inspect", "console", "chrome"], advanced: true, within: "inspector.colors"),
        .init(id: "inspector.dark", group: "theme", icon: "moon.stars",
              title: "让网页检查器保持深色", detail: "Search 用浅色时，这些工具仍保持深色",
              more: "关闭后，跟随「外观」。若开启了 Chrome 配色，它也同样跟随这里。",
              keys: ["inspector.dark"], words: ["devtools", "inspect", "console", "dark"], advanced: true, within: "inspector.colors"),
        .init(id: "tabs.layout", group: "window", icon: "sidebar.left",
              title: "标签页", detail: "横向排在窗口顶部、竖向排在侧边成列，或只显示图标",
              more: "只显示图标时，每个标签页的图标构成一条窄列，标题放在悬浮提示里。指针划过时不会展开。",
              keys: ["sidebar", "sidebar.position", "sidebar.icons"],
              words: ["sidebar", "vertical tabs", "column", "left", "right", "top", "tab bar", "position",
                      "icons only", "compact", "collapsed", "narrow", "favicons"], kind: .wide),
        .init(id: "sidebar.icons.crossMiddle", group: "window", icon: "xmark.circle",
              title: "关闭按钮居中在图标上", detail: "仅图标模式：指针移到当前标签页上时，图标中央直接显示一个大 ×",
              more: "点它即可关闭标签页，比角落那个小 × 更好点。关闭后，× 会在片刻后出现在磁贴角落，点中央则打开地址。",
              keys: ["sidebar.icons.crossMiddle"], words: ["close button", "close tab", "x", "cross", "centre", "center", "middle", "icons only", "accessibility", "bigger", "hover"], within: "tabs.layout"),
        .init(id: "sidebar.hides", group: "window", icon: "sidebar.squares.left",
              title: "隐藏侧边栏，指针到边缘时才出现", detail: "页面占满整个窗口；用 ⌘S 把标签页唤出",
              keys: ["sidebar.hides"], words: ["auto hide", "sidebar"], parent: "tabs.layout"),
        .init(id: "window.column", group: "window", icon: "sidebar.left",
              title: "侧边栏", detail: "它如何折叠滑动、有哪些按钮，以及全屏时的卡片",
              kind: .wide, advanced: true),
        .init(id: "sidebar.slides", group: "window", icon: "rectangle.lefthalf.inset.filled.arrow.left",
              title: "侧边栏滑入滑出", detail: "用 ⌘S 或从窗口边缘唤出、收起侧边栏时，滑动更柔和",
              more: "若在「系统设置 › 辅助功能 › 显示」中开启了「减弱动态效果」，侧边栏会改为淡入淡出。开启「减弱动画」则立即出现、立即消失。",
              keys: [Motion.slidesKey], words: ["animation", "animate", "smooth", "slide", "sidebar", "arc"], advanced: true, within: "window.column"),
        .init(id: "sidebar.foldIcons", group: "window", icon: "arrow.down.right.and.arrow.up.left",
              title: "⌘S 将侧边栏折叠为仅图标", detail: "标签页以窄窄一列图标的形式保留在视野里；再按 ⌘S 恢复标题",
              more: "关闭后，⌘S 会直接隐藏侧边栏，页面占满整个窗口。开启后，把指针顶到窗口边缘，图标会带着标题浮在页面上——除非同时开启了「只用 ⌘S 唤回折叠的侧边栏」。",
              keys: ["sidebar.foldIcons"], words: ["collapse", "collapsed", "compact", "narrow", "hide sidebar", "icons only", "favicons"], advanced: true, within: "window.column"),
        .init(id: "sidebar.foldStays", group: "window", icon: "hand.raised",
              title: "只用 ⌘S 唤回折叠的侧边栏", detail: "指针到窗口边缘时，不会让 ⌘S 折叠的侧边栏展开",
              more: "关闭后，把指针顶到窗口边缘、或快速掠过边缘，都会让折叠的侧边栏浮到页面上，与 Arc 一样。而对于隐藏到指针靠近才出现的侧边栏，仍然从边缘唤出。",
              keys: ["sidebar.foldStays"], words: ["hover", "edge", "peek", "hide sidebar", "auto show", "sidebar", "arc", "shortcut"], advanced: true, within: "window.column"),
        .init(id: "fold.saysOpenedBehind", group: "window", icon: "text.bubble",
              title: "链接在折叠侧边栏后方打开时给出提示", detail: "窗口底部显示「已在新标签页中打开」；点击即可前往该标签页",
              keys: ["fold.saysOpenedBehind"], words: ["opened in a new tab", "notice", "toast", "background tab", "cmd click", "folded", "hidden sidebar", "arc"], advanced: true, within: "window.column"),
        .init(id: "fold.loadingLine", group: "window", icon: "slider.horizontal.below.rectangle",
              title: "页面顶部的加载进度线", detail: "用一条细线显示页面加载到什么程度",
              more: "无论标签页在侧边、在顶部还是折叠起来，页面顶部都会有一条线，随加载进度延伸，加载完即消失。关闭后，只有标签页上的环形进度提示正在加载。",
              keys: ["fold.loadingLine"], words: ["loading", "progress", "line", "bar", "spinner", "indicator", "load", "hidden sidebar", "folded", "arc"]),
        .init(id: "layout.cards", group: "window", icon: "rectangle.inset.filled",
              title: "页面以卡片形式呈现", detail: "页面四周留出一点空间，边角圆润",
              more: "关闭后，页面贴着窗口边缘，侧边栏为白色、带一条细线。",
              keys: ["layout.cards"], words: ["edge to edge", "rounded", "margin"], kind: .wide, parent: "tabs.layout"),
        .init(id: "layout.cardsFullScreen", group: "window", icon: "arrow.up.left.and.arrow.down.right",
              title: "全屏时保留卡片", detail: "关闭后，窗口占满屏幕时页面会铺到边缘",
              keys: ["layout.cardsFullScreen"], words: ["full screen", "fullscreen", "card", "margin", "rounded", "zen", "arc"], advanced: true, within: "window.column"),
        .init(id: "sidebar.floating", group: "window", icon: "sidebar.left",
              title: "把隐藏的侧边栏浮成卡片", detail: "在铺满边缘的模式下，折叠或隐藏时侧边栏以圆角浮层呈现",
              keys: ["sidebar.floating"], words: ["floating", "island", "card", "edge to edge", "rounded", "sidebar", "folded", "hidden"], advanced: true, within: "window.column"),
        .init(id: "window.squareFolded", group: "window", icon: "square",
              title: "侧边栏折叠时窗口用直角", detail: "⌘S 折叠侧边栏时窗口也随之变直角，还原时再变回圆角",
              keys: ["window.squareFolded"], words: ["corners", "corner radius", "rounded", "square", "edge to edge", "edgeless", "hide sidebar", "fold"], advanced: true, within: "window.column"),
        .init(id: "window.lightsFullScreen", group: "window", icon: "circle.grid.3x3.circle",
              title: "全屏时窗口按钮留在标签页旁", detail: "不必把指针移到顶部就能关闭和退出全屏",
              more: "窗口占满屏幕时，那三个按钮仍待在窗口里的位置——侧边栏角落，或顶部标签页之前。屏幕顶部的菜单栏仍会下拉。",
              keys: ["window.lightsFullScreen"], words: ["traffic lights", "window buttons", "close", "full screen", "fullscreen", "exit full screen", "red yellow green"], advanced: true, within: "window.column"),
        .init(id: "window.menuBarOver", group: "window", icon: "menubar.rectangle",
              title: "全屏时菜单栏浮在页面上方", detail: "菜单栏下拉时页面保持不动，而不是跟着一起下移",
              more: "关闭后，标签页、工具栏和页面会随屏幕顶部菜单栏的出现一起下移，与 Safari、Chrome 一样。开启后，菜单栏浮在它们之上，与 1.0.17 之前相同。",
              keys: ["window.menuBarOver"], words: ["menu bar", "full screen", "fullscreen", "overlay", "over", "shift", "move", "push", "jump", "top bar", "hover", "reveal"], advanced: true, within: "window.column"),
        .init(id: "window.top", group: "window", icon: "rectangle.topthird.inset.filled",
              title: "标签页排在顶部", detail: "后退、前进和重新载入在左侧，标签栏更矮",
              kind: .wide, advanced: true),
        .init(id: "toolbar.left", group: "window", icon: "arrow.left.arrow.right",
              title: "后退、前进和重新载入在左侧", detail: "紧挨窗口按钮，排在标签页之前",
              keys: ["toolbar.left"], words: ["toolbar", "buttons", "navigation"], advanced: true, within: "window.top"),
        .init(id: "tabs.compact", group: "window", icon: "rectangle.compress.vertical",
              title: "更矮的标签栏", detail: "标签页上下只留几点空隙，给页面更多空间",
              keys: ["tabs.compact"], words: ["compact", "slim", "thin", "height", "padding", "tab bar", "toolbar"], advanced: true, within: "window.top"),
        .init(id: "address.shown", group: "window", icon: "link",
              title: "始终显示地址栏", detail: "页面完整网址始终可见，随时可输入",
              keys: ["address.shown"], words: ["address bar", "url", "location", "url bar", "omnibox", "full address", "full url", "https", "protocol", "url field", "address field", "sidebar"]),
        .init(id: "address.floatingOnCommand", group: "window", icon: "macwindow",
              title: "⌘L 打开浮动地址栏", detail: "点击地址栏即可输入",
              keys: ["address.floatingOnCommand"], words: ["command l", "address bar", "floating address", "center", "centre", "address field"],
              parent: "address.shown", within: "address.shown"),
        .init(id: "address.floatingOnClick", group: "window", icon: "macwindow",
              title: "点击地址栏打开浮动输入框", detail: "完整地址浮在页面上供输入，与 Arc 一样",
              keys: ["address.floatingOnClick"], words: ["click", "address bar", "floating address", "center", "centre", "address field", "arc", "command bar"],
              parent: "address.shown", within: "address.shown"),
        .init(id: "address.siteOnly", group: "window", icon: "link",
              title: "地址栏只显示网站", detail: "如 searchbrowser.app，前面有个链接可复制完整地址",
              more: "与 Arc 关闭「显示完整网址」时相同。点击地址栏仍会给出完整地址供输入。",
              keys: ["address.siteOnly"], words: ["address bar", "url", "domain", "host", "site", "full url", "short", "minimal", "copy link", "arc"],
              parent: "address.shown", within: "address.shown"),
        .init(id: "address.paneToolbars", group: "window", icon: "rectangle.split.2x1",
              title: "分屏时每个页面各有工具栏", detail: "地址栏位于页面上方时：后退、前进、重新载入和地址分别浮在各页面之上",
              more: "与 Arc 一样：分屏的每个页面都有自己的那一行、自己的地址和关闭按钮，而不是只给最后点击的页面一行。",
              keys: ["address.paneToolbars"], words: ["split", "split view", "toolbar", "address bar", "pane", "arc", "each page"],
              parent: "address.shown", within: "address.shown"),
        .init(id: "address.width", group: "window", icon: "arrow.left.and.right",
              title: "地址栏宽度", detail: "标签页排在顶部时它之前的部分",
              keys: ["address.width"], words: ["address bar", "url", "width", "wide"], parent: "address.shown", advanced: true),
        .init(id: "address.place", group: "window", icon: "rectangle.topthird.inset.filled",
              title: "地址栏位置", detail: "标签页排在侧边时",
              more: "在页面上方时，地址占据页面上端单独的一行，与 Chrome 一样：它之前是后退、前进和重新载入，之后是扩展。该行使用这些内容时，侧边栏就让出它们。",
              keys: ["address.place"],
              words: ["address bar", "url", "toolbar", "top", "above", "chrome", "position", "extensions", "back", "reload"],
              parent: "address.shown", advanced: true),
        .init(id: "scrollbars.fade", group: "window", icon: "scroll",
              title: "停止滚动后淡出滚动条", detail: "页面上细窄的滚动条只在滚动时出现，用鼠标也一样",
              more: "与 macOS 对触控板的处理一致，不受「系统设置 › 外观 › 显示滚动条」设置影响。关闭后，Search 会遵循该设置。",
              keys: ["scrollbars.fade"], words: ["scroll bar", "scrollbar", "scrollbars", "overlay", "fade", "hide", "auto hide", "when scrolling"], advanced: true),
        .init(id: "window.glass", group: "window", icon: "square.on.square.intersection.dashed",
              title: "毛玻璃", detail: "透过标签页和边框，隐约看到窗口后面的景象，呈模糊状",
              more: "与 Arc、Zen 相同。毛玻璃会取空间的颜色；透明度与颗粒感在空间菜单 › 颜色… 里调。全屏时不可用。",
              keys: ["window.glass"], words: ["glass", "translucent", "transparent", "blur", "frosted", "vibrancy", "see through", "arc", "zen"]),
        .init(id: "window.glass.style", group: "window", icon: "drop",
              title: "毛玻璃样式", detail: "磨砂，或 Mac 的液态玻璃",
              keys: ["window.glass.style"], words: ["liquid glass", "liquid", "frosted", "glass", "tahoe"], parent: "window.glass"),
        .init(id: "window.glass.clear", group: "window", icon: "circle.lefthalf.filled",
              title: "透明度", detail: "从带空间颜色的玻璃到完全透明",
              keys: ["window.glass.clear"], words: ["transparency", "tint", "opacity", "glass"], parent: "window.glass"),
        .init(id: "window.glass.grain", group: "window", icon: "circle.dotted",
              title: "颗粒感", detail: "玻璃上覆一层细腻的颗粒",
              keys: ["window.glass.grain"], words: ["grain", "noise", "texture", "glass"], parent: "window.glass", advanced: true),
        .init(id: "tabs.liquid", group: "tablook", icon: "drop.halffull",
              title: "液态玻璃标签页", detail: "当前标签页上覆着一块玻璃，滑动时移到下一个标签页",
              more: "玻璃滑过之处，标签页会随之弯曲。分屏页面保留灰色，固定方块保留自己的外观；「固定方块上的玻璃」控制固定方块是否跟随玻璃。开启「减弱动态效果」时会直接跳到所选标签页。",
              keys: ["tabs.liquid"], words: ["liquid glass", "liquid", "glass", "active tab", "selected tab", "animation", "wobble"], advanced: true),
        .init(id: "tabs.liquid.pins", group: "tablook", icon: "pin",
              title: "固定方块上的玻璃", detail: "当前所在的固定方块同样覆在玻璃之下",
              keys: ["tabs.liquid.pins"], words: ["liquid glass", "glass", "pinned", "pin", "square"], advanced: true, within: "tabs.liquid"),
        .init(id: "sidebar.roomy", group: "tablook", icon: "textformat.size.larger",
              title: "更宽松的标签页", detail: "侧边栏中行更高、标题更大、固定方块也更大",
              keys: ["sidebar.roomy"], words: ["bigger", "larger", "text size", "accessibility"], parent: "tabs.layout"),
        .init(id: "sidebar.roomy.squares", group: "tablook", icon: "square.grid.2x2",
              title: "更大的固定方块", detail: "固定方块随行高一起变大；关闭后保持通常大小",
              keys: ["sidebar.roomy.squares"], words: ["pins", "pinned", "squares", "small", "smaller", "favorites", "arc", "laptop"],
              within: "sidebar.roomy"),
        .init(id: "sidebar.doorsUp", group: "tablook", icon: "rectangle.topthird.inset.filled",
              title: "按钮放在顶部", detail: "空间足够时，书签、扩展和下载紧挨着后退、前进、重新载入",
              keys: ["sidebar.doorsUp"], words: ["minimal", "toolbar", "footer", "bottom", "icons", "clean"], advanced: true, within: "window.column"),
        .init(id: "extensions.atAddress", group: "tablook", icon: "puzzlepiece.extension",
              title: "扩展放在地址处", detail: "放得下时，固定的扩展挨着地址；放不下时排成一行放在地址下方",
              keys: ["extensions.atAddress"], words: ["extensions", "pinned", "arc", "address", "grid", "rows", "toolbar"], advanced: true, within: "window.column"),
        .init(id: "buttons.shown", group: "tablook", icon: "square.grid.3x1.below.line.grid.1x2",
              title: "按钮", detail: "取消勾选那些用快捷键就能做到的按钮，把空间让给标签页",
              kind: .wide, advanced: true),
        .init(id: "helm.shown", group: "tablook", icon: "arrow.left.arrow.right",
              title: "后退、前进和重新载入", detail: "取消勾选那些用快捷键就能做到的按钮，把空间让给标签页",
              more: "⌘[、⌘] 和 ⌘R 始终有效，与是否显示无关。在侧边栏中它们挨着窗口按钮；在顶部时位于该行末端。",
              keys: ["helm.back.hidden", "helm.forward.hidden", "helm.reload.hidden"],
              words: ["toolbar", "buttons", "navigation", "hide", "back", "forward", "reload", "minimal", "clean"], kind: .wide, advanced: true, within: "buttons.shown"),
        .init(id: "foot.shown", group: "tablook", icon: "square.grid.3x1.below.line.grid.1x2",
              title: "侧边栏下方的按钮", detail: "取消勾选「新标签页」「扩展」「书签」或「你的配置文件」即可隐藏对应按钮",
              more: "「新标签页」是标签页下方那一行；⌘T、在标签页下方双击，以及侧边栏菜单仍可新建。标签页在顶部时，其余按钮位于该行末端。固定的扩展保留自己的按钮，书签和「设置 › 扩展」仍可从菜单进入。",
              keys: ["column.newTab.hidden", "foot.extensions.hidden", "foot.bookmarks.hidden", "foot.profile.hidden"],
              words: ["toolbar", "buttons", "footer", "bottom", "hide", "new tab", "plus", "extensions", "puzzle", "bookmarks", "profile", "customise", "customize", "minimal", "clean"], kind: .wide, advanced: true, within: "buttons.shown"),
        .init(id: "sidebar.foldButton", group: "tablook", icon: "sidebar.left",
              title: "侧边栏按钮", detail: "紧挨窗口按钮，效果与 ⌘S 相同，用来隐藏侧边栏",
              more: "侧边栏隐藏后，⌘S 或把指针移到窗口边缘就能唤回；此后该按钮可把它收起。地址栏位于页面上方时，侧边栏隐藏期间该按钮留在地址栏起点，与 Arc 一样，点它即可唤回。",
              keys: ["sidebar.foldButton"], words: ["hide sidebar", "collapse", "toggle", "fold", "traffic lights", "safari", "arc"], advanced: true, within: "window.column"),
        .init(id: "sidebar.narrowIcons", group: "tablook", icon: "rectangle.leftthird.inset.filled",
              title: "收窄至图标", detail: "把侧边栏拖过最窄处，它会变成一条网站图标条",
              more: "这条图标条保留空间的颜色，像标签页那样显示字母或图标。后退、前进和重新载入仍由快捷键负责。把边缘往外拖，或按 ⌘S，即可恢复标题。",
              keys: ["sidebar.narrowIcons"], words: ["collapse", "collapsed", "compact", "narrow", "thin", "strip", "icons only", "auto"], advanced: true, within: "window.column"),
        .init(id: "sidebar.player", group: "tablook", icon: "play.circle",
              title: "其他标签页正在播放的内容", detail: "在侧边栏底部，可暂停、续播或前往该标签页",
              more: "当你在别的标签页时，正在出声的标签页会显示在侧边栏底部上方。",
              keys: ["sidebar.player"], words: ["media", "music", "now playing", "pause", "player", "sound", "audio"], kind: .note, findOnly: true),
        .init(id: "glyph", group: "tablook", icon: "app",
              title: "标签页显示", detail: "字母，或网站的图标",
              more: "显示在标题旁，也显示在固定方块上。",
              keys: ["glyph"], words: ["favicon", "icons", "letters"], advanced: true),
        .init(id: "tabs.highContrast", group: "tablook", icon: "bold",
              title: "高对比度文字", detail: "标签页标题用黑色或白色，而非柔和的灰色",
              keys: ["tabs.highContrast"], words: ["contrast", "accessibility", "bold", "readable", "black", "white"]),
        .init(id: "tabs.pinCounts", group: "tablook", icon: "app.badge",
              title: "在固定项上显示数量", detail: "固定页面的未读数，以角标形式显示在图标上",
              keys: ["tabs.pinCounts"], words: ["badge", "unread", "count", "messages", "notifications", "pinned", "whatsapp"], kind: .note, findOnly: true),
        .init(id: "bookmarks.bar", group: "tablook", icon: "bookmark",
              title: "显示书签栏", detail: "在页面上方以一行展示你的书签",
              keys: ["bookmarks.bar"], words: ["favorites bar"]),
        .init(id: "bookmarks.side", group: "tablook", icon: "list.bullet.rectangle",
              title: "在侧边栏中显示书签栏", detail: "显示在每个空间的侧边栏顶部，其文件夹可就地展开",
              more: "书签栏上的每个书签和文件夹占一行，排在固定项之前，而不是显示在页面上方。点击文件夹会就地展开，其中的书签和文件夹缩进显示在下方，再点一次即收起；文件夹会保持你离开时的展开状态。侧边栏为仅图标模式时，文件夹以菜单形式展开，与书签栏上一致。",
              keys: ["bookmarks.side"], words: ["favorites bar", "bookmarks toolbar", "sidebar", "column", "folders",
                                                 "inline", "tree", "expand", "nested", "fold", "outline"],
              parent: "bookmarks.bar"),
        .init(id: "bookmarks.extras", group: "tablook", icon: "bookmark",
              title: "书签栏", detail: "仅显示图标，或只在新标签页显示",
              kind: .wide, advanced: true),
        .init(id: "bookmarks.iconsOnly", group: "tablook", icon: "square.grid.2x2",
              title: "书签栏只显示图标", detail: "每个书签显示为网站图标，悬停时显示名称",
              more: "文件夹保留名称。书签显示在侧边栏时，它们在那里并排成磁贴。你已重命名为空的书签本来也只显示图标。",
              keys: ["bookmarks.iconsOnly"], words: ["favorites bar", "bookmarks toolbar", "favicons", "compact", "icon only", "names", "titles"], advanced: true, within: "bookmarks.extras"),
        .init(id: "bookmarks.newTabOnly", group: "tablook", icon: "plus.square",
              title: "只在新标签页显示书签栏", detail: "打开页面时隐藏，与 Chrome、Edge 的做法一致",
              more: "一旦屏幕上当前标签页是新标签页，书签栏就会恢复，侧边栏折叠时也一样。",
              keys: ["bookmarks.newTabOnly"], words: ["favorites bar", "bookmarks toolbar", "new tab", "only", "hide", "chrome", "edge"], advanced: true, within: "bookmarks.extras"),
        .init(id: "motion.light", group: "motion", icon: "leaf",
              title: "低电量模式下省电", detail: "Mac 省电或发热时减少动画；闲置标签页更早休眠",
              more: "在低电量模式下，或 Mac 发热时生效。页面本身不受影响。",
              keys: [Motion.lightKey], words: ["battery", "animations", "motion"], kind: .note, findOnly: true),
        .init(id: "motion.extras", group: "motion", icon: "wind",
              title: "动态效果", detail: "更少的动画、下载弧线，或更利落的空间切换",
              kind: .wide, advanced: true),
        .init(id: "motion.downloads", group: "motion", icon: "arrow.down.circle",
              title: "下载动画", detail: "新下载会以弧线飞入下载按钮，完成时显示对勾",
              more: "从你点击的位置飞出。开启「减弱动态效果」时跳过动画；「已保存」提示仍会告知文件何时到位。",
              keys: ["motion.downloads"], words: ["downloads", "animation", "arc", "fly", "checkmark", "motion"], advanced: true, within: "motion.extras"),
        .init(id: "motion.snappySpaces", group: "motion", icon: "hare",
              title: "更利落的空间切换", detail: "用点击或按键切换空间时弹簧更迅速；滑动切换保持不变",
              more: "用点击或快捷键切换空间时，采用更紧的弹簧并给空间按钮一个短暂按压效果，更接近 Arc。触控板滑动不受影响，而「减弱动画」仍会跳过滑动过程。",
              keys: [SwipeGlide.snappyKey], words: ["spaces", "spring", "snappy", "faster", "animation", "motion", "arc", "switch", "click", "shortcut"], advanced: true, within: "motion.extras"),
        .init(id: "motion.instant", group: "motion", icon: "bolt",
              title: "减弱动画", detail: "切换标签页、空间和面板时立即完成，没有滑动或淡入淡出",
              more: "只作用于 Search 自身，与「系统设置」中的「减弱动态效果」无关。⌘1–⌘9 选中的标签页会立即照亮，页面也立即显示。",
              keys: [Motion.instantKey], words: ["animations", "motion", "instant", "faster", "reduce motion", "transitions"], advanced: true, within: "motion.extras"),

        // Tabs
        .init(id: "tabs.newPlace", group: "newtabs", icon: "arrow.right.to.line",
              title: "新标签页的位置", detail: "链接或 ⌘T 新建的标签页在标签行中的位置",
              more: "「当前之后」会把 ⌘ 点击的链接放在其页面紧后面；⌘T 的新标签页则排在末尾，除非同时开启了「⌘T 也在当前之后打开」。固定项始终排在最前；来自标签组的链接仍留在组内。标签页排在侧边时，「顶部」还会把「新标签页」那一行移到标签页上方，位于所有分组之下。",
              keys: ["tabs.newPlace"], words: ["new tab", "order"]),
        .init(id: "tabs.privateWindow", group: "newtabs", icon: "macwindow",
              title: "在独立窗口中打开无痕标签页", detail: "⇧⌘N 和「在无痕标签页中打开」会为每个配置文件使用一个无痕窗口",
              keys: ["tabs.privateWindow"], words: ["private browsing", "incognito"], within: "tabs.newPlace"),
        .init(id: "tabs.newPrivate", group: "newtabs", icon: "eye.slash.circle",
              title: "新标签页默认无痕", detail: "⌘T、+ 按钮和 ⌘N 都会打开无痕标签页",
              more: "若开启了「在独立窗口中打开无痕标签页」，它们会在那里打开。固定标签页、启动时恢复的标签页、来自普通标签页的链接，以及「在组中新建标签页」都保持原样。",
              keys: ["tabs.newPrivate"], words: ["private browsing", "incognito", "always private", "private mode"], within: "tabs.newPlace"),
        .init(id: "tabs.newEveryTime", group: "newtabs", icon: "plus.square.on.square",
              title: "⌘T 每次都开新标签页", detail: "即使已有一个空白新标签页，也与 Safari 一样",
              more: "关闭后，⌘T 会跳到你已经有的那个空白新标签页，避免堆出一排空标签页。两种情况下，你已经在里面输入过内容的标签页都会保留，⌘T 则在它旁边再开一个。",
              keys: ["tabs.newEveryTime"], words: ["cmd t", "new tab", "empty tab", "blank tab", "another tab", "safari", "reuse"], within: "tabs.newPlace"),
        .init(id: "tabs.newAfterCurrent", group: "newtabs", icon: "arrow.right.to.line.compact",
              title: "⌘T 也在当前之后打开", detail: "⌘T 新建的标签页紧跟在当前标签页之后，与 ⌘ 点击的链接一样",
              more: "从固定项打开时，排在所有固定项之后；从分屏打开时，排在分屏之后。从组内标签页打开时仍排在末尾（与之前一样），因为 ⌘T 的标签页不属于任何组。",
              keys: ["tabs.newAfterCurrent"], words: ["cmd t", "new tab", "next to", "beside", "after current", "position", "order"], within: "tabs.newPlace"),
        .init(id: "tabs.frontBeside", group: "newtabs", icon: "arrow.turn.down.right",
              title: "在前台打开的链接排在来源页旁边", detail: "会开新标签页的链接，排在它来自的那个标签页紧后面",
              more: "按你点击的顺序排列，与 ⌘ 点击一致，这样你在页面和它开出的标签页之间来回切换时顺序稳定。切到其他标签页后，再从该页面重新开始。",
              keys: ["tabs.frontBeside"], words: ["target blank", "new tab", "order", "next to", "opener", "link"], kind: .note, findOnly: true),
        .init(id: "tabs.newAfterLast", group: "closing", icon: "plus.rectangle.on.rectangle",
              title: "关闭最后一个标签页时留一个空白页", detail: "否则你会落到某个固定标签页上",
              keys: ["tabs.newAfterLast"], words: ["last tab"], kind: .note, findOnly: true),
        .init(id: "tabs.closeShortcut", group: "closing", icon: "xmark.rectangle",
              title: "⌘W 关闭什么", detail: "默认情况下，组内标签页只是收起：页面卸载，而那一行仍在",
              kind: .wide, advanced: true),
        .init(id: "tabs.closeGroupedTabs", group: "closing", icon: "xmark.rectangle",
              title: "⌘W 一次关闭组内标签页", detail: "关闭时，⌘W 收起页面并把标签页留在组里",
              more: "右键组内标签页选择「收起」可保留那一行。用 ⇧⌘T 重新打开已关闭的标签页。",
              keys: ["tabs.closeGroupedTabs"], words: ["cmd w", "tab groups", "close tab", "put away", "gray", "grey"],
              advanced: true, within: "tabs.closeShortcut"),
        .init(id: "tabs.keepWindow", group: "closing", icon: "macwindow",
              title: "最后一个标签页关闭时保留窗口", detail: "在最后一个空白标签页上按 ⌘W 会保留它；⇧⌘W 才关闭窗口",
              more: "与 Arc 一样：关闭最后一个页面会留下一个空白标签页，再关它则不会有更多动作，这样就不会因为多按一次 ⌘W 误关窗口。",
              keys: ["tabs.keepWindow"], words: ["last tab", "close window", "keep window", "cmd w"], advanced: true, within: "tabs.closeShortcut"),
        .init(id: "tabs.closeWindowWithPage", group: "closing", icon: "xmark.rectangle",
              title: "随最后一个页面一起关闭窗口", detail: "在唯一页面上按 ⌘W 会关闭窗口，而不是留下空白标签页",
              more: "与 Safari、Chrome 一样。仅当该页面是窗口里唯一的标签页时生效：旁边有固定项或分组时不会有变化。⇧⌘T 可连页面一起找回窗口。这是「最后一个标签页关闭时保留窗口」的另一端：开启一个就会关掉另一个。",
              keys: ["tabs.closeWindowWithPage"], words: ["last tab", "close window", "cmd w", "safari", "chrome"], advanced: true, within: "tabs.closeShortcut"),
        .init(id: "tabs.closeUnderField", group: "closing", icon: "xmark.square",
              title: "⌘W 关闭地址框下的标签页", detail: "否则它会先收起地址框",
              more: "适用于覆盖在页面上的地址框（由 ⌘L 或 ⌘K 唤起），与 Safari、Chrome 一致。⌘T 的浮动新标签页仍只会被收起，而 Escape 始终收起地址框。",
              keys: ["tabs.closeUnderField"], words: ["cmd w", "cmd l", "address field", "close tab", "safari", "chrome"], advanced: true, within: "tabs.closeShortcut"),
        .init(id: "tabs.closeGoesBack", group: "closing", icon: "arrow.uturn.backward",
              title: "关闭标签页后回到上一个", detail: "否则你会落到它旁边的标签页上",
              more: "回到你在此空间中最后查看过的那个标签页，正如 ⌃Tab 会带你去的地方。分屏的另一半仍保持在最前。",
              keys: ["tabs.closeGoesBack"], words: ["close", "previous tab", "recent"]),
        .init(id: "tabs.swipeBackCloses", group: "closing", icon: "xmark.circle",
              title: "后退滑动会关闭链接打开的标签页", detail: "回到你原来的标签页，与 Safari、Arc 一样",
              more: "在链接开出的新标签页上、且它之前没有历史记录时，后退滑动会显示一个叉号并关闭该标签页，然后前往你最后查看的标签页。你在该标签页内点进去的页面仍会照常逐级后退。仅限滑动手势：鼠标的后退键在此处不起作用，与之前相同。",
              keys: ["tabs.swipeBackCloses"], words: ["swipe", "back", "close", "target blank", "new tab", "opener", "gesture", "link"], kind: .note, findOnly: true),
        .init(id: "home.grid", group: "newtabs", icon: "square.grid.4x3.fill",
              title: "在新标签页显示起始页书签", detail: "书签中名为 Home 的文件夹里的网站，显示在地址框下方",
              more: "在书签里建一个名为 Home 的文件夹并放入网站：空白标签页会以磁贴形式显示最多 16 个，带名称，按你排定的顺序。",
              keys: ["home.grid"], words: ["home", "home page", "start page", "new tab", "speed dial", "favorites"], kind: .note, findOnly: true),
        .init(id: "home.tiles", group: "newtabs", icon: "square.grid.3x2",
              title: "新标签页上的常用网站", detail: "地址框下方的小卡片，可在那里添加、编辑和移动",
              more: "点 + 添加网站，或右键标签页选择「添加到新标签页」。右键小卡片可编辑或移除，也可点悬停时出现的 ×；拖动卡片可重新排序，或选中后按 ⌘ 加方向键。最多 12 个。它们保存在名为 Home 的书签文件夹里，所以每个配置文件各有自己的一份，并随书签同步。无痕标签页会显示它们但不会改动，新标签页也绝不会为它们去请求任何内容。",
              keys: ["home.tiles"], words: ["shortcuts", "tiles", "speed dial", "top sites", "most visited", "favorites", "new tab", "start page", "home"]),
        .init(id: "tabs.undoReopens", group: "closing", icon: "arrow.uturn.backward.circle",
              title: "⌘Z 重新打开已关闭的标签页", detail: "在刚关闭后立即生效，效果与 ⇧⌘T 相同；刚移入文件夹或分组的标签页也会退回",
              more: "仅当关闭或移动是你最后做的事时才生效：只要输入或点击了别的内容，⌘Z 就会恢复为常规撤销。自身使用 ⌘Z 的页面（比如文档或绘图）仍保留其行为。多个标签页一起移动时会一起退回。",
              keys: ["tabs.undoReopens"], words: ["undo", "reopen", "closed tab", "cmd z", "restore", "move", "folder", "group"], kind: .note, findOnly: true),
        .init(id: "tabs.switcher", group: "closing", icon: "arrow.left.arrow.right.square",
              title: "⌃Tab 切换器", detail: "快速按 ⌃Tab 会去往哪里，以及是否包含固定项",
              kind: .wide, advanced: true),
        .init(id: "tabs.switcherBehindFirst", group: "closing", icon: "rectangle.stack",
              title: "⌃Tab 优先去往后台打开的链接", detail: "否则快速 ⌃Tab 会回到你之前所在的标签页",
              more: "用 ⌘ 点击、鼠标中键或「在新标签页中打开链接」打开的页面，会排在 ⌃Tab 切换器中该页面之后、最新的在最前。关闭后，它会排在你之前所在的标签页之后。",
              keys: ["tabs.switcherBehindFirst"], words: ["ctrl tab", "switcher", "background", "recent", "new tab"], advanced: true, within: "tabs.switcher"),
        .init(id: "tabs.switcherLeavesOutPins", group: "closing", icon: "pin.slash",
              title: "⌃Tab 切换器不包含固定标签页", detail: "否则固定标签页会与普通标签页一起出现",
              more: "开启后，固定标签页留在原位，不出现在 ⌃Tab 切换器网格中。关闭后，切换器会包含活跃或处于前台的固定标签页。",
              keys: ["tabs.switcherLeavesOutPins"], words: ["ctrl tab", "switcher", "pins", "pinned", "exclude"], advanced: true, within: "tabs.switcher"),
        .init(id: "tabs.keysLeaveOutPins", group: "closing", icon: "pin.slash",
              title: "「下一个标签页」「上一个标签页」和 ⌘1–9 是否计入固定项", detail: "计入全部固定标签页、只计入固定方块，或都不计入",
              more: "这些快捷键始终计入普通标签页。「只计入固定方块」会先数方块，跳过固定行（无论是否在文件夹里）。",
              keys: [TabKeyPins.key, TabKeyPins.legacyKey], words: ["next tab", "previous tab", "cmd 1", "numbers", "pins", "pinned", "rows", "squares", "exclude", "skip"], advanced: true, within: "tabs.switcher"),
        .init(id: "tabs.lazy", group: "newtabs", icon: "hourglass",
              title: "后台标签页在访问时才加载", detail: "在页面后方打开的链接会等到你前往该标签页时才加载",
              more: "适用于 ⌘ 点击、鼠标中键，或从其他应用一次打开的一批链接。⇧⌘ 点击仍会立即带你过去。",
              keys: ["tabs.lazy"], words: ["lazy", "background"], advanced: true),
        .init(id: "tabs.popupWindows", group: "newtabs", icon: "macwindow.on.rectangle",
              title: "定尺寸弹窗用小窗口打开", detail: "要求固定尺寸窗口的网站会得到窗口，而不是标签页",
              more: "通话、登录或聊天请求指定尺寸的窗口时，就会得到这样一个窗口，与 Safari 一样。拦截弹窗的规则仍然生效。",
              keys: ["tabs.popupWindows"], words: ["popup", "pop-up", "window"], kind: .note, findOnly: true),
        .init(id: "tabs.sleep", group: "memory", icon: "moon.zzz",
              title: "让闲置的标签页休眠", detail: "休息中的标签页会释放页面，回来时仍在原处",
              more: "当前所在空间里的固定标签页、有声的、通话中的，以及输入过内容的都不会休眠。右键网站的卡片可让它保持唤醒。",
              keys: ["tabs.sleep", SleepPace.key], words: ["memory", "discard", "suspend", "ram"], kind: .wide),
        .init(id: "tabs.sleep.selfSaving", group: "memory", icon: "doc.text",
              title: "让会自动保存的页面临时休眠，例如 Google 文档",
              detail: "文档、表格和幻灯片即使输入过内容也会休眠",
              more: "关闭后，只要输入过内容，标签页就保持唤醒。两种情况下「让标签页休眠」都会先询问。",
              keys: ["tabs.sleep.selfSaving"], words: ["google docs", "sheets", "slides", "autosave", "typed", "sleep", "awake"],
              within: "tabs.sleep"),
        .init(id: "tabs.marks", group: "tabbar", icon: "number",
              title: "标签页标题与标识", detail: "休眠标签页、快捷键编号、悬停显示内存、标题整理和 GitHub 拉取请求",
              kind: .wide, advanced: true),
        .init(id: "tabs.sleep.dim", group: "memory", icon: "moon",
              title: "让休眠的标签页变暗", detail: "休息中的标签页标题和图标会变淡，直到你前往它",
              keys: ["tabs.sleep.dim"], words: ["sleep", "dim", "fade", "inactive", "suspend"], advanced: true, within: "tabs.marks"),
        .init(id: "tabs.sleep.dimWaitingPins", group: "memory", icon: "pin.slash",
              title: "让启动后未打开过的固定项变暗", detail: "尚未载入页面的固定项会变淡，直到你打开它",
              more: "固定方块本身就会变暗；以行形式排列的固定项需开启「让休眠的标签页变暗」才变暗。固定项一旦打开就保持唤醒。关闭后，自启动起一直等待的固定项与其他项看起来一样。",
              keys: ["tabs.sleep.dimWaitingPins"], words: ["pins", "pinned", "dim", "fade", "launch", "loaded", "unloaded", "sleep"],
              advanced: true, within: "tabs.marks"),
        .init(id: "pins.colours", group: "memory", icon: "paintpalette",
              title: "彩色固定方块", detail: "休眠的方块不会变暗；当前所在的方块带一圈取自图标颜色的边框",
              more: "与 Arc 一样：当前所在的方块为实心（浅色窗口里是白色，深色窗口里是深灰），其边框取图标在该位置的用色。黑色 logo 得到黑色边框，白底磁贴上的 logo 得到浅灰边框；字母或 Search 自有页面则用灰色。仅适用于侧边栏顶部的方块。",
              keys: ["pins.colours"],
              words: ["arc", "pins", "pinned", "squares", "favorites", "favourites", "ring", "border", "outline", "colour", "color", "dim", "fade", "faded", "grey", "gray", "sleeping", "favicon"],
              advanced: true, within: "tabs.marks"),
        .init(id: "tabs.memory", group: "memory", icon: "memorychip",
              title: "悬停时显示标签页内存", detail: "用页面 WebKit 进程占用的内存替代标签页标题",
              more: "把指针在标签页上停留一秒即可看到，适用于侧边栏、顶部栏和分屏。多个页面可能共用一个进程，所以两个标签页可能显示相同数字。休眠或空白标签页仍显示标题。",
              keys: ["tabs.memory"], words: ["ram", "process", "memory usage", "hover"], advanced: true, within: "tabs.marks"),
        .init(id: "tabs.close.after", group: "memory", icon: "timer",
              title: "关闭长期未用的标签页", detail: "固定、已命名和已分组的标签页会保留。⇧⌘T 可找回",
              more: "从你最后离开该标签页的时刻算起，Search 退出期间也算。无痕标签页、有声的、通话中的以及输入过内容的都会保留。",
              keys: ["tabs.close.after"], words: ["auto close", "archive", "clean up"]),
        .init(id: "tabs.shortcuts", group: "tabbar", icon: "command",
              title: "按住 ⌘ 时显示标签页编号", detail: "⌘1–9 各自选中哪个标签页；有按空间分组的按钮时，⌃ 会给空间编号",
              keys: ["tabs.shortcuts"], words: ["numbers", "shortcut", "space numbers", "control"], advanced: true, within: "tabs.marks"),
        .init(id: "tabs.pullRequestStatus", group: "tabbar", icon: "arrow.triangle.branch",
              title: "在标签页上显示 GitHub 拉取请求状态", detail: "在标题旁显示图标：打开、草稿、已合并或已关闭",
              more: "从 github.com 上拉取请求的页头读取。若页面没有标明该拉取请求及其状态，则不显示图标。",
              keys: ["tabs.pullRequestStatus"], words: ["github", "PR", "merged", "draft", "closed"], advanced: true, within: "tabs.marks"),
        .init(id: "tabs.address", group: "tabbar", icon: "lock",
              title: "在当前标签页上显示地址", detail: "用网站替换标题；指针移上去后标题再现",
              more: "其他字母表中的形近域名会按其真实样子显示，普通的 http 会标为不安全。关闭后，仅这两类情况当前标签页仍会这样显示。",
              keys: ["tabs.address"], words: ["url", "domain", "security", "address bar"]),
        .init(id: "tabs.click", group: "tabbar", icon: "cursorarrow.click",
              title: "标签页上及其旁边的点击", detail: "保留标签页名称、双击重命名，或从标签页旁边缩放窗口",
              kind: .wide, advanced: true),
        .init(id: "tabs.clickKeepsName", group: "tabbar", icon: "character.textbox",
              title: "点击当前标签页只保留名称", detail: "地址在上方地址栏里修改，或用 ⌘L",
              more: "需在「设置 › 外观 › 窗口」中开启「始终显示地址栏」：点击当前标签页时它的标题保持不变，标签页因此仍是一列名称。右键菜单中仍有「重命名」，「网站信息…」也仍显示网站卡片。",
              keys: ["tabs.clickKeepsName"],
              words: ["click", "tab name", "title", "keep name", "address bar", "edit address", "url", "sidebar", "rename", "arc"], advanced: true, within: "tabs.click"),
        .init(id: "tabs.clickRenames", group: "tabbar", icon: "pencil",
              title: "双击以重命名", detail: "点击当前标签页会打开它的名称供直接输入，而不是地址",
              more: "点击当前标签页会打开它的名称供直接输入，与右键菜单中的「重命名」相同，而不是打开地址。要改地址请用 ⌘L。",
              keys: ["tabs.clickRenames"],
              words: ["rename", "name", "title", "double click", "click", "tab name"], advanced: true, within: "tabs.click"),
        .init(id: "tabs.doubleClickTitleBar", group: "tabbar", icon: "macwindow",
              title: "双击标签页旁按标题栏处理", detail: "按 macOS 的设置执行缩放、最小化或不做任何事，而不是新建标签页",
              more: "在标签页旁边的空白处、或侧边栏中标签页下方双击，会执行「系统设置 › 桌面与程序坞」对窗口标题栏设定的动作：缩放、最小化或不做任何事。关闭后，会像 Safari 那样新建标签页。在标签页的上方和下方则始终按标题栏处理。",
              keys: ["tabs.doubleClickTitleBar"],
              words: ["double click", "double-click", "title bar", "titlebar", "zoom", "maximise", "maximize", "minimise", "minimize", "empty space", "new tab", "tab bar"], advanced: true, within: "tabs.click"),
        .init(id: "tabs.clearKeepsFront", group: "tabbar", icon: "trash.slash",
              title: "「清除」保留当前标签页", detail: "第一次点击会保留屏幕上的标签页，以及你已经选中的标签页",
              more: "标签页上方那一行里的「清除」，会留下屏幕上的标签页（包括分屏的两半）以及用 ⌘ 或 ⇧ 点击选中的标签页。再点一次「清除」即可关闭剩余的散落标签页。⇧⌘T 可找回被点击关闭的内容。",
              keys: ["tabs.clearKeepsFront"], words: ["clear", "close tabs", "keep active tab", "arc", "zen", "loose tabs"], advanced: true, within: "tabs.click"),
        .init(id: "tabs.tidy", group: "tabbar", icon: "sparkles",
              title: "整理标签页标题", detail: "Apple 智能会把冗长的页面标题缩短为页面要讲的内容",
              more: "由 macOS 内置模型在本机完成：页面的任何内容都不会离开这台 Mac。你重命名过的标签页保留其名称；页面标题变化时会先显示它自己的标题，直到它也被整理。",
              keys: ["tabs.tidy"], words: ["apple intelligence", "ai", "title", "short", "clean", "tidy", "arc"], advanced: true, within: "tabs.marks"),
        .init(id: "tabs.mirror", group: "tabwindows", icon: "rectangle.on.rectangle",
              title: "所有窗口共享同一组标签页", detail: "每个窗口都显示同一空间中相同的已打开标签页",
              more: "在一个窗口里打开、关闭、移动、分组或重命名的标签页，在其他窗口里同样如此。每个窗口各自显示页面，所以同一个标签页可以同时开在两个窗口里。无痕标签页留在自己窗口内，关闭窗口会把它的标签页留在其他窗口中。",
              keys: ["tabs.mirror"], words: ["mirror", "arc", "sync tabs", "shared tabs", "every window", "all windows", "same tabs", "windows"], advanced: true),
        .init(id: "tabs.livePages", group: "tabwindows", icon: "macwindow.and.cursorarrow",
              title: "把页面移到你在用的窗口", detail: "每个标签页只有一份活动页面，与 Arc 一样，而不是每个窗口各一份",
              more: "在另一个窗口选中某个标签页时，它的页面会原样移过来，无需重新加载：你输入的内容、滚动位置、视频、通话或叠在上面的预览都会保留。它离开的那个窗口会显示「正在另一窗口中显示」，并带「移到这里」。若关闭持有该页面的窗口，页面会留在同一空间的另一个窗口中。固定项在同一空间的不同窗口间也是如此；无痕固定项留在自己的窗口里。",
              keys: ["tabs.livePages"], words: ["arc", "live", "move page", "reload", "load again", "same page", "one page", "every window", "windows", "bring here", "call", "pin", "pinned"],
              parent: "tabs.mirror", advanced: true, within: "tabs.mirror"),

        // Browsing
        .init(id: "search.engine", group: "search", icon: "magnifyingglass",
              title: "使用以下引擎搜索", detail: "不是地址的词会送到这里",
              keys: ["search.engine", "search.custom", "search.customSuggest"],
              words: ["google", "duckduckgo", "engine", "kagi", "bing", "suggestions"]),
        .init(id: "search.shift", group: "search", icon: "shift",
              title: "Shift-Return 使用以下引擎搜索", detail: "关闭时：Shift-Return 与 Return 行为相同",
              more: "一个按键就能切换的第二个引擎：Return 用你的默认引擎，Shift-Return 用这一个，且完全按你输入的内容。",
              keys: ["search.shift", "search.shiftCustom"], words: ["shift enter", "second engine", "alternate", "google", "perplexity"], advanced: true),
        .init(id: "search.suggest", group: "search", icon: "text.magnifyingglass",
              title: "来自搜索引擎的建议", detail: "你输入的内容会发给搜索引擎，由它给出搜索建议",
              more: "建议显示在地址框下方。自定义引擎可在「使用以下引擎搜索」中为它启用。无痕标签页永远不会启用，地址也不会。",
              keys: ["search.suggest"], words: ["autocomplete", "suggest"]),
        .init(id: "field.top", group: "search", icon: "return",
              title: "Return 选择第一条建议", detail: "Return 会前往列表最上方的那一项，而不是搜索你输入的内容",
              more: "与 Arc 的命令栏一样：输入时地址框下方的第一项会被自动选中，因此不必按方向键。按 ↑ 可取消选中，此时 Return 会搜索你输入的内容。已完整输入的地址仍会前往它指向的位置。",
              keys: ["field.top"], words: ["arc", "enter", "return", "first suggestion", "top hit", "autocomplete", "arrow keys", "command bar"], advanced: true),
        .init(id: "search.keywords", group: "search", icon: "character.cursor.ibeam",
              title: "网站快捷键", detail: "在搜索词前加一个词，即可送到该网站：\"yt cats\"",
              keys: ["search.keywords"], words: ["keyword", "bang"]),
        .init(id: "links.little", group: "links", icon: "rectangle.on.rectangle",
              title: "其他应用中的链接打开于", detail: "快速预览，或 Search 中的标签页",
              more: "小窗口可用 Escape 关闭，或用「在 Search 中打开」（⌘O）转为标签页。标签页会在浏览器窗口当前显示的空间中打开。空间路由、空间选择器和复用已打开标签页的规则仍然生效。",
              keys: [Preferences.littleKey], words: ["little arc", "mini window", "external links", "browser tab", "last-used space"]),
        .init(id: "links.little.tabs", group: "links", icon: "arrow.right.square",
              title: "跳转到已打开该页面的标签页", detail: "来自其他应用的链接会切换到那个标签页，而不是重新打开页面",
              keys: ["links.little.tabs"], words: ["switch to tab", "already open", "duplicate", "existing tab"], advanced: true),
        .init(id: "reader.follows", group: "reading", icon: "circle.righthalf.filled",
              title: "阅读模式跟随浅色与深色", detail: "深色窗口中文章为深底浅字",
              more: "角落里的小开关可让文章为浅色、深色或跟随窗口，设置会沿用到下一篇。",
              keys: ["reader.follows"], words: ["reader", "dark"], kind: .note, findOnly: true),
        .init(id: "float.style", group: "video", icon: "pip",
              title: "浮动视频", detail: "用 Search 自己的窗口，或 macOS 的画中画",
              more: "Search 的窗口无需点击就会浮起视频，并在其中保持页面存活。画中画是 Safari 采用的那套，带系统控件。",
              keys: ["float.style"], words: ["pip", "picture in picture", "mini player"]),
        .init(id: "float.own", group: "video", icon: "pip.exit",
              title: "让视频自行浮起", detail: "离开它所在的标签页或离开 Search 时，正在播放的视频会浮出",
              more: "回来时它会回到标签页中；当它的窗口仍在另一屏幕上可见时则保持不动。⇧⌘P 仍可手动浮起。Google Meet 通话有自己的开关：「Google Meet 自己的小窗口」。",
              keys: ["float.leave", "float.away"], words: ["pip", "picture in picture", "switch apps"], kind: .wide),
        .init(id: "float.minimize", group: "video", icon: "minus.circle",
              title: "最小化浮动视频", detail: "按钮可把浮动视频缩成小份，同一按钮可再展开",
              keys: ["float.minimize"], words: ["minimize", "pip", "collapse", "small"], kind: .note, findOnly: true),
        .init(id: "meet.pip", group: "video", icon: "person.2.crop.square.stack",
              title: "Google Meet 自己的小窗口", detail: "离开 Meet 通话的标签页后，通话会以小窗口跟随，带 Meet 自己的按钮",
              more: "与 Chrome 一样：通话画面的各个磁贴，以及 Meet 自己的静音、摄像头和挂断，浮在所有应用上方的角落。回到通话、或点 Meet 自己的返回标签页按钮即可关闭。Search 会告诉 Meet 自己是 Chrome，这也是 Meet 所要求的。",
              keys: ["meet.pip"], words: ["google meet", "meet", "picture in picture", "pip", "mini window", "call", "video call", "document picture-in-picture"], kind: .note, findOnly: true),
        .init(id: "media.click", group: "video", icon: "play.slash",
              title: "自动播放", detail: "视频是否自行开始播放，以及是否带声音",
              more: "与 Safari 一样。「有声音时停止媒体」允许静音视频自动播放，声音则等你点击；网站卡片可以让它播放声音。「全部允许」让所有网站带声播放，「从不」则都要点击后才开始。",
              keys: [Preferences.waitsKey, Preferences.soundKey],
              words: ["autoplay", "auto-play", "videos wait for a click", "sound", "allow all", "never auto-play", "stop media with sound"]),
        .init(id: "video.keys", group: "video", icon: "space",
              title: "空格与方向键控制视频", detail: "空格可播放或暂停已点击的视频，← → 快退快进五秒，与 Chrome 一致",
              more: "适用于使用浏览器自带控件的视频。网站自行绘制的播放器（如 YouTube）保留它们自己的按键。",
              keys: ["video.keys"], words: ["space bar", "spacebar", "arrow keys", "seek", "pause", "play", "keyboard", "video"], kind: .note, findOnly: true),
        .init(id: "fullscreen.extras", group: "video", icon: "arrow.up.left.and.arrow.down.right",
              title: "全屏", detail: "按两次 Esc 退出，以及全屏时窗口仍在自己的桌面上可用",
              kind: .wide, advanced: true),
        .init(id: "fullscreen.escapeTwice", group: "video", icon: "escape",
              title: "按两次 Esc 退出全屏", detail: "第一次按下会显示提示，与 Arc 一样",
              keys: ["fullscreen.escapeTwice"], words: ["escape", "full screen"], advanced: true, within: "fullscreen.extras"),
        .init(id: "fullscreen.keepsWindow", group: "video", icon: "macwindow",
              title: "全屏期间保留窗口可用", detail: "视频在另一桌面播放时，窗口的标签页仍可在自己的桌面上触及",
              keys: ["fullscreen.keepsWindow"], words: ["full screen", "desktop", "space", "video"], advanced: true, within: "fullscreen.extras"),
        .init(id: "translate.target", group: "pages", icon: "translate",
              title: "翻译语言", detail: "页面在这台 Mac 上翻译",
              keys: ["translate.target"], words: ["translate", "language"]),
        .init(id: "pageZoom", group: "pages", icon: "plus.magnifyingglass",
              title: "页面缩放", detail: "每个网站的起始缩放。⌘+ 与 ⌘− 的缩放按网站分别记住",
              keys: ["pageZoom"], words: ["zoom", "size", "scale"]),
        .init(id: "pages.capture", group: "pages", icon: "camera.viewfinder",
              title: "截取页面", detail: "「显示」菜单中的「截取…」可复制某个区域、某个元素或整个页面",
              more: "框选一个区域、点击某个元素，或选择「整页」；Esc 取消。图片会被复制，并以 PNG 存入你的下载文件夹（除非开启了「仅复制截取」），不会发往任何其他位置。",
              keys: ["pages.capture"], words: ["screenshot", "capture", "snapshot", "picture", "png", "arc"], kind: .note, findOnly: true),
        .init(id: "pages.extras", group: "pages", icon: "camera.viewfinder",
              title: "截取、隐藏元素和页面脚本", detail: "仅复制截取、移动或缩放隐藏的内容，以及运行你自己的脚本",
              kind: .wide, advanced: true),
        .init(id: "pages.capture.copyOnly", group: "pages", icon: "doc.on.clipboard",
              title: "仅复制截取", detail: "图片只复制，不在下载文件夹中保存文件",
              keys: ["pages.capture.copyOnly"], words: ["screenshot", "capture", "clipboard", "copy", "png", "downloads", "save"], advanced: true, within: "pages.extras"),
        .init(id: "hiding.shapes", group: "pages", icon: "arrow.up.and.down.and.arrow.left.and.right",
              title: "用「隐藏元素」移动和缩放", detail: "拖动描边的对象可移动它，拖其右侧或底边可缩放",
              more: "与隐藏的内容一样按网站记住，列在「此网站上已隐藏」中，也可用同样方式还原；⌘Z 撤销最近一次改动。直接点击仍是隐藏。",
              keys: ["hiding.shapes"], words: ["hide elements", "move", "resize", "drag", "size", "position", "zap", "arc", "boost"], advanced: true, within: "pages.extras"),
        .init(id: "sites.scripts", group: "pages", icon: "chevron.left.forwardslash.chevron.right",
              title: "运行你自己的页面脚本", detail: "Scripts 文件夹中声明了运行位置的 JavaScript 文件",
              more: "默认关闭。把带 @match 头的 .js 文件放进 Application Support/Search/Scripts。脚本永远不会在无痕标签页或 Search 自己的页面上运行。",
              keys: ["sites.scripts"], words: ["userscript", "user script", "user scripts", "greasemonkey", "tampermonkey", "violentmonkey", "javascript", "js", "script", "scripts", "match", "inject", "custom script"], kind: .wide, advanced: true, within: "pages.extras"),
        .init(id: "sites.styles", group: "pages", icon: "paintbrush",
              title: "为网站定制样式", detail: "用你自己的规则改变网站外观：显示 › 编辑网站样式…",
              more: "边输入边生效，作用于该网站的每个页面，类似 Arc 的 Boosts。仅支持 CSS：Search 绝不会在页面中运行你写的脚本。关闭后，所有样式都保留但不生效。",
              keys: ["sites.styles"], words: ["boost", "boosts", "css", "style", "stylesheet", "customize", "custom css", "arc", "theme"], findOnly: true),
        .init(id: "pages.120", group: "pages", icon: "speedometer",
              title: "120 Hz 页面刷新", detail: "在支持的屏幕上滚动更顺滑。用电池时更省电",
              more: "页面内的动画与滚动最高可达每秒 120 帧，而 Safari 是 60 帧。",
              keys: ["pages.120.mode", "pages.120"], words: ["promotion", "frame rate", "fps", "smooth", "120"], advanced: true),

        // Spaces & Pins
        .init(id: "arc.setup", group: "arc", icon: "wand.and.stars",
              title: "按 Arc 的方式设置", detail: "标签页放左侧、启用空间与固定行，并采用 Arc 的习惯，例如 12 小时后关闭标签页",
              more: "还会开启「在浮动地址框中新建标签页」「让视频自行浮起」「后退滑动关闭链接打开的标签页」以及「Shift 点击预览链接」。只改动当前关闭的那些设置。用「撤销」可恢复你原来的设置。",
              words: ["arc", "the browser company", "auto archive", "archive", "peek", "picture in picture", "swipe back"]),
        .init(id: "arc.import", group: "arc", icon: "square.and.arrow.down",
              title: "导入 Arc 的空间与固定项", detail: "从这台 Mac 上的 Arc 读取你的空间、固定标签页和文件夹",
              words: ["arc", "import"]),
        .init(id: "spaces", group: "spaces", icon: "square.stack.3d.up",
              title: "空间", detail: "相互独立的标签页集合，用 ⌃1–⌃9 或滑动切换",
              more: "每个空间都可以跟随其他空间的登录状态，或独立开始，之后可在其菜单中修改。若你开启了 Mission Control 自带的 Control-1 至 Control-9，它们会优先占用这些按键。",
              keys: ["spaces"], words: ["workspaces", "profiles", "reorder", "order", "arrange"]),
        .init(id: "spaces.extras", group: "spaces", icon: "rectangle.3.group",
              title: "空间的更多选项", detail: "⌘1–⌘9、每个空间一个按钮、询问链接去向，以及跨空间共用同一标签页",
              kind: .wide, advanced: true),
        .init(id: "spaces.commandNumbers", group: "spaces", icon: "command",
              title: "⌘1–⌘9 切换空间", detail: "标签页改为用 ⌃1–⌃9，与 Arc 一样",
              more: "两套按键互换位置。你在「键盘与鼠标 › 快捷键」中改过的空间按键，仍按你设定的执行。若开启了 Mission Control 自带的 Control-1 至 Control-9，它们会优先占用这些按键。",
              keys: [Preferences.spacesOnCommandKey],
              words: ["arc", "cmd", "command", "control", "ctrl", "spaces", "numbers", "digits", "shortcut", "keys", "⌘1", "⌃1", "switch spaces", "swap"], advanced: true, within: "spaces.extras"),
        .init(id: "spaces.buttons", group: "spaces", icon: "square.grid.3x1.below.line.grid.1x2",
              title: "每个空间一个按钮", detail: "每个空间排在书签旁，一次点击即可到达",
              more: "取代原先空间的单个图标及其菜单。点击当前所在的空间会打开该菜单，最后一个空间后面的 + 可新建空间（可在下方切换）。在侧边栏底部时，这些按钮居中排列。",
              keys: [Preferences.spaceButtonsKey],
              words: ["arc", "spaces", "buttons", "icons", "switcher", "dot", "footer", "bottom"], advanced: true, within: "spaces.extras"),
        .init(id: "spaces.dots", group: "spaces", icon: "circle.grid.2x1",
              title: "其他空间显示为圆点", detail: "当前所在的空间保留其图标",
              more: "其他空间是与其颜色对应的小圆点（没有颜色的空间为灰色），顺序不变。指向其中一个可看名称；点击即前往该空间。",
              keys: [Preferences.spaceDotsKey],
              words: ["zen", "dots", "spaces", "buttons", "small", "compact", "footer"], parent: "spaces.buttons", advanced: true, within: "spaces.extras"),
        .init(id: "spaces.plus", group: "spaces", icon: "plus",
              title: "最后一个空间后显示 +", detail: "用于新建空间，与空间菜单里的「新建空间…」效果相同",
              more: "关闭后，这一行只放各空间的按钮；「新建空间…」仍留在空间菜单中。",
              keys: [Preferences.spacePlusKey],
              words: ["plus", "+", "new space", "add", "button", "hide", "spaces", "footer"], parent: "spaces.buttons", advanced: true, within: "spaces.extras"),
        .init(id: "spaces.heading", group: "spaces", icon: "text.alignleft",
              title: "标签页上方显示空间名称", detail: "显示空间的图标和名称，与 Arc 一样",
              more: "在固定方块下方的一行低调文字，图标使用空间颜色，这样不必看侧边栏底部也能知道自己在哪个空间。仅图标模式下不显示。",
              keys: [Preferences.spaceHeadingKey],
              words: ["arc", "spaces", "name", "title", "heading", "header", "label"], advanced: true, within: "spaces.extras"),
        .init(id: "spaces.wrap", group: "spaces", icon: "arrow.triangle.2.circlepath",
              title: "在两端循环切换空间", detail: "越过最后一个空间回到第一个，在第一个之前回到最后一个",
              more: "滑动、在标签页上滚动滚轮、「下一个空间」「上一个空间」以及鼠标的前进/后退键都会循环，而不会停在「新建空间」卡片上。菜单中的「新建空间…」仍可新建。只有单个空间时，越过它仍会打开那张卡片。默认关闭，除非手动开启。",
              keys: [Preferences.wrapSpacesKey],
              words: ["spaces", "wrap", "loop", "cycle", "round", "ends", "circular", "ring"], advanced: true, within: "spaces.extras"),
        .init(id: "spaces.spread", group: "spaces", icon: "rectangle.split.3x1",
              title: "并排显示所有空间", detail: "底部按钮，可一次铺开所有空间的标签页",
              more: "再次点击它，或点击任一空间中的标签页，即可收起。点击空间名称会前往该空间。",
              keys: [Preferences.spreadDoorKey],
              words: ["spaces", "all", "overview", "expand", "side by side", "columns", "panels", "spread", "footer", "bottom"], advanced: true, within: "spaces.extras"),
        .init(id: "spaces.spreadPages", group: "spaces", icon: "sidebar.left",
              title: "空间旁边的 Search 自有页面", detail: "在面板位置显示书签、下载、设置、历史记录和归档",
              more: "空间铺开期间，⌘,、⇧⌘J、历史记录、已归档标签页和书签列表也会在这里出现，而不是藏在后面的标签页里。「空间」可把面板唤回。",
              keys: [Preferences.spreadPagesKey],
              words: ["spaces", "side by side", "tray", "bookmarks", "downloads", "settings", "history", "archive", "panel", "spread"], advanced: true, within: "spaces.extras"),
        .init(id: "profiles", group: "spaces", icon: "person.2",
              title: "配置文件", detail: "拥有各自登录状态、历史记录和书签的空间",
              more: "默认各用独立窗口，除非开启了「单一窗口中的配置文件」。扩展、密码和设置是共享的。每个配置文件旁的箭头可调整顺序，数字快捷键也按此顺序。",
              words: ["profile", "accounts", "work", "personal", "reorder", "order", "shortcuts"]),
        .init(id: "profiles.oneWindow", group: "spaces", icon: "macwindow",
              title: "单一窗口中的配置文件", detail: "所有配置文件的空间都在一个窗口里，就地切换",
              more: "选择另一个配置文件的空间时，该配置文件的窗口会顶替当前窗口的位置，因此各自仍保留自己的登录状态。关闭这个窗口会一并关闭它们全部。",
              keys: ["profiles.oneWindow"], words: ["arc", "profiles", "single window", "merge"], parent: "profiles", advanced: true),
        .init(id: "spaces.links", group: "spaces", icon: "arrow.triangle.branch",
              title: "把链接发送到空间", detail: "指向你指定的网站的链接会在其所属空间中打开，并带上该空间的登录状态",
              more: "适用于来自其他应用的链接，以及另一空间中的页面在新标签页打开的链接。网站包含其子域名。手动输入的地址、在自身标签页中跟随的链接以及无痕标签页都保持原样。右键标签页可把它的网站发送到其所在空间。其余情况下，来自其他应用且不匹配任何网站的链接会发往同一个空间。",
              keys: [SpaceRoutes.key, SpaceRoutes.rulesKey, SpaceRoutes.otherKey],
              words: ["arc", "air traffic control", "route", "routing", "rules", "domain", "site", "open in space", "default space", "default profile", "everything else", "links from other apps"],
              parent: "spaces"),
        .init(id: "links.ask", group: "spaces", icon: "questionmark.square.dashed",
              title: "询问其他应用中的链接去哪个空间",
              detail: "在链接加载前选择它要打开的空间",
              more: "一个小面板会列出所有空间：按数字键可在对应空间中打开链接，按 Return 则在标记的那个中打开。若开启了「把链接发送到空间」，选「总是」会为其网站保存一条规则。",
              keys: ["links.ask", "links.ask.last"],
              words: ["choose space", "which space", "links from other apps", "panel", "ask"], advanced: true, within: "spaces.extras"),
        .init(id: "pins.sameTab", group: "spaces", icon: "pin",
              title: "跨空间使用同一标签页",
              detail: "在所有空间都保留的固定项，在共享登录状态的空间中共享同一页面",
              more: "在同一窗口的另一个空间中打开共享固定项时，可接着上次的进度继续，无需重新加载页面。",
              keys: ["pins.sameTab"], words: ["shared pins", "video", "playback", "scroll"], advanced: true, within: "spaces.extras"),
        .init(id: "pins.keep", group: "pins", icon: "pin.circle",
              title: "固定项保留其网站", detail: "在别处打开的链接盖在固定项之上，⌘W 把它带回原页面",
              more: "与 Arc、Safari 一样：从固定项点到其他网站的链接会以预览形式盖在其上打开；用 ⌘W 关闭、或在 Search 退出时仍打开的固定项，会回到当初固定的那个页面。若开启了「固定标签页中的链接在新标签页打开」，这些链接会作为标签页打开，而不是预览。",
              keys: ["pins.home", "pins.peek"], words: ["pinned tabs", "go home", "reset pin"], kind: .note, findOnly: true),
        .init(id: "pins.list", group: "pins", icon: "list.bullet.rectangle",
              title: "固定行", detail: "固定项以行的形式排在方块下方，其余项上方有「清除」",
              more: "与 Arc 一样：常驻的网站用方块，收藏的页面用行，其余项上方有一行带「清除」。右键标签页即可把固定为一行。离开原页面的行，点击其图标即可回去。",
              keys: ["pins.list"], words: ["arc", "pinned", "back to pinned page", "reset pin", "favicon", "go home"], parent: "tabs.layout"),
        .init(id: "pins.preview", group: "pins", icon: "rectangle.on.rectangle",
              title: "悬停时预览固定项", detail: "指针停在固定项上，可看其页面缩略图和未读数",
              more: "稍等片刻，固定项旁会出现一张小卡片，显示页面当前的样子；若已休眠则显示离开时的样子，并带有标题，以及 Gmail 等网页邮箱的未读邮件数。显示预览不会加载或唤醒任何页面，无痕标签页的页面永远不会被截取。",
              keys: ["pins.preview"],
              words: ["preview", "hover", "hover card", "glance", "peek", "thumbnail", "pinned", "gmail", "unread", "calendar", "arc"], kind: .note, findOnly: true),
        .init(id: "pins.folders", group: "pins", icon: "folder",
              title: "固定行中的文件夹", detail: "固定行可放进文件夹，文件夹还能再套文件夹，与 Arc 一样",
              more: "右键固定行选择「新建文件夹」，或把一行拖到文件夹上。文件夹点击即折叠，最多三层。从 Arc 迁移时，它的文件夹会原样保留为文件夹。「新建实时文件夹…」会用网站的 RSS 或 Atom 源填充，每半小时刷新一次。",
              keys: ["pins.folders"],
              words: ["arc", "folder", "folders", "nested", "subfolder", "pinned folder", "pinned tabs", "organise", "organize",
                      "live folder", "feed", "rss", "atom"], kind: .note, findOnly: true),
        .init(id: "pins.clicks", group: "pins", icon: "pin",
              title: "固定项上的点击", detail: "⌘ 点击会开新标签页，来自固定项的链接在其旁边打开",
              kind: .wide, advanced: true),
        .init(id: "pins.folderPeek", group: "pins", icon: "folder.badge.questionmark",
              title: "预览折叠的文件夹和分组", detail: "指针停在折叠的文件夹或标签组上，可看其中页面列表",
              more: "半秒后，侧边栏旁会出现一个小列表，显示该文件夹本身的页面（不含其内部文件夹里的），最后打开的排在最前，尚未打开过的排在后面，按文件夹中的顺序。点击可打开其中一个，文件夹保持折叠。实时文件夹不在此列。折叠的标签组标题也有同样效果，列出组内标签页；标签页排在顶部时，列表显示在标题下方。",
              keys: ["pins.folderPeek"],
              words: ["arc", "folder", "folded", "collapsed", "peek", "preview", "hover", "list", "pinned folder", "recent", "tab group", "group"],
              parent: "pins.list", advanced: true),
        .init(id: "tabs.preview", group: "pins", icon: "rectangle.on.rectangle",
              title: "悬停时预览每个标签页", detail: "固定项所用的卡片同样适用于侧边栏中的任何标签页",
              more: "指针停在标签页所在的行、图标列中的磁贴或预览列表中的页面上一会儿，就会出现一张小卡片，显示页面当前的样子；若已休眠则显示离开时的样子，并附标题和未读数。当前位于最前的标签页不会显示。固定项无需开启此项也会显示预览。",
              keys: ["tabs.preview"],
              words: ["preview", "hover", "hover card", "glance", "thumbnail", "tab preview", "tab hover", "chrome"],
              advanced: true, within: "pins.folderPeek"),
        .init(id: "pins.slash", group: "pins", icon: "slash.circle",
              title: "固定行离开原页面时显示斜杠",
              detail: "固定项在别处时，图标与标题之间会出现斜杠",
              more: "与 Arc 一样：在固定行中跟随一个链接，或往里面输入其他地址，这一行会显示为「图标 / 你当前所在页面」，这样偏离原位的固定项就能与安分待在原页面的区分开。一旦固定项回到原页面，或当前位置变成了它的页面，斜杠就消失。仅适用于固定行；方块不受影响。",
              keys: ["pins.slash"],
              words: ["arc", "slash", "pinned row", "pinned url", "away", "wandered", "navigated", "indicator", "separator"],
              advanced: true, within: "pins.clicks"),
        .init(id: "pins.commandNewTab", group: "pins", icon: "command",
              title: "⌘ 点击固定项打开新标签页",
              detail: "在固定项的网站打开新标签页，或把漂移的页面转入散落标签页",
              more: "与 Arc 一样：⌘ 点击固定项会在其地址处打开新标签页；若该固定项已漂离原页面，漂移的页面会保留在散落标签页中，固定项则回到原址开一个新标签页。关闭后，⌘ 点击会把该固定项加入你的标签页选择。",
              keys: ["pins.commandNewTab"],
              words: ["command click", "cmd click", "pinned", "arc", "selection", "multi select"], advanced: true, within: "pins.clicks"),
        .init(id: "pins.linksNewTab", group: "pins", icon: "arrow.up.forward.square",
              title: "固定标签页中的链接在新标签页打开",
              detail: "固定项中点击的链接会开在散落标签页旁，固定项仍留在自己的页面",
              more: "文件夹内的固定项和散落固定项都适用，指向本网站和指向其他网站的链接都算。重定向、表单提交、页面内跳转以及网站自身的登录页仍在固定项内打开。关闭后，站内链接会在固定项内打开，与 Arc 一样。开启期间，它会取代「固定项保留其网站」的预览行为。",
              keys: ["pins.linksNewTab"],
              words: ["pinned", "pinned folder", "links", "new tab", "arc", "pin stays", "open links"], advanced: true, within: "pins.clicks"),
        .init(id: "pins.crossDeletes", group: "pins", icon: "xmark.circle",
              title: "固定行的叉号会删除固定项",
              detail: "指针悬停时，用叉号替代原本放下固定项的减号",
              more: "与散落标签页的叉号关闭方式一致：一次点击同时移除固定项及其页面，与菜单里的「删除」相同，⇧⌘T 可把该页面作为标签页找回。已经放下的固定项也显示叉号。关闭后，减号会放下并保留固定项，与 Arc 一样。仅适用于固定行；方块不受影响。",
              keys: ["pins.crossDeletes"],
              words: ["remove pin", "delete pin", "unpin", "minus", "cross", "close pin", "pinned row", "arc"], advanced: true, within: "pins.clicks"),
        .init(id: "newtab.floating", group: "opening", icon: "rectangle.and.text.magnifyingglass",
              title: "在浮动地址框中新建标签页", detail: "⌘T 会在页面上方升起地址框，与 Arc 一样",
              more: "Return 会在新标签页中打开你输入的内容；Escape、⌘W 或点击别处即可收起。",
              keys: ["newtab.floating"], words: ["command bar", "cmd t", "spotlight"]),
        .init(id: "field.extras", group: "opening", icon: "character.cursor.ibeam",
              title: "⌘T 地址框", detail: "在窗口中央显示，以及查找你已打开的标签页",
              kind: .wide, advanced: true),
        .init(id: "field.window", group: "opening", icon: "rectangle.center.inset.filled",
              title: "地址框位于窗口中央", detail: "让浮动地址框和空白标签页的地址框在窗口中居中",
              more: "覆盖在页面上时，⌘T 和 ⌘L 的地址框位置更高，与 Arc、Zen 一样，侧边栏会随页面一起变暗。空白标签页的地址框保持其高度，分屏中的每个空面板也各有自己的地址框。关闭后，地址框居中于侧边栏旁的页面上。",
              keys: ["field.window"], words: ["command bar", "cmd t", "cmd l", "spotlight", "centre", "center", "position", "arc", "zen"], advanced: true, within: "field.extras"),
        .init(id: "newtab.high", group: "opening", icon: "arrow.up.to.line",
              title: "新标签页的地址框位置更高", detail: "在空白标签页上，地址框靠近窗口顶部，而不是略高于中间",
              more: "与「地址框位于窗口中央」对 ⌘L 的处理一致，这样新标签页后面的背景图能露出其中间部分。关闭后，地址框略高于中线，与之前相同。",
              keys: ["newtab.high"], words: ["new tab", "empty tab", "field", "position", "higher", "top", "y axis", "theme", "background", "picture"], advanced: true, within: "field.extras"),
        .init(id: "newtab.recent", group: "opening", icon: "clock.arrow.circlepath",
              title: "新标签页中显示最近访问", detail: "在你输入之前，⌘T 的地址框会列出最近去过的三个地方",
              more: "「打开空白标签页」会默认选中。按 ↓ 可从这台 Mac 的历史记录中选择最近访问。已经打开的页面不会列出，无痕标签页不提供最近访问。",
              keys: ["newtab.recent"], words: ["recent", "history", "suggestions", "cmd t", "last visited"], kind: .note, findOnly: true),
        .init(id: "newtab.arc", group: "opening", icon: "rectangle.stack",
              title: "⌘T 查找已打开的标签页", detail: "输入时，匹配的已打开标签页或固定项会被选中，按 Return 即前往",
              more: "输入时，优先选中匹配的已打开标签页，其次是固定项，再次是地址框补全到的历史记录位置，这样按 Return 会切换到已有的页面，而不是重复打开。按 ↑ 可取消选中，此时 Return 会打开你输入的内容。",
              keys: ["newtab.arc"], words: ["arc", "open tabs", "switch tab", "pins", "cmd t", "tab search"], advanced: true, within: "field.extras"),
        .init(id: "commandbar", group: "opening", icon: "chevron.right.square",
              title: "地址栏命令", detail: "在地址栏中单独输入 \"settings\" 或 \"new tab\" 即可前往",
              more: "输入名称的一部分，如 \"down\" 或 \"dwn\"，会在列表下方显示该命令，并列出所有名称包含所输词语的菜单命令和设置页面，类似 Arc 的命令栏。",
              keys: ["commandbar"], words: ["commands", "command palette"], kind: .note, findOnly: true),
        .init(id: "news.note", group: "opening", icon: "sparkles",
              title: "更新后显示提示", detail: "新版本首次打开时显示一张简短的卡片",
              keys: [Preferences.updateNoteKey], words: ["update", "updates", "what's new", "whats new", "popup", "pop-up", "card", "release notes", "after update"]),
        .init(id: "start.fresh", group: "opening", icon: "sunrise",
              title: "Search 打开时", detail: "进入新标签页；固定项、分组和已命名标签页仍会恢复，上次的其他标签页则不会",
              keys: [Preferences.freshKey], words: ["restore", "session", "startup", "fresh window", "continue where you left off", "new tab page"]),

        // Passwords
        .init(id: "passwords.open", group: "passwords", icon: "key.viewfinder",
              title: "你的密码", detail: "安全保存在你的 Mac 上，需 Touch ID 才能查看", words: ["keychain"]),
        .init(id: "passwords.save", group: "passwords", icon: "square.and.arrow.down",
              title: "提示保存密码", detail: "每个网站询问一次，拒绝过的网站不再询问",
              keys: ["passwords.save"], words: ["save password"]),
        .init(id: "passwords.fill", group: "passwords", icon: "rectangle.and.pencil.and.ellipsis",
              title: "填写登录信息", detail: "点击登录框，该网站的账号就会从中展开",
              keys: ["passwords.fill"], words: ["autofill", "login"]),
        .init(id: "passwords.fill.prove", group: "passwords", icon: "touchid",
              title: "填充前要求 Touch ID", detail: "在把已保存的密码填入页面之前，要求验证 Touch ID 或 Mac 密码",
              more: "确认过一次后，Search 在一分钟内不会再次询问，直到你的 Mac 休眠或锁定。Apple 密码和扩展会用它们自己的方式询问。",
              keys: ["passwords.fill.prove"], words: ["touch id", "authenticate", "autofill", "lock", "biometric", "fingerprint", "password", "secure"],
              parent: "passwords.fill"),
        .init(id: "passkeys", group: "passwords", icon: "person.badge.key",
              title: "提供通行密钥", detail: "在支持通行密钥的网站上，用 Touch ID 登录",
              keys: ["passkeys"], words: ["webauthn", "touch id"]),
        .init(id: "passwords.apple", group: "apple", icon: "applelogo",
              title: "来自 Apple「密码」App 的密码", detail: "开启「填写登录信息」后，账号和验证码就会出现",
              more: "非官方功能。Search 以 Chrome 扩展的身份，与 Apple 为其 Chrome 扩展提供的辅助程序通信。无痕标签页中永不启用。",
              keys: ["passwords.apple"], words: ["icloud keychain", "apple"]),
        .init(id: "passwords.apple.keep", group: "apple", icon: "timer",
              title: "Search 退出后保持连接", detail: "Search 再次打开或更新时无需重新输入验证码，直到你断开连接",
              more: "Search 自带的一个小进程会在 Search 关闭期间维持 Apple 的辅助程序运行，且只有 Search 能访问它。断开连接或关闭 Apple 密码即会终止。重启 Mac 后需要重新输入验证码。",
              keys: ["passwords.apple.keep"], words: ["apple passwords", "code", "pairing", "relaunch", "restart", "keep"],
              within: "passwords.apple"),
        .init(id: "contacts.fill", group: "forms", icon: "person.crop.rectangle",
              title: "填写你的联系信息", detail: "从「通讯录」读取你的信息，在姓名、邮箱、电话和地址框下方提供",
              more: "点击一次也会填好表单其余的空框。只会读取你自己的名片，且 macOS 会先询问。",
              keys: ["contacts.fill"], words: ["autofill", "address", "email", "phone", "name", "contacts", "me card"]),
        .init(id: "cards.fill", group: "forms", icon: "creditcard",
              title: "保存在 Search 中的卡片和地址", detail: "在结账页的卡片和地址框下方提供，需先通过 Touch ID",
              more: "卡片保存在这台 Mac 的钥匙串中，永不同步，其安全码也从不保存。每次填充都要求 Touch ID 或 Mac 密码（确认一次后对该网站有效一分钟）。只会填入卡片自身的输入框，无论是页面本身的，还是 Stripe 等已知支付服务的框架中的。无痕标签页中永不启用。支付完成后，Search 会询问是否保存你输入的卡片。",
              keys: ["cards.fill"], words: ["credit card", "debit card", "payment", "checkout", "autofill", "wallet", "visa", "mastercard", "address", "shipping", "billing"],
              within: "contacts.fill"),

        // Privacy
        .init(id: "shield", group: "blocking", icon: "shield.lefthalf.filled",
              title: "拦截广告和跟踪器", detail: "阻止那些只做跟踪的公司，以及 YouTube 的广告",
              more: "在 YouTube 上，播放器自身数据中声明的广告会在视频开始前被移除。可在「已关闭的网站」中为某个网站及其子域名关闭此功能，或使用网站卡片。你也可以在这里添加自己的过滤规则。",
              keys: ["shield", "shield.custom"], words: ["adblock", "ad blocker", "ads", "youtube", "allowlist", "whitelist", "filters", "easylist", "ublock"]),
        .init(id: "sites.keep", group: "blocking", icon: "eye.slash",
              title: "阻止跟踪器跨站跟踪你", detail: "默认关闭，除非手动开启，与 Chrome 一样。无痕标签页始终开启",
              more: "开启后（与 Safari 一样），若某网站主要经由跟踪器链接访问（例如从 Google 点到 YouTube、从登录按钮点到 GitHub），在连续一周未在其上点击或输入后，它可能丢失已保存的偏好设置，继而是登录状态。关闭后，你很少打开的网站会保留登录状态，而其他网站内的跟踪器又能跨站跟踪你，与 Chrome 一样。",
              keys: ["sites.keep"], words: ["itp", "cookies", "tracking", "cross-site", "intelligent tracking prevention"]),
        .init(id: "privacy.clickIDs", group: "blocking", icon: "scissors",
              title: "从链接中移除点击跟踪", detail: "从链接中剥离跟踪代码（gclid、fbclid）。无痕标签页始终如此",
              more: "广告网络加到链接上的 ID，用来让网站知道是谁点的。营销活动标签（utm_）会保留，与 Safari 一样。",
              keys: ["privacy.clickIDs"], words: ["gclid", "fbclid", "click id", "link tracking", "tracking parameters"]),
        .init(id: "privacy.gpc", group: "blocking", icon: "hand.raised",
              title: "告知网站不要出售或共享你的数据", detail: "发送信号，要求网站不要出售你的数据。无痕标签页始终如此",
              more: "发送 Sec-GPC: 1 标头，部分法律要求网站遵守它。",
              keys: ["privacy.gpc"], words: ["gpc", "do not sell", "do not track", "dnt", "global privacy control"]),
        .init(id: "privacy.httpsFirst", group: "blocking", icon: "lock",
              title: "优先尝试 HTTPS，并识别 Wi-Fi 登录页", detail: "网站支持时，优先加载页面的安全版本",
              more: "优先 HTTPS：若网站没有 HTTPS，则按原请求加载。本地地址（localhost、.test、.local、IP 地址）保持原样。Wi-Fi 登录检测：开启后，仅当网络发生变化或页面加载失败时，Search 才会检测（经 http 向 captive.apple.com 发一次请求，经 https 向 8.8.8.8 发一次），随后显示一条提示栏提供登录页。关闭后不会执行任何检测。",
              keys: ["privacy.httpsFirst", "network.captivePortal"], words: ["https", "https only", "https first", "secure", "upgrade", "http", "wifi", "wi-fi", "captive", "portal", "login", "sign in", "hotspot", "gateway"]),
        .init(id: "notifications.ask", group: "permissions", icon: "bell.badge",
              title: "允许网站请求发送通知", detail: "只有你允许的网站才能触达你 Mac 的通知",
              keys: ["notifications.ask"], words: ["notifications", "alerts", "push"]),
        .init(id: "privacy.forget", group: "permissions", icon: "arrow.uturn.backward.circle",
              title: "摄像头、麦克风、位置和通知", detail: "每个网站被允许或拒绝了什么",
              words: ["permissions", "camera", "microphone", "location", "reset"]),
        .init(id: "clear.history", group: "clear", icon: "clock.arrow.circlepath",
              title: "历史记录", detail: "你去过的每一个地址",
              more: "「导出…」会把每个页面、其标题以及你最后访问的时间保存为历史记录文件（.json）——格式与 Safari 导出的相同，「迁移数据 › 文件…」可以读回。每个配置文件一个文件。「清除…」可选择回溯多久来遗忘。也可在「文件 › 导出历史记录…」中操作。",
              words: ["clear history", "export", "save", "backup", "json", "download", "archive"]),
        .init(id: "clear.cookies", group: "clear", icon: "person.crop.circle.badge.xmark",
              title: "Cookie 与登录状态", detail: "会让你退出所有网站", words: ["cookies", "sign out"]),
        .init(id: "clear.cache", group: "clear", icon: "internaldrive",
              title: "缓存", detail: "仅清除页面图片和文件的已保存副本", words: ["clear cache", "empty caches", "cache storage"]),

        // Keyboard & Mouse
        // Drawn with the shortcut list; also reachable from Find a setting.
        .init(id: "keys.singleNavigation", group: "shortcuts", icon: "keyboard",
              title: "单键导航", detail: "页面没有占用某个键时，可用 J、K、D、V、空格或 /",
              more: "文本输入框、表单以及页面自身的快捷键会保留它们各自的按键。",
              keys: ["keys.singleNavigation"], words: ["single key", "keyboard shortcuts"], findOnly: true),
        .init(id: "links.peek", group: "mouse", icon: "eye",
              title: "预览链接", detail: "它的页面会在你正在阅读的页面之上以面板形式打开",
              more: "Escape 收起；按另一个键则保留为标签页。",
              keys: ["links.peek", "links.peekClick"], words: ["preview", "shift click", "peek"]),
        .init(id: "peek.split", group: "mouse", icon: "rectangle.split.2x1",
              title: "预览与分屏视图", detail: "预览跟随其标签页，⌥ 点击则分屏，还有分屏控件、把标签页拖到另一个标签页上",
              kind: .wide, advanced: true),
        .init(id: "links.peek.stays", group: "mouse", icon: "eye.slash",
              title: "预览跟随其标签页", detail: "切到其他标签页会隐藏它，其中的视频和声音会暂停；回来时再次显示",
              keys: ["links.peek.stays"], words: ["peek", "keep peek", "switch tabs"], advanced: true, within: "peek.split"),
        .init(id: "links.optionSplit", group: "mouse", icon: "rectangle.split.2x1",
              title: "⌥ 点击链接在分屏视图中打开", detail: "它的页面出现在你正在阅读的页面旁边，与「在分屏视图中打开链接」相同",
              more: "关闭后，⌥ 点击与普通点击一样跟随链接。而在 Safari 中，⌥ 点击会改为下载该链接。",
              keys: ["links.optionSplit"], words: ["option click", "alt click", "split", "side by side", "link", "open beside"], advanced: true, within: "peek.split"),
        .init(id: "split.controls", group: "mouse", icon: "rectangle.split.2x1",
              title: "分屏视图中页面上的控件", detail: "指针悬停时：可把它左移或右移、移出分屏，或关闭",
              more: "与分隔线的右键菜单和「标签页」菜单相同，只是更顺手。",
              keys: ["split.controls"], words: ["split", "side by side", "move page", "swap", "close page", "separate", "buttons", "controls"], advanced: true, within: "peek.split"),
        .init(id: "tabs.dropOnto", group: "mouse", icon: "rectangle.split.2x1",
              title: "把一个标签页拖到另一个上即可分屏", detail: "停在侧边栏某个标签页的中央再松手，两者就组成分屏视图",
              more: "指针所在的半边即为拖来的标签页所占的那半边。关闭后，沿侧边栏往下拖标签页只会移动位置。",
              keys: ["tabs.dropOnto"], words: ["drag", "drop", "split", "side by side", "merge", "combine", "column", "sidebar"], advanced: true, within: "peek.split"),
        .init(id: "tabs.splitRow", group: "mouse", icon: "rectangle.split.2x1.fill",
              title: "分屏在侧边栏中并排成一行", detail: "一个分屏占一行，每个页面各占半行，而不是每页一行",
              keys: ["tabs.splitRow"], words: ["split", "side by side", "half", "50/50", "one line", "column", "sidebar"],
              parent: "tabs.dropOnto", advanced: true, within: "peek.split"),
        .init(id: "mouse.habits", group: "mouse", icon: "computermouse",
              title: "鼠标与按键习惯", detail: "退格键后退、滑动轻点、中键滚动、平滑滚轮、菜单附加项",
              kind: .wide, advanced: true),
        .init(id: "keys.backspaceBack", group: "mouse", icon: "delete.left",
              title: "退格键后退", detail: "⌫ 后退一页，⇧⌫ 前进，与早期浏览器一致",
              more: "仅在你没有在输入框或可编辑文本中打字、且未按住其他键时生效。关闭后，与 Safari 一样：用 ⌘[ 后退。",
              keys: ["keys.backspaceBack"], words: ["backspace", "delete key", "back", "previous page", "go back", "history", "keyboard"], advanced: true, within: "mouse.habits"),
        .init(id: "keys.tabLinks", group: "mouse", icon: "arrow.right.to.line",
              title: "Tab 键依次高亮页面上的每一项", detail: "Tab 也会走到每个链接，而不只是输入框和按钮，与 Safari 一样",
              more: "关闭后，与 Safari 一样：此时 ⌥Tab 会走每一项，而开启本项则跳过链接。按钮和其他控件还会遵循 Mac 的「系统设置 › 键盘 › 键盘导航」。",
              keys: ["keys.tabLinks"], words: ["tab", "tab key", "keyboard navigation", "focus", "links", "highlight", "accessibility", "full keyboard access", "safari", "keyboard"], advanced: true, within: "mouse.habits"),
        .init(id: "keys.escapeStops", group: "mouse", icon: "escape",
              title: "Escape 停止正在加载的页面", detail: "效果如同重新载入按钮变成的 ✕，或 ⌘。",
              more: "仅当 Escape 没有其他可收起的内容时：地址框、查找、预览或面板会优先响应。已加载完成的页面会自己独占 Escape。",
              keys: ["keys.escapeStops"], words: ["escape", "esc", "stop", "stop loading", "cancel", "loading", "safari", "keyboard"], advanced: true, within: "mouse.habits"),
        .init(id: "media.keepKeys", group: "mouse", icon: "playpause",
              title: "让媒体键停留在已暂停的标签页", detail: "播放键和 AirPods 会留给你暂停的那个标签页，而不是 10 秒后就交还",
              more: "关闭后，后台暂停十秒后 Search 会把媒体键交还出去，好让别的音乐 App 接手。如果你常在 Search 里听东西、而按播放键会误开「音乐」，就把它打开。",
              keys: ["media.keepKeys"], words: ["media keys", "play", "pause", "airpods", "now playing", "apple music", "youtube music", "spotify", "audio"], advanced: true, within: "mouse.habits"),
        .init(id: "swipe.taps", group: "mouse", icon: "hand.tap",
              title: "触控板在后退/前进滑动时轻点", detail: "滑动足够远时轻点一下即执行，回退一格时反馈更轻",
              more: "关闭后，前后滑动照常工作，只是触控板不会有轻点反馈。",
              keys: ["swipe.taps"], words: ["haptic", "haptics", "force touch", "tap", "click", "vibration", "feedback", "trackpad", "swipe", "gesture", "back", "forward"],
              advanced: true, within: "mouse.habits"),
        .init(id: "autoscroll", group: "mouse", icon: "arrow.up.and.down.circle",
              title: "用中键滚动", detail: "按下滚轮后移动鼠标即可滚动，与 Windows 一样",
              keys: ["autoscroll"], words: ["middle click", "autoscroll", "wheel"], advanced: true, within: "mouse.habits"),
        .init(id: "wheel.smooth", group: "mouse", icon: "computermouse",
              title: "鼠标滚轮平滑滚动", detail: "滚轮每一格会滑过几帧，与 Chrome 一样，而不是直接跳变",
              more: "触控板和本身就能平滑滚动的鼠标保持原样。按住 ⌘、⌃ 或 ⌥ 时，一格会按原样作用于页面，用于缩放。",
              keys: ["wheel.smooth"], words: ["smooth scrolling", "mouse wheel", "notch", "logitech", "jumpy", "choppy", "chrome"], advanced: true, within: "mouse.habits"),
        .init(id: "bookmarks.fromMenu", group: "mouse", icon: "contextualmenu.and.cursorarrow",
              title: "右键菜单中的选项", detail: "「为这个标签页添加书签」或「为此页面添加书签」，以及「前往」选中的地址（如 example.com）",
              more: "「添加书签」与「书签 › 添加此页面」（⇧⌘B）相同，作用于你右键的标签页；若页面已被收藏，则改为「编辑书签…」。当选中文本本身就是地址、或含有地址时，「前往」会出现在「使用以下引擎搜索」上方，并在新标签页中打开它。",
              keys: ["bookmarks.fromMenu", "menu.goToSelection"],
              words: ["add bookmark", "favorite", "context menu", "contextual menu", "right click", "save page", "tab menu",
                      "go to", "open address", "selected text", "selection", "url", "domain"],
              kind: .wide, advanced: true, within: "mouse.habits"),
        .init(id: "swipe.history", group: "mouse", icon: "hand.draw",
              title: "按住滑动可从历史记录中选择", detail: "后退滑动后手指不松开，即可挑选页面",
              more: "向左或向右滑动并保持手指按下：该方向上的页面会浮现，上下移动即可选择。",
              keys: ["swipe.history"], words: ["gesture", "trackpad", "back"], kind: .note, findOnly: true),
        .init(id: "launcher.on", group: "anywhere", icon: "rectangle.and.text.magnifyingglass",
              title: "在任意应用中打开地址框", detail: "用你自设的按键，在当前应用之上唤起它，与 Spotlight 一样",
              more: "Return 会在最前的 Search 窗口新标签页中打开你输入的内容，或前往已打开该页的标签页，并把 Search 带到前台。Escape、点击别处或再按一次该键即可收起，并回到你原来的位置。当 Search 窗口在最前时，该键留给页面：此时 ⌘L 才是地址框。",
              keys: ["launcher.on", "launcher.key"],
              words: ["spotlight", "launcher", "global", "hotkey", "shortcut", "quick search", "raycast", "alfred", "anywhere"]),
        .init(id: "launcher.key", group: "anywhere", icon: "keyboard",
              title: "按键", detail: "在任意应用中按下它即可唤出地址框",
              keys: ["launcher.key"], words: ["hotkey", "global shortcut", "shift command space"], parent: "launcher.on"),
        .init(id: "launcher.inSearch", group: "anywhere", icon: "macwindow.on.rectangle",
              title: "在 Search 中同样生效", detail: "你的按键在 Search 窗口上也会唤出同一个地址框",
              more: "一个键处处打开地址框。关闭后，当 Search 窗口在最前时该键归页面所有，此时 ⌘L 才是地址框。",
              keys: ["launcher.inSearch"], words: ["hotkey", "global shortcut", "search focused", "in front", "everywhere", "launcher", "spotlight"], within: "launcher.on"),
        .init(id: "launcher.little", group: "anywhere", icon: "macwindow",
              title: "在小窗口中打开", detail: "Return 会在你当前应用之上的小窗口中打开页面，而不是在 Search 窗口里",
              more: "就像其他应用发来的链接那样（设置 › 浏览 › 链接）：一个小窗口展示页面，并带「在 Search 中打开」，可读完就关，也可留着；窗口位于屏幕右侧。已在标签页中打开、并从列表里选中的页面，仍会前往其标签页。开启此项后，该按键在 Search 中也会唤出地址框。",
              keys: ["launcher.little"], words: ["little arc", "little window", "small window", "quick look", "option command n"], parent: "launcher.on", advanced: true),

        // About
        .init(id: "updates.version", group: "updates", icon: "arrow.down.app",
              title: "更新", detail: "每小时自动检查一次", words: ["version", "update"]),
        .init(id: "updates.auto", group: "updates", icon: "arrow.triangle.2.circlepath",
              title: "自动安装更新", detail: "关闭后，Search 会通知你并等待你点「安装」",
              keys: [Updater.installKey], words: ["automatic updates"]),
        .init(id: "updates.notice", group: "updates", icon: "arrow.down.circle",
              title: "有更新就绪时显示提示", detail: "在侧边栏底部显示「更新已就绪」和「重启」，或在标签页旁显示一个胶囊按钮",
              more: "仅在有新版本等待时出现。点它的 ×、或右键 › 隐藏，可将其收起直到下个版本；「重启」在 Search 菜单中也有。",
              keys: [UpdateNotice.key], words: ["update ready", "restart to update", "update notice", "new version"], kind: .note, findOnly: true),
        .init(id: "about.feedback", group: "updates", icon: "envelope",
              title: "发现了问题？", detail: "打开一份已填好版本号的草稿", words: ["bug", "feedback", "report"]),
        .init(id: "about.notes", group: "updates", icon: "sparkles",
              title: "新功能介绍", detail: "每个版本的更新说明，最新的排在最前", words: ["release notes", "changelog"]),
        // An email field each, never sent without a press (OptIn.swift).
        // Only booleans are kept, never the address.
        .init(id: "news.updates", group: "news", icon: "envelope",
              title: "邮件资讯", detail: "很少发送的邮件：只讲实用的新功能和重大更新，别无其他",
              more: "你的邮箱会连同 app-settings 字样以及当前是哪个 Mac 版本一起发送到 searchbrowser.app，并经由我们的邮件服务 Resend。每封邮件都带有退订链接。这台 Mac 只会记住你已订阅，绝不会记住邮箱地址。",
              keys: [OptIn.joinedKey],
              words: ["newsletter", "email", "mailing list", "subscribe", "news", "updates by email"], kind: .wide),
        .init(id: "news.iphone", group: "news", icon: "iphone",
              title: "iPhone 版 Search 测试", detail: "申请 iPhone 版测试，发送到你的邮箱",
              more: "你的邮箱会连同 app-settings 字样一起发送到 searchbrowser.app，用于获取测试资格以及偶尔的测试相关消息。每封邮件都带有退订链接。这台 Mac 只会记住你申请过，绝不会记住邮箱地址。",
              keys: [OptIn.betaKey],
              words: ["iphone", "ios", "beta", "testflight", "mobile", "phone", "email"], kind: .wide),
        .init(id: "devtools", group: "developer", icon: "hammer",
              title: "开发者工具", detail: "为网页开发者准备的可选工具：精简版，或与 Chrome 类似的完整版",
              more: "网页检查器保留在「显示 › 网页检查器」；当「显示 › 开发者」使用完整版开发者工具时，它会占用 ⌥⌘I、⌥⌘J 和 ⌥⌘C。每个包仅在你请求时下载，每次使用前都会校验 Office Commun 的签名，并只在你首次打开其中某个工具时加载。它们的脚本运行在独立环境中，仅作用于你打开它们的那个标签页。「移除」会删除它的所有文件。",
              keys: ["devtools.primary"],
              words: ["devtools", "developer tools", "lighthouse", "audit", "accessibility", "seo", "performance", "recorder",
                      "device toolbar", "responsive", "emulation", "sensors", "geolocation", "mobile",
                      "chrome devtools", "elements", "styles", "console", "network", "sources", "debugger", "breakpoints",
                      "application", "storage", "cookies", "memory", "heap snapshot", "coverage", "css overview", "issues"], advanced: true),
        .init(id: "developer.local", group: "developer", icon: "chevron.left.forwardslash.chevron.right",
              title: "本地网站的开发者模式", detail: "你自己电脑上的页面（localhost、.test）会显示完整地址和一条工具条",
              more: "工具条浮在页面角落：完整地址、网页检查器、忽略缓存重新载入，以及为该网站的重新加载关闭缓存。任何网站都可以通过其网站卡片或 ⇧⌥⌘I 进入或退出开发者模式，并会被记住。关闭后，只有你手动开启的网站才会显示。",
              keys: [DevMode.localKey, DevMode.sitesKey],
              words: ["developer mode", "dev mode", "localhost", "local", "127.0.0.1", "dev server", "full url", "full address",
                      "cache", "disable cache", "hard reload", "inspector", "devtools", "web developer"], advanced: true),
        .init(id: "bench", group: "developer", icon: "terminal",
              title: "允许脚本驱动 Search", detail: "让这台 Mac 上的程序控制它自己的标签页，用于测试",
              more: "它的标签页与你的标签页并排打开，上面带一个烧瓶标记。详见 ./bench。",
              keys: ["bench"], words: ["automation", "script", "developer", "socket"], advanced: true),
        .init(id: "agents", group: "developer", icon: "cursorarrow.rays",
              title: "允许编程智能体使用 Search", detail: "Claude Code 或 Codex 可以请求在它自己的标签页中浏览，而你全程可见",
              more: "每次连接时，窗口都会先询问你，除非你为它勾选了「始终允许」——该选项仅对 Claude Code 自带的 `claude` 提供（由 Anthropic 签名）；记录最多保留 30 天，最后一次使用后保留 7 天，绝不与你的标签页关联，且在你按下「停止」后会再次询问；可在此处清除。页面上不会绘制任何东西：它工作的标签页带一个小圆点，而「停止」位于侧边栏底部（或标签条）以及「文件 › 停止智能体」（⌃⌥⌘.）中，直到它结束。它只在自己新建的标签页中工作；只有你勾选了「允许它查看我打开的标签页」时，它才能读取你的标签页，且绝不会使用你的标签页。它永远看不到密码、卡号、一次性验证码、无痕标签页、Cookie 或设置，也不能下载或选择文件。它仅通过这台 Mac 上的一个文件连接，绝不经过网络：claude mcp add search -- /path/to/Search/search-mcp。",
              keys: ["agents"],
              words: ["agent", "ai", "claude", "claude code", "codex", "mcp", "automation", "computer use", "developer"]),

        // Moved to a menu, or always on: only the find field says so.
        .init(id: "autocorrect", group: "pages", icon: "textformat.abc.dottedunderline",
              title: "输入时自动纠正拼写", detail: "现在位于「编辑 › 拼写和语法」，与 Safari 相同",
              keys: ["autocorrect"], words: ["autocorrect", "spelling", "spell"], findOnly: true),
        .init(id: "inlinePredictions", group: "pages", icon: "text.cursor",
              title: "显示行内预测", detail: "输入时以灰色显示词语的剩余部分；位于「编辑 › 拼写和语法」",
              keys: ["inlinePredictions"], words: ["inline", "predictions", "predictive text", "suggestions", "completion", "autocomplete", "autocorrect", "spelling"], findOnly: true),
        .init(id: "note.split", group: "window", icon: "rectangle.split.2x1",
              title: "分屏视图", detail: "一直可用：⌥ 点按标签页、把标签页拖到页面上，或按 ⌥⌘N",
              keys: ["splitView"], words: ["split", "side by side"], kind: .note, findOnly: true),
        .init(id: "note.groups", group: "newtabs", icon: "folder",
              title: "标签组", detail: "一直可用：右键标签页 › 移到组 › 新建组",
              keys: ["tabs.groups"], words: ["groups", "folders"], kind: .note, findOnly: true),
        .init(id: "note.panel", group: "links", icon: "sidebar.right",
              title: "侧边面板中的网站", detail: "一直可用：显示 › 侧边面板，或右键标签页",
              keys: ["panel.sites"], words: ["side panel", "claude", "chatgpt"], kind: .note, findOnly: true),
        .init(id: "note.translate", group: "pages", icon: "translate",
              title: "在这台 Mac 上翻译页面", detail: "一直可用：右键页面 › 翻译页面",
              keys: ["translate.pages"], words: ["translate", "language"], kind: .note, findOnly: true),
        .init(id: "extensions.sites", group: "extensions", icon: "globe",
              title: "扩展的运行范围", detail: "每个扩展的「运行于」：所有网站、你指定的网站，或点击时",
              more: "网站越少，其余网站占用的内存也越少。右键扩展的按钮可在当前网站运行它。",
              keys: ["extensions.sites"],
              words: ["site access", "sites", "permissions", "host", "on click", "activetab", "memory", "extension"],
              kind: .note, findOnly: true),
        .init(id: "extensions.safariApps", group: "extensions", icon: "safari",
              title: "来自 Safari App 的扩展", detail: "默认关闭，除非你在「设置 › 扩展」底部开启",
              more: "会列出「应用程序」文件夹中随 App 一起提供的 Safari 扩展，以便作为未打包扩展添加。只有它们的 JavaScript 会运行：原生消息传递和内容拦截器无法工作。",
              keys: [SafariApps.key],
              words: ["safari", "safari extension", "app extension", "appex", "mac app"],
              kind: .note, findOnly: true),
        .init(id: "note.awake", group: "memory", icon: "sun.max",
              title: "让选定的网站保持唤醒", detail: "一直可用：在网站卡片上选择「让此网站保持唤醒」",
              keys: ["tabs.keepAwake"], words: ["awake", "sleep"], kind: .note, findOnly: true),
        .init(id: "note.sitesearch", group: "search", icon: "arrow.right.to.line.compact",
              title: "从地址框搜索某个网站", detail: "一直可用：输入 red，按 Tab，即可搜索 Reddit",
              keys: ["search.sites"], words: ["tab to search", "site search"], kind: .note, findOnly: true),
        .init(id: "note.spaceGradient", group: "spaces", icon: "paintpalette",
              title: "空间的颜色或渐变", detail: "随「空间」功能一直可用：空间菜单 › 颜色…，可选单色或渐变",
              keys: ["spaces.gradient"], words: ["gradient", "theme", "colour", "color", "tint", "grain", "arc"], kind: .note, findOnly: true),
        .init(id: "note.sharedpins", group: "pins", icon: "pin",
              title: "在所有空间中保留固定项", detail: "随「空间」功能一直可用：右键固定项 › 在所有空间中保留",
              keys: ["pins.shared"], words: ["favorites", "shared pins"], kind: .note, findOnly: true),
        .init(id: "note.pinback", group: "pins", icon: "arrow.uturn.backward",
              title: "再按一次固定项的编号即可返回", detail: "一直可用：再按一次该固定项的 ⌘ 数字即可回去",
              keys: ["pins.numberBack"], words: ["cmd 1", "toggle"], kind: .note, findOnly: true),
        .init(id: "note.switcher", group: "mouse", icon: "rectangle.stack",
              title: "标签页切换器中的按键", detail: "一直可用：⌃Tab 打开期间可按 ⌃W、⌃R、⌃M 和 ⌃O",
              keys: ["switcher.keys"], words: ["ctrl tab", "switcher"], kind: .note, findOnly: true),
        .init(id: "note.links", group: "links", icon: "link",
              title: "显示链接指向哪里", detail: "一直可用：页面底部显示链接地址",
              keys: ["links.show"], words: ["status bar", "hover"], kind: .note, findOnly: true),
        .init(id: "note.flick", group: "video", icon: "hand.raised.fingers.spread",
              title: "把浮动视频甩到角落", detail: "一直可用：双指一甩，它就飞向所指的角落",
              keys: ["float.flicks"], words: ["flick", "corner"], kind: .note, findOnly: true),
    ] as [SettingsItem]).filter(offered)

    /// Rows for a feature this Mac's WebKit doesn't have aren't listed at
    /// all, on the page or in the find field (see Privacy.swift).
    private static func offered(_ item: SettingsItem) -> Bool {
        switch item.id {
        case "privacy.clickIDs": return ClickIDs.possible
        case "privacy.gpc": return PrivacySignal.possible
        case "tabs.tidy": return TidyTitles.available
        default: return true
        }
    }

    static func item(_ id: String) -> SettingsItem? { items.first { $0.id == id } }

    // MARK: - finding

    /// The rows whose words match what was typed, in the order of the
    /// sections. Every word typed has to be found somewhere in the row; a
    /// single letter, at the start of one of its words (a lone "d" was in
    /// 175 of the rows, every one of them drawn at the first key).
    static func find(_ typed: String) -> [SettingsItem] {
        let words = typed.lowercased().split(whereSeparator: \.isWhitespace).map(String.init)
        guard !words.isEmpty else { return [] }
        let bytes = words.map { Array($0.utf8) }
        return sought
            .filter { row in
                zip(words, bytes).allSatisfy { word, bytes in
                    word.count == 1 ? row.starts.contains(word.first!) : Self.holds(row.hay, bytes)
                }
            }
            .map(\.item)
    }

    /// Whether the row's words hold the typed ones, byte for byte: both are
    /// lowercased the same way, and String's own search, Unicode-aware,
    /// cost a millisecond a key over the index.
    private static func holds(_ hay: [UInt8], _ word: [UInt8]) -> Bool {
        hay.withUnsafeBytes { hay in
            word.withUnsafeBytes { word in
                memmem(hay.baseAddress, hay.count, word.baseAddress, word.count) != nil
            }
        }
    }

    /// Each row's words, lowercased, and the letters its words start with,
    /// worked out once and in the order of the sections, rather than again
    /// for every row at every key typed (idea 1333).
    private static let sought: [(item: SettingsItem, hay: [UInt8], starts: Set<Character>)] = {
        let order = SettingsPanel.Page.allCases
        let groupIndex = Dictionary(groups.enumerated().map { ($1.id, $0) }, uniquingKeysWith: { first, _ in first })
        let pageOf = Dictionary(groups.map { ($0.id, $0.page) }, uniquingKeysWith: { first, _ in first })
        return items
            .map { item -> (item: SettingsItem, hay: String, starts: Set<Character>, rank: (Int, Int)) in
                let page = pageOf[item.group] ?? .general
                // A row under Advanced is found by that word too.
                let hay = ([item.title, item.detail, item.more ?? "", group(item.group)?.title ?? "", page.title,
                            item.advanced ? "advanced" : ""]
                    + item.words + item.keys).joined(separator: " ").lowercased()
                let starts = Set(hay.split { !$0.isLetter && !$0.isNumber }.compactMap(\.first))
                return (item, hay, starts, (order.firstIndex(of: page) ?? 0, groupIndex[item.group] ?? 0))
            }
            // Stable: rows of one group keep the order they are written in.
            .enumerated()
            .sorted { ($0.element.rank.0, $0.element.rank.1, $0.offset) < ($1.element.rank.0, $1.element.rank.1, $1.offset) }
            .map { ($0.element.item, Array($0.element.hay.utf8), $0.element.starts) }
    }()

    /// Whether a dependent row means anything as things are set now. Its
    /// section hides it otherwise; the find field shows it dimmed.
    @MainActor static func applies(_ item: SettingsItem, _ prefs: Preferences) -> Bool {
        // A row of several lines counts while one of them does; a row with
        // a switch of its own and a line under it counts by its own switch.
        if item.within == nil, item.keys.isEmpty, case let lines = lines(of: item.id), !lines.isEmpty {
            return lines.contains { applies($0, prefs) }
        }
        switch item.id {
        // Shown while on whatever the look, so it can always be turned off.
        case "pages.dusk": return prefs.look != .light || prefs.darkensPages
        case "inspector.dark": return prefs.look != .dark
        case "sidebar.roomy", "sidebar.player", "sidebar.doorsUp", "sidebar.foldButton", "sidebar.narrowIcons": return prefs.sidebar && !prefs.sideIcons
        case "sidebar.roomy.squares": return prefs.sidebar && !prefs.sideIcons && prefs.roomyTabs
        case "tabs.sleep.selfSaving": return prefs.sleepsTabs
        case "sidebar.hides", "sidebar.slides", "layout.cards", "pins.list": return prefs.sidebar
        case "extensions.atAddress": return prefs.sidebar && !prefs.iconColumn && prefs.addressLine && !prefs.toolbar
        case "layout.cardsFullScreen": return prefs.sidebar && prefs.cards
        case "sidebar.floating": return prefs.sidebar && !prefs.cards
        case "window.squareFolded": return prefs.sidebar
        case "sidebar.icons.crossMiddle": return prefs.sidebar && (prefs.sideIcons || prefs.narrowsToIcons)
        case "address.width": return prefs.addressLine && !prefs.sidebar
        case "address.place": return prefs.addressLine && prefs.sidebar
        case "address.floatingOnCommand", "address.floatingOnClick": return prefs.addressLine
        case "tabs.livePages": return prefs.mirrorsTabs
        case "tabs.clickKeepsName": return prefs.addressLine && !prefs.iconColumn && !prefs.tabClickRenames
        // A click that edits nothing, or edits the name, has no card to leave out.
        case "tabs.clickRenames": return !prefs.iconColumn
        case "tabs.liquid": return LiquidTab.available && !(prefs.sidebar && prefs.sideIcons)
        case "tabs.liquid.pins": return LiquidTab.available && prefs.liquidTabs && !(prefs.sidebar && prefs.sideIcons)
        case "window.glass.style": return prefs.glass && GlassStyle.liquidAvailable
        // With spaces on they are in the space's Colour…, beside its colour.
        case "window.glass.clear", "window.glass.grain": return prefs.glass && !prefs.usesSpaces
        case "pins.folders", "pins.slash": return prefs.sidebar && prefs.listsPins
        case "pins.folderPeek": return prefs.sidebar || prefs.usesTabGroups
        case "tabs.preview": return prefs.sidebar
        case "sidebar.foldIcons", "sidebar.foldStays": return prefs.sidebar && !prefs.sideHides
        case "bookmarks.side": return prefs.sidebar && prefs.bookmarksBar
        // Icons only: on the bar above the page or in the column alike.
        case "bookmarks.iconsOnly": return prefs.bookmarksBar
        case "bookmarks.newTabOnly": return prefs.bookmarksBar && !prefs.sideBookmarks
        case "passwords.fill.prove": return prefs.fillsPasswords
        case "passwords.apple.keep": return prefs.applePasswords
        case "toolbar.left", "tabs.compact": return !prefs.sidebar
        case "address.paneToolbars": return prefs.toolbar && prefs.splitView
        case "profiles.oneWindow": return Profiles.shared.several
        case "spaces.links", "links.ask", "spaces.buttons", "spaces.spread", "spaces.wrap", "spaces.heading", "pins.sameTab": return prefs.usesSpaces
        case "spaces.dots", "spaces.plus": return prefs.showsSpaceButtons
        case "spaces.spreadPages": return prefs.usesSpaces && prefs.spreadDoor
        case "tabs.frontBeside", "tabs.newAfterCurrent": return prefs.newTabPlace == .next
        case "newtab.recent", "newtab.arc": return prefs.floatingNewTab
        case "mail.default": return prefs.webmail != .none
        case "links.peek.stays": return prefs.peeksLinks || prefs.pinsPeek
        case "tabs.dropOnto": return prefs.sidebar
        case "tabs.splitRow": return prefs.sidebar && prefs.splitsOnDrop
        case "launcher.key", "launcher.inSearch": return prefs.launcher
        case "pages.capture.copyOnly": return prefs.capturesPages
        case "icloud.erase": return ICloudSync.shared.on
        default: return true
        }
    }

    /// What a dimmed dependent row says instead of its own line, as things
    /// are set now: Transparency and Grain are dimmed for two reasons, and
    /// with Glass off the space's Colour… has no Glass section to send you to.
    @MainActor static func needs(_ item: SettingsItem, _ prefs: Preferences) -> String {
        // Not a `case … where`: its condition would hold for the last name only.
        if ["window.glass.clear", "window.glass.grain"].contains(item.id), !prefs.glass {
            return "需开启「毛玻璃」后才能使用，见「外观 › 窗口」"
        }
        return needs(item)
    }

    /// What a dimmed dependent row says instead of its own line.
    static func needs(_ item: SettingsItem) -> String {
        switch item.id {
        case "pages.dusk": return "Search 未设为「浅色」时可用"
        case "inspector.dark": return "Search 未设为「深色」时可用"
        case "toolbar.left", "tabs.compact", "address.width", "window.top": return "标签页排在顶部时可用"
        case "bookmarks.extras": return "显示书签栏时可用"
        case "tabs.click": return "侧边栏显示标题、或标签页排在顶部时可用"
        case "sidebar.roomy", "sidebar.doorsUp", "sidebar.foldButton", "sidebar.narrowIcons": return "侧边栏显示标题时可用"
        case "sidebar.roomy.squares": return "开启「更宽松的标签页」且侧边栏显示标题时可用"
        case "extensions.atAddress": return "地址显示在侧边栏时可用"
        case "address.floatingOnCommand", "address.floatingOnClick": return "开启「始终显示地址栏」时可用"
        case "tabs.livePages": return "开启「所有窗口共享同一组标签页」时可用"
        case "address.paneToolbars": return "开启分屏视图、且地址栏位于页面上方时可用"
        case "tabs.liquid": return LiquidTab.available ? "侧边栏显示标题、或标签页排在顶部时可用" : "液态玻璃需要 macOS 26"
        case "window.glass.style": return GlassStyle.liquidAvailable ? "需开启「毛玻璃」" : "液态玻璃需要 macOS 26"
        case "window.glass.clear", "window.glass.grain": return "开启空间后，在空间菜单 › 颜色… 中设置"
        case "sidebar.foldIcons", "sidebar.foldStays": return "侧边栏排在侧边、且未设为「指针到边缘才出现」时可用"
        case "layout.cardsFullScreen": return "标签页排在侧边、且开启「页面以卡片形式呈现」时可用"
        case "sidebar.floating": return "标签页排在侧边、且为「铺满边缘」时可用"
        case "icloud.erase": return "开启「通过 iCloud 同步」时可用"
        case "tabs.clickKeepsName": return "需始终显示地址栏、侧边栏显示标题或标签页排在顶部，并关闭「双击重命名」"
        case "tabs.clickRenames": return "侧边栏显示标题、或标签页排在顶部时可用"
        case "profiles.oneWindow": return "有多个配置文件时可用"
        case "spaces.links", "links.ask", "spaces.buttons", "spaces.spread", "spaces.wrap", "spaces.heading", "pins.sameTab": return "开启空间后可用"
        case "spaces.dots", "spaces.plus": return "开启「每个空间一个按钮」后可用"
        case "spaces.spreadPages": return "开启「并排显示所有空间」后可用"
        case "sidebar.player": return "侧边栏显示标题时可用"
        case "tabs.frontBeside", "tabs.newAfterCurrent": return "新标签页位置设为「当前之后」时可用"
        case "newtab.recent", "newtab.arc": return "新标签页使用浮动地址框时可用"
        case "mail.default": return "为邮件链接选定了网页邮箱时可用"
        case "links.peek.stays": return "链接或固定项以预览方式打开时可用"
        case "tabs.splitRow": return "开启「把一个标签页拖到另一个上即可分屏」后可用"
        case "launcher.key", "launcher.inSearch": return "开启「在任意应用中打开地址框」后可用"
        case "bookmarks.side": return "显示书签栏且标签页排在侧边时可用"
        case "pins.folderPeek": return "标签页排在侧边、或开启标签组时可用"
        case "pins.slash": return "开启「固定行」后可用"
        default: return "标签页排在侧边时可用"
        }
    }
}

// MARK: - merged controls

/// Tabs: across the top, a column down either side, or that column as
/// icons only. Reads and writes `sidebar` and `sidebar.position`, as the
/// two switches did, and `sidebar.icons`. Icons only keeps the side the
/// column was on.
enum TabsLayout: String, CaseIterable, Identifiable {
    case top, left, right, icons
    var id: String { rawValue }
    var title: String {
        switch self {
        case .top: return "顶部"
        case .left: return "左侧"
        case .right: return "右侧"
        case .icons: return "仅图标"
        }
    }
}

/// Sleep tabs: Never, or how soon. `tabs.sleep` and `tabs.sleep.pace`.
enum SleepChoice: String, CaseIterable, Identifiable {
    case never, later, normal, sooner
    var id: String { rawValue }
    var title: String { self == .never ? "从不" : pace!.title }
    var pace: SleepPace? { SleepPace(rawValue: rawValue) }
    var detail: String {
        guard let pace else { return "每个标签页都会一直保留它的页面，无论你离开多久。" }
        return pace.detail.replacingOccurrences(of: "。", with: "") + "，标签页会休息，回去时再唤醒。"
    }
}

/// Float the video on its own: `float.leave` and `float.away`.
enum FloatOwn: String, CaseIterable, Identifiable {
    case never, tabs, tabsOrApps
    var id: String { rawValue }
    var title: String {
        switch self {
        case .never: return "从不"
        case .tabs: return "切换标签页时"
        case .tabsOrApps: return "切换标签页或应用时"
        }
    }
}

/// Auto-play, as Safari's three. `media.sound` and `media.click`.
enum AutoplayChoice: String, CaseIterable, Identifiable {
    case all, muted, never
    var id: String { rawValue }
    var title: String {
        switch self {
        case .all: return "允许全部自动播放"
        case .muted: return "有声音时停止媒体"
        case .never: return "从不自动播放"
        }
    }
}

/// Peek at a link: Off, or the click that does it. `links.peek` and
/// `links.peekClick`.
enum PeekChoice: String, CaseIterable, Identifiable {
    case off, shift, optionShift, optionCommand
    var id: String { rawValue }
    var title: String { self == .off ? "关闭" : click!.title }
    var click: PeekClick? { PeekClick(rawValue: rawValue) }
}

extension Preferences {
    var tabsLayout: TabsLayout {
        get { !sidebar ? .top : sideIcons ? .icons : (sidePosition == .right ? .right : .left) }
        set {
            switch newValue {
            case .top:
                sidebar = false
            case .icons:
                sideIcons = true
                sidebar = true
            case .left, .right:
                sidePosition = newValue == .right ? .right : .left
                sideIcons = false
                sidebar = true
            }
        }
    }

    var sleepChoice: SleepChoice {
        get { sleepsTabs ? (SleepChoice(rawValue: sleepPace.rawValue) ?? .normal) : .never }
        set {
            if let pace = newValue.pace { sleepPace = pace; sleepsTabs = true } else { sleepsTabs = false }
        }
    }

    /// Away alone (never seen from the switches, but possible) reads as the
    /// nearest choice that includes it.
    var floatOwn: FloatOwn {
        get { floatsAway ? .tabsOrApps : (floatsOnLeave ? .tabs : .never) }
        set {
            floatsOnLeave = newValue != .never
            floatsAway = newValue == .tabsOrApps
        }
    }

    var pinsKeepSite: Bool {
        get { pinsGoHome || pinsPeek }
        set { pinsGoHome = newValue; pinsPeek = newValue }
    }

    /// Both on (never from Settings, but possible) reads as Never.
    var autoplay: AutoplayChoice {
        get { waitsForPlay ? .never : (playsSound ? .all : .muted) }
        set {
            waitsForPlay = newValue == .never
            playsSound = newValue == .all
        }
    }

    var peekChoice: PeekChoice {
        get { peeksLinks ? (PeekChoice(rawValue: peekClick.rawValue) ?? .shift) : .off }
        set {
            if let click = newValue.click { peekClick = click; peeksLinks = true } else { peeksLinks = false }
        }
    }

    /// Set Up Like Arc: what it turns on, and what was there before, so
    /// Undo can put it back.
    struct ArcSetup {
        /// The three keys the tabs' layout is made of, so Undo puts back
        /// the side and icons a top layout kept underneath.
        var side: (shown: Bool, icons: Bool, position: SidebarPosition)
        var spaces: Bool
        var rows: Bool
        var keep: (home: Bool, peek: Bool)
        var floating: Bool
        /// Arc's habits, added after 1.0.7: tabs that close themselves,
        /// the video that floats out, swipe back closing a link's tab, and
        /// peek. Kept key by key, so Undo puts back the exact choice.
        var life: TabLife
        var float: (leave: Bool, away: Bool)
        var swipeCloses: Bool
        var peek: (on: Bool, click: PeekClick)
    }

    var arcSnapshot: ArcSetup {
        ArcSetup(side: (sidebar, sideIcons, sidePosition), spaces: usesSpaces, rows: listsPins, keep: (pinsGoHome, pinsPeek), floating: floatingNewTab,
                 life: tabLife, float: (floatsOnLeave, floatsAway), swipeCloses: swipeBackCloses, peek: (peeksLinks, peekClick))
    }

    /// Any duration, float or click someone chose counts: Set Up only
    /// turns on what is off, with Arc's own (12 hours, on leaving a tab,
    /// Shift-click), and leaves a choice already made alone.
    var looksLikeArc: Bool {
        tabsLayout == .left && usesSpaces && listsPins && pinsGoHome && pinsPeek && floatingNewTab
            && tabLife != .never && floatOwn != .never && swipeBackCloses && peeksLinks
    }

    /// Turns Arc's way on and says what changed.
    @discardableResult
    func setUpLikeArc() -> [String] {
        var changed: [String] = []
        if tabsLayout != .left { tabsLayout = .left; changed.append("标签页放左侧") }
        if !usesSpaces { usesSpaces = true; changed.append("空间") }
        if !listsPins { listsPins = true; changed.append("固定行") }
        if !(pinsGoHome && pinsPeek) { pinsKeepSite = true; changed.append("固定项保留其网站") }
        if !floatingNewTab { floatingNewTab = true; changed.append("浮动新标签页") }
        if tabLife == .never { tabLife = .halfDay; changed.append("12 小时后关闭标签页") }
        if floatOwn == .never { floatOwn = .tabs; changed.append("视频自行浮起") }
        if !swipeBackCloses { swipeBackCloses = true; changed.append("后退滑动关闭链接标签页") }
        if !peeksLinks { peekChoice = .shift; changed.append("Shift 点击预览链接") }
        return changed
    }

    /// Only what differs is written back, so a key Set Up never touched
    /// stays as unwritten as it was.
    func restore(_ before: ArcSetup) {
        if sidePosition != before.side.position { sidePosition = before.side.position }
        if sideIcons != before.side.icons { sideIcons = before.side.icons }
        if sidebar != before.side.shown { sidebar = before.side.shown }
        if usesSpaces != before.spaces { usesSpaces = before.spaces }
        if listsPins != before.rows { listsPins = before.rows }
        if pinsGoHome != before.keep.home { pinsGoHome = before.keep.home }
        if pinsPeek != before.keep.peek { pinsPeek = before.keep.peek }
        if floatingNewTab != before.floating { floatingNewTab = before.floating }
        if tabLife != before.life { tabLife = before.life }
        if floatsOnLeave != before.float.leave { floatsOnLeave = before.float.leave }
        if floatsAway != before.float.away { floatsAway = before.float.away }
        if swipeBackCloses != before.swipeCloses { swipeBackCloses = before.swipeCloses }
        if peekClick != before.peek.click { peekClick = before.peek.click }
        if peeksLinks != before.peek.on { peeksLinks = before.peek.on }
    }

}

/// Set Up Like Arc, wherever it is offered (Settings, the welcome, after
/// Arc's spaces are brought over): what was there before it, for one Undo
/// shared by all three.
@MainActor
final class LikeArc: ObservableObject {
    static let shared = LikeArc()
    @Published private(set) var before: Preferences.ArcSetup?

    /// Sets it up, keeps what was there, and says what changed.
    @discardableResult
    func setUp(_ prefs: Preferences) -> [String] {
        let was = prefs.arcSnapshot
        let changed = prefs.setUpLikeArc()
        if !changed.isEmpty { before = was }
        return changed
    }

    func undo(_ prefs: Preferences) {
        guard let before else { return }
        prefs.restore(before)
        self.before = nil
    }

    /// Undo is there while it is still set up like Arc: changed by hand
    /// since, there is nothing to undo.
    func undoable(_ prefs: Preferences) -> Bool { before != nil && prefs.looksLikeArc }

    static func said(_ changed: [String]) -> String {
        changed.isEmpty ? "已按 Arc 的方式设置" : "已开启：" + changed.joined(separator: "、")
    }
}

// MARK: - for the bench

extension SettingsIndex {
    /// The merged controls as Settings shows them, and the switches whose
    /// defaults changed: what Tests/settings_layout.py reads back.
    @MainActor static func values(_ prefs: Preferences) -> [String: Any] {
        [
            "glyph": prefs.glyph.rawValue,
            "tabs.layout": prefs.tabsLayout.rawValue,
            "tabs.sleep": prefs.sleepChoice.rawValue,
            "float.own": prefs.floatOwn.rawValue,
            "pins.keep": prefs.pinsKeepSite,
            "pins.sameTab": prefs.pinsSameTab,
            "pins.home": prefs.pinsGoHome,
            "pins.peek": prefs.pinsPeek,
            "pins.linksNewTab": prefs.pinLinksOpenTabs,
            "keys.singleNavigation": prefs.singleKeyNavigation,
            "keys.backspaceBack": prefs.backspaceGoesBack,
            "keys.tabLinks": prefs.tabHighlightsLinks,
            "keys.escapeStops": prefs.escapeStopsLoading,
            "media.keepKeys": prefs.keepsMediaKeys,
            "motion.snappySpaces": prefs.snappySpaces,
            "swipe.taps": prefs.swipeTaps,
            "sites.scripts": prefs.userScripts,
            "tabs.newEveryTime": prefs.newTabEveryTime,
            "tabs.newAfterCurrent": prefs.newTabAfterCurrent,
            "links.peek": prefs.peekChoice.rawValue,
            "media.click": prefs.autoplay.rawValue,
            "pages.120": prefs.fastPages.rawValue,
            "swipe.history": prefs.holdsHistory,
            "tabs.address": prefs.showsAddress,
            "tabs.pullRequestStatus": prefs.showsPullRequestStatus,
            "links.show": prefs.showsLinks,
            "float.flicks": prefs.floatFlicks,
            "arc": prefs.looksLikeArc,
            "profiles.oneWindow": prefs.profilesInOneWindow,
            "tabs.privateWindow": prefs.privateTabsInSeparateWindow,
            "tabs.newPrivate": prefs.newTabsArePrivate,
            "tabs.mirror": prefs.mirrorsTabs,
            "tabs.livePages": prefs.movesLivePages,
            "sidebar.slides": prefs.slidesColumn,
            "always": [
                "splitView": prefs.splitView, "tabs.groups": prefs.usesTabGroups,
                "panel.sites": prefs.sitesInPanel, "translate": PageTranslator.enabled,
                "tabs.keepAwake": prefs.keepsSitesAwake, "search.sites": prefs.searchesSites,
                "pins.shared": prefs.sharesPins, "pins.numberBack": prefs.pinNumberGoesBack,
                "switcher.keys": prefs.switcherKeys,
            ],
        ]
    }

    /// A merged control moved as Settings moves it. False for an id or a
    /// value it doesn't know.
    @MainActor static func apply(_ id: String, _ value: Any, to prefs: Preferences) -> Bool {
        switch id {
        case "tabs.layout":
            guard let layout = (value as? String).flatMap(TabsLayout.init) else { return false }
            prefs.tabsLayout = layout
        case "tabs.pullRequestStatus":
            guard let on = value as? Bool else { return false }
            prefs.showsPullRequestStatus = on
        case "tabs.sleep":
            guard let choice = (value as? String).flatMap(SleepChoice.init) else { return false }
            prefs.sleepChoice = choice
        case "float.own":
            guard let choice = (value as? String).flatMap(FloatOwn.init) else { return false }
            prefs.floatOwn = choice
        case "pins.keep":
            guard let on = value as? Bool else { return false }
            prefs.pinsKeepSite = on
        case "tabs.privateWindow":
            guard let on = value as? Bool else { return false }
            prefs.privateTabsInSeparateWindow = on
        case "tabs.newPrivate":
            guard let on = value as? Bool else { return false }
            prefs.newTabsArePrivate = on
        case "tabs.mirror":
            guard let on = value as? Bool else { return false }
            prefs.mirrorsTabs = on
        case "tabs.livePages":
            guard let on = value as? Bool else { return false }
            prefs.movesLivePages = on
        case "pins.sameTab":
            guard let on = value as? Bool else { return false }
            prefs.pinsSameTab = on
        case "pins.folders":
            guard let on = value as? Bool else { return false }
            prefs.pinFolders = on
        case "pins.linksNewTab":
            guard let on = value as? Bool else { return false }
            prefs.pinLinksOpenTabs = on
        case "keys.singleNavigation":
            guard let on = value as? Bool else { return false }
            prefs.singleKeyNavigation = on
        case "keys.backspaceBack":
            guard let on = value as? Bool else { return false }
            prefs.backspaceGoesBack = on
        case "keys.tabLinks":
            guard let on = value as? Bool else { return false }
            prefs.tabHighlightsLinks = on
        case "keys.escapeStops":
            guard let on = value as? Bool else { return false }
            prefs.escapeStopsLoading = on
        case "media.keepKeys":
            guard let on = value as? Bool else { return false }
            prefs.keepsMediaKeys = on
        case "motion.snappySpaces":
            guard let on = value as? Bool else { return false }
            prefs.snappySpaces = on
        case "swipe.taps":
            guard let on = value as? Bool else { return false }
            prefs.swipeTaps = on
        case "sites.scripts":
            guard let on = value as? Bool else { return false }
            prefs.userScripts = on
        case "tabs.newEveryTime":
            guard let on = value as? Bool else { return false }
            prefs.newTabEveryTime = on
        case "tabs.newAfterCurrent":
            guard let on = value as? Bool else { return false }
            prefs.newTabAfterCurrent = on
        case "sidebar.slides":
            guard let on = value as? Bool else { return false }
            prefs.slidesColumn = on
        case "downloads.icons":
            guard let on = value as? Bool else { return false }
            prefs.downloadIcons = on
        case "sidebar.floating":
            guard let on = value as? Bool else { return false }
            prefs.floatingColumn = on
        case "window.lightsFullScreen":
            guard let on = value as? Bool else { return false }
            prefs.lightsInFullScreen = on
        case "window.menuBarOver":
            guard let on = value as? Bool else { return false }
            prefs.menuBarOverPage = on
        case "profiles.oneWindow":
            guard let on = value as? Bool else { return false }
            prefs.profilesInOneWindow = on
        case "links.peek":
            guard let choice = (value as? String).flatMap(PeekChoice.init) else { return false }
            prefs.peekChoice = choice
        case "media.click":
            guard let choice = (value as? String).flatMap(AutoplayChoice.init) else { return false }
            prefs.autoplay = choice
        case "arc.setup":
            LikeArc.shared.setUp(prefs)
        case "arc.undo":
            LikeArc.shared.undo(prefs)
        default:
            return false
        }
        return true
    }

    static func describe(_ item: SettingsItem) -> [String: Any] {
        ["id": item.id, "page": item.page.rawValue, "group": item.group,
         "groupTitle": group(item.group)?.title ?? "", "title": item.title, "detail": item.detail,
         "keys": item.keys, "findOnly": item.findOnly, "note": item.kind == .note,
         "parent": item.parent ?? "", "advanced": item.advanced, "within": item.within ?? ""]
    }
}
