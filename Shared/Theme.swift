import SwiftUI

struct SeasonPalette {
    let background: Color
    let backgroundTwo: Color
    let surface: Color
    let ink: Color
    let muted: Color
    let accent: Color
    let onAccent: Color
    let line: Color
    let disc: Color
}

extension Season {
    var palette: SeasonPalette {
        switch self {
        case .outono:
            return SeasonPalette(
                background: Color(hex: 0xEAB879),
                backgroundTwo: Color(hex: 0xF0C489),
                surface: Color(hex: 0xF4E3C3),
                ink: Color(hex: 0x45493A),
                muted: Color(hex: 0x3F4333),
                accent: Color(hex: 0x45493A),
                onAccent: Color(hex: 0xF4E3C3),
                line: Color(hex: 0x45493A),
                disc: Color(hex: 0x6F7F4E)
            )
        case .inverno:
            return SeasonPalette(
                background: Color(hex: 0xB9E4F8),
                backgroundTwo: Color(hex: 0xE8F6FD),
                surface: Color(hex: 0xF8FCFF),
                ink: Color(hex: 0x14284B),
                muted: Color(hex: 0x35507C),
                accent: Color(hex: 0x3F63C8),
                onAccent: .white,
                line: Color(hex: 0x14284B),
                disc: Color(hex: 0x2F748B)
            )
        case .primavera:
            return SeasonPalette(
                background: Color(hex: 0xFBD3DF),
                backgroundTwo: Color(hex: 0xFFEAF1),
                surface: Color(hex: 0xFFF9F2),
                ink: Color(hex: 0x2B2540),
                muted: Color(hex: 0x665A7C),
                accent: Color(hex: 0xF08FB0),
                onAccent: Color(hex: 0x2B2540),
                line: Color(hex: 0x2B2540),
                disc: Color(hex: 0xF08FB0)
            )
        case .verao:
            return SeasonPalette(
                background: Color(hex: 0xBFE6F8),
                backgroundTwo: Color(hex: 0xFFF4D6),
                surface: Color(hex: 0xFFFBF0),
                ink: Color(hex: 0x0B2E57),
                muted: Color(hex: 0x3A5E8C),
                accent: Color(hex: 0xFFC72C),
                onAccent: Color(hex: 0x0B2E57),
                line: Color(hex: 0x0B2E57),
                disc: Color(hex: 0xFFC72C)
            )
        }
    }

    var symbol: String {
        switch self {
        case .primavera: return "camera.macro"
        case .verao: return "sun.max.fill"
        case .outono: return "leaf.fill"
        case .inverno: return "snowflake"
        }
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }
}

/// The black cat, reduced to a round face with amber eyes.
struct SombraMark: View {
    var size: CGFloat = 28
    var season: Season = .inverno

    var body: some View {
        ZStack(alignment: .center) {
            CatEars()
                .fill(Color(hex: 0x141414))
                .frame(width: size * 0.9, height: size * 0.45)
                .offset(y: -size * 0.28)
            Circle()
                .fill(Color(hex: 0x141414))
                .frame(width: size * 0.78, height: size * 0.78)
                .offset(y: size * 0.04)
            HStack(spacing: size * 0.15) {
                Capsule().fill(Color(hex: 0xF2A93B)).frame(width: size * 0.1, height: size * 0.16)
                Capsule().fill(Color(hex: 0xF2A93B)).frame(width: size * 0.1, height: size * 0.16)
            }
            .offset(y: size * 0.01)
            Image(systemName: season.symbol)
                .font(.system(size: size * 0.26, weight: .bold))
                .foregroundStyle(season.palette.accent)
                .padding(size * 0.09)
                .background(season.palette.surface, in: Circle())
                .offset(x: size * 0.34, y: size * 0.32)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

private struct CatEars: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.08, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.42, y: rect.maxY))
        path.closeSubpath()

        path.move(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.08, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.42, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
