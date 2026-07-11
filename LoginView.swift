import SwiftUI
import FirebaseAuth

struct LoginView: View {
    @Binding var isLoggedIn: Bool
    @State private var email = ""
    @State private var password = ""
    @State private var isPasswordVisible = false
    @State private var showRegister = false
    @State private var showForgotPassword = false
    @State private var errorMessage = ""
    @State private var isLoading = false
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(hex: "#1a1a2e"),
                    Color(hex: "#16213e"),
                    Color(hex: "#0f3460")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            GeometryReader { geo in
                Circle()
                    .fill(Color(hex: "#e94560").opacity(0.3))
                    .frame(width: 300, height: 300)
                    .blur(radius: 60)
                    .offset(x: -80, y: -100)
                Circle()
                    .fill(Color(hex: "#533483").opacity(0.4))
                    .frame(width: 250, height: 250)
                    .blur(radius: 60)
                    .offset(x: geo.size.width - 150, y: geo.size.height - 300)
                Circle()
                    .fill(Color(hex: "#f5a623").opacity(0.2))
                    .frame(width: 200, height: 200)
                    .blur(radius: 50)
                    .offset(x: geo.size.width / 2 - 100, y: geo.size.height / 2)
            }
            
            ScrollView {
                VStack(spacing: 32) {
                    
                    VStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color(hex: "#e94560"), Color(hex: "#533483")],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 90, height: 90)
                            Text("🎨")
                                .font(.system(size: 40))
                        }
                        Text("ArtMind")
                            .font(.system(size: 38, weight: .bold, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color(hex: "#e94560"), Color(hex: "#f5a623")],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                        Text("Sanatın sınırlarını keşfet")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.6))
                    }
                    .padding(.top, 60)
                    
                    VStack(spacing: 16) {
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
                        
                        HStack {
                            Image(systemName: "lock.fill")
                                .foregroundColor(Color(hex: "#e94560"))
                                .frame(width: 20)
                            if isPasswordVisible {
                                TextField("", text: $password, prompt: Text("Şifre").foregroundColor(.white.opacity(0.4)))
                                    .foregroundColor(.white)
                            } else {
                                SecureField("", text: $password, prompt: Text("Şifre").foregroundColor(.white.opacity(0.4)))
                                    .foregroundColor(.white)
                            }
                            Button {
                                isPasswordVisible.toggle()
                            } label: {
                                Image(systemName: isPasswordVisible ? "eye.slash.fill" : "eye.fill")
                                    .foregroundColor(.white.opacity(0.4))
                            }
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
                        
                        HStack {
                            Spacer()
                            Button("Şifremi unuttum") {
                                showForgotPassword = true
                            }
                            .font(.footnote)
                            .foregroundColor(Color(hex: "#f5a623"))
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    Button {
                        login()
                    } label: {
                        if isLoading {
                            ProgressView()
                                .tint(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                        } else {
                            Text("Giriş Yap")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                        }
                    }
                    .background(
                        LinearGradient(
                            colors: [Color(hex: "#e94560"), Color(hex: "#533483")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(14)
                    .shadow(color: Color(hex: "#e94560").opacity(0.5), radius: 10, y: 4)
                    .padding(.horizontal, 24)
                    .disabled(isLoading)
                    
                    HStack {
                        Rectangle().fill(.white.opacity(0.2)).frame(height: 1)
                        Text("veya").font(.caption).foregroundColor(.white.opacity(0.4))
                        Rectangle().fill(.white.opacity(0.2)).frame(height: 1)
                    }
                    .padding(.horizontal, 24)
                    
                    Button {
                        // Apple Sign In - ileride eklenecek
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "apple.logo")
                            Text("Apple ile Giriş Yap")
                                .font(.headline)
                        }
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(14)
                    }
                    .padding(.horizontal, 24)
                    
                    HStack(spacing: 4) {
                        Text("Hesabın yok mu?")
                            .foregroundColor(.white.opacity(0.5))
                        Button("Kayıt Ol") {
                            showRegister = true
                        }
                        .foregroundColor(Color(hex: "#f5a623"))
                        .fontWeight(.semibold)
                    }
                    .font(.footnote)
                    .padding(.bottom, 40)
                }
            }
        }
        .sheet(isPresented: $showRegister) {
            RegisterView(isLoggedIn: $isLoggedIn)
        }
        .sheet(isPresented: $showForgotPassword) {
            ForgotPasswordView()
        }
    }
    
    func login() {
        isLoading = true
        errorMessage = ""
        Auth.auth().signIn(withEmail: email, password: password) { result, error in
            isLoading = false
            if let error = error {
                errorMessage = errorToTurkish(error)
            } else {
                isLoggedIn = true
            }
        }
    }
    
    func errorToTurkish(_ error: Error) -> String {
        let code = (error as NSError).code
        switch code {
        case 17008: return "Geçersiz e-posta adresi."
        case 17009: return "Şifre hatalı."
        case 17011: return "Bu e-posta ile kayıtlı hesap bulunamadı."
        case 17010: return "Çok fazla deneme. Lütfen bekleyin."
        default: return "Bir hata oluştu. Tekrar deneyin."
        }
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }
}
