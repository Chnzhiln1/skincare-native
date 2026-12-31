import SwiftUI

// MARK: - 计划页 · 领域模型

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: opacity
        )
    }
}

enum FlowMode: Hashable {
    case am, pm
}

struct PlanStep {
    let title: String
    let note: String
}

struct PlanOverride: Codable, Equatable {
    var am: String
    var pm: String
}

enum PlanType: String, CaseIterable, Hashable {
    case a, ink, bha, rest

    /// 完整方案名（图例/无障碍）
    var name: String {
        switch self {
        case .a: return "A 夜 · 阿达帕林"
        case .ink: return "淡印夜 · 分区"
        case .bha: return "BHA 夜 · 仅 T 区"
        case .rest: return "无酸 · 只保湿"
        }
    }

    /// 详情卡简称（不带成分名）
    var shortName: String {
        switch self {
        case .a: return "A 夜"
        case .ink: return "淡印夜"
        case .bha: return "BHA 夜"
        case .rest: return "无酸"
        }
    }

    var legendName: String {
        switch self {
        case .a: return "阿达帕林"
        case .ink: return "淡印"
        case .bha: return "BHA"
        case .rest: return "无酸"
        }
    }

    /// sRGB 0...1：a #4ADE80 · ink #5AA9FF · bha #F0A63A · rest #8E8E93
    var rgb: (r: Double, g: Double, b: Double) {
        switch self {
        case .a: return (0.2902, 0.8706, 0.5020)
        case .ink: return (0.3529, 0.6627, 1.0)
        case .bha: return (0.9412, 0.6510, 0.2275)
        case .rest: return (0.5569, 0.5569, 0.5765)
        }
    }

    var color: Color {
        let c = rgb
        return Color(.sRGB, red: c.r, green: c.g, blue: c.b, opacity: 1)
    }

    /// 今天实心圆：82% 方案色 + 18% 黑（填充 = 描边）
    var todayFill: Color {
        let c = rgb
        return Color(.sRGB, red: c.r * 0.82, green: c.g * 0.82, blue: c.b * 0.82, opacity: 1)
    }

    /// 今天数字：20% 方案色 + 80% 白
    var todayText: Color {
        let c = rgb
        return Color(.sRGB, red: c.r * 0.2 + 0.8, green: c.g * 0.2 + 0.8, blue: c.b * 0.2 + 0.8, opacity: 1)
    }

    var defaultAM: String {
        switch self {
        case .a, .bha, .rest: return "三式洁面 + 油橄榄 + 保湿 + by365 防晒（出门）"
        case .ink: return "三酸洁面 + 油橄榄 + 保湿 + by365 防晒（出门）"
        }
    }

    var defaultPM: String {
        switch self {
        case .a: return "三式洁面 → 阿达帕林豌豆量全脸薄涂 → 等 5–10 分钟 → 观梨 / C 乳。不叠其他活性。"
        case .ink: return "三式洁面 → 红印点传明酸 / 褐印点光引 → 观梨。没有印子就只做保湿。"
        case .bha: return "三式洁面（不用三酸）→ 两颊先涂乳 → PURID 2–3 滴只涂 T 区 → 等 1–2 分钟 → 观梨薄涂。"
        case .rest: return "三式洁面 → 观梨 / C 乳，只保湿。无酸无 A。"
        }
    }

