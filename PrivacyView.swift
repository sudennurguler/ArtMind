import SwiftUI

struct PrivacyView: View {
    @Environment(\.dismiss) var dismiss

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
                                .fill(Color(hex: "#533483").opacity(0.2))
                                .frame(width: 80, height: 80)
                            Image(systemName: "lock.shield.fill")
                                .font(.system(size: 32))
                                .foregroundColor(Color(hex: "#533483"))
                        }
                        .padding(.top, 10)

                        Text("Gizlilik Politikası")
                            .font(.title2.bold())
                            .foregroundColor(.white)

                        VStack(spacing: 16) {
                            PrivacySection(icon: "photo.fill", title: "Fotoğraf ve Çizimler", content: "Yüklediğiniz çizimler yalnızca yapay zeka analizi için kullanılır. Verileriniz üçüncü şahıslarla paylaşılmaz. Tüm görseller şifreli sunucularda güvenle saklanır.")
                            PrivacySection(icon: "person.fill", title: "Kişisel Veriler", content: "Öğrenci bilgileri (isim, yaş, cinsiyet) yalnızca uygulamanın çalışması için kullanılır. Bu veriler hiçbir şekilde reklam amacıyla kullanılmaz veya satılmaz.")
                            PrivacySection(icon: "brain.head.profile", title: "Yapay Zeka Analizi", content: "Çizimler üzerinde yapılan psikolojik ve duygusal analizler yalnızca bilgilendirme amaçlıdır. Bu analizler profesyonel psikolojik tanı yerine geçmez.")
                            PrivacySection(icon: "icloud.fill", title: "Veri Saklama", content: "Verileriniz Firebase altyapısında güvenli şekilde saklanır. Hesabınızı sildiğinizde tüm verileriniz kalıcı olarak silinir.")
                            PrivacySection(icon: "hand.raised.fill", title: "Çocuk Gizliliği", content: "ArtMind, çocuklara ait verilerin korunmasına özel önem verir. KVKK ve GDPR kapsamında tüm yasal yükümlülükler eksiksiz yerine getirilmektedir.")
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationTitle("Gizlilik")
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

struct PrivacySection: View {
    let icon: String
    let title: String
    let content: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .foregroundColor(Color(hex: "#e94560"))
                    .font(.system(size: 16))
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)
            }
            Text(content)
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.6))
                .lineSpacing(4)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white.opacity(0.08))
        .cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.1), lineWidth: 1))
    }
}
