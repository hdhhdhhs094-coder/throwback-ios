import AVFoundation
import SwiftUI

// Colors sampled at one point per pixel from the 2013 UIKit Controls screen.
// Keep the system status area and the device's safe-area insets on newer phones.
enum ClassicChrome {
    static func color(_ r: Int, _ g: Int, _ b: Int) -> Color {
        Color(.sRGB, red: Double(r) / 255, green: Double(g) / 255,
              blue: Double(b) / 255, opacity: 1)
    }

    static let cell = color(247, 247, 247)
    static let header = color(76, 86, 108)
    static let value = color(56, 84, 135)
    static let rule = color(171, 175, 183)
    /// Bar, bar-button and highlighted-button gradients follow the chosen theme.
    static var navigation: LinearGradient { RetroTheme.current.bar }
    static var button: LinearGradient { RetroTheme.current.button }
    static var selected: LinearGradient { RetroTheme.current.selected }

    static func gameControl() -> UIButton.Configuration {
        let size = CGSize(width: 20, height: 32)
        let plate = UIGraphicsImageRenderer(size: size).image { image in
            let bounds = CGRect(origin: .zero, size: size).insetBy(dx: 0.5, dy: 0.5)
            let path = UIBezierPath(roundedRect: bounds, cornerRadius: 4.5)
            path.addClip()
            let gradient = CAGradientLayer()
            gradient.frame = CGRect(origin: .zero, size: size)
            gradient.colors = [color(163, 181, 204), color(112, 139, 174),
                               color(92, 120, 159), color(65, 93, 133)].map { UIColor($0).cgColor }
            gradient.locations = [0, 0.48, 0.50, 1]
            gradient.render(in: image.cgContext)
            UIColor.black.withAlphaComponent(0.4).setStroke()
            path.stroke()
        }
        var configuration = UIButton.Configuration.plain()
        configuration.background.image = plate.resizableImage(withCapInsets:
            UIEdgeInsets(top: 0, left: 6, bottom: 0, right: 6), resizingMode: .stretch)
        configuration.background.backgroundInsets = NSDirectionalEdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0)
        configuration.baseForegroundColor = .white
        return configuration
    }

    static let rowFont = Font.custom("HelveticaNeue-Bold", size: 17, relativeTo: .body)
}

struct ClassicStripes: View {
    var body: some View {
        Canvas { ctx, size in
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(ClassicChrome.color(214, 219, 228)))
            // The original margin repeats every eight points. At the same
            // phase it darkens by ten levels between rows 85 and 425.
            for x in stride(from: CGFloat.zero, to: size.width, by: 8) {
                for (offset, width, shade) in [(0, 1, 4), (6, 1, 2), (7, 1, 4)] {
                    ctx.fill(Path(CGRect(x: x + CGFloat(offset), y: 0, width: CGFloat(width), height: size.height)),
                             with: .color(ClassicChrome.color(214 - shade, 219 - shade, 228 - shade)))
                }
            }
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .linearGradient(
                Gradient(colors: [.clear, .black.opacity(min(0.08, Double(size.height) / 7400))]),
                startPoint: CGPoint(x: 0, y: 70), endPoint: CGPoint(x: 0, y: size.height + 70)))
        }
        .accessibilityHidden(true)
    }
}

struct ClassicBarButton: ButtonStyle {
    var prominent = false
    var back = false
    var alert = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.custom("HelveticaNeue-Bold", size: alert ? 18 : 12))
            .foregroundStyle(.white)
            .shadow(color: .black.opacity(0.55), radius: 0, y: -1)
            .padding(.leading, back ? 15 : 9)
            .padding(.trailing, 9)
            .frame(minWidth: 30, minHeight: alert ? 42 : 29)
            .background(prominent || configuration.isPressed ? ClassicChrome.selected : ClassicChrome.button)
            .clipShape(ClassicButtonShape(back: back))
            .overlay(ClassicButtonShape(back: back).stroke(.black.opacity(0.4), lineWidth: 1))
            .shadow(color: .white.opacity(0.5), radius: 0, y: 1)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
    }
}

// Three20's toolbarBackButton uses a 4.5pt corner and a left-arrow silhouette.
private struct ClassicButtonShape: Shape {
    let back: Bool

