import AppKit
import SwiftUI

// What you see of saved cards and addresses (Cards.swift): the question
// after a form with a card went out, and the list in Settings › Passwords,
// under Fill in your contact details, with Add, Edit and Remove. A number
// is never shown in the list, only its last four digits; Edit shows it
// once the Mac's owner has said yes.

/// "Save Visa •••• 1234 in Search?" at the foot of the window.
struct CardSaveOffer: View {
    @ObservedObject var browser: Browser
    let offer: Browser.CardOffer

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) { question; actions }.fixedSize()
            VStack(alignment: .leading, spacing: 12) {
                question
                ViewThatFits(in: .horizontal) {
                    actions.fixedSize()
                    VStack(alignment: .leading, spacing: 10) { buttons }
                }
            }
        }
        .font(.system(size: 12))
        .buttonStyle(.plain)
        .padding(.leading, 16)
        .padding(.trailing, 12)
        .padding(.vertical, 9)
        .background(Palette.ground, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(Palette.hairline, lineWidth: 1))
        .shadow(color: .black.opacity(0.12), radius: 20, y: 6)
    }

    private var question: some View {
        Text(CardKeeper.macHasPassword
             ? "Save \(offer.title) · \(offer.secret.expiry.short) in Search? The security code is never kept."
             : "\(CardKeeper.needsPassword), then Search can keep \(offer.title).")
            .font(.system(size: 12.5))
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var actions: some View { HStack(spacing: 12) { buttons } }

    @ViewBuilder
    private var buttons: some View {
        Button("保存") { browser.keepCardOffer() }
            .foregroundStyle(Palette.ground)
            .padding(.horizontal, 11)
            .padding(.vertical, 5)
            .background(Palette.ink, in: Capsule())
        Button("稍后") { browser.dropCardOffer() }
            .foregroundStyle(Palette.muted)
        Button("此处不再询问") { browser.neverCardOffer() }
            .foregroundStyle(Palette.muted)
    }
}

/// Settings › Passwords, under Fill in your contact details, while Cards and
/// addresses saved in Search is on.
struct SavedCardsSettings: View {
    @ObservedObject var browser: Browser
    @State private var cards: [SavedCard] = []
    @State private var places: [SavedAddress] = []

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(cards) { card in
                Rule()
                SettingRow(icon: "creditcard", title: card.title, detail: card.detail) {
                    HStack(spacing: 8) {
                        Pill("编辑…") { edit(card) }
                        Pill("移除") { remove(card) }
                    }
                }
            }
            ForEach(places) { place in
                Rule()
                SettingRow(icon: "house", title: place.name.isEmpty ? place.oneLine : place.name,
                           detail: place.name.isEmpty ? "已保存的地址" : place.oneLine) {
                    HStack(spacing: 8) {
                        Pill("编辑…") { edit(place) }
                        Pill("移除") { remove(place) }
                    }
                }
            }
            Rule()
            SettingRow(icon: "plus.circle", title: "添加卡片或地址",
                       detail: "仅保存在这台 Mac 的钥匙串中。卡片的安全码从不保存",
                       more: "卡号、姓名和有效期只留在这台 Mac 的钥匙串中，绝不同步。填写时会要求 Touch ID 或你的 Mac 密码（同意后对该网站有效一分钟），而且只填进卡片自己的输入框：页面本身、同站点的框架，或已知支付服务（如 Stripe）的框架。绝不在隐私标签页中填写，也绝不由代理或脚本填写。付款之后，Search 会询问是否保存你输入的卡片；它从不自行保存。") {
                HStack(spacing: 8) {
                    Pill("添加卡片…") { addCard() }
                    Pill("添加地址…") { addAddress() }
                }
            }
            if !CardKeeper.never.isEmpty {
                Rule()
                SettingRow(icon: "hand.raised.slash", title: "不再询问保存卡片的网站",
                           detail: "\(CardKeeper.never.count) 个网站") {
                    Pill("忘记") {
                        CardKeeper.never = []
                        reload()
                    }
                }
            }
        }
        .onAppear(perform: reload)
        .onChange(of: browser.cardsChanged) { _, _ in reload() }
    }

    private func reload() {
        cards = CardKeeper.shelf.cards()
        places = CardKeeper.shelf.addresses()
    }

    private func addCard() {
        guard CardKeeper.macHasPassword else { browser.announce(CardKeeper.needsPassword); return }
        CardEditor.card(title: "添加卡片", confirm: "添加", initial: nil) { secret, nickname in
            guard CardKeeper.shelf.keep(secret, nickname: nickname, replacing: nil) != nil else {
                browser.announce("钥匙串拒绝了此操作")
                return
            }
            browser.cardsChanged &+= 1
        }
    }

    /// The number is shown only once the Mac's owner has said yes.
    private func edit(_ card: SavedCard) {
        CardProof.ask("settings", reason: "show your \(card.title)") { context in
            guard let context, let secret = CardKeeper.shelf.secret(of: card.id, context: context) else { return }
            CardEditor.card(title: "编辑\(card.title)", confirm: "保存", initial: (secret, card.nickname)) { changed, nickname in
                guard CardKeeper.shelf.keep(changed, nickname: nickname, replacing: card.id) != nil else {
                    browser.announce("钥匙串拒绝了此操作")
                    return
                }
                browser.cardsChanged &+= 1
            }
        }
    }

    private func remove(_ card: SavedCard) {
        Ask.sure("要移除\(card.title)吗？", detail: "它会被从这台 Mac 的钥匙串中移除。", confirm: "移除") {
            CardKeeper.shelf.remove(card: card.id)
            browser.cardsChanged &+= 1
        }
    }

    private func addAddress() {
        CardEditor.address(title: "添加地址", confirm: "添加", initial: SavedAddress()) { place in
            guard CardKeeper.shelf.keep(place) else { browser.announce("钥匙串拒绝了此操作"); return }
            browser.cardsChanged &+= 1
        }
    }

    private func edit(_ place: SavedAddress) {
        CardEditor.address(title: "编辑地址", confirm: "保存", initial: place) { changed in
            guard CardKeeper.shelf.keep(changed) else { browser.announce("钥匙串拒绝了此操作"); return }
            browser.cardsChanged &+= 1
        }
    }

    private func remove(_ place: SavedAddress) {
        Ask.sure("要移除这个地址吗？", detail: place.oneLine, confirm: "移除") {
            CardKeeper.shelf.remove(address: place.id)
            browser.cardsChanged &+= 1
        }
    }
}

