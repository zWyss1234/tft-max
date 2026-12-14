import AppKit
import SwiftUI
import TFTMaxCore

/// Copie le code du planificateur d'équipe : collé dans TFT, les champions de la compo
/// sont surlignés dans le shop (fonction officielle du jeu).
struct CopyToGameButton: View {
    @Environment(Store.self) var store
    let comp: Comp
    @State private var copied = false

    var body: some View {
        let code = store.file.flatMap { TeamCode.make(units: comp.units, codes: store.plannerCodes, set: $0.set) }
        VStack(alignment: .leading, spacing: 6) {
            Button {
                guard let code else { return }
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(code, forType: .string)
                withAnimation(.easeOut(duration: 0.15)) { copied = true }
                Task {
                    try? await Task.sleep(for: .seconds(4))
                    withAnimation(.easeOut(duration: 0.2)) { copied = false }
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: copied ? "checkmark" : "doc.on.doc")
                        .font(.system(size: 11, weight: .bold))
                    Text(copied ? "Code copié" : "Copier pour TFT")
                        .font(.system(size: 12, weight: .semibold))
                }
                .foregroundStyle(code == nil ? Theme.tertiaryText : .black.opacity(0.85))
                .padding(.horizontal, Theme.Space.m)
                .frame(height: 28)
                .frame(maxWidth: .infinity)
                .background(
                    code == nil ? AnyShapeStyle(Theme.surface) : AnyShapeStyle(copied ? Color.green.opacity(0.85) : Theme.carry),
                    in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                )
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(code == nil)
            .help(code == nil
                  ? "Riot n'a pas encore publié les codes du planificateur pour ce set."
                  : "Copie le code du planificateur d'équipe de TFT")

            Text(code == nil
                 ? "Bientôt : Riot n'a pas encore publié les codes du Set \(store.file?.set ?? 0). Le bouton s'activera seul dès leur sortie."
                 : copied
                 ? "Dans TFT : ouvre le planificateur d'équipe, puis colle le code (⌘V). Les champions seront surlignés dans ton shop."
                 : "Colle-le dans le planificateur d'équipe de TFT pour surligner ces champions dans ton shop.")
                .font(.system(size: 10))
                .foregroundStyle(Theme.tertiaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