    func path(in r: CGRect) -> Path {
        let radius: CGFloat = 4.5
        guard back else { return Path(roundedRect: r, cornerRadius: radius) }
        let neck = r.minX + 10
        var p = Path()
        p.move(to: CGPoint(x: r.minX, y: r.midY))
        p.addLine(to: CGPoint(x: neck - 2, y: r.minY + 2))
        p.addQuadCurve(to: CGPoint(x: neck + 2, y: r.minY), control: CGPoint(x: neck, y: r.minY))
        p.addArc(tangent1End: CGPoint(x: r.maxX, y: r.minY),
                 tangent2End: CGPoint(x: r.maxX, y: r.midY), radius: radius)
        p.addArc(tangent1End: CGPoint(x: r.maxX, y: r.maxY),
                 tangent2End: CGPoint(x: neck, y: r.maxY), radius: radius)
        p.addLine(to: CGPoint(x: neck + 2, y: r.maxY))
        p.addQuadCurve(to: CGPoint(x: neck - 2, y: r.maxY - 2), control: CGPoint(x: neck, y: r.maxY))
        p.closeSubpath()
        return p
    }
}

struct ClassicPage<Leading: View, Trailing: View, Content: View>: View {
    @AppStorage(RetroTheme.storageKey) private var themeRaw = 0
    let title: String
    @ViewBuilder var leading: () -> Leading
    @ViewBuilder var trailing: () -> Trailing
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Text(title)
                    .font(.custom("HelveticaNeue-Bold", size: 20))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.55), radius: 0, y: -1)
                    .accessibilityAddTraits(.isHeader)
                HStack(spacing: 4) {
                    leading()
                    Spacer()
                    trailing()
                }
                .buttonStyle(ClassicBarButton())
                .padding(.horizontal, 5)
            }
            .frame(height: 44)
            .background(ClassicChrome.navigation)
            .background(RetroTheme.current.barBottom.ignoresSafeArea(edges: .top))
            content()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(ClassicStripes().ignoresSafeArea())
        .environment(\.colorScheme, .light)
        .tint(ClassicChrome.value)
        .navigationBarHidden(true)
    }
}

struct ClassicGroup<Content: View>: View {
    var title: String = ""
    var footer: String = ""
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            if !title.isEmpty {
                Text(title)
                    .font(ClassicChrome.rowFont)
                    .foregroundStyle(ClassicChrome.header)
                    .shadow(color: .white, radius: 0, y: 1)
                    .padding(.horizontal, 10)
                    .accessibilityAddTraits(.isHeader)
            }
            VStack(alignment: .leading, spacing: 0, content: content)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(ClassicChrome.cell)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(ClassicChrome.rule, lineWidth: 1))
            if !footer.isEmpty {
                Text(footer)
                    .font(.custom("HelveticaNeue", size: 14, relativeTo: .footnote))
                    .foregroundStyle(ClassicChrome.header)
                    .shadow(color: .white, radius: 0, y: 1)
                    .padding(.horizontal, 10)
            }
        }
    }
}

extension View {
    func classicRow() -> some View {
        font(ClassicChrome.rowFont)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
    }
}

struct ClassicToggle: ToggleStyle {
    @Environment(\.isEnabled) private var enabled

