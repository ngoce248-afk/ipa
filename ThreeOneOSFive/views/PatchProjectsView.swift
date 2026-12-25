import SwiftUI
import UIKit
import UniformTypeIdentifiers

private enum PatchPackagePickerPolicy {
    static let packageType = UTType(filenameExtension: "3105") ?? .data
    static let allowedContentTypes: [UTType] = [packageType, .data]
    static let copiesSelectedDocument = true
}

private enum WallpaperPackagePickerPolicy {
    static let packageType = UTType(filenameExtension: "tendies") ?? .data
    static let allowedContentTypes: [UTType] = [packageType, .data]
}

// MARK: - Neon Cyan/Blue Patch Theme

private enum PatchNeonPalette {
    static let bgTop = Color(red: 0.01, green: 0.07, blue: 0.14)
    static let bgMid = Color(red: 0.02, green: 0.16, blue: 0.28)
    static let bgBottom = Color(red: 0.01, green: 0.05, blue: 0.11)

    static let glowPrimary = Color(red: 0.00, green: 0.88, blue: 1.00)
    static let glowMagenta = Color(red: 0.00, green: 0.96, blue: 0.78)
    static let glowLavender = Color(red: 0.35, green: 0.94, blue: 1.00)

    static let cardFill = Color(red: 0.04, green: 0.14, blue: 0.24).opacity(0.78)
    static let cardFillActive = Color(red: 0.05, green: 0.24, blue: 0.36).opacity(0.88)
    static let cardStroke = Color(red: 0.00, green: 0.90, blue: 1.00).opacity(0.30)
    static let cardStrokeActive = Color(red: 0.00, green: 0.96, blue: 0.84).opacity(0.70)

    static let iconTileFill = Color(red: 0.04, green: 0.24, blue: 0.38).opacity(0.66)
    static let iconTileStroke = Color(red: 0.00, green: 0.92, blue: 1.00).opacity(0.38)

    static let textPrimary = Color.white
    static let textSecondary = Color(red: 0.68, green: 0.92, blue: 0.98)
    static let textMuted = Color(red: 0.48, green: 0.74, blue: 0.84)

    static let safeBg = Color(red: 0.04, green: 0.24, blue: 0.27)
    static let safeFg = Color(red: 0.00, green: 0.96, blue: 0.78)

    static let warnBg = Color(red: 0.28, green: 0.20, blue: 0.08)
    static let warnFg = Color(red: 0.98, green: 0.78, blue: 0.32)

    static let pillActiveStart = Color(red: 0.00, green: 0.78, blue: 0.98)
    static let pillActiveEnd = Color(red: 0.00, green: 0.96, blue: 0.78)

    static let goldDot = Color(red: 0.96, green: 0.82, blue: 0.38)
}

private enum PatchHubCategory: String, CaseIterable, Identifiable {
    case all
    case patches
    case wallpapers
    case tools

    var id: String { rawValue }

    var label: String {
        switch self {
        case .all: return "MOD"
        case .patches: return "PATCH"
        case .wallpapers: return "WALLS"
        case .tools: return "TOOLS"
        }
    }

    var systemImage: String {
        switch self {
        case .all: return "shippingbox.fill"
        case .patches: return "scope"
        case .wallpapers: return "viewfinder"
        case .tools: return "square.grid.2x2.fill"
        }
    }
}

private struct PatchNeonBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    PatchNeonPalette.bgTop,
                    PatchNeonPalette.bgMid,
                    PatchNeonPalette.bgBottom
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            RadialGradient(
                colors: [
                    PatchNeonPalette.glowPrimary.opacity(0.42),
                    Color.clear
                ],
                center: .topTrailing,
                startRadius: 20,
                endRadius: 340
            )

            RadialGradient(
                colors: [
                    Color(red: 0.00, green: 0.72, blue: 0.96).opacity(0.32),
                    Color.clear
                ],
                center: .leading,
                startRadius: 10,
                endRadius: 300
            )

            RadialGradient(
                colors: [
                    PatchNeonPalette.glowMagenta.opacity(0.20),
                    Color.clear
                ],
                center: .bottom,
                startRadius: 30,
                endRadius: 360
            )

            PatchNeonGridPattern()
                .opacity(0.14)
        }
        .ignoresSafeArea()
    }
}

private struct PatchNeonGridPattern: View {
    var body: some View {
        Canvas { context, size in
            let step: CGFloat = 56
            let arm: CGFloat = 3.5
            let color = PatchNeonPalette.glowLavender
            var path = Path()
            var y: CGFloat = 24
            while y < size.height {
                var x: CGFloat = 24
                while x < size.width {
                    path.move(to: CGPoint(x: x - arm, y: y))
                    path.addLine(to: CGPoint(x: x + arm, y: y))
                    path.move(to: CGPoint(x: x, y: y - arm))
                    path.addLine(to: CGPoint(x: x, y: y + arm))
                    x += step
                }
                y += step
            }
            context.stroke(path, with: .color(color), lineWidth: 0.8)
        }
        .allowsHitTesting(false)
    }
}

private struct PatchNeonCircleButton: View {
    let systemImage: String
    var accessibilityLabel: String = ""
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(Color(red: 0.04, green: 0.22, blue: 0.36).opacity(0.72))
                Circle()
                    .strokeBorder(PatchNeonPalette.glowLavender.opacity(0.34), lineWidth: 1)
                Image(systemName: systemImage)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(width: 42, height: 42)
            .shadow(color: PatchNeonPalette.glowPrimary.opacity(0.30), radius: 8, y: 3)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
    }
}

private struct PatchNeonCornerBrackets: View {
    var cornerLength: CGFloat = 11
    var inset: CGFloat = 7
    var color: Color = PatchNeonPalette.glowLavender.opacity(0.55)

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let l = cornerLength
            let i = inset
            Path { path in
                // Top-left
                path.move(to: CGPoint(x: i, y: i + l))
                path.addLine(to: CGPoint(x: i, y: i))
                path.addLine(to: CGPoint(x: i + l, y: i))
                // Top-right
                path.move(to: CGPoint(x: w - i - l, y: i))
                path.addLine(to: CGPoint(x: w - i, y: i))
                path.addLine(to: CGPoint(x: w - i, y: i + l))
                // Bottom-left
                path.move(to: CGPoint(x: i, y: h - i - l))
                path.addLine(to: CGPoint(x: i, y: h - i))
                path.addLine(to: CGPoint(x: i + l, y: h - i))
                // Bottom-right
                path.move(to: CGPoint(x: w - i - l, y: h - i))
                path.addLine(to: CGPoint(x: w - i, y: h - i))
                path.addLine(to: CGPoint(x: w - i, y: h - i - l))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 1.2, lineCap: .square))
        }
        .allowsHitTesting(false)
    }
}

