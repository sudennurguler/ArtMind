import SwiftUI
import FirebaseFirestore
import FirebaseAuth

struct StudentsView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject private var store = StudentStore.shared
    @State private var showAddStudent = false
    @State private var studentToDelete: Student? = nil
    @State private var showDeleteAlert = false

    let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "#1a1a2e"), Color(hex: "#16213e"), Color(hex: "#0f3460")],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ).ignoresSafeArea()

                Group {
                    if store.students.isEmpty {
                        VStack(spacing: 16) {
                            Text("👨‍🎨").font(.system(size: 60))
                            Text("Henüz öğrenci yok")
                                .font(.title3.bold()).foregroundColor(.white)
                            Text("Sağ üstteki + butonuna basarak\nöğrenci ekleyebilirsin")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.5))
                                .multilineTextAlignment(.center)
                        }
                    } else {
                        ScrollView {
                            LazyVGrid(columns: columns, spacing: 16) {
                                ForEach(store.students) { student in
                                    NavigationLink(destination: StudentDetailView(student: student)) {
                                        StudentsPageCard(student: student)
                                    }
                                    .contextMenu {
                                        Button(role: .destructive) {
                                            studentToDelete = student
                                            showDeleteAlert = true
                                        } label: {
                                            Label("Sil", systemImage: "trash")
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.top, 16)
                            .padding(.bottom, 40)
                        }
                    }
                }
            }
            .navigationTitle("Öğrenciler")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(.white.opacity(0.7)).padding(8)
                            .background(.white.opacity(0.1)).clipShape(Circle())
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showAddStudent = true } label: {
                        Image(systemName: "plus")
                            .foregroundColor(.white).padding(8)
                            .background(Color(hex: "#e94560")).clipShape(Circle())
                    }
                }
            }
            .toolbarBackground(Color(hex: "#1a1a2e"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .alert("Öğrenciyi Sil", isPresented: $showDeleteAlert) {
                Button("İptal", role: .cancel) {}
                Button("Sil", role: .destructive) {
                    if let student = studentToDelete {
                        StudentStore.shared.deleteStudent(student)
                    }
                }
            } message: {
                Text("\(studentToDelete?.name ?? "") silinecek. Emin misin?")
            }
        }
        .sheet(isPresented: $showAddStudent) { AddStudentView() }
    }
}

// MARK: - Öğrenci Detay
struct StudentDetailView: View {
    let student: Student
    @State private var analyses: [AnalysisRecord] = []
    @State private var isLoading = true

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#1a1a2e"), Color(hex: "#16213e"), Color(hex: "#0f3460")],
                startPoint: .topLeading, endPoint: .bottomTrailing
            ).ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 12) {
                        Text(student.gender.emoji).font(.system(size: 70))
                            .frame(width: 100, height: 100)
                            .background(LinearGradient(
                                colors: [Color(hex: "#e94560").opacity(0.2), Color(hex: "#533483").opacity(0.2)],
                                startPoint: .topLeading, endPoint: .bottomTrailing))
                            .clipShape(Circle())
                            .overlay(Circle().stroke(LinearGradient(
                                colors: [Color(hex: "#e94560"), Color(hex: "#533483")],
                                startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 2))
                        Text(student.name).font(.title.bold()).foregroundColor(.white)
                        Text("\(student.age) yaşında")
                            .font(.subheadline).foregroundColor(.white.opacity(0.5))
                    }.padding(.top, 20)

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Analiz Geçmişi")
                            .font(.headline).foregroundColor(.white).padding(.horizontal)

                        if isLoading {
                            ProgressView().tint(.white).padding()
                        } else if analyses.isEmpty {
                            VStack(spacing: 8) {
                                Text("🎨").font(.system(size: 40))
                                Text("Henüz analiz yok")
                                    .font(.subheadline).foregroundColor(.white.opacity(0.5))
                            }.padding()
                        } else {
                            ForEach(analyses) { record in
                                NavigationLink(destination: AnalysisDetailView(record: record)) {
                                    HStack(spacing: 12) {
                                        Text(record.emoji).font(.system(size: 32))
                                            .frame(width: 50, height: 50)
                                            .background(.white.opacity(0.08))
                                            .clipShape(Circle())
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(record.emotionLabel)
                                                .font(.headline).foregroundColor(.white)
                                            Text(record.interpretation)
                                                .font(.caption)
                                                .foregroundColor(.white.opacity(0.6))
                                                .lineLimit(2)
                                            Text(record.dateString)
                                                .font(.caption2)
                                                .foregroundColor(.white.opacity(0.3))
                                        }
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .foregroundColor(.white.opacity(0.3))
                                            .font(.caption)
                                    }
                                    .padding()
                                    .background(.white.opacity(0.08))
                                    .cornerRadius(16)
                                    .padding(.horizontal)
                                }
                            }
                        }
                    }
                }.padding(.bottom, 40)
            }
        }
        .navigationTitle(student.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color(hex: "#1a1a2e"), for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .onAppear { fetchAnalyses() }
    }

    func fetchAnalyses() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        let db = Firestore.firestore()
        db.collection("users").document(uid)
            .collection("students").document(student.id)
            .collection("analyses")
            .order(by: "date", descending: true)
            .getDocuments { snapshot, _ in
                isLoading = false
                guard let docs = snapshot?.documents else { return }
                analyses = docs.compactMap { doc in
                    let data = doc.data()
                    guard let label = data["emotionLabel"] as? String,
                          let emoji = data["emoji"] as? String,
                          let interpretation = data["interpretation"] as? String,
                          let timestamp = data["date"] as? Timestamp else { return nil }
                    return AnalysisRecord(
                        id: doc.documentID,
                        emotionLabel: label,
                        emoji: emoji,
                        interpretation: interpretation,
                        date: timestamp.dateValue(),
                        imageURL: data["imageURL"] as? String ?? ""
                    )
                }
            }
    }
}