    func makeBody(configuration: Configuration) -> some View {
        HStack {
            Button { RetroSound.play(.toggle); configuration.isOn.toggle() } label: {
                configuration.label.frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            SwitchThumb(isOn: Binding(get: { configuration.isOn }, set: { configuration.isOn = $0 }))
                .opacity(enabled ? 1 : 0.5)
        }
        .classicRow()
        .accessibilityRepresentation {
            Toggle(isOn: Binding(get: { configuration.isOn }, set: { configuration.isOn = $0 })) {
                configuration.label
            }.toggleStyle(.switch)
        }
    }

    // The track and its lettering travel under a stationary capsule mask.
    // The colors at 2, 4 and 12 points come from the 2013 UIKit capture.
    private struct SwitchThumb: View {
        @Binding var isOn: Bool
        @State private var delta: CGFloat?
        @Environment(\.accessibilityReduceMotion) private var reduceMotion
        private let travel: CGFloat = 52

        var body: some View {
            let offset = min(travel, max(0, (isOn ? travel : 0) + (delta ?? 0)))
            ZStack(alignment: .leading) {
                Capsule().fill(LinearGradient(colors: [Color(white: 0.63), Color(white: 0.96),
                                                       Color(white: 0.96)], startPoint: .top, endPoint: .center))
                Text("OFF").frame(width: 52).foregroundStyle(Color(white: 0.52))
                    .shadow(color: .white, radius: 0, y: 1).offset(x: 27 + offset)
                Capsule().fill(LinearGradient(stops: [
                    .init(color: ClassicChrome.color(36, 98, 151), location: 0),
                    .init(color: ClassicChrome.color(1, 114, 209), location: 0.08),
                    .init(color: ClassicChrome.color(0, 127, 234), location: 0.16),
                    .init(color: ClassicChrome.color(0, 127, 234), location: 0.47),
                    .init(color: ClassicChrome.color(38, 146, 237), location: 0.55),
                    .init(color: ClassicChrome.color(109, 181, 244), location: 1)
                ], startPoint: .top, endPoint: .bottom)).offset(x: offset - travel)
                Text("ON").frame(width: 52).foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.5), radius: 0, y: -1)
                    .offset(x: offset - travel)
                Circle()
                    .fill(LinearGradient(colors: [Color(white: 0.82), Color(white: 0.996)],
                                         startPoint: .top, endPoint: .bottom))
                    .overlay(Circle().strokeBorder(Color(white: 0.62), lineWidth: 1.5))
                    .overlay(Circle().inset(by: 1.5).stroke(.white.opacity(0.82), lineWidth: 1))
                    .frame(width: 27, height: 27)
                    .shadow(color: .black.opacity(0.45), radius: 1)
                    .offset(x: offset)
            }
            .environment(\.font, .custom("HelveticaNeue-Bold", size: 16))
            .frame(width: 79, height: 27)
            .clipShape(Capsule())
            .overlay(Capsule().strokeBorder(.black.opacity(0.22), lineWidth: 0.5))
            .frame(height: 36)
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0)
                .onChanged { delta = $0.translation.width }
                .onEnded { value in
                    let dx = value.translation.width
                    let target = abs(dx) < 4 ? !isOn : (isOn ? travel : 0) + dx >= travel / 2
                    if target != isOn { RetroSound.play(.toggle) }
                    withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.22)) {
                        delta = nil
                        isOn = target
                    }
                })
        }
    }
}

struct ClassicBack: View {
    @Environment(\.dismiss) private var dismiss
    let title: String

    var body: some View {
        Button(title) { dismiss() }.buttonStyle(ClassicBarButton(back: true))
    }
}

struct ClassicChoices: View {
    let title: String
    @Binding var selection: Int
    let choices: [(String, Int)]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ClassicPage(title: title, leading: { ClassicBack(title: "Settings") }, trailing: { EmptyView() }) {
            ScrollView {
                ClassicGroup {
                    ForEach(choices.indices, id: \.self) { index in
                        let choice = choices[index]
                        if index > 0 { Divider() }
                        Button {
                            selection = choice.1
                            dismiss()
                        } label: {
                            HStack {
                                Text(choice.0)
                                Spacer()
                                if selection == choice.1 { Image(systemName: "checkmark").foregroundStyle(ClassicChrome.value) }
                            }.classicRow()
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(selection == choice.1 ? [.isSelected] : [])
                    }
                }
                .padding(10)
            }
        }
    }
}

struct ClassicChoiceRow: View {
    let title: String
    @Binding var selection: Int
    let choices: [(String, Int)]

    var body: some View {
        NavigationLink {
            ClassicChoices(title: title, selection: $selection, choices: choices)
        } label: {
            HStack {
                Text(title)
                Spacer(minLength: 5)
                Text(choices.first { $0.1 == selection }?.0 ?? "")
                    .font(.custom("HelveticaNeue", size: 17, relativeTo: .body))
                    .foregroundStyle(ClassicChrome.value)
                Image(systemName: "chevron.right").font(.caption.bold()).foregroundStyle(.gray)
            }.classicRow()
        }.buttonStyle(.plain)
    }
}