private struct PatchCrystalCluster: View {
    var body: some View {
        Canvas { context, size in
            let w = size.width
            let h = size.height

            func drawShard(
                points: [CGPoint],
                colors: [Color],
                start: CGPoint,
                end: CGPoint
            ) {
                var path = Path()
                guard let first = points.first else { return }
                path.move(to: first)
                for pt in points.dropFirst() { path.addLine(to: pt) }
                path.closeSubpath()
                context.fill(
                    path,
                    with: .linearGradient(
                        Gradient(colors: colors),
                        startPoint: start,
                        endPoint: end
                    )
                )
                context.stroke(
                    path,
                    with: .color(Color.white.opacity(0.28)),
                    lineWidth: 0.7
                )
            }

            // Back left shard
            drawShard(
                points: [
                    CGPoint(x: w * 0.16, y: h * 0.44),
                    CGPoint(x: w * 0.34, y: h * 0.30),
                    CGPoint(x: w * 0.48, y: h * 0.96),
                    CGPoint(x: w * 0.24, y: h * 0.96)
                ],
                colors: [
                    Color(red: 0.00, green: 0.88, blue: 1.00),
                    Color(red: 0.02, green: 0.28, blue: 0.46)
                ],
                start: CGPoint(x: w * 0.22, y: h * 0.30),
                end: CGPoint(x: w * 0.40, y: h * 0.96)
            )

            // Back right shard
            drawShard(
                points: [
                    CGPoint(x: w * 0.80, y: h * 0.24),
                    CGPoint(x: w * 0.96, y: h * 0.46),
                    CGPoint(x: w * 0.80, y: h * 0.98),
                    CGPoint(x: w * 0.62, y: h * 0.98)
                ],
                colors: [
                    Color(red: 0.35, green: 0.96, blue: 1.00),
                    Color(red: 0.02, green: 0.34, blue: 0.54)
                ],
                start: CGPoint(x: w * 0.82, y: h * 0.24),
                end: CGPoint(x: w * 0.72, y: h * 0.98)
            )

            // Center tall shard (left bright facet)
            drawShard(
                points: [
                    CGPoint(x: w * 0.52, y: h * 0.05),
                    CGPoint(x: w * 0.54, y: h * 0.98),
                    CGPoint(x: w * 0.34, y: h * 0.98),
                    CGPoint(x: w * 0.32, y: h * 0.34)
                ],
                colors: [
                    Color.white,
                    Color(red: 0.20, green: 0.94, blue: 1.00),
                    Color(red: 0.02, green: 0.40, blue: 0.62)
                ],
                start: CGPoint(x: w * 0.48, y: h * 0.06),
                end: CGPoint(x: w * 0.36, y: h * 0.98)
            )

            // Center tall shard (right dark facet)
            drawShard(
                points: [
                    CGPoint(x: w * 0.52, y: h * 0.05),
                    CGPoint(x: w * 0.72, y: h * 0.32),
                    CGPoint(x: w * 0.70, y: h * 0.98),
                    CGPoint(x: w * 0.54, y: h * 0.98)
                ],
                colors: [
                    Color(red: 0.60, green: 0.98, blue: 1.00),
                    Color(red: 0.00, green: 0.68, blue: 0.82),
                    Color(red: 0.01, green: 0.22, blue: 0.36)
                ],
                start: CGPoint(x: w * 0.55, y: h * 0.08),
                end: CGPoint(x: w * 0.68, y: h * 0.98)
            )

            // Front right glowing shard
            drawShard(
                points: [
                    CGPoint(x: w * 0.78, y: h * 0.46),
                    CGPoint(x: w * 0.94, y: h * 0.64),
                    CGPoint(x: w * 0.88, y: h * 0.98),
                    CGPoint(x: w * 0.66, y: h * 0.98)
                ],
                colors: [
                    Color(red: 0.55, green: 0.98, blue: 0.90),
                    Color(red: 0.00, green: 0.74, blue: 0.84)
                ],
                start: CGPoint(x: w * 0.78, y: h * 0.46),
                end: CGPoint(x: w * 0.80, y: h * 0.98)
            )

            // Front left sharp shard
            drawShard(
                points: [
                    CGPoint(x: w * 0.18, y: h * 0.62),
                    CGPoint(x: w * 0.38, y: h * 0.52),
                    CGPoint(x: w * 0.42, y: h * 0.98),
                    CGPoint(x: w * 0.18, y: h * 0.98)
                ],
                colors: [
                    Color.white.opacity(0.92),
                    Color(red: 0.00, green: 0.90, blue: 0.94),
                    Color(red: 0.02, green: 0.30, blue: 0.48)
                ],
                start: CGPoint(x: w * 0.22, y: h * 0.56),
                end: CGPoint(x: w * 0.36, y: h * 0.98)
            )
        }
        .shadow(color: PatchNeonPalette.glowMagenta.opacity(0.55), radius: 14, x: 0, y: 2)
        .allowsHitTesting(false)
    }
}

private struct PatchNeonHeroCard: View {
    let title: String
    let subtitle: String
    let statusBadge: String
    let activeCountText: String
    let codeBadge: String