    func steps(for mode: FlowMode) -> [PlanStep] {
        switch (self, mode) {
        case (.a, .am):
            return [
                PlanStep(title: "三式洁面", note: "温水 30 秒内冲净，不搓盘子"),
                PlanStep(title: "油橄榄", note: "2–3 滴掌心搓开，轻按上脸"),
                PlanStep(title: "保湿", note: "脸微湿时涂，锁水更好"),
                PlanStep(title: "by365 防晒", note: "一元硬币量，出门前 15 分钟")
            ]
        case (.a, .pm):
            return [
                PlanStep(title: "三式洁面", note: "当晚有 A，不用三酸，避免叠酸"),
                PlanStep(title: "等脸完全干", note: "湿脸涂 A 刺激翻倍，停 2–3 分钟"),
                PlanStep(title: "阿达帕林 · 豌豆量", note: "全脸薄涂，避开眼周 / 鼻翼 / 嘴角"),
                PlanStep(title: "等 5–10 分钟", note: "吸收期间不叠任何东西"),
                PlanStep(title: "观梨 / C 乳", note: "厚涂保湿，缓冲刺激")
            ]
        case (.ink, .am):
            return [
                PlanStep(title: "三酸洁面", note: "只在印子多时用，20–30 秒冲掉"),
                PlanStep(title: "油橄榄", note: "2–3 滴掌心搓开，轻按上脸"),
                PlanStep(title: "保湿", note: "脸微湿时涂，锁水更好"),
                PlanStep(title: "by365 防晒", note: "印子最怕晒，硬防晒优先")
            ]
        case (.ink, .pm):
            return [
                PlanStep(title: "三式洁面", note: "温和洗，不再用三酸"),
                PlanStep(title: "传明酸 · 红印", note: "只点红印位置，不整脸涂"),
                PlanStep(title: "光引 · 褐印", note: "分区点涂，不与传明酸叠同处"),
                PlanStep(title: "观梨", note: "全脸收尾保湿；没印子只做保湿")
            ]
        case (.bha, .am):
            return [
                PlanStep(title: "三式洁面", note: "温水洗干净，别用力搓"),
                PlanStep(title: "油橄榄", note: "2–3 滴掌心搓开，轻按上脸"),
                PlanStep(title: "保湿", note: "脸微湿时涂，锁水更好"),
                PlanStep(title: "by365 防晒", note: "一元硬币量，出门前 15 分钟")
            ]
        case (.bha, .pm):
            return [
                PlanStep(title: "三式洁面", note: "不用三酸，避免酸叠酸"),
                PlanStep(title: "两颊先涂乳", note: "先护住脆弱部位"),
                PlanStep(title: "PURID 2–3 滴", note: "只涂 T 区，避开眼周"),
                PlanStep(title: "等 1–2 分钟", note: "让酸先吸收再下一步"),
                PlanStep(title: "观梨薄涂", note: "收尾保湿，不要厚敷")
            ]
        case (.rest, .am):
            return [
                PlanStep(title: "三式洁面", note: "温水洗，别用热水"),
                PlanStep(title: "油橄榄", note: "2–3 滴掌心搓开，轻按上脸"),
                PlanStep(title: "保湿", note: "脸微湿时涂，锁水更好"),
                PlanStep(title: "by365 防晒", note: "一元硬币量，出门前 15 分钟")
            ]
        case (.rest, .pm):
            return [
                PlanStep(title: "三式洁面", note: "温和清洁，水温别高"),
                PlanStep(title: "观梨 / C 乳", note: "只保湿，无酸无 A"),
                PlanStep(title: "早点睡", note: "修护日，别熬夜")
            ]
        }
    }
}

// MARK: - 计划页 · 日期工具

struct PlanGridDay: Identifiable {
    let id: Int
    let date: Date
    let inMonth: Bool
}

enum PlanCalendar {
    static let cal = Planner.calendar
    static let weekShort = ["日", "一", "二", "三", "四", "五", "六"]

    /// 一周固定循环：周日 rest、周一 a、周二 ink、周三 bha、周四 a、周五 ink、周六 rest
    static let weekCycle: [PlanType] = [.rest, .a, .ink, .bha, .a, .ink, .rest]

    static func type(for date: Date) -> PlanType {
        let idx = cal.component(.weekday, from: date) - 1
        return weekCycle[max(0, min(6, idx))]
    }

    static func weekdayIndex(_ date: Date) -> Int {
        cal.component(.weekday, from: date) - 1
    }

    static func startOfMonth(_ date: Date) -> Date {
        let comps = cal.dateComponents([.year, .month], from: date)
        return cal.date(from: comps) ?? date
    }

    static func addMonths(_ month: Date, _ delta: Int) -> Date {
        cal.date(byAdding: .month, value: delta, to: startOfMonth(month)) ?? month
    }

    static func monthTitle(_ month: Date) -> String {
        let comps = cal.dateComponents([.year, .month], from: month)
        return "\(comps.year ?? 0)年\(comps.month ?? 1)月"
    }

    static func dayNumber(_ date: Date) -> Int {
        cal.component(.day, from: date)
    }

