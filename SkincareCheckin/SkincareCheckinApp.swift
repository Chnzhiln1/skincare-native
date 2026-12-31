import SwiftUI
import UIKit
import Charts
import UniformTypeIdentifiers

// MARK: - Theme

extension Color {
    static let brand = Color(red: 0.24, green: 0.48, blue: 0.35)
    static let brandDeep = Color(red: 0.12, green: 0.30, blue: 0.22)
    static let brandSoft = Color(red: 0.89, green: 0.95, blue: 0.90)
    static let amber = Color(red: 0.75, green: 0.45, blue: 0.14)
    static let coral = Color(red: 0.72, green: 0.27, blue: 0.27)
    static let slate = Color(red: 0.25, green: 0.39, blue: 0.62)
}

func lightHaptic() {
    UIImpactFeedbackGenerator(style: .light).impactOccurred()
}

// MARK: - Date / Plan helpers

enum Planner {
    static let calendar = Calendar.current

    static let startDate: Date = {
        var c = DateComponents(); c.year = 2026; c.month = 12; c.day = 28
        return calendar.date(from: c)!
    }()

    static let endDate: Date = {
        var c = DateComponents(); c.year = 2027; c.month = 3; c.day = 21
        return calendar.date(from: c)!
    }()

    static let keyFormatter: DateFormatter = {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = .current
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    static let weekdayNames = ["周日", "周一", "周二", "周三", "周四", "周五", "周六"]

    static func key(_ date: Date) -> String { keyFormatter.string(from: date) }
    static func date(from key: String) -> Date? { keyFormatter.date(from: key) }
    static func clamp(_ date: Date) -> Date {
        let d = calendar.startOfDay(for: date)
        if d < startDate { return startDate }
        if d > endDate { return endDate }
        return d
    }
    static func addDays(_ date: Date, _ n: Int) -> Date {
        calendar.date(byAdding: .day, value: n, to: calendar.startOfDay(for: date)) ?? date
    }
    static func offset(_ date: Date) -> Int {
        calendar.dateComponents([.day], from: startDate, to: calendar.startOfDay(for: date)).day ?? 0
    }
    static func weekNumber(_ date: Date) -> Int {
        max(1, min(12, offset(date) / 7 + 1))
    }
    static func weekdayName(_ date: Date) -> String {
        weekdayNames[calendar.component(.weekday, from: date) - 1]
    }
    static func dateLabel(_ date: Date) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return "\(c.year ?? 0) 年 \(c.month ?? 0) 月 \(c.day ?? 0) 日 · \(weekdayName(date))"
    }
    static func subLabel(_ date: Date) -> String {
        let offsetValue = offset(date)
        let week = weekNumber(date)
        let dayInWeek = offsetValue % 7 + 1
        let prefix: String
        if calendar.isDateInToday(date) { prefix = "今天" }
        else if date > Date() { prefix = "提前看" }
        else { prefix = "补记" }
        return "\(prefix) · 第 \(week) 周 · 第 \(dayInWeek) / 7 天"
    }
}

// MARK: - Models

struct AppData: Codable {
    var records: [String: DayRecord] = [:]
    var reviews: [String: String] = [:]
}

struct DayRecord: Codable, Equatable {
    var checks: [String: Bool] = [:]
    var out: Bool = true
    var oil: Int? = nil
    var red: Int? = nil
    var acne: Int = 0
    var note: String = ""
}

struct PlanItem: Identifiable {
    let id: String
    let label: String
    let sub: String
    var optional: Bool = false
}

enum NightTheme {
    case a, pigment, bha, rest

    var badge: String {
        switch self {
        case .a: return "A 夜 · 只留一个活性"
        case .pigment: return "淡印夜 · 分区点涂"
        case .bha: return "BHA 夜 · 只涂 T 区"
        case .rest: return "修护夜 · 留白"
        }
    }
    var title: String {
        switch self {
        case .a: return "阿达帕林夜"
        case .pigment: return "淡印夜"
        case .bha: return "水杨酸夜"
        case .rest: return "修护夜"
        }
    }
    var tag: String {
        switch self {
        case .a: return "阿达帕林"
        case .pigment: return "淡印分区"
        case .bha: return "PURID · 仅 T 区"
        case .rest: return "修护留白"
        }
    }
    var tint: Color {
        switch self {
        case .a: return .brand
        case .pigment: return .slate
        case .bha: return .amber
        case .rest: return Color(red: 0.48, green: 0.54, blue: 0.50)
        }
    }
}

struct DayPlan {
    let theme: NightTheme
    let title: String
    let subtitle: String
    let note: String
    let morning: [PlanItem]
    let night: [PlanItem]
    let habits: [PlanItem]
}