    var body: some View {
        ZStack(alignment: .trailing) {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.03, green: 0.22, blue: 0.36).opacity(0.88),
                            Color(red: 0.02, green: 0.12, blue: 0.22).opacity(0.92)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            RadialGradient(
                colors: [
                    PatchNeonPalette.glowMagenta.opacity(0.28),
                    Color.clear
                ],
                center: .trailing,
                startRadius: 10,
                endRadius: 170
            )
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))

            PatchCrystalCluster()
                .frame(width: 112, height: 112)
                .offset(x: -6, y: 8)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))

            VStack(alignment: .leading, spacing: 8) {
                Text(title.uppercased())
                    .font(.system(size: 24, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                Text(subtitle)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(PatchNeonPalette.textSecondary)
                    .lineLimit(1)

                HStack(spacing: 7) {
                    // Status pill
                    HStack(spacing: 5) {
                        Circle()
                            .fill(.white)
                            .frame(width: 5, height: 5)
                        Text(statusBadge.uppercased())
                            .font(.system(size: 10, weight: .bold))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(
                        LinearGradient(
                            colors: [
                                PatchNeonPalette.pillActiveStart,
                                PatchNeonPalette.pillActiveEnd
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        in: Capsule()
                    )
                    .shadow(color: PatchNeonPalette.glowPrimary.opacity(0.5), radius: 6)

                    // Active counter pill
                    Text(activeCountText.uppercased())
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(PatchNeonPalette.textPrimary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(
                            Color.black.opacity(0.28),
                            in: Capsule()
                        )
                        .overlay(
                            Capsule()
                                .strokeBorder(PatchNeonPalette.glowLavender.opacity(0.25), lineWidth: 0.8)
                        )

                    // Code/ID pill
                    HStack(spacing: 4) {
                        Circle()
                            .fill(PatchNeonPalette.goldDot)
                            .frame(width: 5, height: 5)
                        Text(codeBadge.uppercased())
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                    }
                    .foregroundStyle(PatchNeonPalette.textSecondary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(
                        Color.black.opacity(0.28),
                        in: Capsule()
                    )
                    .overlay(
                        Capsule()
                            .strokeBorder(PatchNeonPalette.glowLavender.opacity(0.22), lineWidth: 0.8)
                    )
                }
                .padding(.top, 2)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 18)
            .padding(.trailing, 76)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(minHeight: 120)
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(PatchNeonPalette.glowLavender.opacity(0.32), lineWidth: 1)
        )
        .overlay(PatchNeonCornerBrackets(cornerLength: 10, inset: 7))
        .shadow(color: Color.black.opacity(0.35), radius: 14, y: 6)
    }
}

private struct PatchNeonReticleArtwork: View {
    let variant: Int
    var isActive: Bool

    var body: some View {
        let stroke = isActive
            ? PatchNeonPalette.glowMagenta.opacity(0.85)
            : PatchNeonPalette.glowLavender.opacity(0.45)

        ZStack {
            switch variant % 4 {
            case 0:
                // Crosshair reticle
                ZStack {
                    Circle().stroke(stroke, style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                        .frame(width: 44, height: 44)
                    Circle().stroke(stroke, lineWidth: 1)
                        .frame(width: 28, height: 28)
                    Rectangle().fill(stroke).frame(width: 50, height: 1)
                    Rectangle().fill(stroke).frame(width: 1, height: 50)
                    Circle().fill(stroke).frame(width: 4, height: 4)
                }
            case 1:
                // Corner-bracket scanner diamond
                ZStack {
                    PatchNeonCornerBrackets(cornerLength: 10, inset: 4, color: stroke)
                        .frame(width: 42, height: 42)
                    Rectangle()
                        .fill(stroke.opacity(0.28))
                        .overlay(Rectangle().stroke(stroke, lineWidth: 1))
                        .frame(width: 18, height: 18)
                        .rotationEffect(.degrees(45))
                    Circle().fill(Color.white.opacity(0.85)).frame(width: 4, height: 4)
                }
            case 2:
                // Upward neon chevrons
                ZStack {
                    Circle()
                        .fill(stroke.opacity(0.22))
                        .frame(width: 30, height: 30)
                        .blur(radius: 6)
                    VStack(spacing: -2) {
                        ForEach(0..<3, id: \.self) { _ in
                            Image(systemName: "chevron.up")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(stroke)
                        }
                    }
                    Circle().fill(stroke).frame(width: 3.5, height: 3.5).offset(x: -18, y: 10)
                    Circle().fill(stroke).frame(width: 3.5, height: 3.5).offset(x: 16, y: -12)
                }
            default:
                // Pulse halo figure emblem
                ZStack {
                    Ellipse()
                        .stroke(stroke.opacity(0.7), lineWidth: 1)
                        .frame(width: 38, height: 10)
                        .offset(y: -14)
                    Image(systemName: "person.fill")
                        .font(.system(size: 20, weight: .regular))
                        .foregroundStyle(stroke)
                        .offset(y: 4)
                }
            }
        }
        .frame(width: 54, height: 50)
        .allowsHitTesting(false)
    }
}

private struct PatchNeonToggle: View {
    let isOn: Bool
    var isDisabled: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack(alignment: isOn ? .trailing : .leading) {
                Capsule()
                    .fill(
                        isOn
                            ? AnyShapeStyle(
                                LinearGradient(
                                    colors: [
                                        PatchNeonPalette.pillActiveStart,
                                        PatchNeonPalette.pillActiveEnd
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            : AnyShapeStyle(Color(red: 0.02, green: 0.12, blue: 0.22).opacity(0.88))
                    )
                    .overlay(
                        Capsule()
                            .strokeBorder(
                                isOn
                                    ? Color.white.opacity(0.45)
                                    : PatchNeonPalette.glowLavender.opacity(0.32),
                                lineWidth: 1
                            )
                    )
                    .frame(width: 48, height: 27)
                    .shadow(
                        color: isOn ? PatchNeonPalette.glowPrimary.opacity(0.55) : .clear,
                        radius: 6
                    )

                Circle()
                    .fill(.white)
                    .frame(width: 21, height: 21)
                    .padding(3)
                    .shadow(color: Color.black.opacity(0.25), radius: 2, y: 1)
            }
            .animation(.spring(response: 0.24, dampingFraction: 0.78), value: isOn)
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
        .opacity(isDisabled ? 0.55 : 1)
    }
}

private struct PatchNeonStatusBadge: View {
    let text: String
    let isWarning: Bool
    let isActive: Bool

    var body: some View {
        let bg: Color = isActive
            ? PatchNeonPalette.glowPrimary.opacity(0.45)
            : (isWarning ? PatchNeonPalette.warnBg : PatchNeonPalette.safeBg)
        let fg: Color = isActive
            ? Color.white
            : (isWarning ? PatchNeonPalette.warnFg : PatchNeonPalette.safeFg)

        Text(text.uppercased())
            .font(.system(size: 9.5, weight: .heavy))
            .foregroundStyle(fg)
            .padding(.horizontal, 7)
            .padding(.vertical, 2.5)
            .background(bg, in: RoundedRectangle(cornerRadius: 5, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .strokeBorder(fg.opacity(0.28), lineWidth: 0.6)
            )
    }
}

private struct PatchNeonModuleCard<Trailing: View>: View {
    let icon: String
    let title: String
    let subtitle: String
    let badgeText: String
    var isWarning: Bool = false
    var isActive: Bool = false
    var artworkVariant: Int = 0
    @ViewBuilder let trailing: () -> Trailing

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(
                        isActive
                            ? PatchNeonPalette.glowPrimary.opacity(0.35)
                            : PatchNeonPalette.iconTileFill
                    )
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(
                        isActive
                            ? PatchNeonPalette.glowLavender.opacity(0.55)
                            : PatchNeonPalette.iconTileStroke,
                        lineWidth: 1
                    )
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 5) {
                Text(title.uppercased())
                    .font(.system(size: 14.5, weight: .heavy, design: .rounded))
                    .foregroundStyle(PatchNeonPalette.textPrimary)
                    .lineLimit(1)

                HStack(spacing: 6) {
                    Text(subtitle)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(PatchNeonPalette.textMuted)
                        .lineLimit(1)

                    PatchNeonStatusBadge(
                        text: badgeText,
                        isWarning: isWarning,
                        isActive: isActive
                    )
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            PatchNeonReticleArtwork(variant: artworkVariant, isActive: isActive)
                .opacity(0.75)

            trailing()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(
                    isActive
                        ? PatchNeonPalette.cardFillActive
                        : PatchNeonPalette.cardFill
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(
                    isActive
                        ? PatchNeonPalette.cardStrokeActive
                        : PatchNeonPalette.cardStroke,
                    lineWidth: 1
                )
        )
        .shadow(
            color: isActive
                ? PatchNeonPalette.glowPrimary.opacity(0.28)
                : Color.black.opacity(0.22),
            radius: 10,
            y: 4
        )
    }
}

private struct PatchNeonBottomBar: View {
    @Binding var selectedCategory: PatchHubCategory
    let cleanerEnabled: Bool

    private var tabs: [PatchHubCategory] {
        cleanerEnabled ? PatchHubCategory.allCases : [.all, .patches, .wallpapers]
    }

    var body: some View {
        HStack(spacing: 4) {
            ForEach(tabs) { tab in
                let isSelected = selectedCategory == tab
                Button {
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.8)) {
                        selectedCategory = tab
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tab.systemImage)
                            .font(.system(size: 16, weight: .semibold))
                        Text(tab.label)
                            .font(.system(size: 10, weight: .bold))
                            .lineLimit(1)
                    }
                    .foregroundStyle(isSelected ? .white : PatchNeonPalette.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background {
                        if isSelected {
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            PatchNeonPalette.pillActiveStart,
                                            PatchNeonPalette.pillActiveEnd
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .shadow(
                                    color: PatchNeonPalette.glowMagenta.opacity(0.55),
                                    radius: 10,
                                    y: 2
                                )
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(5)
        .background(
            RoundedRectangle(cornerRadius: 23, style: .continuous)
                .fill(Color(red: 0.02, green: 0.14, blue: 0.26).opacity(0.92))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 23, style: .continuous)
                .strokeBorder(PatchNeonPalette.glowLavender.opacity(0.30), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.45), radius: 18, y: 8)
    }
}

private struct PatchNeonSearchBar: View {
    @Binding var text: String
    let prompt: String
    let clearLabel: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(PatchNeonPalette.textSecondary)

            TextField(
                "",
                text: $text,
                prompt: Text(prompt).foregroundColor(PatchNeonPalette.textMuted)
            )
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(.white)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .submitLabel(.search)

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(PatchNeonPalette.textSecondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(clearLabel)
            }
        }
        .padding(.horizontal, 14)
        .frame(height: 40)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(red: 0.02, green: 0.13, blue: 0.24).opacity(0.86))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(PatchNeonPalette.glowLavender.opacity(0.28), lineWidth: 1)
        )
    }
}

// MARK: - Main Patch Hub View

struct PatchProjectsView: View {
    @Environment(\.appLanguage) private var language
    @EnvironmentObject private var draftCoordinator: PatchDraftCoordinator
    @EnvironmentObject private var store: PatchProjectStore
    @AppStorage(FeatureVisibility.cleanerStorageKey) private var cleanerEnabled = true
    @State private var showCreate = false
    @State private var showImporter = false
    @State private var pendingImportData: Data?
    @State private var pendingImportError: PatchPackageError?
    @State private var showWallpaperImporter = false
    @State private var showCleaner = false
    @State private var showSearch = false
    @State private var selectedCategory: PatchHubCategory = .patches
    @State private var searchText = ""
    @State private var wallpaperPackages: [WallpaperStagedPackage] = []
    @State private var wallpaperImportFeedback: WallpaperImportFeedback?
    @State private var wallpaperPendingDeletion: WallpaperStagedPackage?
    @State private var isImportingWallpapers = false
    @State private var showSimulatedWallpaperDetail = false
    @State private var simulatedWallpaperDetailGate = OneShotPresentationGate()
    @State private var activeProjectIDs: Set<UUID> = []
    @State private var togglingProjectID: UUID?
    @State private var hubAlert: PatchStoreAlert?
    @State private var pendingDeleteItem: PatchLibraryItem?
    @State private var selectedDetailID: UUID?
    let onOpenSettings: () -> Void
    let onOpenLogs: () -> Void

    private var filteredItems: [PatchLibraryItem] {
        guard selectedCategory == .all || selectedCategory == .patches else { return [] }
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return store.items }
        return store.items.filter { item in
            if item.packageURL.lastPathComponent.localizedCaseInsensitiveContains(query) {
                return true
            }
            guard let project = item.project else { return false }
            if project.name.localizedCaseInsensitiveContains(query)
                || project.author.localizedCaseInsensitiveContains(query) {
                return true
            }
            guard item.canInspectContents else { return false }
            return project.allBundleIdentifiers.contains {
                    $0.localizedCaseInsensitiveContains(query)
                }
                || project.directories.contains {
                    $0.relativePath.localizedCaseInsensitiveContains(query)
                }
                || project.rules.contains {
                    $0.relativePath.localizedCaseInsensitiveContains(query)
                        || $0.replacementFilename.localizedCaseInsensitiveContains(query)
                }
        }
    }

    private var filteredWallpaperPackages: [WallpaperStagedPackage] {
        guard selectedCategory == .all || selectedCategory == .wallpapers else { return [] }
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return wallpaperPackages }
        return wallpaperPackages.filter {
            $0.displayName.localizedCaseInsensitiveContains(query)
        }
    }

    private var shouldShowTools: Bool {
        cleanerEnabled && (selectedCategory == .all || selectedCategory == .tools)
    }

    private var hasVisibleContent: Bool {
        !filteredItems.isEmpty || !filteredWallpaperPackages.isEmpty || shouldShowTools
    }

    private var heroActiveCountText: String {
        let total = store.items.count
        let active = activeProjectIDs.count
        return "\(active)/\(total) ACTIVE"
    }

    private var heroCodeBadge: String {
        if let first = store.items.first {
            let short = first.id.uuidString.prefix(8)
            return "K-\(short)"
        }
        return "K-3105HUB"
    }

    private var heroTitle: String {
        switch selectedCategory {
        case .all: return "MOD HUB"
        case .patches: return "PATCH DATA"
        case .wallpapers: return "WALLPAPERS"
        case .tools: return "TOOLS"
        }
    }

    private var heroSubtitle: String {
        let count = store.items.count + wallpaperPackages.count
        return "Active Profile: 3105 v2.0 (\(count) installed)"
    }

    init(
        onOpenSettings: @escaping () -> Void = {},
        onOpenLogs: @escaping () -> Void = {}
    ) {
        self.onOpenSettings = onOpenSettings
        self.onOpenLogs = onOpenLogs
#if targetEnvironment(simulator)
        _showCreate = State(
            initialValue: ProcessInfo.processInfo.arguments.contains("--simulate-patch-editor")
        )
#endif
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                PatchNeonBackground()

                VStack(spacing: 0) {
                    topBar
                        .padding(.horizontal, 16)
                        .padding(.top, 6)
                        .padding(.bottom, 10)

                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(spacing: 12) {
                            PatchNeonHeroCard(
                                title: heroTitle,
                                subtitle: heroSubtitle,
                                statusBadge: store.isBusy ? "SYNC" : "3105",
                                activeCountText: heroActiveCountText,
                                codeBadge: heroCodeBadge
                            )

                            if showSearch || !searchText.isEmpty {
                                PatchNeonSearchBar(
                                    text: $searchText,
                                    prompt: language.text("installed.search"),
                                    clearLabel: language.text("common.clear")
                                )
                                .transition(.opacity.combined(with: .move(edge: .top)))
                            }

                            if !hasVisibleContent && (store.isBusy || isImportingWallpapers) {
                                loadingState
                            } else if !hasVisibleContent && !searchText.isEmpty {
                                searchEmptyState
                            } else if !hasVisibleContent {
                                emptyState
                            } else {
                                if !filteredItems.isEmpty {
                                    ForEach(Array(filteredItems.enumerated()), id: \.element.id) { index, item in
                                        patchCard(item, index: index)
                                    }
                                }

                                if !filteredWallpaperPackages.isEmpty {
                                    ForEach(Array(filteredWallpaperPackages.enumerated()), id: \.element.id) { index, package in
                                        wallpaperCard(package, index: index + filteredItems.count)
                                    }
                                }

                                if shouldShowTools {
                                    cleanerCard
                                }
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.top, 4)
                        .padding(.bottom, 100)
                    }
                }

                PatchNeonBottomBar(
                    selectedCategory: $selectedCategory,
                    cleanerEnabled: cleanerEnabled
                )
                .padding(.horizontal, 14)
                .padding(.bottom, 12)
            }
            .toolbar(.hidden, for: .navigationBar)
            .preferredColorScheme(.dark)
            .navigationDestination(
                isPresented: Binding(
                    get: { selectedDetailID != nil },
                    set: { if !$0 { selectedDetailID = nil } }
                )
            ) {
                if let id = selectedDetailID {
                    PatchProjectDetailView(
                        store: store,
                        projectID: id,
                        onReceiptChanged: refreshActiveReceipts
                    )
                }
            }
            .sheet(isPresented: $showImporter, onDismiss: {
                if let error = pendingImportError {
                    pendingImportError = nil
                    store.presentImportError(error)
                    return
                }
                guard let data = pendingImportData else { return }
                pendingImportData = nil
                _ = store.importPackage(data: data)
            }) {
                FileDocumentPicker(
                    allowedContentTypes: PatchPackagePickerPolicy.allowedContentTypes,
                    copiesSelectedDocument: PatchPackagePickerPolicy.copiesSelectedDocument,
                    allowsMultipleSelection: false,
                    onSelection: { result in
                        pendingImportData = nil
                        pendingImportError = nil
                        if case .success(let urls) = result, let url = urls.first {
                            let hasAccess = url.startAccessingSecurityScopedResource()
                            defer {
                                if hasAccess { url.stopAccessingSecurityScopedResource() }
                            }
                            do {
                                pendingImportData = try PatchProjectLibrary.readPackage(at: url)
                            } catch let error as PatchPackageError {
                                pendingImportError = error
                            } catch {
                                pendingImportError = .unsupportedFormat
                            }
                        }
                        showImporter = false
                    },
                    onCancel: {
                        pendingImportData = nil
                        pendingImportError = nil
                        showImporter = false
                    }
                )
                .ignoresSafeArea()
            }
            .sheet(isPresented: $showCreate) {
                PatchProjectEditorView(
                    existingProject: nil,
                    passwordIsProtected: false
                ) { project, password in
                    store.create(project: project, password: password)
                }
            }
            .sheet(isPresented: $showCleaner) {
                CleanerView()
            }
            .sheet(item: $draftCoordinator.request) { request in
                PatchProjectEditorView(
                    existingProject: nil,
                    passwordIsProtected: false,
                    initialDraft: request.draft
                ) { project, password in
                    store.create(project: project, password: password)
                    draftCoordinator.clear()
                }
            }
            .sheet(isPresented: $showWallpaperImporter) {
                FileDocumentPicker(
                    allowedContentTypes: WallpaperPackagePickerPolicy.allowedContentTypes,
                    copiesSelectedDocument: true,
                    allowsMultipleSelection: true,
                    onSelection: { result in
                        showWallpaperImporter = false
                        if case .success(let urls) = result, !urls.isEmpty {
                            importWallpaperPackages(urls)
                        }
                    },
                    onCancel: {
                        showWallpaperImporter = false
                    }
                )
                .ignoresSafeArea()
            }
            .alert(item: $wallpaperImportFeedback) { feedback in
                Alert(
                    title: Text(language.text(feedback.titleKey)),
                    message: Text(feedback.message),
                    dismissButton: .default(Text(language.text("common.ok")))
                )
            }
            .alert(item: $hubAlert) { alert in
                Alert(
                    title: Text(language.text(alert.titleKey)),
                    message: Text(alert.message(language: language)),
                    dismissButton: .default(Text(language.text("common.ok")))
                )
            }
            .alert(item: $pendingDeleteItem) { item in
                Alert(
                    title: Text(language.text("common.delete")),
                    message: Text(item.project?.name ?? item.packageURL.lastPathComponent),
                    primaryButton: .destructive(Text(language.text("common.delete"))) {
                        store.delete(item)
                        refreshActiveReceipts()
                    },
                    secondaryButton: .cancel(Text(language.text("common.cancel")))
                )
            }
            .alert(item: $wallpaperPendingDeletion) { package in
                Alert(
                    title: Text(language.text("wallpaper.delete_title")),
                    message: Text(language.text(
                        "wallpaper.delete_message",
                        package.displayName
                    )),
                    primaryButton: .destructive(
                        Text(language.text("common.delete"))
                    ) {
                        deleteWallpaperPackage(package)
                    },
                    secondaryButton: .cancel(Text(language.text("common.cancel")))
                )
            }
            .onAppear {
                reloadWallpaperPackages()
                refreshActiveReceipts()
                consumeExternalImport()
#if targetEnvironment(simulator)
                if ProcessInfo.processInfo.arguments.contains(
                    "--simulate-wallpaper-detail"
                ), !wallpaperPackages.isEmpty,
                   simulatedWallpaperDetailGate.claim() {
                    DispatchQueue.main.async {
                        showSimulatedWallpaperDetail = true
                    }
                }
#endif
            }
            .onChange(of: store.items.count) { _ in
                refreshActiveReceipts()
            }
            .navigationDestination(isPresented: $showSimulatedWallpaperDetail) {
                if let package = wallpaperPackages.first {
                    InstalledWallpaperPackageDetailView(
                        package: package,
                        onApplied: reloadWallpaperPackages
                    )
                }
            }
            .onChange(of: draftCoordinator.importRequest?.id) { _ in
                consumeExternalImport()
            }
        }
    }

    private var topBar: some View {
        HStack(spacing: 10) {
            Menu {
                Button(action: onOpenSettings) {
                    Label(language.text("settings.title"), systemImage: "gearshape")
                }
                Button(action: onOpenLogs) {
                    Label(language.text("logs.title"), systemImage: "doc.text.magnifyingglass")
                }
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        showSearch.toggle()
                    }
                } label: {
                    Label(language.text("common.search"), systemImage: "magnifyingglass")
                }
            } label: {
                ZStack {
                    Circle()
                        .fill(Color(red: 0.04, green: 0.22, blue: 0.36).opacity(0.72))
                    Circle()
                        .strokeBorder(PatchNeonPalette.glowLavender.opacity(0.34), lineWidth: 1)
                    Image(systemName: "line.3.horizontal")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                }
                .frame(width: 42, height: 42)
                .shadow(color: PatchNeonPalette.glowPrimary.opacity(0.30), radius: 8, y: 3)
            }
            .accessibilityLabel(language.text("settings.title"))

            Spacer()

            Menu {
                Button {
                    showCreate = true
                } label: {
                    Label(language.text("patch.new"), systemImage: "doc.badge.plus")
                }
                Button {
                    showImporter = true
                } label: {
                    Label(language.text("patch.import"), systemImage: "square.and.arrow.down")
                }
                Button {
                    showWallpaperImporter = true
                } label: {
                    Label(
                        language.text("wallpaper.import"),
                        systemImage: "photo.badge.plus"
                    )
                }
            } label: {
                ZStack {
                    Circle()
                        .fill(Color(red: 0.04, green: 0.22, blue: 0.36).opacity(0.72))
                    Circle()
                        .strokeBorder(PatchNeonPalette.glowLavender.opacity(0.34), lineWidth: 1)
                    if store.isBusy || isImportingWallpapers {
                        ProgressView()
                            .tint(.white)
                            .scaleEffect(0.85)
                    } else {
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                }
                .frame(width: 42, height: 42)
                .shadow(color: PatchNeonPalette.glowPrimary.opacity(0.30), radius: 8, y: 3)
            }
            .disabled(store.isBusy || isImportingWallpapers)
            .accessibilityLabel(language.text("patch.add"))

            PatchNeonCircleButton(
                systemImage: "arrow.clockwise",
                accessibilityLabel: language.text("common.refresh")
            ) {
                store.reload()
                reloadWallpaperPackages()
                refreshActiveReceipts()
            }
        }
    }

    private func patchCard(_ item: PatchLibraryItem, index: Int) -> some View {
        let isActive = activeProjectIDs.contains(item.id)
        let isBusyRow = togglingProjectID == item.id
        let title = item.project?.name ?? language.text("patch.locked_project")
        let icon = patchIcon(for: item, index: index)
        let subtitle: String = {
            if item.isLocked { return language.text("patch.tap_to_unlock") }
            if isActive { return "Module Active" }
            return "Tap to inject Module"
        }()
        let badge = item.isLocked ? "LOCK" : (isActive ? "ON" : "SAFE")

        return PatchNeonModuleCard(
            icon: icon,
            title: title,
            subtitle: subtitle,
            badgeText: badge,
            isWarning: item.isLocked,
            isActive: isActive,
            artworkVariant: index
        ) {
            if isBusyRow {
                ProgressView()
                    .tint(.white)
                    .frame(width: 48, height: 27)
            } else {
                PatchNeonToggle(
                    isOn: isActive,
                    isDisabled: store.isBusy || (togglingProjectID != nil && togglingProjectID != item.id)
                ) {
                    togglePatch(item, currentlyActive: isActive)
                }
            }
        }
        .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .onTapGesture {
            if item.isLocked {
                store.requestUnlock(for: item)
            } else {
                selectedDetailID = item.id
            }
        }
        .contextMenu {
            if item.isLocked {
                Button {
                    store.requestUnlock(for: item)
                } label: {
                    Label(language.text("patch.unlock"), systemImage: "lock.open.fill")
                }
            } else {
                Button {
                    selectedDetailID = item.id
                } label: {
                    Label(language.text("patch.information"), systemImage: "info.circle")
                }
                Button {
                    togglePatch(item, currentlyActive: isActive)
                } label: {
                    Label(
                        language.text(isActive ? "patch.restore" : "patch.apply"),
                        systemImage: isActive ? "arrow.uturn.backward.circle" : "checkmark.shield.fill"
                    )
                }
            }
            Button(role: .destructive) {
                pendingDeleteItem = item
            } label: {
                Label(language.text("common.delete"), systemImage: "trash")
            }
        }
    }

    private func wallpaperCard(_ package: WallpaperStagedPackage, index: Int) -> some View {
        NavigationLink {
            InstalledWallpaperPackageDetailView(
                package: package,
                onApplied: reloadWallpaperPackages
            )
        } label: {
            PatchNeonModuleCard(
                icon: wallpaperSymbol,
                title: package.displayName,
                subtitle: language.text(
                    "wallpaper.package_summary",
                    Int64(package.payload.descriptors.count),
                    ByteCountFormatter.string(
                        fromByteCount: package.payload.totalBytes,
                        countStyle: .file
                    )
                ),
                badgeText: "SAFE",
                artworkVariant: index
            ) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(PatchNeonPalette.textSecondary)
                    .frame(width: 28)
            }
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button(role: .destructive) {
                wallpaperPendingDeletion = package
            } label: {
                Label(language.text("common.delete"), systemImage: "trash")
            }
        }
    }

    private var cleanerCard: some View {
        Button {
            showCleaner = true
        } label: {
            PatchNeonModuleCard(
                icon: "sparkles",
                title: language.text("tab.cleaner"),
                subtitle: language.text("repository.cleaner_subtitle"),
                badgeText: "SAFE",
                artworkVariant: 2
            ) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(PatchNeonPalette.textSecondary)
                    .frame(width: 28)
            }
        }
        .buttonStyle(.plain)
    }

    private func patchIcon(for item: PatchLibraryItem, index: Int) -> String {
        if item.isLocked { return "lock.doc.fill" }
        let icons = ["sparkles", "viewfinder", "scope", "shippingbox.fill"]
        return icons[index % icons.count]
    }

    private func refreshActiveReceipts() {
        var active = Set<UUID>()
        for item in store.items where DevicePatchService.latestReceipt(projectID: item.id) != nil {
            active.insert(item.id)
        }
        activeProjectIDs = active
    }

    private func togglePatch(_ item: PatchLibraryItem, currentlyActive: Bool) {
        if item.isLocked {
            store.requestUnlock(for: item)
            return
        }
        if currentlyActive {
            guard let receipt = DevicePatchService.latestReceipt(projectID: item.id) else {
                refreshActiveReceipts()
                return
            }
            togglingProjectID = item.id
            Task.detached(priority: .userInitiated) {
                do {
                    try DevicePatchService.restore(receipt: receipt, allowChangedTargets: true)
                    await MainActor.run {
                        togglingProjectID = nil
                        refreshActiveReceipts()
                        hubAlert = PatchStoreAlert(
                            titleKey: "common.done",
                            messageKey: "patch.restored_message"
                        )
                    }
                } catch let error as PatchPackageError {
                    await MainActor.run {
                        togglingProjectID = nil
                        refreshActiveReceipts()
                        hubAlert = PatchStoreAlert(
                            titleKey: "common.failed",
                            messageKey: error.localizationKey,
                            messageArgument: error.localizationArgument
                        )
                    }
                } catch {
                    await MainActor.run {
                        togglingProjectID = nil
                        refreshActiveReceipts()
                        hubAlert = PatchStoreAlert(
                            titleKey: "common.failed",
                            messageKey: "patch.error.restore"
                        )
                    }
                }
            }
        } else {
            guard let baseProject = item.project else { return }
            togglingProjectID = item.id
            Task.detached(priority: .userInitiated) {
                do {
                    let project = item.summary.schemaVersion >= 2 && item.canInspectContents
                        ? try PatchProjectLibrary.synchronizeWorkspace(item: item)
                        : baseProject
                    _ = try DevicePatchService.apply(project: project)
                    await MainActor.run {
                        togglingProjectID = nil
                        store.reload()
                        refreshActiveReceipts()
                        hubAlert = PatchStoreAlert(
                            titleKey: "common.done",
                            messageKey: "patch.applied_message"
                        )
                    }
                } catch let error as PatchPackageError {
                    await MainActor.run {
                        togglingProjectID = nil
                        refreshActiveReceipts()
                        hubAlert = PatchStoreAlert(
                            titleKey: "common.failed",
                            messageKey: error.localizationKey,
                            messageArgument: error.localizationArgument
                        )
                    }
                } catch {
                    await MainActor.run {
                        togglingProjectID = nil
                        refreshActiveReceipts()
                        hubAlert = PatchStoreAlert(
                            titleKey: "common.failed",
                            messageKey: "patch.error.apply"
                        )
                    }
                }
            }
        }
    }

    private func consumeExternalImport() {
        guard let request = draftCoordinator.importRequest else { return }
        draftCoordinator.clearImport()
        store.importPackage(from: request.source)
    }

    private var wallpaperSymbol: String {
        if #available(iOS 18.0, *) {
            return "photo.on.rectangle.angled.fill"
        }
        return "photo.fill.on.rectangle.fill"
    }

    private func reloadWallpaperPackages() {
        wallpaperPackages = WallpaperPackageStore.packages()
    }

    private func deleteWallpaperPackage(_ package: WallpaperStagedPackage) {
        do {
            try WallpaperPackageStore.delete(package)
            reloadWallpaperPackages()
        } catch {
            wallpaperImportFeedback = WallpaperImportFeedback(
                titleKey: "wallpaper.operation_failed",
                message: wallpaperErrorMessage(error)
            )
        }
    }

    private func importWallpaperPackages(_ urls: [URL]) {
        guard !isImportingWallpapers else { return }
        isImportingWallpapers = true
        DispatchQueue.global(qos: .userInitiated).async {
            var imported = 0
            var failures: [String] = []
            for url in urls {
                do {
                    _ = try WallpaperPackageStore.importPackage(from: url)
                    imported += 1
                    log("wallpaper: staged \(url.lastPathComponent)")
                } catch {
                    failures.append(
                        "\(url.lastPathComponent): \(wallpaperErrorMessage(error))"
                    )
                    log("wallpaper: import rejected \(url.lastPathComponent)")
                }
            }
            DispatchQueue.main.async {
                isImportingWallpapers = false
                reloadWallpaperPackages()
                wallpaperImportFeedback = WallpaperImportFeedback(
                    titleKey: failures.isEmpty
                        ? "wallpaper.import_done_title"
                        : "wallpaper.import_result_title",
                    message: failures.isEmpty
                        ? language.text(
                            "wallpaper.import_done_message",
                            Int64(imported)
                        )
                        : failures.joined(separator: "\n")
                )
            }
        }
    }

    private func wallpaperErrorMessage(_ error: Error) -> String {
        if let wallpaperError = error as? WallpaperLabError {
            return language.text(wallpaperError.localizationKey)
        }
        return language.text("wallpaper.error.unknown")
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(PatchNeonPalette.glowPrimary.opacity(0.22))
                    .frame(width: 68, height: 68)
                Image(systemName: "shippingbox.fill")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(PatchNeonPalette.glowLavender)
            }
            Text(language.text("installed.empty_title"))
                .font(.headline.weight(.bold))
                .foregroundStyle(.white)
            Text(language.text("installed.empty_message"))
                .font(.subheadline)
                .foregroundStyle(PatchNeonPalette.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
            Button {
                showCreate = true
            } label: {
                Text(language.text("patch.new"))
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 11)
                    .background(
                        LinearGradient(
                            colors: [
                                PatchNeonPalette.pillActiveStart,
                                PatchNeonPalette.pillActiveEnd
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        in: Capsule()
                    )
                    .shadow(color: PatchNeonPalette.glowPrimary.opacity(0.5), radius: 10)
            }
            .buttonStyle(.plain)
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(PatchNeonPalette.cardFill)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(PatchNeonPalette.cardStroke, lineWidth: 1)
        )
    }

    private var loadingState: some View {
        VStack(spacing: 12) {
            ProgressView()
                .tint(PatchNeonPalette.glowLavender)
            Text(language.text("installed.loading"))
                .font(.subheadline)
                .foregroundStyle(PatchNeonPalette.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 52)
    }

    private var searchEmptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 26, weight: .medium))
                .foregroundStyle(PatchNeonPalette.glowLavender)
            Text(language.text("patch.search_empty"))
                .font(.headline.weight(.bold))
                .foregroundStyle(.white)
            Text(language.text("patch.search_empty_message"))
                .font(.subheadline)
                .foregroundStyle(PatchNeonPalette.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(PatchNeonPalette.cardFill)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(PatchNeonPalette.cardStroke, lineWidth: 1)
        )
    }
}