/// The forms behind Add and Edit: an alert with a few boxes, asked again
/// with what was wrong until it is right or cancelled. Never in a test run,
/// which has no screen to put it on (bench `cards` adds them there).
@MainActor
enum CardEditor {
    private static func box(_ placeholder: String, _ value: String, width: CGFloat = 300) -> NSTextField {
        let field = NSTextField(frame: NSRect(x: 0, y: 0, width: width, height: 24))
        field.placeholderString = placeholder
        field.stringValue = value
        return field
    }

    private static func stack(_ rows: [(String, NSView)]) -> NSView {
        let grid = NSGridView(views: rows.map { label, view in
            let name = NSTextField(labelWithString: label)
            name.alignment = .right
            return [name, view]
        })
        grid.rowSpacing = 6
        grid.columnSpacing = 8
        grid.frame = NSRect(x: 0, y: 0, width: 420, height: CGFloat(rows.count) * 30)
        return grid
    }

    static func card(title: String, confirm: String, initial: (CardSecret, String)?, problem: String? = nil,
                     typed: [String]? = nil, then: @escaping (CardSecret, String) -> Void) {
        guard !Store.testing else { return }
        let number = box("1234 5678 9012 3456", typed?[0] ?? initial?.0.number ?? "")
        let expiry = box("月/年", typed?[1] ?? initial?.0.expiry.short ?? "", width: 90)
        let holder = box("与卡片上一致", typed?[2] ?? initial?.0.holder ?? "")
        let nickname = box("可选，例如：工作", typed?[3] ?? initial?.1 ?? "")
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = problem ?? "仅保存在这台 Mac 的钥匙串中。背面的安全码从不保存：每次都需要你自己输入。"
        alert.accessoryView = stack([("卡号", number), ("有效期", expiry), ("持卡人姓名", holder), ("备注名", nickname)])
        alert.addButton(withTitle: confirm)
        alert.addButton(withTitle: "取消")
        alert.window.initialFirstResponder = number
        guard alert.runModal() == .alertFirstButtonReturn else { return }
        let values = [number.stringValue, expiry.stringValue, holder.stringValue, nickname.stringValue]
        func again(_ why: String) {
            card(title: title, confirm: confirm, initial: initial, problem: why, typed: values, then: then)
        }
        guard let digits = CardNumber.clean(values[0]), CardNumber.valid(digits) else {
            again("卡号看起来不对，请检查每一位数字。")
            return
        }
        guard let when = CardExpiry.parse(values[1]) else {
            again("请按卡片上的格式填写有效期，例如 08/29。")
            return
        }
        let name = values[2].trimmingCharacters(in: .whitespacesAndNewlines)
        then(CardSecret(number: digits, holder: String(name.prefix(80)), expiry: when),
             String(values[3].trimmingCharacters(in: .whitespacesAndNewlines).prefix(40)))
    }

    static func address(title: String, confirm: String, initial: SavedAddress, then: @escaping (SavedAddress) -> Void) {
        guard !Store.testing else { return }
        let lines = initial.street.components(separatedBy: .newlines)
        let name = box("姓名", initial.name)
        let company = box("可选", initial.organization)
        let line1 = box("街道与门牌号", lines.first ?? "")
        let line2 = box("公寓、楼层（可选）", lines.dropFirst().joined(separator: ", "))
        let city = box("城市", initial.city)
        let region = box("省 / 地区（可选）", initial.region)
        let zip = box("邮政编码", initial.postalCode, width: 120)
        let country = box("CN, US, JP…", initial.country, width: 70)
        let email = box("可选", initial.email)
        let phone = box("可选", initial.phone)
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = "仅保存在这台 Mac 的钥匙串中，会在联系人里你的卡片旁的地址输入框中提供。"
        alert.accessoryView = stack([("姓名", name), ("公司", company), ("地址", line1), ("", line2), ("城市", city),
                                     ("省 / 地区", region), ("邮政编码", zip), ("国家", country), ("邮箱", email), ("电话", phone)])
        alert.addButton(withTitle: confirm)
        alert.addButton(withTitle: "取消")
        alert.window.initialFirstResponder = name
        guard alert.runModal() == .alertFirstButtonReturn else { return }
        func clean(_ field: NSTextField) -> String { String(field.stringValue.trimmingCharacters(in: .whitespacesAndNewlines).prefix(200)) }
        var place = initial
        place.name = clean(name)
        place.organization = clean(company)
        place.street = [clean(line1), clean(line2)].filter { !$0.isEmpty }.joined(separator: "\n")
        place.city = clean(city)
        place.region = clean(region)
        place.postalCode = clean(zip)
        place.country = String(clean(country).uppercased().prefix(2))
        place.countryName = SavedAddress.countryName(place.country)
        place.email = clean(email)
        place.phone = clean(phone)
        guard !place.isEmpty else { return }
        then(place)
    }
}
