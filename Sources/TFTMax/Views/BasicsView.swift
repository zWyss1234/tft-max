import SwiftUI

/// Repères généraux, fixes : aucun calcul à partir de la partie (règle Riot).
struct BasicsView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Space.xl) {
                block("Économie", "dollarsign.circle", [
                    "Intérêts : +1 PO par tranche de 10 PO, jusqu'à +5 PO à 50 PO.",
                    "Au-dessus de 50 PO, l'or en plus ne rapporte rien : dépense-le.",
                    "Les séries de victoires ou de défaites donnent de l'or en plus : une série tient mieux qu'un board moyen.",
                    "Garde tes PV : chaque palier de PV perdu réduit ta marge pour rouler plus tard.",
                ])
                levels
                block("Quand rouler", "arrow.triangle.2.circlepath", [
                    "Reroll : roule l'or au-dessus de 50 PO jusqu'aux 3 étoiles des unités clés.",
                    "Niveau 8 rapide : économise jusqu'au niv. 8, puis roule pour les unités à 4 PO.",
                    "PV bas (moins de 40) : stabilise d'abord, même si ça coûte des intérêts.",
                ])
                block("Objets", "shield.lefthalf.filled", [
                    "Fais un objet tank tôt : il sert à toutes les compos.",
                    "Ne verrouille pas ton carry sur un seul objet : prends la compo qui va avec tes composants.",
                ])
                Text("Repères classiques, qui peuvent bouger d'un set à l'autre. Aucun conseil calculé sur ta partie (règles Riot).\n\nTFT Max n'est ni approuvé ni soutenu par Riot Games et ne reflète pas l'avis de Riot Games ni de quiconque ayant participé à la production ou à la gestion de leurs propriétés. Riot Games et Teamfight Tactics sont des marques de Riot Games, Inc.")
                    .font(.system(size: 10))
                    .foregroundStyle(Theme.tertiaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Theme.Space.m)
            .padding(.top, Theme.Space.s)
            .padding(.bottom, Theme.Space.xl)
        }
        .scrollIndicators(.never)
    }

    /// Rythme standard sous forme de tableau étape → niveau, lisible d'un coup d'œil.
    var levels: some View {
        let steps: [(String, String)] = [
            ("2-1", "4"), ("2-5", "5"), ("3-2", "6"), ("3-5 / 4-1", "7"), ("4-2 / 4-5", "8"), ("Fin de partie", "9"),
        ]
        return VStack(alignment: .leading, spacing: Theme.Space.s) {
            header("Niveaux · rythme standard", "chart.bar.fill")
            VStack(spacing: 0) {
                ForEach(Array(steps.enumerated()), id: \.offset) { i, s in
                    HStack {
                        Text(s.0.first?.isNumber == true ? "Étape \(s.0)" : s.0).font(.system(size: 12).monospacedDigit())
                            .foregroundStyle(.white.opacity(0.88))
                        Spacer()
                        Text("Niv. \(s.1)").font(.system(size: 12, weight: .semibold).monospacedDigit())
                    }
                    .padding(.horizontal, Theme.Space.m)
                    .padding(.vertical, 7)
                    .background(i.isMultiple(of: 2) ? Theme.surface : .clear)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(Theme.hairline, lineWidth: 1))
            BulletRow(text: "Une compo reroll reste au niveau de ses unités clés et roule au-dessus de 50 PO.")
        }
    }

    func header(_ title: String, _ symbol: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: symbol).font(.system(size: 11)).foregroundStyle(Theme.secondaryText)
            Text(title).font(.system(size: 13, weight: .semibold))
        }
    }

    func block(_ title: String, _ symbol: String, _ lines: [String]) -> some View {
        VStack(alignment: .leading, spacing: Theme.Space.s) {
            header(title, symbol)
            VStack(alignment: .leading, spacing: 6) {
                ForEach(lines, id: \.self) { BulletRow(text: $0) }
            }
        }
    }
}