private struct WallpaperImportFeedback: Identifiable {
    let id = UUID()
    let titleKey: String
    let message: String
}

struct PatchUnlockView: View {
    @Environment(\.appLanguage) private var language
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: PatchProjectStore
    let request: PatchPasswordRequest
    @State private var password = ""
    @State private var showPassword = false

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.neonBackground

                VStack(spacing: 18) {
                    PatchNeonHeroCard(
                        title: language.text("patch.unlock"),
                        subtitle: request.origin.map {
                            language.text("patch.password_repo_contact", $0.repositoryName)
                        } ?? language.text("patch.password_once_message"),
                        statusBadge: "KEY",
                        activeCountText: "SECURE",
                        codeBadge: "PASS"
                    )

                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 8) {
                            Group {
                                if showPassword {
                                    TextField(
                                        "",
                                        text: $password,
                                        prompt: Text(language.text("patch.password"))
                                            .foregroundColor(PatchNeonPalette.textMuted)
                                    )
                                } else {
                                    SecureField(
                                        "",
                                        text: $password,
                                        prompt: Text(language.text("patch.password"))
                                            .foregroundColor(PatchNeonPalette.textMuted)
                                    )
                                }
                            }
                            .textContentType(.password)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .submitLabel(.done)
                            .foregroundStyle(.white)
                            .onSubmit(unlock)
                            .onChange(of: password) { _ in
                                store.clearUnlockError()
                            }

                            Button {
                                showPassword.toggle()
                            } label: {
                                Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                                    .foregroundStyle(AppTheme.accent)
                            }
                            .buttonStyle(.plain)

                            Button {
                                if let pasted = UIPasteboard.general.string {
                                    password = pasted.trimmingCharacters(in: .whitespacesAndNewlines)
                                    store.clearUnlockError()
                                }
                            } label: {
                                Image(systemName: "doc.on.clipboard")
                                    .foregroundStyle(AppTheme.accent)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 14)
                        .frame(height: 48)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(AppTheme.neonCardFill)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(AppTheme.accent.opacity(0.65), lineWidth: 1.2)
                        )

