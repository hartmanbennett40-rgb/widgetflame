// Flame - iOS 26+, Xcode 26+. Single file SwiftUI app.
import SwiftUI

// MARK: - Model

@MainActor
final class Store: ObservableObject {
    static let fullAt = 30, drop = 2
    let d = UserDefaults.standard

    @Published var start: Date? { didSet { d.set(start, forKey: "start") } }
    @Published var slipped: Bool { didSet { d.set(slipped, forKey: "slipped") } }
    @Published var best: Int { didSet { d.set(best, forKey: "best") } }
    @Published var hue: String { didSet { d.set(hue, forKey: "hue") } }
    @Published var name: String { didSet { d.set(name, forKey: "name") } }

    init() {
        let u = UserDefaults.standard
        if u.bool(forKey: "born") {
            start = u.object(forKey: "start") as? Date
        } else {
            let t = Calendar.current.startOfDay(for: .now)
            start = t
            u.set(t, forKey: "start")
            u.set(true, forKey: "born")
        }
        slipped = u.bool(forKey: "slipped")
        best = u.integer(forKey: "best")
        hue = u.string(forKey: "hue") ?? "Orange"
        name = u.string(forKey: "name") ?? "My streak"
    }

    func days(at now: Date) -> Int {
        guard let s = start else { return 0 }
        let c = Calendar.current
        return max(1, (c.dateComponents([.day], from: s, to: c.startOfDay(for: now)).day ?? 0) + 1)
    }
    func longest(at now: Date) -> Int { max(best, days(at: now)) }
    func lastChance(at now: Date) -> Bool {
        let n = days(at: now)
        return n > 0 && (slipped || n <= Self.drop)
    }
    func reset() {
        let n = days(at: .now)
        guard n > 0, let s = start else { return }
        best = max(best, n)
        if lastChance(at: .now) {
            start = nil; slipped = false
        } else {
            start = Calendar.current.date(byAdding: .day, value: Self.drop, to: s)
            slipped = true
        }
    }
    func light() {
        start = Calendar.current.startOfDay(for: .now)
        slipped = false
    }
}

struct Reward: Identifiable {
    let day: Int, name: String, icon: String
    var id: Int { day }
    static let all = [
        Reward(day: 5, name: "Colors", icon: "paintpalette.fill"),
        Reward(day: 10, name: "Sparks", icon: "sparkles"),
        Reward(day: 15, name: "Gold", icon: "medal.fill"),
        Reward(day: 20, name: "Aurora", icon: "moon.stars.fill"),
        Reward(day: 25, name: "Crown", icon: "crown.fill"),
        Reward(day: 30, name: "Rainbow", icon: "rainbow"),
    ]
}

extension Color {
    init(_ hex: UInt) {
        self.init(red: Double((hex >> 16) & 255) / 255,
                  green: Double((hex >> 8) & 255) / 255,
                  blue: Double(hex & 255) / 255)
    }
}

struct Palette {
    let c: [Color]
    var body: [Color]? = nil
    static let all: [(String, Int, Palette)] = [
        ("Orange", 0, p(0xFFBE3D, 0xFF8C17, 0xEE4E0B, 0xFFC524, 0xFFF2A8)),
        ("Blue", 5, p(0x66D6FF, 0x2793FF, 0x1A50DE, 0x78DDFF, 0xEAFCFF)),
        ("Green", 5, p(0xB0EF52, 0x46CB42, 0x0B9152, 0xD3F255, 0xFCFFCB)),
        ("Pink", 5, p(0xFFA3AE, 0xFF5E92, 0xDB2783, 0xFFBCA6, 0xFFF2DF)),
        ("Gold", 15, p(0xFFEC80, 0xFFC829, 0xE58C0B, 0xFFEF96, 0xFFFDE6)),
        ("Rainbow", 30, Palette(c: [0xFFFFFF, 0xFFB03F, 0x2B1F8A, 0xFFE79A, 0xFFFCEB].map { Color($0) },
                                body: [0xFF5674, 0xFF8B3D, 0xFFCE3A, 0x4ECB6C, 0x389FF5, 0x8A63EE].map { Color($0) })),
    ]
    static let ash = p(0xA3ACB9, 0x7D8694, 0x535C69, 0x98A1AE, 0xB4BCC7)
    static func p(_ v: UInt...) -> Palette { Palette(c: v.map { Color($0) }) }
    static func named(_ n: String, longest: Int) -> Palette {
        all.first { $0.0 == n && $0.1 <= longest }?.2 ?? all[0].2
    }
}