// MARK: - Analiz Detay
struct AnalysisDetailView: View {
    let record: AnalysisRecord

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#1a1a2e"), Color(hex: "#16213e"), Color(hex: "#0f3460")],
                startPoint: .topLeading, endPoint: .bottomTrailing
            ).ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    // Emoji ve duygu
                    VStack(spacing: 12) {
                        Text(record.emoji).font(.system(size: 80))
                            .frame(width: 120, height: 120)
                            .background(LinearGradient(
                                colors: [Color(hex: "#e94560").opacity(0.2), Color(hex: "#533483").opacity(0.2)],
                                startPoint: .topLeading, endPoint: .bottomTrailing))
                            .clipShape(Circle())
                            .overlay(Circle().stroke(LinearGradient(
                                colors: [Color(hex: "#e94560"), Color(hex: "#533483")],
                                startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 2))

                        Text(record.emotionLabel)
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)

                        Text(record.dateString)
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.4))
                    }.padding(.top, 30)

                    // Yorum kartı
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "doc.text.fill")
                                .foregroundColor(Color(hex: "#e94560"))
                            Text("Literatür Yorumu")
                                .font(.headline).foregroundColor(.white)
                        }
                        Text(record.interpretation)
                            .font(.body)
                            .foregroundColor(.white.opacity(0.8))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding()
                    .background(.white.opacity(0.08))
                    .cornerRadius(16)
                    .padding(.horizontal)

                    // Uyarı notu
                    HStack(spacing: 8) {
                        Image(systemName: "info.circle.fill")
                            .foregroundColor(Color(hex: "#f5a623"))
                        Text("Bu sonuç destekleyici nitelikte olup tanısal değildir. Gelişimsel, bağlamsal ve gözlemsel bilgilerle birlikte değerlendirilmelidir.")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.5))
                    }
                    .padding()
                    .background(Color(hex: "#f5a623").opacity(0.1))
                    .cornerRadius(12)
                    .padding(.horizontal)
                }
                .padding(.bottom, 40)
            }
        }
        .navigationTitle("Analiz Detayı")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color(hex: "#1a1a2e"), for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}

// MARK: - Kayıt modeli
struct AnalysisRecord: Identifiable {
    let id: String
    let emotionLabel: String
    let emoji: String
    let interpretation: String
    let date: Date
    let imageURL: String

    var dateString: String {
        let f = DateFormatter()
        f.dateFormat = "dd MMM yyyy, HH:mm"
        f.locale = Locale(identifier: "tr_TR")
        return f.string(from: date)
    }
}

// MARK: - Öğrenci kartı
struct StudentsPageCard: View {
    let student: Student

    var body: some View {
        VStack(spacing: 12) {
            Text(student.gender.emoji).font(.system(size: 56))
                .frame(width: 80, height: 80)
                .background(LinearGradient(
                    colors: [Color(hex: "#e94560").opacity(0.2), Color(hex: "#533483").opacity(0.2)],
                    startPoint: .topLeading, endPoint: .bottomTrailing))
                .clipShape(Circle())
                .overlay(Circle().stroke(LinearGradient(
                    colors: [Color(hex: "#e94560"), Color(hex: "#533483")],
                    startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 2))

            Text(student.name).font(.headline).fontWeight(.bold)
                .foregroundColor(.white).lineLimit(1)
            Text("\(student.age) yaşında")
                .font(.caption).foregroundColor(.white.opacity(0.5))

            HStack(spacing: 4) {
                Image(systemName: "photo.fill").font(.system(size: 10))
                    .foregroundColor(Color(hex: "#e94560"))
                Text("\(student.photoCount) analiz")
                    .font(.caption2).foregroundColor(.white.opacity(0.4))
            }
            .padding(.horizontal, 12).padding(.vertical, 5)
            .background(.white.opacity(0.06)).cornerRadius(10)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20).padding(.horizontal, 8)
        .background(.white.opacity(0.08)).cornerRadius(20)
        .overlay(RoundedRectangle(cornerRadius: 20)
            .stroke(Color.white.opacity(0.1), lineWidth: 1))
    }
}