enum PlanBuilder {
    static func build(date: Date, out: Bool) -> DayPlan {
        let weekday = Planner.calendar.component(.weekday, from: date) // 1 Sun ... 7 Sat
        let isMon = weekday == 2, isTue = weekday == 3, isWed = weekday == 4
        let isThu = weekday == 5, isFri = weekday == 6, isSat = weekday == 7

        var morning: [PlanItem] = [
            PlanItem(id: "m_cleanse",
                     label: "洁面",
                     sub: (isTue || isSat) ? "三酸洁面 1 泵 · 20 秒冲净" : "三式糖脂氨基酸洁面 1 泵 · 20 秒冲净"),
            PlanItem(id: "m_toner", label: "控油水", sub: "无语绿茶控油水，T 区轻拍（空瓶后可换溪木源层孔菌控油水）", optional: true),
            PlanItem(id: "m_olive", label: "油橄榄精华", sub: "肤悦佳 3–4 滴，全脸按压，等 30–60 秒"),
            PlanItem(id: "m_eye", label: "咖啡因眼精华", sub: "1 滴分两眼，无名指点按", optional: true),
            PlanItem(id: "m_moist", label: "保湿", sub: "观梨全脸；两颊干叠适乐肤 C 乳")
        ]
        if out {
            morning.append(PlanItem(id: "m_spf", label: "防晒", sub: "by365（娜丽丝）粉感 / 无色啫喱，一元硬币量；出门前 15 分钟，避开眼周"))
        }

        let theme: NightTheme
        var title = ""
        var subtitle = ""
        var note = ""
        var night: [PlanItem] = []

        if isMon || isThu {
            theme = .a
            title = "阿达帕林夜"
            subtitle = "只留 A，不叠任何其他活性成分。"
            note = "皮肤要干；避开眼周 1cm、鼻翼沟、嘴角。等 5–10 分钟再保湿。"
            night = [
                PlanItem(id: "n_cleanse", label: "三式洁面", sub: "1 泵，洗后擦干"),
                PlanItem(id: "n_eye", label: "咖啡因眼精华", sub: "避开阿达帕林区域", optional: true),
                PlanItem(id: "n_treat", label: "达芙文 0.1% 阿达帕林", sub: "豌豆量全脸薄涂；黑头闭口处不额外加量"),
                PlanItem(id: "n_moist", label: "观梨三修乳 / C 乳", sub: "等 5–10 分钟后薄涂；干燥处叠第二层")
            ]
        } else if isTue || isFri {
            theme = .pigment
            title = "淡印夜"
            subtitle = "红印用传明酸；褐印用优色林光引，分区不叠加。"
            note = "没有对应印子就跳过；两类都没有 → 直接走修护（洁面 + 保湿）。"
            night = [
                PlanItem(id: "n_cleanse", label: "三式洁面", sub: "1 泵"),
                PlanItem(id: "n_treat", label: "红印点传明酸 / 褐印点光引", sub: "红印 1–2 滴传明酸（空瓶后可换拜瑞格，先耳后测 5% 烟酰胺）；褐印 1 泵光引；分区点涂"),
                PlanItem(id: "n_eye", label: "咖啡因眼精华", sub: "1 滴分两眼", optional: true),
                PlanItem(id: "n_moist", label: "观梨三修乳", sub: "全脸保湿；两颊干加 C 乳")
            ]
        } else if isWed {
            theme = .bha
            title = "水杨酸夜"
            subtitle = "只涂 T 区，不全脸；不碰两颊。"
            note = "只涂鼻头、鼻翼、额头中间、下巴；10 分钟内明显刺痛就洗掉，下周只点鼻头。"
            night = [
                PlanItem(id: "n_cleanse", label: "三式洁面", sub: "1 泵，擦干；不用三酸洁面"),
                PlanItem(id: "n_treat", label: "PURID 2% 水杨酸", sub: "2–3 滴，只涂鼻头/鼻翼/额头中间/下巴；等 1–2 分钟"),
                PlanItem(id: "n_eye", label: "咖啡因眼精华", sub: "1 滴分两眼", optional: true),
                PlanItem(id: "n_moist", label: "观梨三修乳", sub: "两颊先涂乳；T 区点酸后薄涂")
            ]
        } else {
            theme = .rest
            title = "修护夜"
            subtitle = "无酸、无 A、无壬二酸；给皮肤一个空白的晚上。"
            note = "不碰酸、A、壬二酸；不挤黑头。周日若褐印明显且稳定，可只在褐印点优色林光引 1 泵。"
            night = [
                PlanItem(id: "n_cleanse", label: "三式洁面", sub: "1 泵；水可省"),
                PlanItem(id: "n_treat", label: "今晚不碰活性", sub: "无酸、无 A、无壬二酸；不挤黑头/不鼻贴"),
                PlanItem(id: "n_eye", label: "咖啡因眼精华", sub: "1 滴分两眼", optional: true),
                PlanItem(id: "n_moist", label: "观梨三修乳 + 两颊 C 乳", sub: "全脸，干燥处叠第二层")
            ]
        }

        let habits: [PlanItem] = [
            PlanItem(id: "h_nosqueeze", label: "没挤黑头 / 没贴鼻贴", sub: "手和粉刺针都放下"),
            PlanItem(id: "h_sleep", label: "23:30 前睡", sub: "睡够比多加一瓶精华有用")
        ]

        return DayPlan(theme: theme, title: title, subtitle: subtitle, note: note, morning: morning, night: night, habits: habits)
    }

    static func requiredItems(_ plan: DayPlan) -> [PlanItem] {
        (plan.morning + plan.night + plan.habits).filter { !$0.optional }
    }
}

struct ProgressInfo {
    let done: Int
    let total: Int
    let pct: Double
    let recorded: Bool
}

struct WeeklyStat: Identifiable {
    let id: Int
    let avg: Double?
    let recordedDays: Int
}

// MARK: - Store

final class AppStore: ObservableObject {
    @Published var data: AppData = AppData() {
        didSet { save() }
    }