// MARK: - Flame (same paths as the widget)

struct UnitPath: Shape {
    let start: (CGFloat, CGFloat)
    let curves: [[CGFloat]]
    func path(in r: CGRect) -> Path {
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: r.minX + x * r.width, y: r.minY + y * r.height)
        }
        var p = Path()
        p.move(to: pt(start.0, start.1))
        for v in curves {
            p.addCurve(to: pt(v[4], v[5]), control1: pt(v[0], v[1]), control2: pt(v[2], v[3]))
        }
        p.closeSubpath()
        return p
    }
    static let body = UnitPath(start: (0.42, 0.035), curves: [
        [0.45, -0.01, 0.515, -0.01, 0.545, 0.035], [0.61, 0.135, 0.605, 0.225, 0.665, 0.29],
        [0.7, 0.325, 0.735, 0.31, 0.755, 0.28], [0.78, 0.245, 0.825, 0.25, 0.85, 0.285],
        [0.945, 0.4, 1, 0.52, 1, 0.66], [1, 0.87, 0.78, 1, 0.5, 1],
        [0.22, 1, 0, 0.87, 0, 0.65], [0, 0.41, 0.34, 0.31, 0.4, 0.085],
        [0.405, 0.065, 0.41, 0.05, 0.42, 0.035]])
    static let core = UnitPath(start: (0.43, 0.06), curves: [
        [0.46, 0, 0.54, 0, 0.57, 0.06], [0.68, 0.27, 1, 0.42, 1, 0.68],
        [1, 0.88, 0.78, 1, 0.5, 1], [0.22, 1, 0, 0.88, 0, 0.68], [0, 0.42, 0.32, 0.27, 0.43, 0.06]])
    static let turn = UnitPath(start: (0.87, 0.46), curves: [
        [0.99, 0.6, 0.99, 0.91, 0.52, 0.955], [0.4, 0.955, 0.28, 0.93, 0.2, 0.88], [0.56, 0.93, 0.89, 0.8, 0.87, 0.46]])
    static let light = UnitPath(start: (0.475, 0.12), curves: [
        [0.49, 0.32, 0.36, 0.44, 0.3, 0.62], [0.26, 0.75, 0.11, 0.76, 0.095, 0.64], [0.11, 0.45, 0.41, 0.35, 0.475, 0.12]])
}

struct FlameView: View {
    let palette: Palette
    let height: CGFloat
    var body: some View {
        let h = height, w = height * 0.78, c = palette.c
        ZStack {
            UnitPath.body.fill(LinearGradient(
                colors: palette.body ?? [c[0], c[1], c[1], c[2]],
                startPoint: palette.body == nil ? .topLeading : .top,
                endPoint: palette.body == nil ? .bottomTrailing : .bottom))
            UnitPath.turn.fill(c[2]).blur(radius: h * 0.03).opacity(palette.body == nil ? 0.7 : 0.35)
            UnitPath.light.fill(c[0]).blur(radius: h * 0.035).opacity(palette.body == nil ? 0.9 : 0.45)
            UnitPath.core.fill(c[3])
                .frame(width: w * 0.6, height: h * 0.6)
                .blur(radius: h * 0.055).opacity(0.6)
                .offset(x: -w * 0.02, y: h * 0.145)
            UnitPath.core.fill(LinearGradient(colors: [c[3], c[4], c[4]], startPoint: .top, endPoint: .bottom))
                .frame(width: w * 0.45, height: h * 0.44)
                .blur(radius: h * 0.008)
                .offset(x: -w * 0.02, y: h * 0.195)
            UnitPath.core.fill(.white)
                .frame(width: w * 0.22, height: h * 0.22)
                .blur(radius: h * 0.04).opacity(0.35)
                .offset(x: -w * 0.03, y: h * 0.27)
        }
        .frame(width: w, height: h)
    }
}

// MARK: - App

