import SwiftUI

// Vitalis page, opened from the "Vitalis" shortcut. Uses the app theme.

private extension View {
    func chipCard() -> some View {
        self
            .background(RoundedRectangle(cornerRadius: 20)
                .fill(Color(light: .white, dark: Color(hex: 0x1c2226))))
            .shadow(color: .black.opacity(0.10), radius: 6, y: 3)
    }
}

private struct ChipEntry { let time: String; let title: String; let value: String }

struct ChipView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var tab = 0
    @State private var pulse = false
    @State private var alerts = true
    @State private var autoMeasure = true

    var body: some View {
        VStack(spacing: 0) {
            topBar
            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    if tab == 0 { homeContent }
                    else if tab == 1 { historyContent }
                    else { settingsContent }
                }
                .padding(.horizontal, 16)
                .padding(.top, 18)
                .padding(.bottom, 20)
            }
            tabBar
        }
        .background(Theme.background)
        .ignoresSafeArea(edges: .top)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) { pulse = true }
        }
    }

    // MARK: Top bar

    private var topBar: some View {
        ZStack {
            HStack(spacing: 14) {
                HStack(spacing: 3) {
                    ForEach(Array([14.0, 26.0, 18.0, 32.0, 12.0].enumerated()), id: \.offset) { _, h in
                        Capsule().fill(Color.white.opacity(0.9)).frame(width: 2, height: CGFloat(h))
                    }
                }
                Text("INOVITEC")
                    .font(.system(size: 22, weight: .light))
                    .tracking(6)
                    .foregroundStyle(.white)
            }
            HStack {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(width: 40, height: 40)
                        .background(Circle().fill(Color.white.opacity(0.25)))
                }
                Spacer()
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 58)
        .padding(.bottom, 20)
        .frame(maxWidth: .infinity)
        .background(
            Theme.headerGradient
                .clipShape(RoundedCorner(radius: 30, corners: [.bottomLeft, .bottomRight]))
                .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
        )
    }

    // MARK: Accueil

    private var homeContent: some View {
        VStack(spacing: 12) {
            HStack(spacing: 18) {
                iconCircle("waveform.path.ecg", tint: Theme.forest, size: 64, scaled: true)
                VStack(alignment: .leading, spacing: 4) {
                    Text("État de santé").font(.title3).foregroundStyle(.primary)
                    Text("Normal").font(.title3.weight(.semibold)).foregroundStyle(Theme.accent)
                }
                Spacer()
            }
            .padding(16)
            .background(Theme.mineralsGradient, in: RoundedRectangle(cornerRadius: 20))
            .shadow(color: .black.opacity(0.10), radius: 6, y: 3)

            metric(icon: "thermometer.medium", tint: Theme.sun, title: "Température", value: "36,6 °C", status: "Normal")
            metric(icon: "heart", tint: Theme.roseBar, title: "Fréquence cardiaque", value: "72 bpm", status: "Normal")
            metric(icon: "lungs.fill", tint: Theme.cyanInk, title: "Oxygène (SpO₂)", value: "98 %", status: "Normal")
            metric(icon: "microbe", tint: Theme.lime, title: "Aucune infection détectée", value: "Analyse en cours...", status: nil, boldTitle: true)
            metric(icon: "heart.circle", tint: Theme.sage, title: "Aucune anomalie détectée", value: "Tout est stable", status: nil, boldTitle: true)
        }
    }

    private func iconCircle(_ name: String, tint: Color, size: CGFloat, scaled: Bool = false) -> some View {
        ZStack {
            Circle().fill(tint.opacity(0.28))
            Image(systemName: name)
                .font(.system(size: size * 0.42))
                .foregroundStyle(tint)
                .scaleEffect(scaled && pulse ? 1.12 : 1)
        }
        .frame(width: size, height: size)
    }

    private func metric(icon: String, tint: Color, title: String, value: String, status: String?, boldTitle: Bool = false) -> some View {
        HStack(spacing: 14) {
            iconCircle(icon, tint: tint, size: 46)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(boldTitle ? .semibold : .regular))
                    .foregroundStyle(.primary)
                Text(value).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            if let status {
                Text(status).font(.caption.weight(.semibold)).foregroundStyle(Theme.accent)
            }
        }
        .padding(14)
        .chipCard()
    }

    // MARK: Historique

    private var historyContent: some View {
        let today = [
            ChipEntry(time: "09:41", title: "Fréquence cardiaque", value: "72 bpm"),
            ChipEntry(time: "09:30", title: "Température", value: "36,6 °C"),
            ChipEntry(time: "09:15", title: "Oxygène (SpO₂)", value: "98 %"),
            ChipEntry(time: "08:50", title: "Analyse d'infection", value: "Aucune")
        ]
        let yesterday = [
            ChipEntry(time: "21:10", title: "Fréquence cardiaque", value: "68 bpm"),
            ChipEntry(time: "18:35", title: "Température", value: "36,8 °C"),
            ChipEntry(time: "12:20", title: "Oxygène (SpO₂)", value: "97 %")
        ]
        return VStack(spacing: 12) {
            sectionTitle("Aujourd'hui")
            ForEach(Array(today.enumerated()), id: \.offset) { _, e in historyRow(e) }
            sectionTitle("Hier")
            ForEach(Array(yesterday.enumerated()), id: \.offset) { _, e in historyRow(e) }
        }
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.footnote.weight(.semibold))
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 6)
    }

    private func historyRow(_ e: ChipEntry) -> some View {
        HStack(spacing: 14) {
            Text(e.time)
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
                .frame(width: 44, alignment: .leading)
            Text(e.title).font(.subheadline).foregroundStyle(.primary)
            Spacer()
            Text(e.value).font(.subheadline.weight(.semibold)).foregroundStyle(Theme.accent)
        }
        .padding(14)
        .chipCard()
    }

    // MARK: Paramètres

    private var settingsContent: some View {
        VStack(spacing: 12) {
            settingRow(icon: "cpu", tint: Theme.forest, title: "Puce connectée", detail: "Inovitec Chip · A1B2")
            settingRow(icon: "battery.75", tint: Theme.lime, title: "Batterie de la puce", detail: "87 %")
            toggleRow(icon: "bell.fill", tint: Theme.sun, title: "Alertes de santé", isOn: $alerts)
            toggleRow(icon: "timer", tint: Theme.cyanInk, title: "Mesure automatique", isOn: $autoMeasure)
            settingRow(icon: "clock.arrow.circlepath", tint: Theme.roseBar, title: "Fréquence des mesures", detail: "Toutes les 15 min")
            settingRow(icon: "arrow.triangle.2.circlepath", tint: Theme.sage, title: "Synchroniser maintenant", detail: "")
        }
    }

    private func settingRow(icon: String, tint: Color, title: String, detail: String) -> some View {
        Button {} label: {
            HStack(spacing: 14) {
                iconCircle(icon, tint: tint, size: 42)
                Text(title).font(.subheadline).foregroundStyle(.primary)
                Spacer()
                if !detail.isEmpty {
                    Text(detail).font(.caption).foregroundStyle(.secondary)
                }
                Image(systemName: "chevron.right").font(.caption).foregroundStyle(.secondary)
            }
            .padding(14)
            .chipCard()
        }
    }

    private func toggleRow(icon: String, tint: Color, title: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: 14) {
            iconCircle(icon, tint: tint, size: 42)
            Text(title).font(.subheadline).foregroundStyle(.primary)
            Spacer()
            Toggle("", isOn: isOn).labelsHidden().tint(Theme.accent)
        }
        .padding(14)
        .chipCard()
    }

    // MARK: Tab bar

    private var tabBar: some View {
        HStack(spacing: 0) {
            tabItem(0, "house.fill", "Accueil")
            tabItem(1, "clock", "Historique")
            tabItem(2, "gearshape", "Paramètres")
        }
        .padding(.vertical, 14)
        .background(Theme.barGradient, in: RoundedRectangle(cornerRadius: 28))
        .shadow(color: .black.opacity(0.25), radius: 8, y: 4)
        .padding(.horizontal, 24)
        .padding(.bottom, 18)
        .padding(.top, 8)
    }

    private func tabItem(_ index: Int, _ icon: String, _ title: String) -> some View {
        Button { tab = index } label: {
            VStack(spacing: 4) {
                Image(systemName: icon).font(.title3)
                Text(title).font(.caption2.weight(.semibold))
            }
            .foregroundStyle(tab == index ? Color.white : Color.white.opacity(0.55))
            .frame(maxWidth: .infinity)
        }
    }
}