struct ClassicWallpaper: View {
    @AppStorage(RetroWallpaper.storageKey) private var wallpaperRaw = 0

    var body: some View {
        RetroWallpaper(rawValue: wallpaperRaw).map { RetroWallpaperView(wallpaper: $0) }
            ?? RetroWallpaperView(wallpaper: .blueMarble)
    }
}

struct ClassicLockScreen: View {
    let unlock: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drag: CGFloat = 0

    private let glass = LinearGradient(stops: [
        .init(color: .white.opacity(0.34), location: 0),
        .init(color: .black.opacity(0.42), location: 0.50),
        .init(color: .black.opacity(0.64), location: 0.51),
        .init(color: .black.opacity(0.52), location: 1)
    ], startPoint: .top, endPoint: .bottom)

    var body: some View {
        GeometryReader { _ in
            ZStack {
                Color.black.ignoresSafeArea()
                ClassicWallpaper().ignoresSafeArea()
                VStack(spacing: 0) {
                    TimelineView(.periodic(from: .now, by: 1)) { clock in
                        VStack(spacing: 0) {
                            Text(clock.date, format: .dateTime.hour().minute())
                                .font(.custom("HelveticaNeue-Light", size: 66))
                            Text(clock.date, format: .dateTime.weekday(.wide).month(.wide).day())
                                .font(.custom("HelveticaNeue", size: 17))
                        }
                        .shadow(color: .black.opacity(0.75), radius: 1, y: -1)
                    }
                    .frame(maxWidth: .infinity).frame(height: 98)
                    .background(glass).overlay(alignment: .bottom) { Color.white.opacity(0.35).frame(height: 1) }
                    Spacer()
                    GeometryReader { shelf in
                        let thumb: CGFloat = 66
                        let travel = max(1, shelf.size.width - thumb - 4)
                        let x = min(travel, max(0, drag))
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(LinearGradient(colors: [.black, Color(white: 0.18)],
                                                     startPoint: .top, endPoint: .bottom))
                                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(.white.opacity(0.55)))
                            TimelineView(.animation(minimumInterval: 1.0 / 24, paused: reduceMotion)) { tick in
                                let time = tick.date.timeIntervalSinceReferenceDate
                                let sweep = reduceMotion ? 0.5 : (time.truncatingRemainder(dividingBy: 2.4) / 2.4) * 1.8 - 0.4
                                Text("slide to unlock")
                                    .font(.custom("HelveticaNeue", size: 23))
                                    .foregroundStyle(LinearGradient(colors: [Color(white: 0.57), .white, Color(white: 0.57)],
                                        startPoint: UnitPoint(x: CGFloat(sweep - 0.22), y: 0.5), endPoint: UnitPoint(x: CGFloat(sweep + 0.22), y: 0.5)))
                            }
                                .frame(maxWidth: .infinity).padding(.leading, thumb)
                                .opacity(max(0.0, 1.0 - Double(x / travel) / 0.55))
                            RoundedRectangle(cornerRadius: 10)
                                .fill(LinearGradient(stops: [
                                    .init(color: .white, location: 0), .init(color: Color(white: 0.85), location: 0.49),
                                    .init(color: Color(white: 0.72), location: 0.50), .init(color: Color(white: 0.91), location: 1)
                                ], startPoint: .top, endPoint: .bottom))
                                .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(.white.opacity(0.85)))
                                .overlay(Image(systemName: "arrow.right").font(.system(size: 28, weight: .heavy))
                                    .foregroundStyle(Color(white: 0.43)).shadow(color: .white, radius: 0, y: 1))
                                .frame(width: thumb, height: 46)
                                .offset(x: 2 + x)
                                .gesture(DragGesture(minimumDistance: 0, coordinateSpace: .named("lock-track"))
                                    .onChanged { drag = $0.translation.width }
                                    .onEnded { value in
                                        if value.translation.width >= travel * 0.96 {
                                            RetroSound.play(.unlock)
                                            unlock()
                                        } else {
                                            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { drag = 0 }
                                        }
                                    })
                        }
                        .coordinateSpace(name: "lock-track")
                        .accessibilityRepresentation {
                            Button("Slide to unlock") { RetroSound.play(.unlock); unlock() }
                        }
                    }
                    .frame(height: 50).padding(.horizontal, 18).padding(.vertical, 22)
                    .background(glass.ignoresSafeArea(edges: .bottom))
                    .overlay(alignment: .top) { Color.white.opacity(0.4).frame(height: 1) }
                }
            }
        }.foregroundStyle(.white).preferredColorScheme(.dark)
    }
}