                        if let errorKey = store.unlockErrorKey {
                            Text(language.text(errorKey))
                                .font(.footnote.weight(.medium))
                                .foregroundStyle(Color(red: 1.0, green: 0.45, blue: 0.55))
                        }
                    }

                    Button(action: unlock) {
                        Text(language.text("patch.unlock").uppercased())
                            .font(.system(size: 15, weight: .heavy))
                            .foregroundStyle(.black)
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .background(
                                LinearGradient(
                                    colors: [
                                        AppTheme.accent,
                                        Color(red: 0.00, green: 0.96, blue: 0.78)
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                            )
                            .shadow(color: AppTheme.accent.opacity(0.55), radius: 12)
                    }
                    .buttonStyle(.plain)
                    .disabled(password.isEmpty || store.isBusy)
                    .opacity(password.isEmpty || store.isBusy ? 0.55 : 1)

                    Spacer()
                }
                .padding(16)
            }
            .navigationTitle(language.text("patch.unlock"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(language.text("common.cancel")) { dismiss() }
                        .foregroundStyle(AppTheme.accent)
                }
            }
            .preferredColorScheme(.dark)
        }
    }

    private func unlock() {
        guard !password.isEmpty else { return }
        store.unlock(password: password)
    }
}

private struct PatchStorePresentationModifier: ViewModifier {
    @Environment(\.appLanguage) private var language
    @ObservedObject var store: PatchProjectStore

