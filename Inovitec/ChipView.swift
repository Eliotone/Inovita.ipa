import SwiftUI

// Chip health page (dark style), opened from the "Minéraux" shortcut.

private let chipGreen = Color(red: 0.50, green: 0.85, blue: 0.60)

private extension View {
    func chipCard() -> some View {
        self
            .background(RoundedRectangle(cornerRadius: 18).fill(Color.white.opacity(0.05)))
            .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.white.opacity(0.12), lineWidth: 1))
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
        ZStack {
            LinearGradient(colors: [Color(red: 0.10, green: 0.11, blue: 0.12),
                                    Color(red: 0.03, green: 0.03, blue: 0.04)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                topBar
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {
                        if tab == 0 { homeContent }
                        else if tab == 1 { historyContent }
                        else { settingsContent }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                    .padding(.bottom, 20)
                }
                tabBar
            }
        }
        .preferredColorScheme(.dark)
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
                        Capsule().fill(Color.white.opacity(0.85)).frame(width: 2, height: CGFloat(h))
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
                        .background(Circle().fill(Color.white.opacity(0.08)))
                }
                Spacer()
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 10)
    }

    // MARK: Accueil

    private var homeContent: some View {
        VStack(spacing: 12) {
            HStack(spacing: 18) {
                iconCircle("waveform.path.ecg", size: 64, scaled: true)
                VStack(alignment: .leading, spacing: 4) {
                    Text("État de santé").font(.title3).foregroundStyle(.white)
                    Text("Normal").font(.title3.weight(.medium)).foregroundStyle(chipGreen)
                }
                Spacer()
            }
            .padding(16)
            .chipCard()

            metric(icon: "thermometer.medium", title: "Température", value: "36,6 °C", status: "Normal")
            metric(icon: "heart", title: "Fréquence cardiaque", value: "72 bpm", status: "Normal")
            metric(icon: "lungs.fill", title: "Oxygène (SpO₂)", value: "98 %", status: "Normal")
            metric(icon: "microbe", title: "Aucune infection détectée", value: "Analyse en cours...", status: nil, boldTitle: true)
            metric(icon: "heart.circle", title: "Aucune anomalie détectée", value: "Tout est stable", status: nil, boldTitle: true)
        }
    }

    private func iconCircle(_ name: String, size: CGFloat, scaled: Bool = false) -> some View {
        ZStack {
            Circle().stroke(Color.white.opacity(0.3), lineWidth: 1.5)
            Image(systemName: name)
                .font(.system(size: size * 0.42))
                .foregroundStyle(.white)
                .scaleEffect(scaled && pulse ? 1.12 : 1)
        }
        .frame(width: size, height: size)
    }

    private func metric(icon: String, title: String, value: String, status: String?, boldTitle: Bool = false) -> some View {
        HStack(spacing: 14) {
            iconCircle(icon, size: 46)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(boldTitle ? .semibold : .regular))
                    .foregroundStyle(.white)
                Text(value).font(.subheadline).foregroundStyle(.white.opacity(0.65))
            }
            Spacer()
            if let status {
                Text(status).font(.caption).foregroundStyle(chipGreen)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 14)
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
            .foregroundStyle(.white.opacity(0.55))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 6)
    }

    private func historyRow(_ e: ChipEntry) -> some View {
        HStack(spacing: 14) {
            Text(e.time)
                .font(.caption.monospacedDigit())
                .foregroundStyle(.white.opacity(0.55))
                .frame(width: 44, alignment: .leading)
            Text(e.title).font(.subheadline).foregroundStyle(.white)
            Spacer()
            Text(e.value).font(.subheadline.weight(.medium)).foregroundStyle(chipGreen)
        }
        .padding(14)
        .chipCard()
    }

    // MARK: Paramètres

    private var settingsContent: some View {
        VStack(spacing: 12) {
            settingRow(icon: "cpu", title: "Puce connectée", detail: "Inovitec Chip · A1B2")
            settingRow(icon: "battery.75", title: "Batterie de la puce", detail: "87 %")
            toggleRow(icon: "bell.fill", title: "Alertes de santé", isOn: $alerts)
            toggleRow(icon: "timer", title: "Mesure automatique", isOn: $autoMeasure)
            settingRow(icon: "clock.arrow.circlepath", title: "Fréquence des mesures", detail: "Toutes les 15 min")
            settingRow(icon: "arrow.triangle.2.circlepath", title: "Synchroniser maintenant", detail: "")
        }
    }

    private func settingRow(icon: String, title: String, detail: String) -> some View {
        Button {} label: {
            HStack(spacing: 14) {
                iconCircle(icon, size: 42)
                Text(title).font(.subheadline).foregroundStyle(.white)
                Spacer()
                if !detail.isEmpty {
                    Text(detail).font(.caption).foregroundStyle(.white.opacity(0.55))
                }
                Image(systemName: "chevron.right").font(.caption).foregroundStyle(.white.opacity(0.4))
            }
            .padding(14)
            .chipCard()
        }
    }

    private func toggleRow(icon: String, title: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: 14) {
            iconCircle(icon, size: 42)
            Text(title).font(.subheadline).foregroundStyle(.white)
            Spacer()
            Toggle("", isOn: isOn).labelsHidden().tint(chipGreen)
        }
        .padding(14)
        .chipCard()
    }

    // MARK: Tab bar

    private var tabBar: some View {
        HStack {
            tabItem(0, "house.fill", "Accueil")
            tabItem(1, "clock", "Historique")
            tabItem(2, "gearshape", "Paramètres")
        }
        .padding(.top, 10)
        .padding(.bottom, 6)
        .background(Color.black.opacity(0.5))
        .overlay(Rectangle().fill(Color.white.opacity(0.1)).frame(height: 1), alignment: .top)
    }

    private func tabItem(_ index: Int, _ icon: String, _ title: String) -> some View {
        Button { tab = index } label: {
            VStack(spacing: 4) {
                Image(systemName: icon).font(.title3)
                Text(title).font(.caption)
            }
            .foregroundStyle(tab == index ? Color.white : Color.white.opacity(0.5))
            .frame(maxWidth: .infinity)
        }
    }
}