struct ClassicRemoveBadge: View {
    var body: some View {
        Circle()
            .fill(LinearGradient(colors: [Color(white: 0.33), .black, Color(white: 0.15)],
                                 startPoint: .top, endPoint: .bottom))
            .overlay(Circle().strokeBorder(.white, lineWidth: 2))
            .overlay(Image(systemName: "xmark").font(.system(size: 12, weight: .bold)).foregroundStyle(.white))
            .frame(width: 23, height: 23)
            .shadow(color: .black.opacity(0.65), radius: 1, y: 1)
    }
}

struct ClassicDeleteAlert: View {
    let name: String
    let cancel: () -> Void
    let delete: () -> Void
    @AccessibilityFocusState private var focused: Bool

    var body: some View {
        ZStack {
            Color.black.opacity(0.4).ignoresSafeArea().onTapGesture(perform: cancel)
                .onAppear { RetroSound.play(.alert) }
            VStack(spacing: 9) {
                Text("Delete “\(name)”?").font(.custom("HelveticaNeue-Bold", size: 18))
                    .accessibilityFocused($focused)
                Text("Remove “\(name)” from your library?")
                    .font(.custom("HelveticaNeue", size: 16))
                HStack(spacing: 6) {
                    Button { RetroSound.play(.tap); cancel() } label: { Text("Cancel").fontWeight(.bold).frame(maxWidth: .infinity) }
                    Button { RetroSound.play(.delete); delete() } label: { Text("Delete").frame(maxWidth: .infinity) }
                }
                .buttonStyle(ClassicBarButton(alert: true))
            }
            .multilineTextAlignment(.center).foregroundStyle(.white)
            .shadow(color: .black.opacity(0.65), radius: 0, y: -1)
            .padding(.horizontal, 8).padding(.top, 18).padding(.bottom, 4).frame(width: 284)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(LinearGradient(stops: [
                        .init(color: ClassicChrome.color(99, 116, 154).opacity(0.96), location: 0),
                        .init(color: ClassicChrome.color(61, 80, 123).opacity(0.95), location: 0.34),
                        .init(color: ClassicChrome.color(39, 57, 96).opacity(0.96), location: 0.35),
                        .init(color: ClassicChrome.color(27, 43, 78).opacity(0.96), location: 1)
                    ], startPoint: .top, endPoint: .bottom))
            )
            .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(.white.opacity(0.8), lineWidth: 2))
            .shadow(color: .black.opacity(0.55), radius: 5, y: 3)
            .accessibilityAddTraits(.isModal)
        }
        .onAppear { focused = true }
        .accessibilityAction(.escape, cancel)
    }
}


// MARK: - Throwback retro themes, wallpapers, icons and sounds
//
// Everything here is drawn or synthesized in code. It is inspired by the
// iPod touch / iOS 6 era (glossy bars, pinstripes, shiny icons, a glass dock),
// but uses no Apple artwork or sound files.

/// The colour of the bars and buttons.
enum RetroTheme: Int, CaseIterable, Identifiable {
    case classicBlue, graphite, cherry, mint, grape, sunset

    static let storageKey = "retroTheme"

    var id: Int { rawValue }

    static var current: RetroTheme {
        RetroTheme(rawValue: UserDefaults.standard.integer(forKey: storageKey)) ?? .classicBlue
    }

    var name: String {
        switch self {
        case .classicBlue: return "Classic Blue"
        case .graphite: return "Graphite"
        case .cherry: return "Cherry"
        case .mint: return "Mint"
        case .grape: return "Grape"
        case .sunset: return "Sunset"
        }
    }

    /// The bar's base colour, before the gloss is applied.
    private var base: (Double, Double, Double) {
        switch self {
        case .classicBlue: return (110, 133, 166)
        case .graphite: return (78, 80, 86)
        case .cherry: return (170, 48, 52)
        case .mint: return (52, 150, 112)
        case .grape: return (112, 76, 160)
        case .sunset: return (226, 116, 44)
        }
    }

