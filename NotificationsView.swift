import SwiftUI

struct NotificationsView: View {
    @Environment(\.dismiss) var dismiss
    @State private var analysisNotif = true
    @State private var weeklyReport = false
    @State private var newFeatures = true
    @State private var reminders = false

    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "#1a1a2e"), Color(hex: "#16213e"), Color(hex: "#0f3460")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        ZStack {
                            Circle()
                                .fill(Color(hex: "#f5a623").opacity(0.2))
                                .frame(width: 80, height: 80)
                            Image(systemName: "bell.fill")
                                .font(.system(size: 32))
                                .foregroundColor(Color(hex: "#f5a623"))
                        }
                        .padding(.top, 10)

                        Text("Bildirim Tercihleri")
                            .font(.title2.bold())
                            .foregroundColor(.white)

                        Text("Hangi bildirimleri almak istediğinizi seçin")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.5))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)

                        VStack(spacing: 0) {
                            NotifToggleRow(icon: "wand.and.stars", iconColor: "#e94560", title: "Analiz Tamamlandı", subtitle: "Çizim analizi hazır olduğunda bildir", isOn: $analysisNotif)
                            Divider().background(.white.opacity(0.1))
                            NotifToggleRow(icon: "chart.line.uptrend.xyaxis", iconColor: "#533483", title: "Haftalık Rapor", subtitle: "Öğrenci gelişim raporunu haftalık al", isOn: $weeklyReport)
                            Divider().background(.white.opacity(0.1))
                            NotifToggleRow(icon: "star.fill", iconColor: "#f5a623", title: "Yeni Özellikler", subtitle: "Uygulama güncellemeleri hakkında bilgi al", isOn: $newFeatures)
                            Divider().background(.white.opacity(0.1))
                            NotifToggleRow(icon: "clock.fill", iconColor: "#0f3460", title: "Hatırlatıcılar", subtitle: "Çizim yükleme hatırlatıcıları al", isOn: $reminders)
                        }
                        .background(.white.opacity(0.08))
                        .cornerRadius(20)
                        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.1), lineWidth: 1))
                        .padding(.horizontal, 24)
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationTitle("Bildirimler")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(.white.opacity(0.7))
                            .padding(8)
                            .background(.white.opacity(0.1))
                            .clipShape(Circle())
                    }
                }
            }
            .toolbarBackground(Color(hex: "#1a1a2e"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}

struct NotifToggleRow: View {
    let icon: String
    let iconColor: String
    let title: String
    let subtitle: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .foregroundColor(.white)
                .frame(width: 32, height: 32)
                .background(Color(hex: iconColor))
                .cornerRadius(8)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .foregroundColor(.white)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(subtitle)
                    .foregroundColor(.white.opacity(0.4))
                    .font(.caption)
            }
            Spacer()
            Toggle("", isOn: $isOn)
                .tint(Color(hex: "#e94560"))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}