    /// 单文件 JSON，存于 Application Support/SkincareCheckin/data.json
    /// （按交接说明：不用 SwiftData，避开 LiveContainer 环境的不确定性）
    static let storageURL: URL = {
        let fm = FileManager.default
        let base = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? fm.temporaryDirectory
        let dir = base.appendingPathComponent("SkincareCheckin", isDirectory: true)
        if !fm.fileExists(atPath: dir.path) {
            try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir.appendingPathComponent("data.json")
    }()

    init() {
        if let raw = try? Data(contentsOf: Self.storageURL),
           let decoded = try? JSONDecoder().decode(AppData.self, from: raw) {
            data = decoded
        }
    }

    func save() {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        if let raw = try? encoder.encode(data) {
            try? raw.write(to: Self.storageURL, options: [.atomic])
        }
    }

    func record(for date: Date) -> DayRecord {
        data.records[Planner.key(date)] ?? DayRecord()
    }

    func update(_ date: Date, _ body: (inout DayRecord) -> Void) {
        let key = Planner.key(date)
        var rec = data.records[key] ?? DayRecord()
        body(&rec)
        data.records[key] = rec
    }

    func toggle(_ id: String, for date: Date) {
        update(date) { rec in
            rec.checks[id] = !(rec.checks[id] ?? false)
        }
    }

    func setOut(_ value: Bool, for date: Date) {
        update(date) { $0.out = value }
    }

    func setOil(_ value: Int?, for date: Date) { update(date) { $0.oil = value } }
    func setRed(_ value: Int?, for date: Date) { update(date) { $0.red = value } }
    func setAcne(_ value: Int, for date: Date) { update(date) { $0.acne = max(0, min(50, value)) } }
    func setNote(_ value: String, for date: Date) { update(date) { $0.note = value } }

    func setReview(_ key: String, _ value: String) {
        data.reviews[key] = value
    }

    func progress(for date: Date) -> ProgressInfo {
        let key = Planner.key(date)
        guard let rec = data.records[key] else {
            return ProgressInfo(done: 0, total: 0, pct: 0, recorded: false)
        }
        let plan = PlanBuilder.build(date: date, out: rec.out)
        let required = PlanBuilder.requiredItems(plan)
        let done = required.filter { rec.checks[$0.id] == true }.count
        let total = required.count
        return ProgressInfo(done: done, total: total, pct: total > 0 ? Double(done) / Double(total) : 0, recorded: true)
    }

    func recordedCount() -> Int {
        data.records.keys.compactMap { Planner.date(from: $0) }.filter { progress(for: $0).recorded }.count
    }

    func overallAverage() -> Int {
        let values = data.records.keys.compactMap { Planner.date(from: $0) }.map { progress(for: $0) }.filter { $0.recorded }.map { $0.pct }
        guard !values.isEmpty else { return 0 }
        return Int((values.reduce(0, +) / Double(values.count) * 100).rounded())
    }

    func streak() -> Int {
        var count = 0
        var cursor = Planner.clamp(Date())
        let today = progress(for: cursor)
        if !today.recorded || today.pct < 0.8 {
            cursor = Planner.addDays(cursor, -1)
        }
        while cursor >= Planner.startDate && count < 84 {
            let p = progress(for: cursor)
            if p.recorded && p.pct >= 0.8 {
                count += 1
                cursor = Planner.addDays(cursor, -1)
            } else {
                break
            }
        }
        return count
    }

    func weeklyStats() -> [WeeklyStat] {
        var result: [WeeklyStat] = []
        for week in 1...12 {
            var values: [Double] = []
            for key in data.records.keys {
                guard let date = Planner.date(from: key) else { continue }
                let offsetValue = Planner.offset(date)
                if offsetValue >= (week - 1) * 7 && offsetValue < week * 7 {
                    let p = progress(for: date)
                    if p.recorded { values.append(p.pct) }
                }
            }
            let avg: Double? = values.isEmpty ? nil : values.reduce(0, +) / Double(values.count)
            result.append(WeeklyStat(id: week, avg: avg, recordedDays: values.count))
        }
        return result
    }

    func exportJSON() -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        if let raw = try? encoder.encode(data), let string = String(data: raw, encoding: .utf8) {
            return string
        }
        return "{}"
    }

    func exportCSV() -> String {
        let header = "日期,完成项,总项数,完成率,出门,午后油光,泛红刺痛,新痘闭口,备注,周复盘"
        var rows: [String] = [header]
        for key in data.records.keys.sorted() {
            guard let date = Planner.date(from: key) else { continue }
            let p = progress(for: date)
            let rec = data.records[key] ?? DayRecord()
            let pct = Int((p.pct * 100).rounded())
            let fields: [String] = [
                key,
                "\(p.done)",
                "\(p.total)",
                "\(pct)%",
                rec.out ? "是" : "否",
                rec.oil.map { "\($0)" } ?? "",
                rec.red.map { "\($0)" } ?? "",
                "\(rec.acne)",
                rec.note,
                data.reviews["w\(Planner.weekNumber(date))"] ?? ""
            ]
            rows.append(fields.map(Self.csvEscape).joined(separator: ","))
        }
        // 开头加 UTF-8 BOM，保证 Excel / Numbers 正确识别中文
        return "\u{FEFF}" + rows.joined(separator: "\r\n")
    }

    private static func csvEscape(_ field: String) -> String {
        if field.contains(",") || field.contains("\"") || field.contains("\n") || field.contains("\r") {
            return "\"" + field.replacingOccurrences(of: "\"", with: "\"\"") + "\""
        }
        return field
    }

    enum ExportKind {
        case json, csv
    }

    /// 把导出内容写入临时文件，返回 URL 供 ShareLink 分享
    func exportFileURL(kind: ExportKind) -> URL? {
        let name: String
        let content: String
        switch kind {
        case .json:
            name = "护肤打卡备份.json"
            content = exportJSON()
        case .csv:
            name = "护肤打卡记录.csv"
            content = exportCSV()
        }
        guard let raw = content.data(using: .utf8) else { return nil }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        do {
            try raw.write(to: url, options: [.atomic])
            return url
        } catch {
            return nil
        }
    }

