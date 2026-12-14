import SwiftUI
import TFTMaxCore

/// Plateau TFT 4 rangs × 7 hexagones. Rang 1 = devant (en haut, côté adversaire).
struct BoardView: View {
    let units: [TFTMaxCore.Unit]

    var body: some View {
        GeometryReader { geo in
            let cell = min(geo.size.width / 7.5, 44)
            VStack(alignment: .leading, spacing: -cell * 0.12) {
                ForEach(1...4, id: \.self) { row in
                    HStack(spacing: 2) {
                        ForEach(1...7, id: \.self) { col in
                            hex(row: row, col: col, size: cell)
                        }
                    }
                    .offset(x: row.isMultiple(of: 2) ? cell / 2 : 0)
                }
            }
        }
        .frame(height: 190)
        .overlay(alignment: .topTrailing) {
            Text("devant ↑").font(.system(size: 9)).foregroundStyle(.secondary)
        }
    }

    func hex(row: Int, col: Int, size: CGFloat) -> some View {
        let unit = units.first { $0.row == row && $0.col == col }
        return ZStack {
            Hexagon().fill(Color.white.opacity(0.07))
            Hexagon().stroke(Color.white.opacity(0.15), lineWidth: 1)
            if let unit {
                ChampionIcon(id: unit.champion, size: size * 0.72)
                    .clipShape(Circle())
                    .overlay(alignment: .bottom) {
                        if unit.carry { Image(systemName: "star.fill").font(.system(size: 8)).foregroundStyle(.yellow) }
                    }
            }
        }
        .frame(width: size, height: size * 1.06)
    }
}

struct Hexagon: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let w = r.width, h = r.height
        p.move(to: CGPoint(x: w / 2, y: 0))
        p.addLine(to: CGPoint(x: w, y: h * 0.25))
        p.addLine(to: CGPoint(x: w, y: h * 0.75))
        p.addLine(to: CGPoint(x: w / 2, y: h))
        p.addLine(to: CGPoint(x: 0, y: h * 0.75))
        p.addLine(to: CGPoint(x: 0, y: h * 0.25))
        p.closeSubpath()
        return p
    }
}
