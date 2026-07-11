import SwiftUI
import FirebaseAuth

struct RegisterView: View {
    @Binding var isLoggedIn: Bool
    @Environment(\.dismiss) var dismiss
    @State private var fullName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var isPasswordVisible = false
    @State private var errorMessage = ""
    @State private var isLoading = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: "#1a1a2e"), Color(hex: "#16213e"), Color(hex: "#0f3460")], startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea()

            ScrollView {
                VStack(spacing: 28) {
                    HStack {
                        Button { dismiss() } label: {
                            Image(systemName: "xmark").foregroundColor(.white.opacity(0.7)).padding(10).background(.white.opacity(0.1)).clipShape(Circle())
                        }
                        Spacer()
                    }.padding(.horizontal, 24).padding(.top, 20)

                    VStack(spacing: 8) {
                        Text("Hesap Oluştur")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        Text("ArtMind'a hoş geldin")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.6))
                    }

                    VStack(spacing: 16) {
                        // İsim Soyisim
                        HStack {
                            Image(systemName: "person.fill")
                                .foregroundColor(Color(hex: "#e94560"))
                                .frame(width: 20)
                            TextField("", text: $fullName, prompt: Text("İsim Soyisim").foregroundColor(.white.opacity(0.4)))
                                .foregroundColor(.white)
                                .autocapitalization(.words)
                        }
                        .padding()
                        .background(.white.opacity(0.08))
                        .cornerRadius(14)
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.15), lineWidth: 1))

                        // E-posta
                        HStack {
                            Image(systemName: "envelope.fill")
                                .foregroundColor(Color(hex: "#e94560"))
                                .frame(width: 20)
                            TextField("", text: $email, prompt: Text("E-posta").foregroundColor(.white.opacity(0.4)))
                                .foregroundColor(.white)
                                .keyboardType(.emailAddress)
                                .autocapitalization(.none)
                        }
                        .padding()
                        .background(.white.opacity(0.08))
                        .cornerRadius(14)
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.15), lineWidth: 1))

                        // Şifre
                        HStack {
                            Image(systemName: "lock.fill")
                                .foregroundColor(Color(hex: "#e94560"))
                                .frame(width: 20)
                            if isPasswordVisible {
                                TextField("", text: $password, prompt: Text("Şifre (min. 6 karakter)").foregroundColor(.white.opacity(0.4))).foregroundColor(.white)
                            } else {
                                SecureField("", text: $password, prompt: Text("Şifre (min. 6 karakter)").foregroundColor(.white.opacity(0.4))).foregroundColor(.white)
                            }
                            Button { isPasswordVisible.toggle() } label: {
                                Image(systemName: isPasswordVisible ? "eye.slash.fill" : "eye.fill").foregroundColor(.white.opacity(0.4))
                            }
                        }
                        .padding()
                        .background(.white.opacity(0.08))
                        .cornerRadius(14)
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.15), lineWidth: 1))

                        // Şifre tekrar
                        HStack {
                            Image(systemName: "lock.shield.fill")
                                .foregroundColor(Color(hex: "#e94560"))
                                .frame(width: 20)
                            SecureField("", text: $confirmPassword, prompt: Text("Şifreyi tekrarla").foregroundColor(.white.opacity(0.4))).foregroundColor(.white)
                        }
                        .padding()
                        .background(.white.opacity(0.08))
                        .cornerRadius(14)
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.15), lineWidth: 1))

                        if !errorMessage.isEmpty {
                            Text(errorMessage)
                                .foregroundColor(Color(hex: "#e94560"))
                                .font(.caption)
                                .multilineTextAlignment(.center)
                        }
                    }.padding(.horizontal, 24)

                    Button { register() } label: {
                        if isLoading {
                            ProgressView().tint(.white).frame(maxWidth: .infinity).padding()
                        } else {
                            Text("Kayıt Ol").font(.headline).foregroundColor(.white).frame(maxWidth: .infinity).padding()
                        }
                    }
                    .background(LinearGradient(colors: [Color(hex: "#e94560"), Color(hex: "#533483")], startPoint: .leading, endPoint: .trailing))
                    .cornerRadius(14)
                    .shadow(color: Color(hex: "#e94560").opacity(0.5), radius: 10, y: 4)
                    .padding(.horizontal, 24)
                    .disabled(isLoading)

                    HStack(spacing: 4) {
                        Text("Zaten hesabın var mı?").foregroundColor(.white.opacity(0.5))
                        Button("Giriş Yap") { dismiss() }
                            .foregroundColor(Color(hex: "#f5a623")).fontWeight(.semibold)
                    }.font(.footnote).padding(.bottom, 40)
                }
            }
        }
    }

    func register() {
        guard !fullName.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = "İsim soyisim gerekli."
            return
        }
        guard password == confirmPassword else {
            errorMessage = "Şifreler eşleşmiyor."
            return
        }
        guard password.count >= 6 else {
            errorMessage = "Şifre en az 6 karakter olmalı."
            return
        }
        isLoading = true
        errorMessage = ""

        Auth.auth().createUser(withEmail: email, password: password) { result, error in
            if let error = error {
                isLoading = false
                let code = (error as NSError).code
                switch code {
                case 17007: errorMessage = "Bu e-posta zaten kullanımda."
                case 17008: errorMessage = "Geçersiz e-posta adresi."
                default: errorMessage = "Bir hata oluştu. Tekrar deneyin."
                }
                return
            }

            // İsim kaydet
            let changeRequest = result?.user.createProfileChangeRequest()
            changeRequest?.displayName = fullName.trimmingCharacters(in: .whitespaces)
            changeRequest?.commitChanges { _ in
                isLoading = false
                isLoggedIn = true
                dismiss()
            }
        }
    }
}