    @discardableResult
    func importJSON(_ data: Data) -> Bool {
        guard let decoded = try? JSONDecoder().decode(AppData.self, from: data) else { return false }
        self.data = decoded
        return true
    }

    func reset() {
        data = AppData()
    }
}

// MARK: - Shared UI

struct AppBackground: View {
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        ZStack {
            Color(uiColor: .systemGroupedBackground)
            Circle()
                .fill(Color.brand.opacity(scheme == .dark ? 0.24 : 0.16))
                .frame(width: 340, height: 340)
                .blur(radius: 70)
                .offset(x: 150, y: -280)
            Circle()
                .fill(Color.slate.opacity(scheme == .dark ? 0.18 : 0.10))
                .frame(width: 280, height: 280)
                .blur(radius: 70)
                .offset(x: -160, y: 240)
        }
        .ignoresSafeArea()
    }
}

extension View {
    func cardSurface(radius: CGFloat = 24, padding: CGFloat = 16) -> some View {
        self
            .padding(padding)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(Color.primary.opacity(0.06), lineWidth: 1)
            )
    }
}

struct SectionTitle: View {
    let title: String
    var trailing: String? = nil
    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            HStack(spacing: 7) {
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.brand)
                    .frame(width: 5, height: 16)
                Text(title).font(.headline.weight(.bold))
            }
            Spacer()
            if let trailing {
                Text(trailing).font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 4)
        .padding(.top, 4)
    }
}

struct ProgressRing: View {
    let progress: Double
    let size: CGFloat
    let lineWidth: CGFloat
    let track: Color
    let foreground: Color
    var showsText: Bool = false

    var body: some View {
        ZStack {
            Circle().stroke(track, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: max(0.001, min(1, progress)))
                .stroke(foreground, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: progress)
            if showsText {
                Text("\(Int((progress * 100).rounded()))%")
                    .font(.system(size: size * 0.22, weight: .heavy, design: .rounded))
                    .foregroundStyle(foreground)
            }
        }
        .frame(width: size, height: size)
    }
}

struct CheckRow: View {
    let item: PlanItem
    let checked: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: checked ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24, weight: .medium))
                    .foregroundStyle(checked ? Color.brand : Color.secondary.opacity(0.55))
                    .symbolRenderingMode(.hierarchical)
                    .frame(width: 28, height: 28)
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(item.label)
                            .font(.system(.body, weight: .semibold))
                            .foregroundStyle(checked ? Color.secondary : Color.primary)
                            .strikethrough(checked, color: .secondary)
                        if item.optional {
                            Text("可选")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.secondary.opacity(0.12), in: Capsule())
                        }
                    }
                    Text(item.sub)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            .padding(.vertical, 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct ChecklistCard: View {
    let items: [PlanItem]
    let checks: [String: Bool]
    let onToggle: (String) -> Void
    var emptyNote: String? = nil

    var body: some View {
        VStack(spacing: 0) {
            if items.isEmpty, let emptyNote {
                Text(emptyNote)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 10)
            }
            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                if index > 0 { Divider().opacity(0.6) }
                CheckRow(item: item, checked: checks[item.id] == true) {
                    lightHaptic()
                    onToggle(item.id)
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 4)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.primary.opacity(0.06), lineWidth: 1)
        )
    }
}

