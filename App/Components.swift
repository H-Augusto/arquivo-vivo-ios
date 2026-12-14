import SwiftUI

struct ScreenBackground: View {
    let palette: SeasonPalette

    var body: some View {
        LinearGradient(
            colors: [palette.background, palette.backgroundTwo],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}

struct LabelText: View {
    let text: String
    var color: Color
    var size: CGFloat = 10

    var body: some View {
        Text(text)
            .font(.system(size: size, weight: .semibold, design: .monospaced))
            .tracking(1.4)
            .foregroundStyle(color)
    }
}

struct MemoryPhoto: View {
    let memory: Memory
    let palette: SeasonPalette
    var maxPixel: CGFloat = 1200

    var body: some View {
        Group {
            if memory.photo.kind == "blob",
               let id = memory.photo.id,
               let image = ImageLoader.photo(id: id, maxPixel: maxPixel) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    LinearGradient(
                        colors: [palette.accent.opacity(0.32), palette.surface],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    Image(systemName: "pawprint.fill")
                        .font(.system(size: 34))
                        .foregroundStyle(palette.ink.opacity(0.2))
                }
            }
        }
        .clipped()
    }
}

struct PrimaryButton: View {
    let title: String
    let palette: SeasonPalette
    var filled = true
    var disabled = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .foregroundStyle(filled ? palette.onAccent : palette.ink)
                .background(filled ? palette.ink : palette.surface)
                .overlay(Rectangle().stroke(palette.line, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .opacity(disabled ? 0.45 : 1)
        .disabled(disabled)
    }
}

struct SoftField: View {
    let palette: SeasonPalette

    var body: some View {
        Rectangle()
            .fill(palette.surface)
            .overlay(Rectangle().stroke(palette.line.opacity(0.5), lineWidth: 1))
    }
}
