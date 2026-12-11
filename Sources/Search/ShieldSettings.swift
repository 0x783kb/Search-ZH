import SwiftUI

struct ShieldSettings: View {
    @ObservedObject private var shield = Shield.shared
    @ObservedObject private var custom = CustomFilters.shared
    @State private var site = ""
    @State private var listURL = ""
    @State private var draft = ""

    private var newSite: String? {
        Shield.normalizedHost(site).flatMap { shield.paused.contains($0) ? nil : $0 }
    }

    private var newList: URL? {
        CustomFilters.subscriptionURL(listURL).flatMap { custom.lists.contains($0.absoluteString) ? nil : $0 }
    }

    var body: some View {
        Rule()
        Line("已对其关闭的网站", "包含子域名。已打开的页面会在重新载入后生效。") {
            HStack(spacing: 8) {
                TextField("网站", text: $site, prompt: Text(verbatim: "example.com"))
                    .frame(maxWidth: 145)
                    .onSubmit(addSite)
                Pill("添加", action: addSite)
                    .fixedSize(horizontal: true, vertical: false)
                    .disabled(newSite == nil)
            }
        }
        ForEach(shield.paused.sorted(), id: \.self) { host in
            Rule()
            Line(host) {
                Pill("移除") { shield.pause(host, false) }
                    .accessibilityLabel("将 \(host) 从已关闭 Shield 的网站中移除")
            }
        }
        Rule()
        Line("使用我自己的过滤器", "用 uBlock Origin 或 Adblock Plus 语法添加规则和过滤列表。") {
            Switch(on: Binding(get: { custom.enabled }, set: custom.setEnabled))
                .accessibilityLabel("使用我自己的过滤器")
        }
        if custom.enabled {
            customSettings
        }
    }

    private var customSettings: some View {
        Group {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("我的过滤器").font(.system(size: 13)).foregroundStyle(Palette.ink)
                    Spacer()
                    Pill("保存") { custom.save(draft) }.disabled(draft == custom.myFilters)
                }
                TextEditor(text: $draft)
                    .font(.system(size: 12, design: .monospaced))
                    .frame(height: 100)
                    .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(Palette.hairline))
                    .accessibilityLabel("我的过滤器")
                Text("每行一条过滤规则。例外只对自定义过滤生效。要彻底关闭某个网站的拦截，请使用「已对其关闭的网站」。")
                    .font(.system(size: 11.5))
                    .foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .onAppear { draft = custom.myFilters }
            .onChange(of: custom.myFilters) { old, new in
                if draft == old { draft = new }
            }
            Rule()
            Line("过滤订阅", "添加一个 HTTPS 过滤列表网址。") {
                HStack(spacing: 8) {
                    TextField("过滤列表网址", text: $listURL, prompt: Text(verbatim: "https://example.com/filters.txt"))
                        .frame(maxWidth: 160)
                        .onSubmit(addList)
                    Pill("添加", action: addList)
                        .fixedSize(horizontal: true, vertical: false)
                        .disabled(newList == nil)
                }
            }
            ForEach(custom.lists, id: \.self) { list in
                Rule()
                Line(list, listStatus(list)) {
                    Pill("移除") { custom.remove(list) }
                        .accessibilityLabel("移除订阅 \(list)")
                }
            }
            Rule()
            Line("\(custom.ruleCount) rules, \(custom.skippedCount) skipped",
                 custom.trouble ?? (custom.refreshing ? "正在更新订阅…"
                    : (custom.compiling ? "正在准备过滤规则，可能需要几分钟…" : nil))) {
                Pill("立即更新") { custom.updateNow() }
                    .disabled(custom.lists.isEmpty || custom.refreshing)
            }
        }
    }

    private func addSite() {
        guard let host = newSite else { return }
        shield.pause(host, true)
        site = ""
    }

    private func addList() {
        guard let url = newList else { return }
        custom.add(url)
        listURL = ""
    }

    private func listStatus(_ list: String) -> String? {
        let date = custom.lastUpdated[list]?.formatted(date: .abbreviated, time: .shortened)
        if let trouble = custom.listTrouble[list] {
            if let date { return "\(trouble). Last updated \(date)" }
            return trouble
        }
        return date.map { "Last updated \($0)" }
    }
}
