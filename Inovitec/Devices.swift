import SwiftUI

// MARK: - Catalogue des appareils

struct Device: Identifiable, Equatable {
    let name: String
    let icon: String
    let subtitle: String
    let tint: Color
    let gradient: LinearGradient
    var id: String { name }

    static func == (a: Device, b: Device) -> Bool { a.name == b.name }

    private static let blue  = Color(light: Color(hex: 0x0B3D8F), dark: Color(hex: 0x8DBBFF))
    private static let red   = Color(light: Color(hex: 0xC62828), dark: Color(hex: 0xFF9A9A))
    private static let green = Color(light: Color(hex: 0x1B6E3F), dark: Color(hex: 0xA8E6BD))
    private static let amber = Color(light: Color(hex: 0xB45309), dark: Color(hex: 0xFBD85D))

    static let catalog: [Device] = [
        Device(name: "Vitalis", icon: "drop.fill", subtitle: "Minéraux · Connecté", tint: blue, gradient: Theme.mineralsGradient),
        Device(name: "AquaSync", icon: "waterbottle.fill", subtitle: "389 ml restants", tint: red, gradient: Theme.drinkGradient),
        Device(name: "Adapta", icon: "thermometer.medium", subtitle: "21 °C", tint: blue, gradient: Theme.heatGradient),
        Device(name: "HealUp", icon: "bandage.fill", subtitle: "Guérison : 12 jours", tint: amber, gradient: Theme.sunGradient),
        Device(name: "InoFork", icon: "fork.knife", subtitle: "Repas : 18 min", tint: green, gradient: Theme.limeGradient),
        Device(name: "Vitalis Kids", icon: "drop.fill", subtitle: "Enfant · Connecté", tint: blue, gradient: Theme.mineralsGradient),
        Device(name: "AquaSync Kids", icon: "waterbottle.fill", subtitle: "Enfant · 250 ml", tint: red, gradient: Theme.drinkGradient),
        Device(name: "InoFork Kids", icon: "fork.knife", subtitle: "Enfant · Connecté", tint: green, gradient: Theme.limeGradient),
        Device(name: "HealUp Kids", icon: "bandage.fill", subtitle: "Enfant · Connecté", tint: amber, gradient: Theme.sunGradient),
        Device(name: "MemoPen", icon: "pencil", subtitle: "3 notes", tint: blue, gradient: Theme.heatGradient),
        Device(name: "SkyRead", icon: "eye.fill", subtitle: "Prêt à lire", tint: green, gradient: Theme.mineralsGradient),
        Device(name: "SunShell", icon: "sun.max.fill", subtitle: "UV : modéré", tint: amber, gradient: Theme.sunGradient)
    ]

    // Liste enregistrée sous forme de texte : "Vitalis|AquaSync"
    static func added(from raw: String) -> [Device] {
        let names = raw.split(separator: "|").map(String.init)
        return names.compactMap { n in catalog.first { $0.name == n } }
    }
    static func adding(_ d: Device, to raw: String) -> String {
        var names = raw.split(separator: "|").map(String.init)
        if !names.contains(d.name) { names.append(d.name) }
        return names.joined(separator: "|")
    }
    static func removing(_ d: Device, from raw: String) -> String {
        raw.split(separator: "|").map(String.init).filter { $0 != d.name }.joined(separator: "|")
    }
}

// MARK: - Liste des appareils à ajouter

struct AddDeviceView: View {
    @Binding var addedRaw: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(Device.catalog) { d in
                        let already = Device.added(from: addedRaw).contains(d)
                        if already {
                            row(d, already: true)
                        } else {
                            NavigationLink {
                                PairingView(device: d) {
                                    addedRaw = Device.adding(d, to: addedRaw)
                                    dismiss()
                                }
                            } label: { row(d, already: false) }
                            .buttonStyle(CardButtonStyle())
                        }
                    }
                }
                .padding(16)
            }
            .background(Theme.background)
            .navigationTitle("Ajouter un appareil")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { Button("Fermer") { dismiss() } }
            }
        }
    }

    private func row(_ d: Device, already: Bool) -> some View {
        HStack(spacing: 14) {
            ZStack {
                Circle().fill(d.tint.opacity(0.2)).frame(width: 46, height: 46)
                Image(systemName: d.icon).foregroundStyle(d.tint)
            }
            Text(d.name).font(.headline).foregroundStyle(.primary)
            Spacer()
            if already {
                Label("Ajouté", systemImage: "checkmark.circle.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.accent)
            } else {
                Image(systemName: "chevron.right").font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .background(d.gradient, in: RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.10), radius: 5, y: 3)
        .opacity(already ? 0.6 : 1)
    }
}

// MARK: - Animation de reconnaissance Bluetooth

struct BluetoothRune: Shape {
    func path(in rect: CGRect) -> Path {
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + rect.width * x, y: rect.minY + rect.height * y)
        }
        var path = Path()
        path.move(to: p(0.15, 0.28))
        path.addLine(to: p(0.85, 0.72))
        path.addLine(to: p(0.5, 1.0))
        path.addLine(to: p(0.5, 0.0))
        path.addLine(to: p(0.85, 0.28))
        path.addLine(to: p(0.15, 0.72))
        return path
    }
}

struct PairingView: View {
    let device: Device
    let onDone: () -> Void

    @State private var pulse = false
    @State private var phase = 0   // 0 recherche, 1 détecté, 2 connecté
    @State private var finished = false

    private var title: String {
        switch phase {
        case 0: return "Recherche de \(device.name)…"
        case 1: return "Appareil détecté"
        default: return "\(device.name) connecté"
        }
    }

    var body: some View {
        VStack(spacing: 26) {
            Spacer()
            ZStack {
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .stroke(Theme.accent.opacity(0.5), lineWidth: 3)
                        .frame(width: 220, height: 220)
                        .scaleEffect(pulse ? 1.3 : 0.4)
                        .opacity(pulse ? 0 : 1)
                        .animation(.easeOut(duration: 2.1).repeatForever(autoreverses: false).delay(Double(i) * 0.7),
                                   value: pulse)
                }
                Circle()
                    .fill(phase == 2 ? AnyShapeStyle(Color.green) : AnyShapeStyle(Theme.barGradient))
                    .frame(width: 120, height: 120)
                    .shadow(color: Theme.accent.opacity(0.4), radius: 12, y: 5)
                if phase == 2 {
                    Image(systemName: "checkmark")
                        .font(.system(size: 50, weight: .bold))
                        .foregroundStyle(.white)
                } else {
                    BluetoothRune()
                        .stroke(Color.white, style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round))
                        .frame(width: 40, height: 60)
                }
            }
            .frame(height: 260)

            VStack(spacing: 8) {
                Text(title).font(.title2.bold()).foregroundStyle(.primary)
                Text(phase == 0 ? "Approchez l'appareil de votre téléphone" : device.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .multilineTextAlignment(.center)

            Spacer()

            Button { finish() } label: {
                Text("Passer")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Theme.barGradient, in: Capsule())
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 30)
        }
        .frame(maxWidth: .infinity)
        .background(Theme.background)
        .navigationTitle(device.name)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { pulse = true }
        .task {
            do {
                try await Task.sleep(nanoseconds: 2_500_000_000)
                withAnimation { phase = 1 }
                try await Task.sleep(nanoseconds: 1_500_000_000)
                withAnimation { phase = 2 }
                try await Task.sleep(nanoseconds: 1_000_000_000)
                finish()
            } catch {}
        }
    }

    private func finish() {
        guard !finished else { return }
        finished = true
        onDone()
    }
}