    private func shade(_ factor: Double) -> Color {
        let (r, g, b) = base
        func f(_ c: Double) -> Double {
            factor >= 1 ? c + (255 - c) * (factor - 1) : c * factor
        }
        return Color(.sRGB, red: f(r) / 255, green: f(g) / 255, blue: f(b) / 255, opacity: 1)
    }

    /// Light at the top, a soft highlight, darker towards the bottom.
    var bar: LinearGradient {
        LinearGradient(stops: [
            .init(color: shade(1.62), location: 0),
            .init(color: shade(1.42), location: 0.025),
            .init(color: shade(1.25), location: 0.23),
            .init(color: shade(1.0), location: 0.50),
            .init(color: shade(0.84), location: 0.74),
            .init(color: shade(0.70), location: 0.97),
            .init(color: shade(0.60), location: 1)
        ], startPoint: .top, endPoint: .bottom)
    }

    var barBottom: Color { shade(0.60) }

    /// Buttons have the hard glossy split in the middle.
    var button: LinearGradient {
        LinearGradient(stops: [
            .init(color: shade(1.30), location: 0),
            .init(color: shade(1.02), location: 0.48),
            .init(color: shade(0.86), location: 0.50),
            .init(color: shade(0.62), location: 1)
        ], startPoint: .top, endPoint: .bottom)
    }

    var selected: LinearGradient {
        LinearGradient(stops: [
            .init(color: shade(1.45), location: 0),
            .init(color: shade(1.12), location: 0.48),
            .init(color: shade(0.95), location: 0.50),
            .init(color: shade(0.78), location: 1)
        ], startPoint: .top, endPoint: .bottom)
    }

    var accent: Color { shade(0.95) }
}

/// The picture behind the home and lock screens.
enum RetroWallpaper: Int, CaseIterable, Identifiable {
    case blueMarble, aurora, starfield, sunset, linen, pinstripe, themeGlow

    static let storageKey = "retroWallpaper"

    var id: Int { rawValue }

    var name: String {
        switch self {
        case .blueMarble: return "Blue Marble"
        case .aurora: return "Aurora"
        case .starfield: return "Starfield"
        case .sunset: return "Sunset"
        case .linen: return "Linen"
        case .pinstripe: return "Pinstripe"
        case .themeGlow: return "Theme Glow"
        }
    }
}

struct RetroWallpaperView: View {
    let wallpaper: RetroWallpaper

