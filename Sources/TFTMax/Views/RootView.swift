import SwiftUI
import TFTMaxCore

struct RootView: View {
    @Environment(Store.self) var store
    @State private var tab = 0
    @State private var path: [Comp] = []

    var body: some View {
        VStack(spacing: 0) {
            header
            Picker("", selection: $tab) {
                Text("Compos").tag(0)
                Text("Bases").tag(1)
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .padding(.horizontal, 12)
            .padding(.bottom, 8)

            if tab == 0 {
                NavigationStack(path: $path) {
                    CompListView()
                        .navigationDestination(for: Comp.self) { CompDetailView(comp: $0) }
                }
            } else {
                BasicsView()
            }
        }
        .frame(minWidth: 320, minHeight: 360)
        .task(id: store.file?.comps.count) {
            let env = ProcessInfo.processInfo.environment
            if let q = env["TFTMAX_TAB"], q == "bases" { tab = 1 }
            if let id = env["TFTMAX_OPEN"], let c = store.file?.comps.first(where: { $0.id == id }) { path = [c] }
        }
        .preferredColorScheme(.dark)
    }

    var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("TFT Max").font(.headline)
                Spacer()
                if let f = store.file {
                    Text("Set \(f.set) · patch \(f.patch)")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            if let f = store.file {
                Text("Compos mises à jour le \(Self.frenchDate(f.updated))")
                    .font(.caption2).foregroundStyle(.secondary)
            }
            if let e = store.error {
                Label(e, systemImage: "exclamationmark.triangle.fill")
                    .font(.caption).foregroundStyle(.orange)
            }
            if let i = store.info {
                Text(i).font(.caption2).foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 12)
        .padding(.top, 28) // sous la barre de titre transparente
        .padding(.bottom, 8)
    }

    static func frenchDate(_ iso: String) -> String {
        let p = iso.split(separator: "-")
        return p.count == 3 ? "\(p[2])/\(p[1])/\(p[0])" : iso
    }
}
