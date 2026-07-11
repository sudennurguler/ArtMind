import SwiftUI
import FirebaseAuth

struct ProfileView: View {
    @Binding var isLoggedIn: Bool
    @ObservedObject private var store = StudentStore.shared
    @State private var showLogoutAlert = false
    @State private var showNotifications = false
    @State private var showPrivacy = false
    @State private var showHelp = false
    @State private var showStudents = false
    @State private var showEditProfile = false
    @State private var userName = ""
    @State private var userEmail = ""

    var initials: String {
        let parts = userName.split(separator: " ")
        if parts.count >= 2 {
            return "\(parts[0].prefix(1))\(parts[1].prefix(1))".uppercased()
        } else if let first = parts.first {
            return String(first.prefix(2)).uppercased()
        }
        return "?"
    }

    let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#1a1a2e"), Color(hex: "#16213e"), Color(hex: "#0f3460")],
                startPoint: .topLeading, endPoint: .bottomTrailing
            ).ignoresSafeArea()

            GeometryReader { geo in
                Circle().fill(Color(hex: "#e94560").opacity(0.15))
                    .frame(width: 300, height: 300).blur(radius: 60).offset(x: -80, y: -100)
                Circle().fill(Color(hex: "#533483").opacity(0.2))
                    .frame(width: 250, height: 250).blur(radius: 60)
                    .offset(x: geo.size.width - 100, y: geo.size.height - 400)
            }

            ScrollView {
                VStack(spacing: 24) {
                    Text("Profil")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 24).padding(.top, 60)

                    // Profil kartı
                    Button { showEditProfile = true } label: {
                        VStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(LinearGradient(
                                        colors: [Color(hex: "#e94560"), Color(hex: "#533483")],
                                        startPoint: .topLeading, endPoint: .bottomTrailing))
                                    .frame(width: 90, height: 90)
                                Text(initials)
                                    .font(.system(size: 32, weight: .bold)).foregroundColor(.white)
                            }
                            VStack(spacing: 4) {
                                Text(userName.isEmpty ? "Kullanıcı" : userName)
                                    .font(.title2.bold()).foregroundColor(.white)
                                Text(userEmail)
                                    .font(.subheadline).foregroundColor(.white.opacity(0.5))
                            }
                            HStack(spacing: 4) {
                                Image(systemName: "pencil").font(.caption)
                                Text("Düzenle").font(.caption)
                            }
                            .foregroundColor(Color(hex: "#e94560"))
                            .padding(.horizontal, 16).padding(.vertical, 6)
                            .background(Color(hex: "#e94560").opacity(0.1)).cornerRadius(20)
                        }
                        .frame(maxWidth: .infinity).padding(24)
                        .background(.white.opacity(0.08)).cornerRadius(20)
                        .overlay(RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.white.opacity(0.1), lineWidth: 1))
                    }
                    .buttonStyle(PlainButtonStyle()).padding(.horizontal, 24)

                    // İstatistikler
                    HStack(spacing: 12) {
                        StatCard(
                            value: "\(store.students.reduce(0) { $0 + $1.photoCount })",
                            label: "Analiz", icon: "photo.fill"
                        )
                        StatCard(
                            value: "\(store.students.count)",
                            label: "Öğrenci", icon: "person.2.fill"
                        )
                    }.padding(.horizontal, 24)

                    // Öğrenciler
                    Button { showStudents = true } label: {
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Text("Öğrenciler").font(.headline).foregroundColor(.white)
                                Spacer()
                                Text("\(store.students.count) kişi")
                                    .font(.caption).foregroundColor(.white.opacity(0.5))
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.white.opacity(0.3)).font(.caption)
                            }

                            if store.students.isEmpty {
                                HStack {
                                    Spacer()
                                    VStack(spacing: 8) {
                                        Text("👨‍🎨").font(.system(size: 36))
                                        Text("Henüz öğrenci yok")
                                            .font(.subheadline).foregroundColor(.white.opacity(0.5))
                                    }
                                    Spacer()
                                }.padding(.vertical, 20)
                            } else {
                                LazyVGrid(columns: columns, spacing: 16) {
                                    ForEach(store.students.prefix(4)) { student in
                                        StudentCard(student: student)
                                    }
                                }
                                if store.students.count > 4 {
                                    Text("Tümünü Gör (\(store.students.count))")
                                        .font(.subheadline)
                                        .foregroundColor(Color(hex: "#e94560"))
                                        .frame(maxWidth: .infinity).padding(.vertical, 8)
                                        .background(Color(hex: "#e94560").opacity(0.1))
                                        .cornerRadius(10)
                                }
                            }
                        }
                        .padding(16).background(.white.opacity(0.08)).cornerRadius(20)
                        .overlay(RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.white.opacity(0.1), lineWidth: 1))
                    }
                    .buttonStyle(PlainButtonStyle()).padding(.horizontal, 24)

                    // Ayarlar
                    VStack(spacing: 0) {
                        Button { showNotifications = true } label: {
                            SettingsRow(icon: "bell.fill", title: "Bildirimler", color: "#f5a623")
                        }
                        Divider().background(.white.opacity(0.1))
                        Button { showPrivacy = true } label: {
                            SettingsRow(icon: "lock.fill", title: "Gizlilik", color: "#533483")
                        }
                        Divider().background(.white.opacity(0.1))
                        Button { showHelp = true } label: {
                            SettingsRow(icon: "questionmark.circle.fill", title: "Yardım", color: "#0f3460")
                        }
                    }
                    .background(.white.opacity(0.08)).cornerRadius(20)
                    .overlay(RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1))
                    .padding(.horizontal, 24)

                    // Çıkış yap
                    Button { showLogoutAlert = true } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                            Text("Çıkış Yap").fontWeight(.semibold)
                        }
                        .foregroundColor(Color(hex: "#e94560"))
                        .frame(maxWidth: .infinity).padding()
                        .background(Color(hex: "#e94560").opacity(0.1)).cornerRadius(14)
                        .overlay(RoundedRectangle(cornerRadius: 14)
                            .stroke(Color(hex: "#e94560").opacity(0.3), lineWidth: 1))
                    }
                    .padding(.horizontal, 24).padding(.bottom, 100)
                }
            }
        }
        .onAppear {
            userEmail = Auth.auth().currentUser?.email ?? ""
            userName = Auth.auth().currentUser?.displayName ?? ""
            StudentStore.shared.fetchStudents()
        }
        .fullScreenCover(isPresented: $showEditProfile) { EditProfileView() }
        .fullScreenCover(isPresented: $showNotifications) { NotificationsView() }
        .fullScreenCover(isPresented: $showPrivacy) { PrivacyView() }
        .fullScreenCover(isPresented: $showHelp) { HelpView() }
        .fullScreenCover(isPresented: $showStudents) { StudentsView() }
        .alert("Çıkış Yap", isPresented: $showLogoutAlert) {
            Button("İptal", role: .cancel) {}
            Button("Çıkış Yap", role: .destructive) {
                try? Auth.auth().signOut()
                isLoggedIn = false
            }
        } message: {
            Text("Hesabından çıkış yapmak istediğine emin misin?")
        }
    }
}