    var body: some View {
        GeometryReader { bounds in
            content
                .frame(width: bounds.size.width, height: bounds.size.height)
                .clipped()
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private var content: some View {
        switch wallpaper {
        case .blueMarble:
            ZStack {
                Color.black
                Image("touchHLE_wallpaper").resizable().scaledToFill()
            }
        case .aurora:
            ZStack {
                Color(red: 0.03, green: 0.05, blue: 0.14)
                RadialGradient(colors: [Color(red: 0.2, green: 0.9, blue: 0.6).opacity(0.75), .clear],
                               center: UnitPoint(x: 0.25, y: 0.3), startRadius: 0, endRadius: 360)
                RadialGradient(colors: [Color(red: 0.45, green: 0.3, blue: 1).opacity(0.7), .clear],
                               center: UnitPoint(x: 0.8, y: 0.45), startRadius: 0, endRadius: 380)
                RadialGradient(colors: [Color(red: 0.1, green: 0.5, blue: 1).opacity(0.6), .clear],
                               center: UnitPoint(x: 0.5, y: 0.9), startRadius: 0, endRadius: 420)
            }
        case .starfield:
            Canvas { ctx, size in
                ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .linearGradient(
                    Gradient(colors: [Color(red: 0.01, green: 0.01, blue: 0.06), Color(red: 0.06, green: 0.04, blue: 0.16)]),
                    startPoint: .zero, endPoint: CGPoint(x: 0, y: size.height)))
                var seed: UInt64 = 0x5EED
                func next() -> Double {
                    seed = seed &* 6364136223846793005 &+ 1442695040888963407
                    return Double(seed >> 33) / Double(1 << 31)
                }
                for _ in 0..<260 {
                    let x = next() * size.width, y = next() * size.height
                    let r = 0.4 + next() * 1.4
                    ctx.fill(Path(ellipseIn: CGRect(x: x, y: y, width: r, height: r)),
                             with: .color(.white.opacity(0.35 + next() * 0.65)))
                }
            }
        case .sunset:
            LinearGradient(colors: [Color(red: 0.16, green: 0.1, blue: 0.35), Color(red: 0.85, green: 0.3, blue: 0.4),
                                    Color(red: 1, green: 0.62, blue: 0.3), Color(red: 1, green: 0.85, blue: 0.55)],
                           startPoint: .top, endPoint: .bottom)
        case .linen:
            Canvas { ctx, size in
                ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(white: 0.2)))
                var seed: UInt64 = 0x11AE
                func next() -> Double {
                    seed = seed &* 6364136223846793005 &+ 1442695040888963407
                    return Double(seed >> 33) / Double(1 << 31)
                }
                for y in stride(from: 0.0, to: size.height, by: 2) {
                    ctx.fill(Path(CGRect(x: 0, y: y, width: size.width, height: 1)),
                             with: .color(.white.opacity(0.015 + next() * 0.03)))
                }
                for x in stride(from: 0.0, to: size.width, by: 2) {
                    ctx.fill(Path(CGRect(x: x, y: 0, width: 1, height: size.height)),
                             with: .color(.black.opacity(0.02 + next() * 0.04)))
                }
            }
        case .pinstripe:
            ClassicStripes()
        case .themeGlow:
            ZStack {
                RetroTheme.current.barBottom
                RadialGradient(colors: [RetroTheme.current.accent.opacity(0.9), .black.opacity(0.85)],
                               center: .top, startRadius: 10, endRadius: 700)
            }
        }
    }
}

/// The shine on an icon: a bright arc over its top half.
struct RetroGloss: View {
    var cornerRadius: CGFloat

    var body: some View {
        GeometryReader { g in
            Ellipse()
                .fill(LinearGradient(colors: [.white.opacity(0.62), .white.opacity(0.12)],
                                     startPoint: .top, endPoint: .bottom))
                .frame(width: g.size.width * 1.7, height: g.size.height * 0.95)
                .offset(x: -g.size.width * 0.35, y: -g.size.height * 0.47)
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .allowsHitTesting(false)
    }
}

/// An app-style icon drawn from a symbol, for the dock.
struct RetroSymbolIcon: View {
    let systemImage: String
    var tint: Color? = nil
    var size: CGFloat = 57
    @AppStorage("retroIconGloss") private var gloss = true
    @AppStorage(RetroTheme.storageKey) private var themeRaw = 0

    var body: some View {
        let radius = size * 0.2
        ZStack {
            if let tint {
                LinearGradient(colors: [tint.opacity(0.75), tint], startPoint: .top, endPoint: .bottom)
            } else {
                RetroTheme.current.button
            }
            Image(systemName: systemImage)
                .font(.system(size: size * 0.46, weight: .bold))
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.45), radius: 0, y: -1)
            if gloss { RetroGloss(cornerRadius: radius) }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
        .shadow(color: .black.opacity(0.5), radius: 2, y: 2)
    }
}

/// The glass shelf at the bottom of the home screen.
struct RetroDock<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        HStack(alignment: .top, spacing: 0, content: content)
            .padding(.top, 10)
            .padding(.bottom, 6)
            .frame(maxWidth: .infinity)
            .background(
                ZStack(alignment: .top) {
                    LinearGradient(colors: [.white.opacity(0.32), .white.opacity(0.12), .black.opacity(0.25)],
                                   startPoint: .top, endPoint: .bottom)
                    Color.white.opacity(0.55).frame(height: 1)
                }
                .ignoresSafeArea(edges: .bottom)
            )
    }
}

/// Sound effects, synthesized once and kept in memory.
enum RetroSound: CaseIterable {
    case tap, toggle, unlock, launch, delete, alert

    static let storageKey = "retroSounds"

    private static var players: [RetroSound: AVAudioPlayer] = [:]

