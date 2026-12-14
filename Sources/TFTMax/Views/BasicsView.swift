import SwiftUI

/// Repères généraux, fixes : aucun calcul à partir de la partie (règle Riot).
struct BasicsView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                block("Économie", [
                    "Intérêts : +1 PO par tranche de 10 PO, jusqu'à +5 PO à 50 PO.",
                    "Au-dessus de 50 PO, l'or en plus ne rapporte rien : dépense-le.",
                    "Les séries de victoires ou de défaites donnent de l'or en plus : une série tient mieux qu'un board moyen.",
                    "Garde tes PV : chaque palier de PV perdu réduit ta marge pour rouler plus tard.",
                ])
                block("Niveaux (rythme standard)", [
                    "Niv. 4 au 2-1 · niv. 5 au 2-5 · niv. 6 au 3-2.",
                    "Niv. 7 au 3-5 ou 4-1 · niv. 8 au 4-2 ou 4-5.",
                    "Niv. 9 en fin de partie, quand ton board de niv. 8 est stable.",
                    "Une compo reroll reste au niveau de ses unités clés et roule au-dessus de 50 PO.",
                ])
                block("Quand rouler", [
                    "Reroll : roule l'or au-dessus de 50 PO jusqu'aux 3★ des unités clés.",
                    "Fast 8 : économise jusqu'au niv. 8, puis roule pour les unités à 4 PO.",
                    "PV bas (< 40) : stabilise d'abord, même si ça coûte des intérêts.",
                ])
                block("Objets", [
                    "Fais un objet tank tôt : il sert à toutes les compos.",
                    "Ne verrouille pas ton carry sur un seul objet : prends la compo qui va avec tes composants.",
                ])
                Text("Repères classiques, qui peuvent bouger d'un set à l'autre. Pas de conseil calculé sur ta partie (règles Riot).")
                    .font(.caption2).foregroundStyle(.secondary)
            }
            .padding(12)
        }
    }

    func block(_ title: String, _ lines: [String]) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title.uppercased()).font(.caption2.weight(.bold)).foregroundStyle(.secondary)
            ForEach(lines, id: \.self) { Text("• \($0)").font(.caption).fixedSize(horizontal: false, vertical: true) }
        }
    }
}