struct StudentCard: View {
    let student: Student

    var body: some View {
        VStack(spacing: 10) {
            Text(student.gender.emoji).font(.system(size: 50))
                .frame(width: 70, height: 70)
                .background(.white.opacity(0.08)).clipShape(Circle())
                .overlay(Circle().stroke(LinearGradient(
                    colors: [Color(hex: "#e94560"), Color(hex: "#533483")],
                    startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 2))

            Text(student.name).font(.subheadline).fontWeight(.semibold)
                .foregroundColor(.white).lineLimit(1)
            Text("\(student.age) yaşında")
                .font(.caption).foregroundColor(.white.opacity(0.5))

            HStack(spacing: 4) {
                Image(systemName: "photo.fill").font(.system(size: 10))
                    .foregroundColor(Color(hex: "#e94560"))
                Text("\(student.photoCount) analiz")
                    .font(.caption2).foregroundColor(.white.opacity(0.4))
            }
            .padding(.horizontal, 10).padding(.vertical, 4)
            .background(.white.opacity(0.06)).cornerRadius(10)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16).padding(.horizontal, 8)
        .background(.white.opacity(0.08)).cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16)
            .stroke(Color.white.opacity(0.1), lineWidth: 1))
    }
}

struct StatCard: View {
    let value: String
    let label: String
    let icon: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon).font(.system(size: 22))
                .foregroundColor(Color(hex: "#e94560"))
            Text(value).font(.system(size: 28, weight: .bold)).foregroundColor(.white)
            Text(label).font(.caption).foregroundColor(.white.opacity(0.5))
        }
        .frame(maxWidth: .infinity).padding(.vertical, 20)
        .background(.white.opacity(0.08)).cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16)
            .stroke(Color.white.opacity(0.1), lineWidth: 1))
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    let color: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon).foregroundColor(.white)
                .frame(width: 32, height: 32)
                .background(Color(hex: color)).cornerRadius(8)
            Text(title).foregroundColor(.white).font(.subheadline)
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundColor(.white.opacity(0.3)).font(.caption)
        }
        .padding(.horizontal, 16).padding(.vertical, 14)
    }
}