    static func play(_ sound: RetroSound) {
        let enabled = UserDefaults.standard.object(forKey: storageKey) as? Bool ?? true
        guard enabled else { return }
        if players[sound] == nil, let player = try? AVAudioPlayer(data: sound.wav) {
            player.volume = 0.6
            player.prepareToPlay()
            players[sound] = player
        }
        guard let player = players[sound] else { return }
        player.currentTime = 0
        player.play()
    }

    private static let rate = 44_100.0

    /// Samples in -1...1.
    private var samples: [Double] {
        let r = RetroSound.rate
        var noiseSeed: UInt32 = 0x1234_5678
        func noise() -> Double {
            noiseSeed ^= noiseSeed << 13
            noiseSeed ^= noiseSeed >> 17
            noiseSeed ^= noiseSeed << 5
            return Double(noiseSeed) / Double(UInt32.max) * 2 - 1
        }
        func tick(_ t: Double, freq: Double, decay: Double) -> Double {
            let tone: Double = sin(2 * Double.pi * freq * t) * 0.7
            let hiss: Double = noise() * 0.3
            return (tone + hiss) * exp(-t * decay)
        }
        switch self {
        case .tap:
            return (0..<Int(r * 0.03)).map { (i: Int) -> Double in tick(Double(i) / r, freq: 2600, decay: 260) * 0.8 }
        case .toggle:
            return (0..<Int(r * 0.04)).map { (i: Int) -> Double in tick(Double(i) / r, freq: 1800, decay: 180) * 0.9 }
        case .unlock:
            // Two latch clicks, the second higher.
            let n = Int(r * 0.16)
            return (0..<n).map { (i: Int) -> Double in
                let t: Double = Double(i) / r
                let a: Double = tick(t, freq: 1500, decay: 140)
                let b: Double = t > 0.07 ? tick(t - 0.07, freq: 2300, decay: 150) : 0
                return (a + b) * 0.8
            }
        case .launch:
            // A soft rising whoosh.
            var low = 0.0
            let n = Int(r * 0.22)
            return (0..<n).map { (i: Int) -> Double in
                let t: Double = Double(i) / r
                let k: Double = 0.02 + 0.25 * (t / 0.22)
                low += (noise() - low) * k
                let env: Double = sin(Double.pi * t / 0.22)
                return low * env * 1.4
            }
        case .delete:
            // A pop that falls in pitch.
            var phase = 0.0
            let n = Int(r * 0.12)
            return (0..<n).map { (i: Int) -> Double in
                let t: Double = Double(i) / r
                let fall: Double = exp(-t * 14)
                let freq: Double = 700 * fall + 160
                phase += 2 * Double.pi * freq / r
                let env: Double = exp(-t * 28)
                return sin(phase) * env * 0.9
            }
        case .alert:
            // Two gentle bell notes.
            let n = Int(r * 0.5)
            func bell(_ t: Double, freq: Double) -> Double {
                guard t > 0 else { return 0 }
                let tone: Double = sin(2 * Double.pi * freq * t)
                let env: Double = exp(-t * 7)
                return tone * env
            }
            return (0..<n).map { (i: Int) -> Double in
                let t: Double = Double(i) / r
                let a: Double = bell(t, freq: 1320)
                let b: Double = bell(t - 0.12, freq: 990)
                return (a + b) * 0.35
            }
        }
    }

    /// 16-bit mono PCM in a WAV container.
    private var wav: Data {
        let pcm = samples.map { Int16(max(-1, min(1, $0)) * 32_000) }
        var data = Data()
        func append<T: FixedWidthInteger>(_ value: T) {
            withUnsafeBytes(of: value.littleEndian) { data.append(contentsOf: $0) }
        }
        let byteCount = UInt32(pcm.count * 2)
        data.append(contentsOf: Array("RIFF".utf8)); append(UInt32(36) + byteCount)
        data.append(contentsOf: Array("WAVE".utf8))
        data.append(contentsOf: Array("fmt ".utf8)); append(UInt32(16))
        append(UInt16(1)); append(UInt16(1)); append(UInt32(44_100)); append(UInt32(88_200))
        append(UInt16(2)); append(UInt16(16))
        data.append(contentsOf: Array("data".utf8)); append(byteCount)
        for sample in pcm { append(sample) }
        return data
    }
}
