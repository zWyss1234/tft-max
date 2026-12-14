import SwiftUI
import TFTMaxCore

/// Plateau TFT 4 rangs × 7 hexagones. Rang 1 = devant (en haut, côté adversaire).
/// Les rangs pairs sont décalés d'un demi-hexagone, comme dans le jeu.
struct BoardView: View {
    @Environment(Store.self) var store
    let units: [TFTMaxCore.Unit]
    private let gap: CGFloat = 3
    /// Place sous chaque rang pour le nom du champion.
    private let label: CGFloat = 12

    var body: some View {
        GeometryReader { geo in
            // 7,5 hexagones (décalage des rangs pairs) + 6,5 espaces doivent tenir dans la largeur.
            let w = min((geo.size.width - gap * 6.5) / 7.5, 46)
            let used = w * 7.5 + gap * 6.5
            let h = w * 1.1547 // hexagone régulier, pointe en haut
            VStack(alignment: .leading, spacing: -h * 0.25 + gap + label) {
                ForEach(1...4, id: \.self) { row in
                    HStack(spacing: gap) {
                        ForEach(1...7, id: \.self) { col in hex(row: row, col: col, w: w, h: h) }
                    }
                    .offset(x: row.isMultiple(of: 2) ? (w + gap) / 2 : 0)
                }
            }
            .padding(.leading, max(0, (geo.size.width - used) / 2))
            .frame(width: geo.size.width, alignment: .leading)
        }
        .frame(height: boardHeight)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Plateau de placement")
    }

    // Hauteur pour la largeur max d'un panneau de 380 pt ; le GeometryReader réduit au besoin.
    private var boardHeight: CGFloat {
        let h = 46 * 1.1547
        return h * 4 - (h * 0.25 - gap - label) * 3 + label
    }

    func hex(row: Int, col: Int, w: CGFloat, h: CGFloat) -> some View {
        let unit = units.first { $0.row == row && $0.col == col }
        return ZStack {
            Hexagon().fill(row <= 2 ? Color.white.opacity(0.06) : Color.white.opacity(0.04))
            Hexagon().stroke(Color.white.opacity(unit == nil ? 0.10 : 0.0), lineWidth: 1)
            if let unit {
                ChampionIcon(id: unit.champion, size: w * 0.7, carry: unit.carry, round: true)
                    .overlay(alignment: .bottom) {
                        // Objets sur le champion, comme dans le jeu.
                        if !unit.items.isEmpty {
                            HStack(spacing: 1) {
                                ForEach(Array(unit.items.enumerated()), id: \.offset) { _, item in
                                    ItemIcon(id: item, size: w * 0.27)
                                }
                            }
                            .padding(1)
                            .background(.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 3, style: .continuous))
                            .offset(y: w * 0.2)
                        }
                    }
                    .offset(y: -h * 0.06)
            }
        }
        .frame(width: w, height: h)
        .overlay(alignment: .bottom) {
            if let unit {
                Text(store.catalog.championName(unit.champion))
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(unit.carry ? Theme.carry : .white.opacity(0.85))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(width: w + gap * 2)
                    .offset(y: label - 1)
            }
        }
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