@main
struct FlameApp: App {
    @StateObject private var store = Store()
    var body: some Scene {
        WindowGroup {
            RootView().environmentObject(store).preferredColorScheme(.dark)
        }
    }
}

struct RootView: View {
    var body: some View {
        TabView {
            Tab("Flame", systemImage: "flame.fill") { Screen { HomeView(now: $0) } }
            Tab("Stats", systemImage: "chart.bar.fill") { Screen { StatsView(now: $0) } }
            Tab("Rewards", systemImage: "trophy.fill") { Screen { RewardsView(now: $0) } }
            Tab("Settings", systemImage: "gearshape.fill") { Screen { SettingsView(now: $0) } }
        }
        .tint(Color(0xFF8A1F))
        .tabBarMinimizeBehavior(.onScrollDown)
    }
}

struct Screen<Content: View>: View {
    @EnvironmentObject var s: Store
    @ViewBuilder let content: (Date) -> Content
    var body: some View {
        TimelineView(.periodic(from: .now, by: 60)) { t in
            let now = max(t.date, Date.now)
            let n = s.days(at: now)
            let colors: [Color] = n == 0 ? [Color(0x2B3038), Color(0x15181D)]
                : s.longest(at: now) >= 20 ? [Color(0x2A2478), Color(0x0A5A66)]
                : [Color(0x194A78), Color(0x0B2747)]
            ZStack {
                LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
                    .ignoresSafeArea()
                content(now)
            }
        }
    }
}

extension View {
    func glassCard() -> some View {
        padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassEffect(.regular, in: .rect(cornerRadius: 28))
    }
}

struct HomeView: View {
    @EnvironmentObject var s: Store
    let now: Date
    @State private var spin = 0.0
    @State private var confirm = false

    var body: some View {
        let n = s.days(at: now), best = s.longest(at: now)
        let size = 0.6 + 0.4 * min(1, Double(max(1, n) - 1) / 29)
        VStack(spacing: 0) {
            Text(s.name).font(.headline).foregroundStyle(.secondary)
                .padding(.horizontal, 18).padding(.vertical, 10)
                .glassEffect()
            Spacer()
            ZStack(alignment: .bottom) {
                if n > 0 && best >= 10 {
                    Image(systemName: "sparkles").font(.system(size: 64))
                        .foregroundStyle(.yellow.opacity(0.7))
                        .offset(x: 120, y: -230)
                        .symbolEffect(.pulse)
                }
                FlameView(palette: n == 0 ? .ash : .named(s.hue, longest: best), height: 300 * size)
                    .opacity(n == 0 ? 0.6 : 1)
                    .rotation3DEffect(.degrees(spin), axis: (x: 0, y: 1, z: 0))
                    .onTapGesture {
                        guard n > 0 else { return }
                        withAnimation(.bouncy(duration: 1.2)) { spin += 360 }
                    }
            }
            .frame(height: 310, alignment: .bottom)
            .animation(.bouncy, value: n)
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("\(n)").font(.system(size: 96, weight: .heavy, design: .rounded))
                    .contentTransition(.numericText())
                Text(n == 1 ? "day" : "days").font(.system(size: 28, weight: .bold, design: .rounded))
                if n > 0 && best >= 25 {
                    Image(systemName: "crown.fill").foregroundStyle(.yellow)
                }
            }
            Text(line(n, best)).font(.headline)
                .foregroundStyle(n > 0 ? Color(0xFFC57A) : .secondary)
            Spacer()
            if n > 0 {
                Button { confirm = true } label: {
                    Label(s.lastChance(at: now) ? "Reset to 0" : "Reset -2 days", systemImage: "arrow.counterclockwise")
                        .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 8)
                }
                .buttonStyle(.glass)
            } else {
                Button { withAnimation(.bouncy) { s.light() } } label: {
                    Label("Light it", systemImage: "flame.fill")
                        .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 8)
                }
                .buttonStyle(.glassProminent)
            }
        }
        .padding(24)
        .confirmationDialog(s.lastChance(at: now) ? "This puts your flame out." : "This takes 2 days off.",
                            isPresented: $confirm, titleVisibility: .visible) {
            Button("Reset", role: .destructive) { withAnimation(.bouncy) { s.reset() } }
        }
    }

    func line(_ n: Int, _ best: Int) -> String {
        if n == 0 { return "Flame is out" }
        guard let r = Reward.all.first(where: { $0.day > best }) else { return "All rewards won" }
        let left = r.day - n
        return "\(r.name) in \(left) \(left == 1 ? "day" : "days")"
    }
}