struct ScoreRow: View {
    let title: String
    let hint: String
    let value: Int?
    let warm: Bool
    let onSelect: (Int?) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title).font(.subheadline.weight(.semibold))
                Spacer()
                Text(hint).font(.caption2).foregroundStyle(.secondary)
            }
            HStack(spacing: 6) {
                ForEach(0..<6, id: \.self) { n in
                    Button {
                        lightHaptic()
                        onSelect(value == n ? nil : n)
                    } label: {
                        Text("\(n)")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(value == n ? Color.white : Color.secondary)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(value == n ? (warm ? Color.amber : Color.brand) : Color.secondary.opacity(0.10))
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

struct NoteEditor: View {
    let placeholder: String
    @Binding var text: String
    var minHeight: CGFloat = 86

    var body: some View {
        ZStack(alignment: .topLeading) {
            if text.isEmpty {
                Text(placeholder)
                    .font(.subheadline)
                    .foregroundStyle(.tertiary)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 9)
                    .allowsHitTesting(false)
            }
            TextEditor(text: $text)
                .font(.subheadline)
                .scrollContentBackground(.hidden)
                .background(Color.clear)
                .frame(minHeight: minHeight)
                .padding(.horizontal, -1)
        }
        .padding(6)
        .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

// MARK: - Root

enum AppTab: Hashable {
    case today, plan, review, me
}

struct RootView: View {
    @State private var tab: AppTab = .today
    @EnvironmentObject private var store: AppStore

    var body: some View {
        TabView(selection: $tab) {
            Tab("今天", systemImage: "checkmark.circle.fill", value: AppTab.today) {
                TodayView()
            }
            Tab("计划", systemImage: "calendar", value: AppTab.plan) {
                PlanView()
            }
            Tab("复盘", systemImage: "chart.bar.fill", value: AppTab.review) {
                ReviewView()
            }
            Tab("我的", systemImage: "person.crop.circle", value: AppTab.me) {
                MeView()
            }
        }
        .tint(Color.brand)
    }
}

// MARK: - Today

struct TodayView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.scenePhase) private var scenePhase
    @State private var viewDate: Date = Planner.clamp(Date())
    /// 为 true 时跟随系统日期：跨午夜 / 从后台回来自动切到新的一天
    @State private var followToday = true

    private var rec: DayRecord { store.record(for: viewDate) }
    private var plan: DayPlan { PlanBuilder.build(date: viewDate, out: rec.out) }
    private var info: ProgressInfo { store.progress(for: viewDate) }
    private var isToday: Bool { Planner.calendar.isDateInToday(viewDate) }

    private func syncTodayIfNeeded() {
        guard followToday else { return }
        let today = Planner.clamp(Date())
        if !Planner.calendar.isDate(viewDate, inSameDayAs: today) {
            viewDate = today
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                ScrollView {
                    VStack(spacing: 14) {
                        dateBar
                        heroCard
                        outCard
                        morningSection
                        nightSection
                        habitsSection
                        skinLogSection
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 4)
                    .padding(.bottom, 110)
                }
                .scrollIndicators(.hidden)
            }
            .navigationTitle("今天")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                if !isToday {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("回到今天") {
                            lightHaptic()
                            followToday = true
                            viewDate = Planner.clamp(Date())
                        }
                        .font(.subheadline.weight(.semibold))
                    }
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in
                syncTodayIfNeeded()
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { syncTodayIfNeeded() }
            }
        }
    }

    private var dateBar: some View {
        HStack(spacing: 10) {
            Button {
                lightHaptic()
                followToday = false
                viewDate = Planner.clamp(Planner.addDays(viewDate, -1))
            } label: {
                Image(systemName: "chevron.left")
                    .font(.headline.weight(.bold))
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .disabled(viewDate <= Planner.startDate)
            .opacity(viewDate <= Planner.startDate ? 0.35 : 1)

            VStack(spacing: 2) {
                Text(Planner.dateLabel(viewDate))
                    .font(.subheadline.weight(.semibold))
                    .multilineTextAlignment(.center)
                Text(Planner.subLabel(viewDate))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)

            Button {
                lightHaptic()
                followToday = false
                viewDate = Planner.clamp(Planner.addDays(viewDate, 1))
            } label: {
                Image(systemName: "chevron.right")
                    .font(.headline.weight(.bold))
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .disabled(viewDate >= Planner.endDate)
            .opacity(viewDate >= Planner.endDate ? 0.35 : 1)
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 2)
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Label(plan.theme.badge, systemImage: "sparkles")
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.white.opacity(0.16), in: Capsule())
                Spacer()
                Text("W\(Planner.weekNumber(viewDate)) · \(Planner.weekdayName(viewDate))")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.white.opacity(0.85))
            }
            Text(plan.title)
                .font(.title2.weight(.heavy))
                .padding(.top, 8)
            Text(plan.subtitle)
                .font(.footnote)
                .foregroundStyle(Color.white.opacity(0.86))
            HStack(spacing: 16) {
                ProgressRing(progress: info.pct,
                             size: 82,
                             lineWidth: 7,
                             track: Color.white.opacity(0.22),
                             foreground: Color(red: 0.86, green: 0.96, blue: 0.88),
                             showsText: true)
                VStack(alignment: .leading, spacing: 2) {
                    Text("今日完成")
                        .font(.caption2)
                        .foregroundStyle(Color.white.opacity(0.75))
                    Text("\(info.done) / \(info.total)")
                        .font(.system(size: 26, weight: .heavy, design: .rounded))
                    Text(info.recorded ? "已自动保存到本机" : "勾选后自动保存")
                        .font(.caption2)
                        .foregroundStyle(Color.white.opacity(0.65))
                }
                Spacer()
            }
            .padding(.top, 12)
        }
        .padding(18)
        .foregroundStyle(.white)
        .background(
            LinearGradient(colors: [Color.brandDeep, Color.brand],
                           startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 28, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.white.opacity(0.18), lineWidth: 1)
        )
    }

    private var outCard: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("今天出门（需要防晒）").font(.subheadline.weight(.bold))
                Text("出门 >20–30 分钟或晴天外出 → 开；纯宅家 → 关")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            Toggle("", isOn: Binding(
                get: { rec.out },
                set: { value in
                    lightHaptic()
                    store.setOut(value, for: viewDate)
                }
            ))
            .labelsHidden()
            .tint(Color.brand)
            .accessibilityLabel("今天是否出门需要防晒")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private var morningSection: some View {
        VStack(spacing: 8) {
            SectionTitle(title: "早间", trailing: "按顺序")
            ChecklistCard(items: plan.morning, checks: rec.checks) { id in
                store.toggle(id, for: viewDate)
            }
            if !rec.out {
                HStack(spacing: 6) {
                    Image(systemName: "house.fill")
                    Text("宅家日 · 已跳过防晒（出门时打开上面的开关）")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 4)
            }
        }
    }

    private var nightSection: some View {
        VStack(spacing: 8) {
            SectionTitle(title: "今晚", trailing: plan.theme.tag)
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "info.circle.fill")
                    .foregroundStyle(plan.theme.tint)
                Text(plan.note)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(plan.theme.tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            ChecklistCard(items: plan.night, checks: rec.checks) { id in
                store.toggle(id, for: viewDate)
            }
        }
    }

    private var habitsSection: some View {
        VStack(spacing: 8) {
            SectionTitle(title: "习惯", trailing: "不追求满分，真实记录")
            ChecklistCard(items: plan.habits, checks: rec.checks) { id in
                store.toggle(id, for: viewDate)
            }
        }
    }

    private var skinLogSection: some View {
        VStack(spacing: 8) {
            SectionTitle(title: "皮肤记录", trailing: "约 10 秒")
            VStack(alignment: .leading, spacing: 16) {
                ScoreRow(title: "午后油光", hint: "0 不油 · 5 很油", value: rec.oil, warm: false) { value in
                    store.setOil(value, for: viewDate)
                }
                ScoreRow(title: "泛红 / 刺痛", hint: "0 无 · 5 明显", value: rec.red, warm: true) { value in
                    store.setRed(value, for: viewDate)
                }
                VStack(alignment: .leading, spacing: 8) {
                    Text("新痘 / 闭口").font(.subheadline.weight(.semibold))
                    HStack(spacing: 14) {
                        Button {
                            lightHaptic()
                            store.setAcne(rec.acne - 1, for: viewDate)
                        } label: {
                            Image(systemName: "minus")
                                .font(.headline.weight(.bold))
                                .frame(width: 44, height: 44)
                                .background(Color.secondary.opacity(0.10), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .disabled(rec.acne <= 0)
                        .opacity(rec.acne <= 0 ? 0.35 : 1)

                        Text("\(rec.acne)")
                            .font(.title3.weight(.heavy))
                            .frame(minWidth: 34)

                        Button {
                            lightHaptic()
                            store.setAcne(rec.acne + 1, for: viewDate)
                        } label: {
                            Image(systemName: "plus")
                                .font(.headline.weight(.bold))
                                .frame(width: 44, height: 44)
                                .background(Color.secondary.opacity(0.10), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        Spacer()
                        Text("颗").font(.caption).foregroundStyle(.secondary)
                    }
                }
                VStack(alignment: .leading, spacing: 8) {
                    Text("今天的变化 / 备注").font(.subheadline.weight(.semibold))
                    NoteEditor(placeholder: "例：额头多了 2 颗闭口；两颊吹风后有点红；红印变淡了…",
                               text: Binding(
                                   get: { store.record(for: viewDate).note },
                                   set: { store.setNote($0, for: viewDate) }
                               ))
                }
            }
            .cardSurface()
        }
    }
}

// MARK: - Plan

private struct WeekPlanRow: Identifiable {
    let id = UUID()
    let day: String
    let badge: String
    let tint: Color
    let body: String
}

struct PlanView: View {
    private let rows: [WeekPlanRow] = [
        WeekPlanRow(day: "周一", badge: "A 夜 · 阿达帕林", tint: .brand,
                    body: "早：三式洁面 + 油橄榄 + 保湿 + by365 防晒（出门）。晚：三式洁面 → 阿达帕林豌豆量全脸薄涂 → 等 5–10 分钟 → 观梨/C 乳。不叠其他活性。"),
        WeekPlanRow(day: "周二", badge: "淡印夜 · 分区", tint: .slate,
                    body: "早：三酸洁面 + 油橄榄 + 保湿 + by365 防晒（出门）。晚：三式洁面 → 红印点传明酸 / 褐印点光引 → 观梨。没有印子就只做保湿。"),
        WeekPlanRow(day: "周三", badge: "BHA 夜 · 仅 T 区", tint: .amber,
                    body: "早：三式洁面 + 油橄榄 + 保湿 + by365 防晒（出门）。晚：三式洁面（不用三酸）→ 两颊先涂乳 → PURID 2–3 滴只涂 T 区 → 等 1–2 分钟 → 观梨薄涂。"),
        WeekPlanRow(day: "周四", badge: "A 夜 · 阿达帕林", tint: .brand,
                    body: "同周一。早上三式洁面；晚上只留 A，不叠任何淡印/酸类。"),
        WeekPlanRow(day: "周五", badge: "淡印夜 · 分区", tint: .slate,
                    body: "同周二。红印传明酸、褐印光引，分区点涂；不叠同一位置。"),
        WeekPlanRow(day: "周六", badge: "修护夜 · 留白", tint: Color(red: 0.48, green: 0.54, blue: 0.50),
                    body: "早：三酸洁面 + 油橄榄 + 保湿 + by365 防晒（出门）。晚：三式洁面 → 眼精华（可省）→ 观梨 + 两颊 C 乳。无酸无 A。"),
        WeekPlanRow(day: "周日", badge: "修护夜 · 留白", tint: Color(red: 0.48, green: 0.54, blue: 0.50),
                    body: "早：三式洁面 + 油橄榄 + 保湿 + by365 防晒（出门）。晚：三式洁面 → 观梨 + 两颊 C 乳；褐印稳定可只点光引 1 泵。")
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                ScrollView {
                    VStack(spacing: 14) {
                        ForEach(rows) { row in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(row.day).font(.headline.weight(.bold))
                                    Text(row.badge)
                                        .font(.caption.weight(.bold))
                                        .foregroundStyle(row.tint)
                                        .padding(.horizontal, 9)
                                        .padding(.vertical, 4)
                                        .background(row.tint.opacity(0.12), in: Capsule())
                                    Spacer()
                                }
                                Text(row.body)
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                                    .lineSpacing(2)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .cardSurface(padding: 14)
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            SectionTitle(title: "产品速查", trailing: "现有够用")
                            VStack(alignment: .leading, spacing: 10) {
                                DisclosureGroup("继续 / 降频 / 暂停") {
                                    Text("继续：三式洁面、无语绿茶控油水、油橄榄、优色林光引、达芙文、观梨、适乐肤 C 乳、TO 咖啡因、贝德玛控油乳（按需）、by365 防晒（已决定买，替下玉泽）。\n降频：丝塔芙三酸洁面只在周二、周六早上；红之泥膜冬天最多 1 次/2 周，只涂 T 区。\n暂停：初尹 20% 壬二酸（最多周日褐印米粒量点涂，刺痛即停）；完美日记、理肤泉防晒、玉泽清爽特护 SPF42 不回购（太润，不适合油皮）。\n用完为止：Sounderone 5% 传明酸只点红印 1–2 滴，不湿敷；空瓶后可换拜瑞格传明酸精华（先耳后测 5% 烟酰胺耐受）。\n换购：无语绿茶控油水空瓶后可换溪木源层孔菌控油水（无酸、含香精，定位舒缓水，不替代水杨酸/阿达帕林）。")
                                        .font(.footnote)
                                        .foregroundStyle(.secondary)
                                        .padding(.top, 6)
                                }
                                Divider()
                                DisclosureGroup("新增采购 / 空瓶换购（有需要再买）") {
                                    Text("① by365（Naris 娜丽丝）防晒（已决定买）：优先 SA-2 粉感/哑光 60g 或无色防晒啫喱 70g，避开提亮/润色款；约一元硬币或两指长，出门前 15 分钟，避开眼睑边缘 0.5–1cm，户外每 2–3 小时补涂；先试熏眼与可卸性，先买 1 支不囤。\n② 妮维雅男士舒缓保湿刮胡泡 200ml（约 ¥34.9，可选；仅当电动剃须刀支持湿剃时用）。\n③ 可换（空瓶后）：拜瑞格 BioRegen 传明酸精华 30ml（约 ¥99；3% 传明酸 + 5% 烟酰胺 + 1% CLAIR BLANCHE-II）。仅接替周二、周五淡印夜红印位置，只点红印，不与优色林光引叠同一点；先耳后测试 5% 烟酰胺耐受。\n④ 可换（空瓶后）：溪木源层孔菌控油水。仅接替无语绿茶控油水；无酸、含香精，定位舒缓水。\n暂不买：Topix 绿茶 CF、Cos De BAHA 传明酸水/烟酰胺水、言之有物传明酸喷雾、10% 烟酰胺、新酸类、新美白、新壬二酸、Miniso 鼻贴与粉刺针。")
                                        .font(.footnote)
                                        .foregroundStyle(.secondary)
                                        .padding(.top, 6)
                                }
                                Divider()
                                DisclosureGroup("三条铁律") {
                                    Text("1. 不挤黑头、不用鼻贴。\n2. 防晒只在出门日，但出门日必须涂。\n3. 连续 2 晚刺痛 → 停 A 和 BHA 各 1 次；脱皮、渗液、持续红斑或明显灼痛 → 停全部活性，尽快皮肤科就诊。")
                                        .font(.footnote)
                                        .foregroundStyle(.secondary)
                                        .padding(.top, 6)
                                }
                            }
                            .padding(14)
                            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 4)
                    .padding(.bottom, 110)
                }
                .scrollIndicators(.hidden)
            }
            .navigationTitle("计划")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

// MARK: - Review

private struct Milestone: Identifiable {
    let id: String
    let week: Int
    let title: String
    let prompt: String
}

struct ReviewView: View {
    @EnvironmentObject private var store: AppStore
    private let milestones: [Milestone] = [
        Milestone(id: "w4", week: 4, title: "第 4 周复盘", prompt: "两颊还干/泛红吗？洗脸还刺痛吗？午后油光有无略轻？"),
        Milestone(id: "w8", week: 8, title: "第 8 周复盘", prompt: "额头闭口少了吗？新红印还转黑吗？黑头视觉上变淡了吗？"),
        Milestone(id: "w12", week: 12, title: "第 12 周复盘", prompt: "黑头/痘印是否改善？需要皮肤科评估吗？下一阶段怎么调整？")
    ]

    private var stats: [WeeklyStat] { store.weeklyStats() }
    private var curWeek: Int { Planner.weekNumber(Planner.clamp(Date())) }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                ScrollView {
                    VStack(spacing: 14) {
                        HStack(spacing: 10) {
                            StatCard(value: "\(store.recordedCount())", label: "已记录天数")
                            StatCard(value: "\(store.overallAverage())%", label: "平均完成率")
                            StatCard(value: "\(store.streak())", label: "连续达标")
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            SectionTitle(title: "12 周完成率", trailing: "当前第 \(curWeek) 周")
                            Chart(stats) { stat in
                                BarMark(
                                    x: .value("周", "W\(stat.id)"),
                                    y: .value("完成率", stat.avg ?? 0)
                                )
                                .foregroundStyle((stat.avg == nil ? Color.secondary.opacity(0.2) : Color.brand).gradient)
                                .cornerRadius(4)
                            }
                            .chartYScale(domain: 0...1)
                            .chartYAxis {
                                AxisMarks(position: .leading, values: [0, 0.25, 0.5, 0.75, 1.0]) { value in
                                    AxisGridLine().foregroundStyle(Color.secondary.opacity(0.18))
                                    AxisValueLabel {
                                        if let v = value.as(Double.self) {
                                            Text("\(Int(v * 100))%").font(.caption2)
                                        }
                                    }
                                }
                            }
                            .frame(height: 190)
                            Text("按已记录天数求平均；空白周显示为低柱。不用追求 100%，看趋势。")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        .cardSurface()

                        ForEach(milestones) { m in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(m.title).font(.headline.weight(.bold))
                                    if curWeek >= m.week {
                                        Text("已到节点")
                                            .font(.caption2.weight(.bold))
                                            .foregroundStyle(Color.brand)
                                            .padding(.horizontal, 7)
                                            .padding(.vertical, 2)
                                            .background(Color.brand.opacity(0.12), in: Capsule())
                                    }
                                    Spacer()
                                }
                                Text(m.prompt)
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                                NoteEditor(
                                    placeholder: "写在这里，自动保存…",
                                    text: Binding(
                                        get: { store.data.reviews[m.id] ?? "" },
                                        set: { store.setReview(m.id, $0) }
                                    ),
                                    minHeight: 68
                                )
                            }
                            .cardSurface(padding: 14)
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Label("什么时候就医", systemImage: "cross.case.fill")
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(Color.coral)
                            Text("成片囊肿/结节、聚合性痤疮或留凹陷疤；皮疹持续不退、渗液或剧烈灼痛；剃须后反复成片脓疱；可疑色素斑迅速变黑变大。本 App 是护肤品方案，不替代医生诊断。")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.coral.opacity(0.10), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 4)
                    .padding(.bottom, 110)
                }
                .scrollIndicators(.hidden)
            }
            .navigationTitle("复盘")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

struct StatCard: View {
    let value: String
    let label: String
    var body: some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.title2.weight(.heavy))
                .foregroundStyle(Color.brand)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.primary.opacity(0.06), lineWidth: 1)
        )
    }
}

