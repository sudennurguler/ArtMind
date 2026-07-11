import SwiftUI

struct HomeView: View {
    @ObservedObject private var store = AnalysisStore.shared

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#1a1a2e"), Color(hex: "#16213e"), Color(hex: "#0f3460")],
                startPoint: .topLeading, endPoint: .bottomTrailing
            ).ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Merhaba 👋")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.6))
                            Text("Son Analizler")
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 60)

                    if store.recentAnalyses.isEmpty {
                        VStack(spacing: 16) {
                            Text("🎨").font(.system(size: 60))
                            Text("Henüz analiz yok")
                                .font(.title3.bold()).foregroundColor(.white)
                            Text("+ butonuna basarak\nbir çizim analiz et")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.5))
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 80)
                    } else {
                        LazyVStack(spacing: 16) {
                            ForEach(store.recentAnalyses) { record in
                                HomeAnalysisCard(record: record)
                            }
                        }
                        .padding(.horizontal, 24)
                    }
                }
                .padding(.bottom, 100)
            }
        }
        .onAppear {
            AnalysisStore.shared.fetchRecentAnalyses()
        }
    }
}

struct HomeAnalysisCard: View {
    let record: HomeAnalysisRecord

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 14) {
                Text(record.emoji)
                    .font(.system(size: 40))
                    .frame(width: 64, height: 64)
                    .background(LinearGradient(
                        colors: [Color(hex: "#e94560").opacity(0.2), Color(hex: "#533483").opacity(0.2)],
                        startPoint: .topLeading, endPoint: .bottomTrailing))
                    .clipShape(Circle())
                    .overlay(Circle().stroke(LinearGradient(
                        colors: [Color(hex: "#e94560"), Color(hex: "#533483")],
                        startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1.5))

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(record.emotionLabel)
                            .font(.headline).foregroundColor(.white)
                        Spacer()
                        Text(record.dateString)
                            .font(.caption2).foregroundColor(.white.opacity(0.4))
                    }
                    Text(record.studentName)
                        .font(.subheadline)
                        .foregroundColor(Color(hex: "#e94560"))
                    Text(record.interpretation)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                        .lineLimit(2)
                }
            }
        }
        .padding(16)
        .background(.white.opacity(0.08))
        .cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16)
            .stroke(Color.white.opacity(0.1), lineWidth: 1))
    }
}
