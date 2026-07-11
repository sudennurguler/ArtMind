import SwiftUI
import FirebaseAuth

struct ForgotPasswordView: View {
    @Environment(\.dismiss) var dismiss
    @State private var email = ""
    @State private var message = ""
    @State private var isSuccess = false
    @State private var isLoading = false
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#1a1a2e"), Color(hex: "#16213e"), Color(hex: "#0f3460")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 32) {
                
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(.white.opacity(0.7))
                            .padding(10)
                            .background(.white.opacity(0.1))
                            .clipShape(Circle())
                    }
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                
                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(Color(hex: "#f5a623").opacity(0.2))
                            .frame(width: 80, height: 80)
                        Image(systemName: "key.fill")
                            .font(.system(size: 32))
                            .foregroundColor(Color(hex: "#f5a623"))
                    }
                    
                    Text("Şifremi Unuttum")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text("E-posta adresinizi girin, şifre sıfırlama bağlantısı gönderelim.")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                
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
                    
                    if !message.isEmpty {
                        Text(message)
                            .foregroundColor(isSuccess ? Color.green : Color(hex: "#e94560"))
                            .font(.caption)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.horizontal, 24)
                
                Button {
                    sendReset()
                } label: {
                    if isLoading {
                        ProgressView().tint(.white)
                            .frame(maxWidth: .infinity).padding()
                    } else {
                        Text("Sıfırlama Bağlantısı Gönder")
                            .font(.headline).foregroundColor(.white)
                            .frame(maxWidth: .infinity).padding()
                    }
                }
                .background(
                    LinearGradient(
                        colors: [Color(hex: "#f5a623"), Color(hex: "#e94560")],
                        startPoint: .leading, endPoint: .trailing
                    )
                )
                .cornerRadius(14)
                .shadow(color: Color(hex: "#f5a623").opacity(0.5), radius: 10, y: 4)
                .padding(.horizontal, 24)
                .disabled(isLoading || isSuccess)
                
                Spacer()
            }
        }
    }
    
    func sendReset() {
        isLoading = true
        message = ""
        Auth.auth().sendPasswordReset(withEmail: email) { error in
            isLoading = false
            if let error = error {
                let code = (error as NSError).code
                switch code {
                case 17008: message = "Geçersiz e-posta adresi."
                case 17011: message = "Bu e-posta ile kayıtlı hesap bulunamadı."
                default: message = "Bir hata oluştu. Tekrar deneyin."
                }
            } else {
                isSuccess = true
                message = "✅ Sıfırlama bağlantısı e-postanıza gönderildi!"
            }
        }
    }
}