    func body(content: Content) -> some View {
        content
            .sheet(item: $store.passwordRequest, onDismiss: store.cancelUnlock) { request in
                PatchUnlockView(store: store, request: request)
            }
            .alert(item: $store.alert) { alert in
                Alert(
                    title: Text(language.text(alert.titleKey)),
                    message: Text(alert.message(language: language)),
                    dismissButton: .default(Text(language.text("common.ok")))
                )
            }
    }
}

extension View {
    func patchStorePresentation(_ store: PatchProjectStore) -> some View {
        modifier(PatchStorePresentationModifier(store: store))
    }
}

// MARK: - Neon Patch Detail View

private struct PatchProjectDetailView: View {
    @Environment(\.appLanguage) private var language
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: PatchProjectStore
    let projectID: UUID
    var onReceiptChanged: () -> Void = {}
    @State private var showEditor = false
    @State private var editingRule: PatchRule?
    @State private var showApplyConfirmation = false
    @State private var showRestoreConfirmation = false
    @State private var showChangedRestoreConfirmation = false
    @State private var showResetConfirmation = false
    @State private var restoreChangedPaths: [String] = []
    @State private var isWorking = false
    @State private var actionAlert: PatchStoreAlert?
    @State private var shareRequest: PatchShareRequest?
    @State private var receiptSnapshot: PatchTransactionReceipt?

    private var item: PatchLibraryItem? {
        store.items.first(where: { $0.id == projectID })
    }

    private var receipt: PatchTransactionReceipt? {
        receiptSnapshot ?? DevicePatchService.latestReceipt(projectID: projectID)
    }

