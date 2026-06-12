import PixelCatAssistantCore
import SwiftUI

struct PixelCatView: View {
    var frame: CatFrame
    var facing: Facing
    var scale: Double
    var skin: CatSkin
    var highlighted: Bool

    private var sprite: [String] {
        Self.sprites[frame] ?? Self.sprites[.idle]!
    }

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(sprite.enumerated()), id: \.offset) { y, row in
                HStack(spacing: 0) {
                    ForEach(Array(row.enumerated()), id: \.offset) { x, char in
                        Rectangle()
                            .fill(color(for: char, x: x, y: y))
                            .frame(width: scale, height: scale)
                    }
                }
            }
        }
        .scaleEffect(x: facing == .left ? -1 : 1, y: 1)
        .shadow(color: .black.opacity(0.35), radius: 0, x: 4, y: 5)
        .accessibilityLabel("Pixel cat assistant")
    }

    private func color(for char: Character, x: Int, y: Int) -> Color {
        if char == "." { return .clear }
        if char == "p" { return Color(red: 0.96, green: 0.45, blue: 0.71) }

        if char == "e", highlighted {
            switch skin {
            case .white: return Color(red: 0.23, green: 0.51, blue: 0.96)
            case .orange: return Color(red: 0.13, green: 0.77, blue: 0.37)
            case .grey, .cow, .black: return Color(red: 0.96, green: 0.45, blue: 0.71)
            }
        }

        switch skin {
        case .black:
            return defaultBlackColor(for: char)
        case .white:
            if char == "b" { return .white }
            if char == "w" || char == "e" { return .black }
        case .orange:
            if char == "b" { return Color(red: 0.98, green: 0.57, blue: 0.24) }
            if char == "w" { return Color(red: 0.76, green: 0.25, blue: 0.05) }
            if char == "e" { return Color(red: 0.47, green: 0.21, blue: 0.06) }
        case .grey:
            if char == "b" { return Color(red: 0.61, green: 0.64, blue: 0.69) }
            if char == "w" { return Color(red: 0.29, green: 0.33, blue: 0.39) }
            if char == "e" { return Color(red: 0.23, green: 0.51, blue: 0.96) }
        case .cow:
            if char == "b" { return cowSpotColor(x: x, y: y) }
            if char == "w" { return .black }
            if char == "e" { return Color(red: 0.92, green: 0.70, blue: 0.03) }
        }

        return .clear
    }

    private func defaultBlackColor(for char: Character) -> Color {
        switch char {
        case "b": return Color(red: 0.09, green: 0.09, blue: 0.09)
        case "w": return .black
        case "e": return Color(red: 0.05, green: 0.65, blue: 0.91)
        default: return .clear
        }
    }

    private func cowSpotColor(x: Int, y: Int) -> Color {
        let patch = ((x / 4) + (y / 3)).isMultiple(of: 2)
        let bodySpot = (y == 7 && (5...8).contains(x)) || (y == 8 && (5...9).contains(x))
        return patch || bodySpot ? .white : Color(red: 0.09, green: 0.09, blue: 0.09)
    }

    private static let sprites: [CatFrame: [String]] = [
        .idle: [
            ".......ww...ww..",
            "......wbww.wbww.",
            ".....wbbbbwbbbbw",
            ".....wbbbbbbbbbw",
            ".....wbweebweebw",
            "..ww.wbbbbbbbbbw",
            ".wbww.wwwwwwww..",
            ".wbwbbbbbbbbbw..",
            "..wbbbbbbbbbbbw.",
            "...wwwwwwwwwwww.",
            "....w.w....w.w..",
            "....www....www.."
        ],
        .idleBlink: [
            ".......ww...ww..",
            "......wbww.wbww.",
            ".....wbbbbwbbbbw",
            ".....wbbbbbbbbbw",
            ".....wbwwwwwwbbw",
            "..ww.wbbbbbbbbbw",
            ".wbww.wwwwwwww..",
            ".wbwbbbbbbbbbw..",
            "..wbbbbbbbbbbbw.",
            "...wwwwwwwwwwww.",
            "....w.w....w.w..",
            "....www....www.."
        ],
        .walk1: [
            ".......ww...ww..",
            "......wbww.wbww.",
            ".....wbbbbwbbbbw",
            ".....wbbbbbbbbbw",
            ".....wbweebweebw",
            "..ww.wbbbbbbbbbw",
            ".wbww.wwwwwwww..",
            ".wbwbbbbbbbbbw..",
            "..wbbbbbbbbbbbw.",
            "...wwwwwwwwwwww.",
            ".....ww.....ww..",
            ".....ww.....ww.."
        ],
        .walk2: [
            "........ww...ww.",
            ".......wbww.wbww",
            "......wbbbbwbbbw",
            "......wbbbbbbbbw",
            "......wbweebweew",
            "...ww.wbbbbbbbbw",
            "..wbww.wwwwwwww.",
            "..wbwbbbbbbbbbw.",
            "...wbbbbbbbbbbbw",
            "....wwwwwwwwwwww",
            ".....w.w....w.w.",
            ".....w.w....w.w."
        ],
        .meltSleep: [
            "................",
            "................",
            ".......ww...ww..",
            "......wbww.wbww.",
            ".....wbbbbwbbbbw",
            ".....wwwwwwwwwbw",
            "....wbbbbbbbbbbw",
            "...wbbbbbbbbbbbbw",
            "..wbbbbbbbbbbbbbbw",
            ".wwwwwwwwwwwwwwwwww",
            ".wwwwwwwwwwwwwwwww.",
            "..................."
        ],
        .meltSleepTail: [
            "................",
            "................",
            ".......ww...ww..",
            "......wbww.wbww.",
            ".....wbbbbwbbbbw",
            ".....wwwwwwwwwbw",
            "....wbbbbbbbbbbww.",
            "...wbbbbbbbbbbbbww",
            "..wbbbbbbbbbbbbbbw",
            ".wwwwwwwwwwwwwwwwww",
            ".wwwwwwwwwwwwwwwww.",
            "..................."
        ],
        .meltEyes: [
            "................",
            "................",
            ".......ww...ww..",
            "......wbww.wbww.",
            ".....wbbbbwbbbbw",
            ".....wweewweewbw",
            "....wbbbbbbbbbbw",
            "...wbbbbbbbbbbbbw",
            "..wbbbbbbbbbbbbbbw",
            ".wwwwwwwwwwwwwwwwww",
            ".wwwwwwwwwwwwwwwww.",
            "..................."
        ]
    ]
}