struct StatsView: View {
    @EnvironmentObject var s: Store
    let now: Date
    var body: some View {
        let n = s.days(at: now)
        let block = max(0, n - 1) / 30
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Stats").font(.largeTitle.bold())
                GlassEffectContainer(spacing: 14) {
                    VStack(spacing: 14) {
                        HStack(spacing: 14) {
                            stat("Current", "\(n)", "flame.fill")
                            stat("Longest", "\(s.longest(at: now))", "trophy.fill")
                        }
                        HStack(spacing: 14) {
                            stat("Full size", n >= 30 ? "Done" : "\(30 - n)d", "arrow.up.right")
                            stat("Resets left", "\(n == 0 ? 0 : s.lastChance(at: now) ? 1 : 2)", "arrow.counterclockwise")
                        }
                    }
                }
                VStack(alignment: .leading, spacing: 14) {
                    Text("Days \(block * 30 + 1) to \(block * 30 + 30)").font(.headline)
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 10) {
                        ForEach(0..<30, id: \.self) { i in
                            Circle().fill(i < n - block * 30 ? Color(0xFF8A1F) : .white.opacity(0.15))
                                .aspectRatio(1, contentMode: .fit)
                        }
                    }
                }
                .glassCard()
            }
            .padding(20)
        }
    }
    func stat(_ title: String, _ value: String, _ icon: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
            Text(value).font(.system(size: 34, weight: .heavy, design: .rounded))
        }
        .glassCard()
    }
}

struct RewardsView: View {
    @EnvironmentObject var s: Store
    let now: Date
    var body: some View {
        let best = s.longest(at: now)
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Rewards").font(.largeTitle.bold())
                ForEach(Reward.all) { r in
                    let won = best >= r.day
                    HStack(spacing: 14) {
                        Image(systemName: r.icon).font(.title2)
                            .frame(width: 48, height: 48)
                            .background(won ? Color(0xFF9A2B) : .white.opacity(0.1), in: Circle())
                        VStack(alignment: .leading, spacing: 3) {
                            Text(r.name).font(.headline)
                            Text(won ? "Unlocked" : "\(r.day - best) days to go")
                                .font(.subheadline).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: won ? "checkmark.circle.fill" : "lock.fill")
                            .foregroundStyle(won ? .green : .secondary)
                    }
                    .glassCard()
                    .opacity(won ? 1 : 0.65)
                }
            }
            .padding(20)
        }
    }
}

struct SettingsView: View {
    @EnvironmentObject var s: Store
    let now: Date
    var body: some View {
        let best = s.longest(at: now)
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Settings").font(.largeTitle.bold())
                VStack(alignment: .leading, spacing: 12) {
                    Label("What you're tracking", systemImage: "pencil").font(.headline)
                    TextField("My streak", text: $s.name)
                        .padding(12)
                        .background(.white.opacity(0.1), in: .rect(cornerRadius: 14))
                }
                .glassCard()
                VStack(alignment: .leading, spacing: 14) {
                    Label("Flame color", systemImage: "paintpalette.fill").font(.headline)
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 16) {
                        ForEach(Palette.all, id: \.0) { item in
                            let open = best >= item.1
                            Button { s.hue = item.0 } label: {
                                VStack(spacing: 6) {
                                    FlameView(palette: open ? item.2 : .ash, height: 62)
                                    if open {
                                        Text(item.0).font(.caption.weight(.semibold))
                                    } else {
                                        Label("Day \(item.1)", systemImage: "lock.fill").font(.caption2)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(s.hue == item.0 ? .white.opacity(0.15) : .clear, in: .rect(cornerRadius: 18))
                            }
                            .buttonStyle(.plain)
                            .disabled(!open)
                        }
                    }
                }
                .glassCard()
            }
            .padding(20)
        }
        .scrollDismissesKeyboard(.interactively)
    }
}