    private var isWorkspaceProject: Bool {
        (item?.summary.schemaVersion ?? 1) >= 2
    }

    private var moduleCount: Int {
        guard let project = item?.project else { return 0 }
        return isWorkspaceProject
            ? project.allBundleIdentifiers.count + project.rules.count + project.directories.count
            : project.rules.count
    }

    var body: some View {
        ZStack {
            PatchNeonBackground()

            VStack(spacing: 0) {
                detailTopBar
                    .padding(.horizontal, 16)
                    .padding(.top, 6)
                    .padding(.bottom, 10)

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 12) {
                        if let item, let project = item.project {
                            PatchNeonHeroCard(
                                title: project.name,
                                subtitle: project.author.isEmpty
                                    ? "Active Profile: \(item.origin?.repositoryName ?? "Local Package")"
                                    : "Author: \(project.author)",
                                statusBadge: receipt != nil ? "ACTIVE" : "READY",
                                activeCountText: receipt != nil
                                    ? "\(max(moduleCount, 1))/\(max(moduleCount, 1)) ACTIVE"
                                    : "0/\(moduleCount) ACTIVE",
                                codeBadge: "K-\(item.id.uuidString.prefix(8))"
                            )

                            // Master Apply / Restore Toggle Card
                            PatchNeonModuleCard(
                                icon: receipt != nil ? "checkmark.shield.fill" : "bolt.fill",
                                title: language.text(receipt != nil ? "patch.applied_message" : "patch.apply"),
                                subtitle: receipt != nil ? "Tap to restore original" : "Tap to inject Module",
                                badgeText: receipt != nil ? "ON" : "SAFE",
                                isActive: receipt != nil,
                                artworkVariant: 0
                            ) {
                                if isWorking {
                                    ProgressView()
                                        .tint(.white)
                                        .frame(width: 48, height: 27)
                                } else {
                                    PatchNeonToggle(
                                        isOn: receipt != nil,
                                        isDisabled: isWorking
                                    ) {
                                        if receipt != nil {
                                            showRestoreConfirmation = true
                                        } else {
                                            showApplyConfirmation = true
                                        }
                                    }
                                }
                            }

                            if project.isPrivate && !item.canInspectContents {
                                PatchNeonModuleCard(
                                    icon: "lock.shield.fill",
                                    title: language.text("patch.private_hidden_title"),
                                    subtitle: language.text("patch.private_hidden_message"),
                                    badgeText: "LOCK",
                                    isWarning: true,
                                    artworkVariant: 1
                                ) {
                                    EmptyView()
                                }
                            } else if isWorkspaceProject {
                                ForEach(Array(project.allBundleIdentifiers.enumerated()), id: \.element) { idx, bundleID in
                                    PatchNeonModuleCard(
                                        icon: "app.dashed",
                                        title: bundleID,
                                        subtitle: "Target Container",
                                        badgeText: receipt != nil ? "ON" : "SAFE",
                                        isActive: receipt != nil,
                                        artworkVariant: idx + 1
                                    ) {
                                        EmptyView()
                                    }
                                }

                                if let workspaceURL = item.workspaceURL {
                                    NavigationLink {
                                        FileBrowserView(
                                            containerPath: workspaceURL.path,
                                            title: project.name,
                                            bundleID: nil
                                        )
                                    } label: {
                                        PatchNeonModuleCard(
                                            icon: "folder.fill",
                                            title: language.text("patch.open_workspace"),
                                            subtitle: "\(project.rules.count) files • \(project.directories.count) folders",
                                            badgeText: "SAFE",
                                            artworkVariant: 2
                                        ) {
                                            Image(systemName: "chevron.right")
                                                .font(.system(size: 13, weight: .bold))
                                                .foregroundStyle(PatchNeonPalette.textSecondary)
                                        }
                                    }
                                    .buttonStyle(.plain)
                                }
                            } else {
                                ForEach(Array(project.rules.enumerated()), id: \.element.id) { idx, rule in
                                    Button {
                                        editingRule = rule
                                    } label: {
                                        PatchNeonModuleCard(
                                            icon: ["sparkles", "viewfinder", "scope", "doc.fill"][idx % 4],
                                            title: rule.replacementFilename,
                                            subtitle: rule.relativePath,
                                            badgeText: receipt != nil ? "ON" : "SAFE",
                                            isActive: receipt != nil,
                                            artworkVariant: idx
                                        ) {
                                            Image(systemName: "chevron.right")
                                                .font(.system(size: 13, weight: .bold))
                                                .foregroundStyle(PatchNeonPalette.textSecondary)
                                        }
                                    }
                                    .buttonStyle(.plain)
                                }
                            }

                            if receipt != nil {
                                Button {
                                    showResetConfirmation = true
                                } label: {
                                    PatchNeonModuleCard(
                                        icon: "arrow.counterclockwise.circle.fill",
                                        title: language.text("patch.reset"),
                                        subtitle: "Re-apply snapshot state",
                                        badgeText: "SAFE",
                                        artworkVariant: 3
                                    ) {
                                        Image(systemName: "chevron.right")
                                            .font(.system(size: 13, weight: .bold))
                                            .foregroundStyle(PatchNeonPalette.textSecondary)
                                    }
                                }
                                .buttonStyle(.plain)
                                .disabled(isWorking)

                                Button {
                                    showRestoreConfirmation = true
                                } label: {
                                    PatchNeonModuleCard(
                                        icon: "arrow.uturn.backward.circle.fill",
                                        title: language.text("patch.restore"),
                                        subtitle: "Restore original files",
                                        badgeText: "SAFE",
                                        artworkVariant: 1
                                    ) {
                                        Image(systemName: "chevron.right")
                                            .font(.system(size: 13, weight: .bold))
                                            .foregroundStyle(PatchNeonPalette.textSecondary)
                                    }
                                }
                                .buttonStyle(.plain)
                                .disabled(isWorking)
                            }

                            Button(action: prepareExport) {
                                PatchNeonModuleCard(
                                    icon: "square.and.arrow.up.fill",
                                    title: language.text("patch.export"),
                                    subtitle: item.summary.isPasswordProtected
                                        ? language.text("patch.password_locked")
                                        : language.text("patch.no_password"),
                                    badgeText: item.summary.isPasswordProtected ? "LOCK" : "SAFE",
                                    isWarning: item.summary.isPasswordProtected,
                                    artworkVariant: 2
                                ) {
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundStyle(PatchNeonPalette.textSecondary)
                                }
                            }
                            .buttonStyle(.plain)
                            .disabled(isWorking)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.top, 4)
                    .padding(.bottom, 32)
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .preferredColorScheme(.dark)
        .onAppear {
            receiptSnapshot = DevicePatchService.latestReceipt(projectID: projectID)
        }
        .sheet(isPresented: $showEditor) {
            if let item, let project = item.project {
                PatchProjectEditorView(
                    existingProject: project,
                    passwordIsProtected: item.summary.isPasswordProtected
                ) { updatedProject, _ in
                    store.update(project: updatedProject)
                }
            }
        }
        .sheet(item: $editingRule) { rule in
            PatchRuleEditorView(rule: rule) { updatedRule in
                updateRule(updatedRule)
            }
        }
        .confirmationDialog(
            language.text("patch.apply_confirm_title"),
            isPresented: $showApplyConfirmation,
            titleVisibility: .visible
        ) {
            Button(language.text("patch.apply")) { apply() }
            Button(language.text("common.cancel"), role: .cancel) {}
        } message: {
            Text(language.text("patch.apply_confirm_message"))
        }
        .confirmationDialog(
            language.text("patch.restore_confirm_title"),
            isPresented: $showRestoreConfirmation,
            titleVisibility: .visible
        ) {
            Button(language.text("patch.restore"), role: .destructive) { prepareRestore() }
            Button(language.text("common.cancel"), role: .cancel) {}
        } message: {
            Text(language.text("patch.restore_confirm_message"))
        }
        .confirmationDialog(
            language.text("patch.restore_changed_title"),
            isPresented: $showChangedRestoreConfirmation,
            titleVisibility: .visible
        ) {
            Button(language.text("patch.restore_changed_action"), role: .destructive) {
                restore(allowChangedTargets: true)
            }
            Button(language.text("common.cancel"), role: .cancel) {}
        } message: {
            Text(changedRestoreMessage)
        }
        .confirmationDialog(
            language.text("patch.reset_confirm_title"),
            isPresented: $showResetConfirmation,
            titleVisibility: .visible
        ) {
            Button(language.text("patch.reset"), role: .destructive) { resetToAppliedState() }
            Button(language.text("common.cancel"), role: .cancel) {}
        } message: {
            Text(language.text("patch.reset_confirm_message"))
        }
        .alert(item: $actionAlert) { alert in
            Alert(
                title: Text(language.text(alert.titleKey)),
                message: Text(alert.message(language: language)),
                dismissButton: .default(Text(language.text("common.ok")))
            )
        }
        .sheet(item: $shareRequest) { request in
            PatchActivityView(items: [request.url])
                .ignoresSafeArea()
        }
    }

    private var detailTopBar: some View {
        HStack {
            PatchNeonCircleButton(
                systemImage: "chevron.left",
                accessibilityLabel: language.text("common.back")
            ) {
                dismiss()
            }

            Spacer()

            HStack(spacing: 10) {
                if !isWorkspaceProject, item?.canInspectContents == true {
                    PatchNeonCircleButton(
                        systemImage: "pencil",
                        accessibilityLabel: language.text("patch.edit")
                    ) {
                        showEditor = true
                    }
                }

                PatchNeonCircleButton(
                    systemImage: "arrow.clockwise",
                    accessibilityLabel: language.text("common.refresh")
                ) {
                    store.reload()
                    receiptSnapshot = DevicePatchService.latestReceipt(projectID: projectID)
                    onReceiptChanged()
                }
            }
        }
    }

    private func updateRule(_ updatedRule: PatchRule) {
        guard var project = item?.project,
              let index = project.rules.firstIndex(where: { $0.id == updatedRule.id }) else {
            return
        }
        project.rules[index] = updatedRule
        project.updatedAt = Date()
        do {
            try PatchPackageCodec.validate(project)
            store.update(project: project)
        } catch let error as PatchPackageError {
            actionAlert = PatchStoreAlert(
                titleKey: "common.failed",
                messageKey: error.localizationKey,
                messageArgument: error.localizationArgument
            )
        } catch {
            actionAlert = PatchStoreAlert(
                titleKey: "common.failed",
                messageKey: "patch.error.invalid_project"
            )
        }
    }

    private func apply() {
        guard let item, let baseProject = item.project else { return }
        isWorking = true
        Task.detached(priority: .userInitiated) {
            do {
                let project = item.summary.schemaVersion >= 2 && item.canInspectContents
                    ? try PatchProjectLibrary.synchronizeWorkspace(item: item)
                    : baseProject
                let appliedReceipt = try DevicePatchService.apply(project: project)
                await MainActor.run {
                    receiptSnapshot = appliedReceipt
                    store.reload()
                    onReceiptChanged()
                    isWorking = false
                    actionAlert = PatchStoreAlert(titleKey: "common.done", messageKey: "patch.applied_message")
                }
            } catch let error as PatchPackageError {
                await MainActor.run {
                    isWorking = false
                    actionAlert = PatchStoreAlert(
                        titleKey: "common.failed",
                        messageKey: privateErrorKey(for: error),
                        messageArgument: privateErrorArgument(for: error)
                    )
                }
            } catch {
                await MainActor.run {
                    isWorking = false
                    actionAlert = PatchStoreAlert(titleKey: "common.failed", messageKey: "patch.error.apply")
                }
            }
        }
    }

    private func prepareExport() {
        guard let item else { return }
        isWorking = true
        Task.detached(priority: .userInitiated) {
            do {
                if item.summary.schemaVersion >= 2, item.canInspectContents {
                    _ = try PatchProjectLibrary.synchronizeWorkspace(item: item)
                }
                await MainActor.run {
                    store.reload()
                    isWorking = false
                    shareRequest = PatchShareRequest(url: item.packageURL)
                }
            } catch let error as PatchPackageError {
                await MainActor.run {
                    isWorking = false
                    actionAlert = PatchStoreAlert(
                        titleKey: "common.failed",
                        messageKey: privateErrorKey(for: error),
                        messageArgument: privateErrorArgument(for: error)
                    )
                }
            } catch {
                await MainActor.run {
                    isWorking = false
                    actionAlert = PatchStoreAlert(
                        titleKey: "common.failed",
                        messageKey: "patch.error.invalid_project"
                    )
                }
            }
        }
    }

    private var changedRestoreMessage: String {
        guard item?.project?.isPrivate != true || item?.isAuthorCopy == true else {
            return language.text(
                "patch.restore_changed_private_message",
                Int64(restoreChangedPaths.count)
            )
        }
        var visiblePaths = restoreChangedPaths.prefix(5).joined(separator: "\n")
        if restoreChangedPaths.count > 5 {
            visiblePaths += "\n…"
        }
        return language.text(
            "patch.restore_changed_message",
            Int64(restoreChangedPaths.count),
            visiblePaths
        )
    }

    private func prepareRestore() {
        guard let receipt else { return }
        isWorking = true
        Task.detached(priority: .userInitiated) {
            do {
                let inspection = try DevicePatchService.inspectRestore(receipt: receipt)
                if inspection.changedTargets.isEmpty {
                    try DevicePatchService.restore(receipt: receipt)
                    await MainActor.run {
                        receiptSnapshot = nil
                        onReceiptChanged()
                        isWorking = false
                        actionAlert = PatchStoreAlert(
                            titleKey: "common.done",
                            messageKey: "patch.restored_message"
                        )
                    }
                } else {
                    await MainActor.run {
                        isWorking = false
                        restoreChangedPaths = inspection.changedTargets.map(\.displayPath)
                        showChangedRestoreConfirmation = true
                    }
                }
            } catch let error as PatchPackageError {
                await MainActor.run {
                    isWorking = false
                    actionAlert = PatchStoreAlert(
                        titleKey: "common.failed",
                        messageKey: privateErrorKey(for: error),
                        messageArgument: privateErrorArgument(for: error)
                    )
                }
            } catch {
                await MainActor.run {
                    isWorking = false
                    actionAlert = PatchStoreAlert(
                        titleKey: "common.failed",
                        messageKey: "patch.error.restore"
                    )
                }
            }
        }
    }

    private func restore(allowChangedTargets: Bool) {
        guard let receipt else { return }
        isWorking = true
        Task.detached(priority: .userInitiated) {
            do {
                try DevicePatchService.restore(
                    receipt: receipt,
                    allowChangedTargets: allowChangedTargets
                )
                await MainActor.run {
                    receiptSnapshot = nil
                    onReceiptChanged()
                    isWorking = false
                    actionAlert = PatchStoreAlert(titleKey: "common.done", messageKey: "patch.restored_message")
                }
            } catch let error as PatchPackageError {
                await MainActor.run {
                    isWorking = false
                    actionAlert = PatchStoreAlert(
                        titleKey: "common.failed",
                        messageKey: privateErrorKey(for: error),
                        messageArgument: privateErrorArgument(for: error)
                    )
                }
            } catch {
                await MainActor.run {
                    isWorking = false
                    actionAlert = PatchStoreAlert(titleKey: "common.failed", messageKey: "patch.error.restore")
                }
            }
        }
    }

    private func resetToAppliedState() {
        guard let receipt, let project = item?.project else { return }
        isWorking = true
        Task.detached(priority: .userInitiated) {
            do {
                try DevicePatchService.resetToAppliedState(
                    receipt: receipt,
                    project: project
                )
                await MainActor.run {
                    receiptSnapshot = DevicePatchService.latestReceipt(projectID: projectID)
                    onReceiptChanged()
                    isWorking = false
                    actionAlert = PatchStoreAlert(
                        titleKey: "common.done",
                        messageKey: "patch.reset_message"
                    )
                }
            } catch let error as PatchPackageError {
                await MainActor.run {
                    isWorking = false
                    actionAlert = PatchStoreAlert(
                        titleKey: "common.failed",
                        messageKey: privateErrorKey(for: error),
                        messageArgument: privateErrorArgument(for: error)
                    )
                }
            } catch {
                await MainActor.run {
                    isWorking = false
                    actionAlert = PatchStoreAlert(
                        titleKey: "common.failed",
                        messageKey: "patch.error.reset"
                    )
                }
            }
        }
    }

    private func privateErrorKey(for error: PatchPackageError) -> String {
        guard item?.project?.isPrivate == true,
              item?.isAuthorCopy == false else {
            return error.localizationKey
        }
        return "patch.error.private_operation"
    }

    private func privateErrorArgument(for error: PatchPackageError) -> String? {
        guard item?.project?.isPrivate == true,
              item?.isAuthorCopy == false else {
            return error.localizationArgument
        }
        return nil
    }
}

private struct PatchShareRequest: Identifiable {
    let id = UUID()
    let url: URL
}

private struct PatchActivityView: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(
        _ uiViewController: UIActivityViewController,
        context: Context
    ) {}
}
