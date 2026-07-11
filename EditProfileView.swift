import SwiftUI
import FirebaseAuth

struct EditProfileView: View {
    @Environment(\.dismiss) var dismiss
    @State private var displayName = ""
    @State private var newEmail = ""
    @State private var currentPassword = ""
    @State private var newPassword = ""
    @State private var confirmPassword = ""
    @State private var deletePassword = ""
    @State private var showDeleteAlert = false
    @State private var errorMessage = ""
    @State private var successMessage = ""

    var initials: String {
        let name = displayName
        let parts = name.split(separator: " ")
        if parts.count >= 2 {
            return "\(parts[0].prefix(1))\(parts[1].prefix(1))".uppercased()
        } else if let first = parts.first {
            return String(first.prefix(2)).uppercased()
        }
        return "?"
    }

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

                        // Profil ikonu
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color(hex: "#e94560"), Color(hex: "#533483")],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 80, height: 80)
                            Text(initials.isEmpty ? "?" : initials)
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.white)
                        }
                        .padding(.top, 10)

                        // Mesajlar
                        if !errorMessage.isEmpty {
                            Text(errorMessage)
                                .foregroundColor(Color(hex: "#e94560"))
                                .font(.caption)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 24)
                        }

                        if !successMessage.isEmpty {
                            Text(successMessage)
                                .foregroundColor(.green)
                                .font(.caption)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 24)
                        }

                        // İsim Soyisim
                        SectionCard(title: "İsim Soyisim", icon: "person.fill") {
                            VStack(spacing: 12) {
                                HStack {
                                    Image(systemName: "person.fill")
                                        .foregroundColor(Color(hex: "#e94560"))
                                        .frame(width: 20)
                                    TextField("", text: $displayName,
                                              prompt: Text("İsim Soyisim").foregroundColor(.white.opacity(0.4)))
                                        .foregroundColor(.white)
                                        .autocapitalization(.words)
                                }
                                .padding()
                                .background(.white.opacity(0.08))
                                .cornerRadius(14)
                                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.15), lineWidth: 1))

                                Button {
                                    updateDisplayName()
                                } label: {
                                    Text("İsmi Güncelle")
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(
                                            LinearGradient(
                                                colors: [Color(hex: "#e94560"), Color(hex: "#533483")],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                        .cornerRadius(14)
                                }
                            }
                        }
                        .padding(.horizontal, 24)

                        // E-posta
                        SectionCard(title: "E-posta", icon: "envelope.fill") {
                            VStack(spacing: 12) {
                                HStack {
                                    Image(systemName: "envelope.fill")
                                        .foregroundColor(Color(hex: "#e94560"))
                                        .frame(width: 20)
                                    TextField("", text: $newEmail,
                                              prompt: Text("Yeni e-posta").foregroundColor(.white.opacity(0.4)))
                                        .foregroundColor(.white)
                                        .keyboardType(.emailAddress)
                                        .autocapitalization(.none)
                                }
                                .padding()
                                .background(.white.opacity(0.08))
                                .cornerRadius(14)
                                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.15), lineWidth: 1))

                                HStack {
                                    Image(systemName: "lock.fill")
                                        .foregroundColor(Color(hex: "#e94560"))
                                        .frame(width: 20)
                                    SecureField("", text: $currentPassword,
                                                prompt: Text("Mevcut şifre").foregroundColor(.white.opacity(0.4)))
                                        .foregroundColor(.white)
                                }
                                .padding()
                                .background(.white.opacity(0.08))
                                .cornerRadius(14)
                                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.15), lineWidth: 1))

                                Button {
                                    updateEmail()
                                } label: {
                                    Text("E-postayı Güncelle")
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(
                                            LinearGradient(
                                                colors: [Color(hex: "#e94560"), Color(hex: "#533483")],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                        .cornerRadius(14)
                                }
                            }
                        }
                        .padding(.horizontal, 24)

                        // Şifre
                        SectionCard(title: "Şifre Değiştir", icon: "lock.rotation") {
                            VStack(spacing: 12) {
                                HStack {
                                    Image(systemName: "lock.fill")
                                        .foregroundColor(Color(hex: "#e94560"))
                                        .frame(width: 20)
                                    SecureField("", text: $currentPassword,
                                                prompt: Text("Mevcut şifre").foregroundColor(.white.opacity(0.4)))
                                        .foregroundColor(.white)
                                }
                                .padding()
                                .background(.white.opacity(0.08))
                                .cornerRadius(14)
                                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.15), lineWidth: 1))

                                HStack {
                                    Image(systemName: "lock.rotation")
                                        .foregroundColor(Color(hex: "#e94560"))
                                        .frame(width: 20)
                                    SecureField("", text: $newPassword,
                                                prompt: Text("Yeni şifre (min. 6 karakter)").foregroundColor(.white.opacity(0.4)))
                                        .foregroundColor(.white)
                                }
                                .padding()
                                .background(.white.opacity(0.08))
                                .cornerRadius(14)
                                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.15), lineWidth: 1))

                                HStack {
                                    Image(systemName: "lock.shield.fill")
                                        .foregroundColor(Color(hex: "#e94560"))
                                        .frame(width: 20)
                                    SecureField("", text: $confirmPassword,
                                                prompt: Text("Yeni şifreyi tekrarla").foregroundColor(.white.opacity(0.4)))
                                        .foregroundColor(.white)
                                }
                                .padding()
                                .background(.white.opacity(0.08))
                                .cornerRadius(14)
                                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.15), lineWidth: 1))

                                Button {
                                    updatePassword()
                                } label: {
                                    Text("Şifreyi Güncelle")
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(
                                            LinearGradient(
                                                colors: [Color(hex: "#e94560"), Color(hex: "#533483")],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                        .cornerRadius(14)
                                }
                            }
                        }
                        .padding(.horizontal, 24)

                        // Hesabı Sil
                        SectionCard(title: "Hesabı Sil", icon: "trash.fill") {
                            VStack(spacing: 12) {
                                Text("Hesabınızı silmek için şifrenizi girin. Bu işlem geri alınamaz.")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.5))
                                    .multilineTextAlignment(.leading)

                                HStack {
                                    Image(systemName: "lock.fill")
                                        .foregroundColor(Color(hex: "#e94560"))
                                        .frame(width: 20)
                                    SecureField("", text: $deletePassword,
                                                prompt: Text("Şifrenizi girin").foregroundColor(.white.opacity(0.4)))
                                        .foregroundColor(.white)
                                }
                                .padding()
                                .background(.white.opacity(0.08))
                                .cornerRadius(14)
                                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color(hex: "#e94560").opacity(0.3), lineWidth: 1))

                                Button {
                                    showDeleteAlert = true
                                } label: {
                                    HStack(spacing: 8) {
                                        Image(systemName: "trash.fill")
                                        Text("Hesabı Kalıcı Olarak Sil")
                                            .fontWeight(.semibold)
                                    }
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(Color(hex: "#e94560"))
                                    .cornerRadius(14)
                                }
                                .disabled(deletePassword.isEmpty)
                                .opacity(deletePassword.isEmpty ? 0.5 : 1)
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationTitle("Hesabımı Düzenle")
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
            .alert("Hesabı Sil", isPresented: $showDeleteAlert) {
                Button("İptal", role: .cancel) {
                    deletePassword = ""
                }
                Button("Evet, Sil", role: .destructive) {
                    deleteAccount()
                }
            } message: {
                Text("Hesabınız kalıcı olarak silinecek. Bu işlem geri alınamaz.")
            }
        }
        .onAppear {
            displayName = Auth.auth().currentUser?.displayName ?? ""
            newEmail = Auth.auth().currentUser?.email ?? ""
        }
    }

    func updateDisplayName() {
        errorMessage = ""
        successMessage = ""
        guard !displayName.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = "İsim boş olamaz."
            return
        }
        let changeRequest = Auth.auth().currentUser?.createProfileChangeRequest()
        changeRequest?.displayName = displayName.trimmingCharacters(in: .whitespaces)
        changeRequest?.commitChanges { error in
            if error != nil {
                errorMessage = "İsim güncellenemedi."
            } else {
                successMessage = "✅ İsim başarıyla güncellendi!"
            }
        }
    }

    func updateEmail() {
        errorMessage = ""
        successMessage = ""
        guard !newEmail.isEmpty, !currentPassword.isEmpty else {
            errorMessage = "Tüm alanları doldurun."
            return
        }
        guard let user = Auth.auth().currentUser,
              let email = user.email else { return }

        let credential = EmailAuthProvider.credential(withEmail: email, password: currentPassword)
        user.reauthenticate(with: credential) { _, error in
            if error != nil {
                errorMessage = "Mevcut şifre hatalı."
                return
            }
            user.sendEmailVerification(beforeUpdatingEmail: newEmail) { error in
                if error != nil {
                    errorMessage = "E-posta güncellenemedi."
                } else {
                    successMessage = "✅ Doğrulama maili gönderildi!"
                    currentPassword = ""
                }
            }
        }
    }

    func updatePassword() {
        errorMessage = ""
        successMessage = ""
        guard !currentPassword.isEmpty, !newPassword.isEmpty, !confirmPassword.isEmpty else {
            errorMessage = "Tüm alanları doldurun."
            return
        }
        guard newPassword == confirmPassword else {
            errorMessage = "Yeni şifreler eşleşmiyor."
            return
        }
        guard newPassword.count >= 6 else {
            errorMessage = "Şifre en az 6 karakter olmalı."
            return
        }
        guard let user = Auth.auth().currentUser,
              let email = user.email else { return }

        let credential = EmailAuthProvider.credential(withEmail: email, password: currentPassword)
        user.reauthenticate(with: credential) { _, error in
            if error != nil {
                errorMessage = "Mevcut şifre hatalı."
                return
            }
            user.updatePassword(to: newPassword) { error in
                if error != nil {
                    errorMessage = "Şifre güncellenemedi."
                } else {
                    successMessage = "✅ Şifre başarıyla güncellendi!"
                    currentPassword = ""
                    newPassword = ""
                    confirmPassword = ""
                }
            }
        }
    }

    func deleteAccount() {
        guard !deletePassword.isEmpty else {
            errorMessage = "Şifre boş olamaz."
            return
        }
        guard let user = Auth.auth().currentUser,
              let email = user.email else { return }

        let credential = EmailAuthProvider.credential(withEmail: email, password: deletePassword)
        user.reauthenticate(with: credential) { _, error in
            if error != nil {
                errorMessage = "Şifre hatalı. Hesap silinemedi."
                deletePassword = ""
                return
            }
            user.delete { error in
                if error != nil {
                    errorMessage = "Hesap silinemedi. Tekrar deneyin."
                } else {
                    try? Auth.auth().signOut()
                    dismiss()
                }
            }
        }
    }
}

struct SectionCard<Content: View>: View {
    let title: String
    let icon: String
    let content: Content

    init(title: String, icon: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.icon = icon
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundColor(Color(hex: "#e94560"))
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)
            }
            content
        }
        .padding(16)
        .background(.white.opacity(0.08))
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
    }
}