    static func dateTitle(_ date: Date) -> String {
        "\(cal.component(.month, from: date))月\(cal.component(.day, from: date))日 · 周\(weekShort[weekdayIndex(date)])"
    }

    /// 补满整周的月历网格（5 或 6 行 × 7 列）
    static func gridDays(for month: Date) -> [PlanGridDay] {
        let first = startOfMonth(month)
        let pad = weekdayIndex(first)
        let total = cal.range(of: .day, in: .month, for: first)?.count ?? 30
        let weeks = Int(ceil(Double(pad + total) / 7.0))
        return (0..<(weeks * 7)).map { i in
            let date = cal.date(byAdding: .day, value: i - pad, to: first) ?? first
            let inMonth = cal.isDate(date, equalTo: first, toGranularity: .month)
            return PlanGridDay(id: i, date: date, inMonth: inMonth)
        }
    }
}

// MARK: - 偏好键

private struct DoneButtonRectKey: PreferenceKey {
    static var defaultValue: CGRect = .zero
    static func reduce(value: inout CGRect, nextValue: () -> CGRect) {
        value = nextValue()
    }
}

private struct SlotRectsKey: PreferenceKey {
    static var defaultValue: [FlowMode: CGRect] = [:]
    static func reduce(value: inout [FlowMode: CGRect], nextValue: () -> [FlowMode: CGRect]) {
        value.merge(nextValue()) { _, new in new }
    }
}

private extension View {
    /// 计划页卡片底：rgba(28,28,30,.78) + 1px rgba(255,255,255,.06) 描边 + 圆角 26
    func planCardSurface() -> some View {
        self
            .background(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(Color(red: 28.0 / 255.0, green: 28.0 / 255.0, blue: 30.0 / 255.0).opacity(0.78))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .stroke(Color.white.opacity(0.06), lineWidth: 1)
            )
    }
}

// MARK: - 计划页