// MARK: - Me

struct MeView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showImporter = false
    @State private var showReset = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var showAlert = false

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                ScrollView {
                    VStack(spacing: 14) {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionTitle(title: "数据备份", trailing: "只存在本机")
                            Text("所有记录只保存在这台 iPhone 的 App 容器里，不上传服务器。换 App、重装或删除 App 会丢失记录，重要记录请定期导出备份。")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                            if let jsonURL = store.exportFileURL(kind: .json) {
                                ShareLink(item: jsonURL) {
                                    SettingsRow(icon: "square.and.arrow.up", tint: .brand, title: "导出备份（JSON）", subtitle: "通过系统分享保存到文件 / 发给自己的微信")
                                }
                                .buttonStyle(.plain)
                            }
                            Divider()
                            if let csvURL = store.exportFileURL(kind: .csv) {
                                ShareLink(item: csvURL) {
                                    SettingsRow(icon: "tablecells", tint: .amber, title: "导出表格（CSV）", subtitle: "可用 Numbers / Excel 打开，含每日完成率与皮肤评分")
                                }
                                .buttonStyle(.plain)
                            }
                            Divider()
                            Button {
                                showImporter = true
                            } label: {
                                SettingsRow(icon: "square.and.arrow.down", tint: .slate, title: "导入备份", subtitle: "选择之前导出的 JSON 文件")
                            }
                            .buttonStyle(.plain)
                            Divider()
                            Button(role: .destructive) {
                                showReset = true
                            } label: {
                                SettingsRow(icon: "trash", tint: .coral, title: "清空全部记录", subtitle: "不可撤销")
                            }
                            .buttonStyle(.plain)
                        }
                        .cardSurface()

                        VStack(alignment: .leading, spacing: 10) {
                            SectionTitle(title: "关于")
                            HStack {
                                Text("版本").font(.subheadline)
                                Spacer()
                                Text("2.0 · 原生 SwiftUI").font(.subheadline).foregroundStyle(.secondary)
                            }
                            Divider()
                            HStack {
                                Text("安装方式").font(.subheadline)
                                Spacer()
                                Text("LiveContainer + SideStore").font(.subheadline).foregroundStyle(.secondary)
                            }
                            Divider()
                            Text("本 App 使用原生 SwiftUI 构建；底部 TabBar、导航栏、工具栏和 Toggle 在 iOS 26 及以上自动采用系统 Liquid Glass 材质。数据保存在本机。")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                        .cardSurface()

                        VStack(alignment: .leading, spacing: 8) {
                            SectionTitle(title: "使用说明")
                            Text("1. 每天打开「今天」，按日期下的早间 / 今晚清单逐个勾选。\n2. 出门日打开「今天出门」，防晒会出现在早间清单；纯宅家关掉即可。\n3. 「计划」可随时查一周安排和产品用法。\n4. 「复盘」查看 12 周完成率并填写第 4/8/12 周总结。\n5. 连续 2 晚刺痛 → 停 A 和 BHA 各 1 次；出现脱皮、渗液、持续红斑或明显灼痛请停全部活性并就医。")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                                .lineSpacing(3)
                        }
                        .cardSurface()
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 4)
                    .padding(.bottom, 110)
                }
                .scrollIndicators(.hidden)
            }
            .navigationTitle("我的")
            .navigationBarTitleDisplayMode(.large)
            .fileImporter(isPresented: $showImporter, allowedContentTypes: [.json]) { result in
                switch result {
                case .success(let url):
                    let scoped = url.startAccessingSecurityScopedResource()
                    defer { if scoped { url.stopAccessingSecurityScopedResource() } }
                    if let data = try? Data(contentsOf: url), store.importJSON(data) {
                        alertTitle = "导入成功"
                        alertMessage = "已恢复备份数据。"
                    } else {
                        alertTitle = "导入失败"
                        alertMessage = "文件不是有效的护肤打卡备份 JSON。"
                    }
                    showAlert = true
                case .failure:
                    alertTitle = "导入失败"
                    alertMessage = "没有选中有效的文件。"
                    showAlert = true
                }
            }
            .alert(alertTitle, isPresented: $showAlert) {
                Button("好", role: .cancel) {}
            } message: {
                Text(alertMessage)
            }
            .confirmationDialog("确定清空全部记录？", isPresented: $showReset, titleVisibility: .visible) {
                Button("清空", role: .destructive) {
                    store.reset()
                    alertTitle = "已清空"
                    alertMessage = "全部打卡记录和复盘笔记已删除。"
                    showAlert = true
                }
                Button("取消", role: .cancel) {}
            } message: {
                Text("此操作不可撤销。")
            }
        }
    }
}

struct SettingsRow: View {
    let icon: String
    let tint: Color
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 34, height: 34)
                .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(.primary)
                Text(subtitle).font(.caption2).foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }
}

// MARK: - App

@main
struct SkincareCheckinApp: App {
    @StateObject private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
        }
    }
}
