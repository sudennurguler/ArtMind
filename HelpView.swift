import SwiftUI

struct HelpView: View {
    @Environment(\.dismiss) var dismiss
    @State private var expandedFAQ: String? = nil

    let faqs: [(String, String)] = [
        ("Çizim analizi nasıl çalışır?", "Öğrencinin çizimini yükledikten sonra yapay zeka, renk kullanımı, çizim yoğunluğu ve kompozisyon gibi faktörleri analiz ederek duygusal ve psikolojik bir yorum üretir."),
        ("Analiz sonuçları ne kadar güvenilir?", "Analizler bilgilendirme amaçlıdır ve profesyonel psikolojik tanı yerine geçmez. Ciddi endişeleriniz için mutlaka bir uzmana başvurun."),
        ("Öğrenci verilerini kimler görebilir?", "Öğrenci verileri yalnızca siz görebilirsiniz. Verileriniz şifreli sunucularda saklanır ve üçüncü şahıslarla paylaşılmaz."),
        ("Kaç öğrenci ekleyebilirim?", "Ücretsiz planda sınırsız öğrenci ekleyebilirsiniz."),
        ("Eski analizlere nasıl ulaşabilirim?", "Öğrenci profiline tıkladığınızda tüm geçmiş çizimler ve analizlere ulaşabilirsiniz."),
        ("Uygulamayı nasıl güncellerim?", "App Store'dan uygulamayı bulup Güncelle butonuna basmanız yeterli."),
    ]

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
                    VStack(spacing: 24) {
                        ZStack {
                            Circle()
                                .fill(Color(hex: "#0f3460").opacity(0.4))
                                .frame(width: 80, height: 80)
                            Image(systemName: "questionmark.circle.fill")
                                .font(.system(size: 32))
                                .foregroundColor(.white)
                        }
                        .padding(.top, 10)

                       

                        VStack(alignment: .leading, spacing: 12) {
                            Text("Sık Sorulan Sorular")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding(.horizontal, 24)

                            VStack(spacing: 8) {
                                ForEach(faqs, id: \.0) { faq in
                                    FAQRow(
                                        question: faq.0,
                                        answer: faq.1,
                                        isExpanded: expandedFAQ == faq.0,
                                        onTap: {
                                            withAnimation(.spring()) {
                                                expandedFAQ = expandedFAQ == faq.0 ? nil : faq.0
                                            }
                                        }
                                    )
                                }
                            }
                            .padding(.horizontal, 24)
                        }

                        VStack(alignment: .leading, spacing: 16) {
                            Text("Bize Ulaşın")
                                .font(.headline)
                                .foregroundColor(.white)

                            Button {
                                let email = "artmind.destek@gmail.com"
                                let subject = "ArtMind Destek Talebi"
                                let body = "Merhaba ArtMind Ekibi,"
                                let urlString = "mailto:\(email)?subject=\(subject)&body=\(body)"
                                    .addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                                if let url = URL(string: urlString) {
                                    UIApplication.shared.open(url)
                                }
                            } label: {
                                HStack(spacing: 14) {
                                    Image(systemName: "envelope.fill")
                                        .foregroundColor(.white)
                                        .frame(width: 32, height: 32)
                                        .background(Color(hex: "#e94560"))
                                        .cornerRadius(8)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("E-posta Gönder")
                                            .font(.subheadline)
                                            .fontWeight(.medium)
                                            .foregroundColor(.white)
                                        Text("artmind.destek@gmail.com")
                                            .font(.caption)
                                            .foregroundColor(.white.opacity(0.5))
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.white.opacity(0.3))
                                        .font(.caption)
                                }
                                .padding(16)
                                .background(.white.opacity(0.08))
                                .cornerRadius(14)
                                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.1), lineWidth: 1))
                            }
                        }
                        .padding(16)
                        .background(.white.opacity(0.08))
                        .cornerRadius(20)
                        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.1), lineWidth: 1))
                        .padding(.horizontal, 24)
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationTitle("Yardım")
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

struct QuickHelpCard: View {
    let icon: String
    let title: String
    let color: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(.white)
                .frame(width: 50, height: 50)
                .background(Color(hex: color))
                .cornerRadius(12)
            Text(title)
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(.white.opacity(0.08))
        .cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.1), lineWidth: 1))
    }
}

struct FAQRow: View {
    let question: String
    let answer: String
    let isExpanded: Bool
    let onTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: onTap) {
                HStack {
                    Text(question)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.leading)
                    Spacer()
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(Color(hex: "#e94560"))
                        .font(.caption)
                }
                .padding(16)
            }
            if isExpanded {
                Text(answer)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.6))
                    .lineSpacing(4)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
            }
        }
        .background(.white.opacity(0.08))
        .cornerRadius(14)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(isExpanded ? Color(hex: "#e94560").opacity(0.3) : Color.white.opacity(0.1), lineWidth: 1))
    }
}