struct PlanView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.scenePhase) private var scenePhase

    private enum OverlayPhase {
        case hidden, open, closing
    }

    @State private var today: Date = Planner.calendar.startOfDay(for: Date())
    @State private var viewMonth: Date = PlanCalendar.startOfMonth(Date())

    /// 选中的日期：与「今天」页共享同一份选中日期（store.selectedDay）
    private var selected: Date { store.selectedDay }

    @State private var editing = false
    @State private var draftAM = ""
    @State private var draftPM = ""

    @State private var scopePhase: OverlayPhase = .hidden
    @State private var doneButtonRect: CGRect = .zero
    @State private var scopePanelPoint: CGPoint = .zero
    @State private var scopeAnchor: UnitPoint = UnitPoint(x: 0.9, y: 0)

    @State private var flowPhase: OverlayPhase = .hidden
    @State private var flowMode: FlowMode = .am
    @State private var flowAnchor: UnitPoint = .center
    @State private var slotRects: [FlowMode: CGRect] = [:]
    @State private var rootSize: CGSize = .zero

    // MARK: 派生

    private var isSelectedToday: Bool {
        Planner.calendar.isDate(selected, inSameDayAs: today)
    }

    private var selectedType: PlanType {
        PlanCalendar.type(for: selected)
    }

    private var currentContent: PlanOverride {
        store.planContent(for: selected, today: today)
    }

    private var dimmed: Bool {
        scopePhase != .hidden || flowPhase != .hidden
    }

    // MARK: 主体

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .topLeading) {
                planBackground

                mainScroll
                    .blur(radius: dimmed ? 2 : 0)
                    .animation(.easeOut(duration: 0.2), value: dimmed)

                scopeOverlay(size: geo.size)
                flowOverlay(size: geo.size)
            }
            .coordinateSpace(name: "planRoot")
            .onAppear {
                rootSize = geo.size
                syncToday()
                viewMonth = PlanCalendar.startOfMonth(store.selectedDay)
            }
            .onChange(of: geo.size) { _, newSize in
                rootSize = newSize
            }
            .onChange(of: store.selectedDay) { _, newDay in
                // 「今天」页改了日期 → 月历翻到该日期所在月份
                let month = PlanCalendar.startOfMonth(newDay)
                if !Planner.calendar.isDate(month, equalTo: viewMonth, toGranularity: .month) {
                    withAnimation(.easeOut(duration: 0.22)) { viewMonth = month }
                }
            }
            .onPreferenceChange(DoneButtonRectKey.self) { rect in
                doneButtonRect = rect
            }
            .onPreferenceChange(SlotRectsKey.self) { rects in
                slotRects = rects
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in
            syncToday()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { syncToday() }
        }
    }

    private func syncToday() {
        let newToday = Planner.calendar.startOfDay(for: Date())
        if newToday != today { today = newToday }
        store.refreshTodayIfNeeded()
    }

    private var planBackground: some View {
        ZStack {
            Color.black
            RadialGradient(
                colors: [Color(red: 48.0 / 255.0, green: 124.0 / 255.0, blue: 98.0 / 255.0).opacity(0.30), .clear],
                center: UnitPoint(x: 0.78, y: 0.10),
                startRadius: 0,
                endRadius: 500
            )
            RadialGradient(
                colors: [Color(red: 22.0 / 255.0, green: 48.0 / 255.0, blue: 78.0 / 255.0).opacity(0.22), .clear],
                center: UnitPoint(x: 0.08, y: 0.34),
                startRadius: 0,
                endRadius: 440
            )
        }
        .ignoresSafeArea()
    }

    private var mainScroll: some View {
        ScrollView(.vertical) {
            VStack(alignment: .leading, spacing: 0) {
                Text("计划")
                    .font(.system(size: 42, weight: .bold))
                    .tracking(-0.6)
                    .foregroundStyle(Color.white)
                    .padding(.leading, 22)
                    .padding(.top, 10)

                calendarCard
                    .padding(.horizontal, 20)
                    .padding(.top, 14)

                legendView
                    .padding(.horizontal, 28)
                    .padding(.top, 13)

                detailCard
                    .padding(.horizontal, 20)
                    .padding(.top, 14)

                Text("点任意日期查看当天安排 · 左右箭头切换月份")
                    .font(.system(size: 11))
                    .tracking(0.3)
                    .foregroundStyle(Color(hex: 0x57575D))
                    .frame(maxWidth: .infinity)
                    .padding(.top, 14)

                Color.clear.frame(height: 96)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollIndicators(.hidden)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: 月历

    private var calendarCard: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                monthArrowButton("chevron.left") { shiftMonth(-1) }
                Spacer(minLength: 0)
                Text(PlanCalendar.monthTitle(viewMonth))
                    .font(.system(size: 17, weight: .semibold))
                    .tracking(0.3)
                    .monospacedDigit()
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 8)
                    .glassEffect(.regular, in: Capsule())
                Spacer(minLength: 0)
                monthArrowButton("chevron.right") { shiftMonth(1) }
            }
            .padding(.horizontal, 2)
            .padding(.top, 0)
            .padding(.bottom, 8)

            HStack(spacing: 0) {
                ForEach(0..<7, id: \.self) { idx in
                    Text(PlanCalendar.weekShort[idx])
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Color(hex: 0x75757B))
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.bottom, 4)

            monthGrid
        }
        .padding(.top, 12)
        .padding(.horizontal, 12)
        .padding(.bottom, 18)
        .planCardSurface()
    }

    private func monthArrowButton(_ systemName: String, action: @escaping () -> Void) -> some View {
        Button {
            lightHaptic()
            action()
        } label: {
            Image(systemName: systemName)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color(hex: 0x8A8A90))
                .frame(width: 34, height: 34)
                .glassEffect(.regular.interactive(), in: Circle())
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var monthGrid: some View {
        let days = PlanCalendar.gridDays(for: viewMonth)
        let rows: [[PlanGridDay]] = stride(from: 0, to: days.count, by: 7).map { start in
            Array(days[start..<min(start + 7, days.count)])
        }
        return VStack(spacing: 6) {
            ForEach(rows.indices, id: \.self) { r in
                HStack(spacing: 0) {
                    ForEach(rows[r]) { d in
                        dayCell(d)
                    }
                }
            }
        }
    }

    private func dayCell(_ day: PlanGridDay) -> some View {
        let isToday = Planner.calendar.isDate(day.date, inSameDayAs: today)
        let isSelected = Planner.calendar.isDate(day.date, inSameDayAs: selected)
        let type = PlanCalendar.type(for: day.date)
        return PlanDayCell(
            day: PlanCalendar.dayNumber(day.date),
            type: type,
            isToday: isToday,
            isSelected: isSelected,
            inMonth: day.inMonth
        ) {
            lightHaptic()
            select(day.date)
        }
    }

    private var legendView: some View {
        HStack(spacing: 16) {
            ForEach(PlanType.allCases, id: \.self) { type in
                HStack(spacing: 5) {
                    Circle()
                        .fill(type.color)
                        .frame(width: 8, height: 8)
                    Text(type.legendName)
                        .font(.system(size: 11.5))
                        .foregroundStyle(Color(hex: 0x94949A))
                }
            }
        }
    }

    // MARK: 当日详情卡

    private var detailCard: some View {
        let type = selectedType
        let base = currentContent
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 10) {
                VStack(alignment: .leading, spacing: 5) {
                    HStack(alignment: .firstTextBaseline, spacing: 9) {
                        Text(PlanCalendar.dateTitle(selected))
                            .font(.system(size: 21, weight: .semibold))
                            .tracking(0.4)
                            .foregroundStyle(Color.white)
                        if isSelectedToday {
                            Text("今天")
                                .font(.system(size: 13))
                                .foregroundStyle(Color(hex: 0x83838A))
                        }
                    }
                    Text(type.shortName)
                        .font(.system(size: 14, weight: .medium))
                        .tracking(0.2)
                        .foregroundStyle(type.color)
                }
                Spacer(minLength: 0)
                if editing {
                    editActionButtons(type: type)
                } else {
                    editButton
                }
            }
            .padding(.bottom, 14)

            if editing {
                VStack(spacing: 10) {
                    slotEditor(tag: "早", placeholder: "早上做什么…", text: $draftAM)
                    slotEditor(tag: "晚", placeholder: "晚上做什么…", text: $draftPM)
                }
            } else {
                VStack(spacing: 10) {
                    slotRow(tag: "早", text: base.am, mode: .am)
                    slotRow(tag: "晚", text: base.pm, mode: .pm)
                }
            }
        }
        .padding(.top, 17)
        .padding(.horizontal, 20)
        .padding(.bottom, 18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .planCardSurface()
    }

    private var editButton: some View {
        Button {
            lightHaptic()
            let base = currentContent
            draftAM = base.am
            draftPM = base.pm
            editing = true
        } label: {
            Image(systemName: "pencil")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color(hex: 0x9A9AA1))
                .frame(width: 30, height: 30)
                .background(Circle().fill(Color.white.opacity(0.06)))
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.top, -7)
        .padding(.trailing, -7)
        .accessibilityLabel("编辑当天安排")
    }

    private func editActionButtons(type: PlanType) -> some View {
        HStack(spacing: 2) {
            Button {
                resetEditing()
            } label: {
                Text("取消")
                    .font(.system(size: 13))
                    .foregroundStyle(Color(hex: 0x8E8E93))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Button {
                lightHaptic()
                finishEditing()
            } label: {
                Text("完成")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(type.color)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .contentShape(Rectangle())
                    .background(
                        GeometryReader { g in
                            Color.clear.preference(
                                key: DoneButtonRectKey.self,
                                value: g.frame(in: .named("planRoot"))
                            )
                        }
                    )
            }
            .buttonStyle(.plain)
        }
        .padding(.top, -3)
        .padding(.trailing, -8)
    }

    private func slotTag(_ tag: String) -> some View {
        Text(tag)
            .font(.system(size: 11.5))
            .foregroundStyle(Color(hex: 0x8E8E93))
            .frame(width: 22, height: 22)
            .background(
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(Color.white.opacity(0.06))
            )
            .padding(.top, 1)
    }

    private func slotRow(tag: String, text: String, mode: FlowMode) -> some View {
        let collapsed = (flowPhase == .open && flowMode == mode)
        return Button {
            openFlow(mode)
        } label: {
            HStack(alignment: .top, spacing: 10) {
                slotTag(tag)
                Text(text)
                    .font(.system(size: 13))
                    .lineSpacing(6)
                    .foregroundStyle(Color(hex: 0x9A9AA1))
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .background(
            GeometryReader { g in
                Color.clear.preference(
                    key: SlotRectsKey.self,
                    value: [mode: g.frame(in: .named("planRoot"))]
                )
            }
        )
        .scaleEffect(collapsed ? 0.88 : 1)
        .blur(radius: collapsed ? 10 : 0)
        .opacity(collapsed ? 0 : 1)
        .animation(.easeOut(duration: 0.34), value: collapsed)
    }

    private func slotEditor(tag: String, placeholder: String, text: Binding<String>) -> some View {
        HStack(alignment: .top, spacing: 10) {
            slotTag(tag)
            TextField(
                "",
                text: text,
                prompt: Text(placeholder).foregroundStyle(Color(hex: 0x5C5C62)),
                axis: .vertical
            )
            .font(.system(size: 13))
            .lineSpacing(6)
            .foregroundStyle(Color(hex: 0xE8E8EA))
            .tint(Color(hex: 0x4ADE80))
            .textFieldStyle(.plain)
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.white.opacity(0.05))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
            )
        }
    }

    // MARK: 作用范围面板

    private func scopeOverlay(size: CGSize) -> some View {
        let shown = (scopePhase == .open)
        let panelX = scopePanelPoint.x
        let panelY = scopePanelPoint.y
        let anchor = scopeAnchor
        let scale: CGFloat = shown ? 1 : (scopePhase == .closing ? 0.30 : 0.26)
        let blurRadius: CGFloat = shown ? 0 : 4
        let dy: CGFloat = shown ? 0 : (scopePhase == .closing ? -8 : -12)

        return ZStack(alignment: .topLeading) {
            Color.black.opacity(shown ? 0.5 : 0)
                .frame(width: size.width, height: size.height)
                .contentShape(Rectangle())
                .onTapGesture { closeScope() }
                .allowsHitTesting(shown)
                .animation(.easeOut(duration: shown ? 0.22 : 0.24), value: shown)

            VStack(spacing: 10) {
                scopePill("仅修改此日程") { applyToThisDay() }
                scopePill("修改所有将来日程") { applyToFuture() }
            }
            .frame(width: 196)
            .scaleEffect(scale, anchor: anchor)
            .blur(radius: blurRadius)
            .opacity(shown ? 1 : 0)
            .offset(x: panelX, y: panelY + dy)
            .allowsHitTesting(shown)
            .animation(
                shown
                    ? .timingCurve(0.18, 0.9, 0.28, 1, duration: 0.38)
                    : .timingCurve(0.5, 0, 0.75, 0.4, duration: 0.24),
                value: shown
            )
        }
    }

    private func scopePill(_ title: String, action: @escaping () -> Void) -> some View {
        Button {
            lightHaptic()
            action()
        } label: {
            Text(title)
                .font(.system(size: 16, weight: .medium))
                .tracking(0.6)
                .foregroundStyle(Color(hex: 0xFF6B6B))
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .glassEffect(.regular.interactive(), in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    // MARK: 流程图面板

    private func flowOverlay(size: CGSize) -> some View {
        let shown = (flowPhase == .open)
        let panelW = size.width - 20
        let panelH = size.height * 0.57
        let panelX: CGFloat = 10
        let panelY = size.height - panelH
        let type = selectedType

        return ZStack(alignment: .topLeading) {
            Color.black.opacity(shown ? 0.5 : 0)
                .frame(width: size.width, height: size.height)
                .contentShape(Rectangle())
                .onTapGesture { closeFlow() }
                .allowsHitTesting(shown)
                .animation(.easeOut(duration: shown ? 0.22 : 0.24), value: shown)

            FlowPanelView(
                dateTitle: PlanCalendar.dateTitle(selected),
                type: type,
                mode: flowMode,
                steps: type.steps(for: flowMode),
                onClose: { closeFlow() }
            )
            .frame(width: panelW, height: panelH)
            .scaleEffect(shown ? 1 : 0.26, anchor: flowAnchor)
            .blur(radius: shown ? 0 : 14)
            .opacity(shown ? 1 : 0)
            .offset(x: panelX, y: panelY)
            .allowsHitTesting(shown)
            .animation(.easeOut(duration: shown ? 0.34 : 0.24), value: shown)
        }
    }

    // MARK: 交互

    private func select(_ date: Date) {
        resetEditing()
        if scopePhase == .open { closeScope() }
        if flowPhase == .open { closeFlow() }
        withAnimation(.easeOut(duration: 0.22)) {
            if !Planner.calendar.isDate(date, equalTo: viewMonth, toGranularity: .month) {
                viewMonth = PlanCalendar.startOfMonth(date)
            }
            store.pickDay(date)
        }
    }

    private func shiftMonth(_ delta: Int) {
        resetEditing()
        if scopePhase == .open { closeScope() }
        if flowPhase == .open { closeFlow() }
        let newMonth = PlanCalendar.addMonths(viewMonth, delta)
        withAnimation(.easeOut(duration: 0.22)) {
            viewMonth = newMonth
            store.pickDay(newMonth)
        }
    }

    private func resetEditing() {
        editing = false
        draftAM = ""
        draftPM = ""
    }

    private func finishEditing() {
        let base = currentContent
        let am = draftAM.trimmingCharacters(in: .whitespacesAndNewlines)
        let pm = draftPM.trimmingCharacters(in: .whitespacesAndNewlines)
        // 无修改：直接退出编辑态，不弹面板
        if am == base.am.trimmingCharacters(in: .whitespacesAndNewlines),
           pm == base.pm.trimmingCharacters(in: .whitespacesAndNewlines) {
            resetEditing()
            return
        }
        // 快照面板位置与展开原点（避免退出编辑态后「完成」按钮消失导致定位跳动）
        let panelW: CGFloat = 196
        let panelH: CGFloat = 106
        let size = rootSize
        let px = max(8, size.width - 16 - panelW)
        var py = doneButtonRect.maxY + 12
        if py + panelH > size.height - 14 {
            py = max(8, doneButtonRect.minY - 12 - panelH)
        }
        scopePanelPoint = CGPoint(x: px, y: py)
        let ax = (doneButtonRect.midX - px) / panelW
        let ay = (doneButtonRect.midY - py) / panelH
        scopeAnchor = UnitPoint(x: min(1, max(0, ax)), y: min(1, max(0, ay)))
        scopePhase = .open
    }

    private func applyToThisDay() {
        let am = draftAM.trimmingCharacters(in: .whitespacesAndNewlines)
        let pm = draftPM.trimmingCharacters(in: .whitespacesAndNewlines)
        store.setPlanOverride(PlanOverride(am: am, pm: pm), for: selected)
        resetEditing()
        closeScope()
    }

    private func applyToFuture() {
        let am = draftAM.trimmingCharacters(in: .whitespacesAndNewlines)
        let pm = draftPM.trimmingCharacters(in: .whitespacesAndNewlines)
        store.setPlanTypeOverride(PlanOverride(am: am, pm: pm), for: selectedType, clearingDay: selected)
        resetEditing()
        closeScope()
    }

    private func closeScope() {
        guard scopePhase == .open else { return }
        scopePhase = .closing
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.26) {
            if scopePhase == .closing { scopePhase = .hidden }
        }
    }

    private func openFlow(_ mode: FlowMode) {
        guard scopePhase == .hidden, flowPhase == .hidden else { return }
        lightHaptic()
        flowMode = mode
        flowAnchor = anchorForRow(slotRects[mode] ?? .zero, in: rootSize)
        flowPhase = .open
    }

    private func closeFlow() {
        guard flowPhase == .open else { return }
        flowPhase = .closing
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.26) {
            if flowPhase == .closing { flowPhase = .hidden }
        }
    }

    private func anchorForRow(_ row: CGRect, in size: CGSize) -> UnitPoint {
        guard size.width > 0, size.height > 0 else { return UnitPoint(x: 0.5, y: 0.9) }
        let panelW = size.width - 20
        let panelH = size.height * 0.57
        let panelX: CGFloat = 10
        let panelY = size.height - panelH
        let x = (row.midX - panelX) / max(1, panelW)
        let y = (row.midY - panelY) / max(1, panelH)
        return UnitPoint(x: min(1, max(0, x)), y: min(0.98, max(0.02, y)))
    }
}

// MARK: - 月历日格

private struct PlanDayCell: View {
    let day: Int
    let type: PlanType
    let isToday: Bool
    let isSelected: Bool
    let inMonth: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 2) {
                ZStack {
                    if isToday {
                        Circle()
                            .fill(type.todayFill)
                            .frame(width: 34, height: 34)
                        Circle()
                            .stroke(type.todayFill, lineWidth: 1.5)
                            .frame(width: 34, height: 34)
                    } else if isSelected {
                        Circle()
                            .fill(Color.white.opacity(0.10))
                            .frame(width: 34, height: 34)
                    }
                    Text("\(day)")
                        .font(.system(size: 16, weight: isToday ? .semibold : .medium))
                        .monospacedDigit()
                        .foregroundStyle(textColor)
                }
                .frame(width: 34, height: 34)

                Circle()
                    .fill(type.color)
                    .frame(width: 5, height: 5)
                    .opacity((!isToday && inMonth) ? 1 : 0)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// 今天：同色更浅数字；选中：白色；本月：#E6E6E8；补位：#3B3B40
    private var textColor: Color {
        if isToday { return type.todayText }
        if isSelected { return .white }
        return inMonth ? Color(hex: 0xE6E6E8) : Color(hex: 0x3B3B40)
    }
}

// MARK: - 流程图面板

private struct FlowPanelView: View {
    let dateTitle: String
    let type: PlanType
    let mode: FlowMode
    let steps: [PlanStep]
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Capsule()
                .fill(Color.white.opacity(0.28))
                .frame(width: 36, height: 4)
                .frame(maxWidth: .infinity)
                .padding(.top, 8)

            HStack(alignment: .top, spacing: 10) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(dateTitle)
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundStyle(Color.white)
                    HStack(spacing: 0) {
                        Text(type.shortName)
                            .foregroundStyle(type.color)
                        Text(" · \(mode == .am ? "早间" : "晚间")流程")
                            .foregroundStyle(Color(hex: 0x8E8E93))
                    }
                    .font(.system(size: 12.5))
                }
                Spacer(minLength: 0)
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 12.5, weight: .bold))
                        .foregroundStyle(Color(hex: 0x9A9AA1))
                        .frame(width: 30, height: 30)
                        .background(Circle().fill(Color.white.opacity(0.08)))
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.top, -6)
                .padding(.trailing, -6)
                .accessibilityLabel("收起")
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)

            VStack(spacing: 0) {
                ForEach(0..<steps.count, id: \.self) { idx in
                    stepRow(steps[idx], isLast: idx == steps.count - 1)
                        .frame(maxHeight: .infinity, alignment: .top)
                }
            }
            .frame(maxWidth: 268)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.top, 10)
            .padding(.horizontal, 16)
            .padding(.bottom, 20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(
            ZStack {
                Rectangle().fill(.ultraThinMaterial)
                Color(red: 30.0 / 255.0, green: 30.0 / 255.0, blue: 33.0 / 255.0).opacity(0.92)
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 34, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 34, style: .continuous)
                .stroke(Color.white.opacity(0.06), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.45), radius: 24, x: 0, y: 12)
    }

    private func stepRow(_ step: PlanStep, isLast: Bool) -> some View {
        HStack(alignment: .top, spacing: 13) {
            ZStack(alignment: .top) {
                if !isLast {
                    Rectangle()
                        .fill(type.color.opacity(0.35))
                        .frame(width: 1.5)
                        .frame(maxHeight: .infinity)
                        .offset(y: 18)
                }
                Circle()
                    .fill(type.color.opacity(0.18))
                    .overlay(Circle().stroke(type.color, lineWidth: 1.5))
                    .frame(width: 18, height: 18)
                    .shadow(color: type.color.opacity(0.35), radius: 4)
            }
            .frame(width: 18)
            .frame(maxHeight: .infinity, alignment: .top)

            VStack(alignment: .leading, spacing: 3) {
                Text(step.title)
                    .font(.system(size: 16.5, weight: .semibold))
                    .foregroundStyle(Color(hex: 0xF2F2F4))
                Text(step.note)
                    .font(.system(size: 11.5))
                    .foregroundStyle(Color(hex: 0x8E8E93))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, -1)
            Spacer(minLength: 0)
        }
    }
}
