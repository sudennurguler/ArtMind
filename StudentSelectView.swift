import SwiftUI

struct StudentSelectView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject private var store = StudentStore.shared
    @State private var showAddStudent = false
    var onSelect: (Student) -> Void

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#1a1a2e"), Color(hex: "#16213e"), Color(hex: "#0f3460")],
                startPoint: .topLeading, endPoint: .bottomTrailing
            ).ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(.white.opacity(0.7)).padding(10)
                            .background(.white.opacity(0.1)).clipShape(Circle())
                    }
                    Spacer()
                    Text("Öğrenci Seç").font(.headline).foregroundColor(.white)
                    Spacer()
                    Button { showAddStudent = true } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "plus")
                            Text("Öğrenci Ekle").font(.caption)
                        }
                        .foregroundColor(.white).padding(.horizontal, 10).padding(.vertical, 6)
                        .background(Color(hex: "#e94560")).cornerRadius(20)
                    }
                }.padding()

                if store.students.isEmpty {
                    Spacer()
                    VStack(spacing: 12) {
                        Text("🎨").font(.system(size: 50))
                        Text("Henüz öğrenci yok").font(.headline).foregroundColor(.white)
                        Text("+ Öğrenci Ekle butonuna bas")
                            .font(.subheadline).foregroundColor(.white.opacity(0.5))
                    }
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(store.students) { student in
                                Button {
                                    onSelect(student)
                                    dismiss()
                                } label: {
                                    HStack(spacing: 16) {
                                        Text(student.gender.emoji)
                                            .font(.system(size: 40))
                                            .frame(width: 60, height: 60)
                                            .background(.white.opacity(0.1))
                                            .clipShape(Circle())
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(student.name)
                                                .font(.headline).foregroundColor(.white)
                                            Text("\(student.age) yaşında")
                                                .font(.subheadline).foregroundColor(.white.opacity(0.5))
                                        }
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .foregroundColor(.white.opacity(0.3))
                                    }
                                    .padding().background(.white.opacity(0.08)).cornerRadius(16)
                                    .overlay(RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color.white.opacity(0.1), lineWidth: 1))
                                }.padding(.horizontal)
                            }
                        }.padding(.top, 8)
                    }
                }
            }
        }
        .onAppear { store.fetchStudents() }
        .sheet(isPresented: $showAddStudent) {
            AddStudentView()
        }
    }
}

struct AddStudentView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject private var store = StudentStore.shared
    @State private var name = ""
    @State private var age = 8
    @State private var gender: Student.Gender = .male

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#1a1a2e"), Color(hex: "#16213e"), Color(hex: "#0f3460")],
                startPoint: .topLeading, endPoint: .bottomTrailing
            ).ignoresSafeArea()

            VStack(spacing: 28) {
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(.white.opacity(0.7)).padding(10)
                            .background(.white.opacity(0.1)).clipShape(Circle())
                    }
                    Spacer()
                    Text("Öğrenci Ekle").font(.headline).foregroundColor(.white)
                    Spacer()
                    Color.clear.frame(width: 36)
                }.padding()

                Text(gender.emoji)
                    .font(.system(size: 80))
                    .frame(width: 120, height: 120)
                    .background(.white.opacity(0.08)).clipShape(Circle())
                    .overlay(Circle().stroke(
                        LinearGradient(colors: [Color(hex: "#e94560"), Color(hex: "#533483")],
                                       startPoint: .topLeading, endPoint: .bottomTrailing),
                        lineWidth: 2))

                VStack(spacing: 16) {
                    HStack {
                        Image(systemName: "person.fill")
                            .foregroundColor(Color(hex: "#e94560")).frame(width: 20)
                        TextField("", text: $name,
                                  prompt: Text("İsim").foregroundColor(.white.opacity(0.4)))
                            .foregroundColor(.white).autocapitalization(.words)
                    }
                    .padding().background(.white.opacity(0.08)).cornerRadius(14)
                    .overlay(RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.white.opacity(0.15), lineWidth: 1))

                    HStack {
                        Image(systemName: "calendar")
                            .foregroundColor(Color(hex: "#e94560")).frame(width: 20)
                        Text("Yaş:").foregroundColor(.white.opacity(0.6))
                        Spacer()
                        HStack(spacing: 20) {
                            Button { if age > 3 { age -= 1 } } label: {
                                Image(systemName: "minus.circle.fill")
                                    .foregroundColor(Color(hex: "#e94560")).font(.title2)
                            }
                            Text("\(age)").font(.title2.bold()).foregroundColor(.white)
                                .frame(width: 40)
                            Button { if age < 18 { age += 1 } } label: {
                                Image(systemName: "plus.circle.fill")
                                    .foregroundColor(Color(hex: "#e94560")).font(.title2)
                            }
                        }
                    }
                    .padding().background(.white.opacity(0.08)).cornerRadius(14)
                    .overlay(RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.white.opacity(0.15), lineWidth: 1))

                    HStack(spacing: 12) {
                        Button { gender = .male } label: {
                            HStack(spacing: 8) { Text("👦"); Text("Erkek").fontWeight(.semibold) }
                                .foregroundColor(gender == .male ? .white : .white.opacity(0.4))
                                .frame(maxWidth: .infinity).padding()
                                .background(gender == .male ?
                                    AnyView(LinearGradient(
                                        colors: [Color(hex: "#e94560"), Color(hex: "#533483")],
                                        startPoint: .leading, endPoint: .trailing)) :
                                    AnyView(Color.white.opacity(0.08)))
                                .cornerRadius(14)
                        }
                        Button { gender = .female } label: {
                            HStack(spacing: 8) { Text("👧"); Text("Kız").fontWeight(.semibold) }
                                .foregroundColor(gender == .female ? .white : .white.opacity(0.4))
                                .frame(maxWidth: .infinity).padding()
                                .background(gender == .female ?
                                    AnyView(LinearGradient(
                                        colors: [Color(hex: "#e94560"), Color(hex: "#533483")],
                                        startPoint: .leading, endPoint: .trailing)) :
                                    AnyView(Color.white.opacity(0.08)))
                                .cornerRadius(14)
                        }
                    }
                }.padding(.horizontal, 24)

                Spacer()

                Button {
                    let trimmed = name.trimmingCharacters(in: .whitespaces)
                    guard !trimmed.isEmpty else { return }
                    let student = Student(name: trimmed, age: age, gender: gender)
                    store.addStudent(student)
                    dismiss()
                } label: {
                    Text("Öğrenci Ekle")
                        .font(.headline).foregroundColor(.white)
                        .frame(maxWidth: .infinity).padding()
                        .background(LinearGradient(
                            colors: [Color(hex: "#e94560"), Color(hex: "#533483")],
                            startPoint: .leading, endPoint: .trailing))
                        .cornerRadius(14)
                }.padding(.horizontal, 24).padding(.bottom, 40)
            }
        }
    }
}
