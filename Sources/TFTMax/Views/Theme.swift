import SwiftUI
import TFTMaxCore

/// Valeurs partagées de l'interface : espacements, couleurs de coût et de tier, surfaces.
enum Theme {
    enum Space {
        static let xs: CGFloat = 4
        static let s: CGFloat = 8
        static let m: CGFloat = 12
        static let l: CGFloat = 16
        static let xl: CGFloat = 24
    }

    /// Or du carry (étoile, bordure, étiquette).
    static let carry = Color(red: 0.98, green: 0.80, blue: 0.33)
    /// Voile sombre sur le flou, pour rester lisible au-dessus d'une scène de jeu claire.
    static let veil = Color.black.opacity(0.42)
    static let surface = Color.white.opacity(0.055)
    static let surfaceHover = Color.white.opacity(0.10)
    static let hairline = Color.white.opacity(0.09)
    static let secondaryText = Color.white.opacity(0.62)
    static let tertiaryText = Color.white.opacity(0.45)

    static func cost(_ cost: Int?) -> Color {
        switch cost {
        case 1: Color(red: 0.62, green: 0.64, blue: 0.68)
        case 2: Color(red: 0.27, green: 0.78, blue: 0.45)
        case 3: Color(red: 0.25, green: 0.58, blue: 0.98)
        case 4: Color(red: 0.74, green: 0.42, blue: 0.98)
        case 5: Color(red: 0.98, green: 0.76, blue: 0.25)
        default: Color.white.opacity(0.3)
        }
    }

    static func tier(_ tier: Tier) -> Color {
        switch tier {
        case .S: Color(red: 1.00, green: 0.45, blue: 0.42)
        case .A: Color(red: 1.00, green: 0.70, blue: 0.36)
        case .B: Color(red: 0.98, green: 0.88, blue: 0.42)
        case .C: Color(red: 0.58, green: 0.86, blue: 0.50)
        }
    }
}

/// Titre de section : petites capitales, discret, avec un accessoire optionnel à droite.
struct SectionTitle<Accessory: View>: View {
    let title: String
    @ViewBuilder var accessory: Accessory

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title.uppercased())
                .font(.system(size: 10, weight: .bold))
                .tracking(0.6)
                .foregroundStyle(Theme.tertiaryText)
            Spacer()
            accessory
        }
    }
}

extension SectionTitle where Accessory == EmptyView {
    init(_ title: String) { self.title = title; self.accessory = EmptyView() }
}

/// Ligne à puce avec retrait suspendu (le texte qui passe à la ligne reste aligné).
struct BulletRow: View {
    let text: String
    var symbol: String? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Space.s) {
            if let symbol {
                Image(systemName: symbol)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(Theme.secondaryText)
                    .frame(width: 12)
            } else {
                Circle().fill(Theme.tertiaryText).frame(width: 4, height: 4)
                    .frame(width: 12)
                    .alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + 4 }
            }
            Text(text)
                .font(.system(size: 12))
                .foregroundStyle(.white.opacity(0.88))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
