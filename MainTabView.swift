import SwiftUI

struct MainTabView: View {
    @Binding var isLoggedIn: Bool
    @State private var selectedTab = 0
    @State private var showCreate = false
    
    var body: some View {
        ZStack(alignment: .bottom) {
            
            // Sayfa içeriği
            Group {
                switch selectedTab {
                case 0:
                    HomeView()
                case 2:
                    ProfileView(isLoggedIn: $isLoggedIn)
                default:
                    HomeView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // Custom Tab Bar
            ZStack {
                // Arka plan
                RoundedRectangle(cornerRadius: 30)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 30)
                            .stroke(Color.white.opacity(0.15), lineWidth: 1)
                    )
                    .frame(height: 70)
                    .shadow(color: .black.opacity(0.3), radius: 20, y: 5)
                
                HStack(spacing: 0) {
                    // Anasayfa
                    Button {
                        selectedTab = 0
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: selectedTab == 0 ? "house.fill" : "house")
                                .font(.system(size: 22))
                                .foregroundColor(selectedTab == 0 ? Color(hex: "#e94560") : .white.opacity(0.5))
                            Text("Anasayfa")
                                .font(.system(size: 10))
                                .foregroundColor(selectedTab == 0 ? Color(hex: "#e94560") : .white.opacity(0.5))
                        }
                        .frame(maxWidth: .infinity)
                    }
                    
                    // Ortadaki + butonu
                    Button {
                        showCreate = true
                    } label: {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color(hex: "#e94560"), Color(hex: "#533483")],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 58, height: 58)
                                .shadow(color: Color(hex: "#e94560").opacity(0.6), radius: 10, y: 4)
                            
                            Image(systemName: "plus")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                        }
                        .offset(y: -16)
                    }
                    .frame(maxWidth: .infinity)
                    
                    // Profil
                    Button {
                        selectedTab = 2
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: selectedTab == 2 ? "person.fill" : "person")
                                .font(.system(size: 22))
                                .foregroundColor(selectedTab == 2 ? Color(hex: "#e94560") : .white.opacity(0.5))
                            Text("Profil")
                                .font(.system(size: 10))
                                .foregroundColor(selectedTab == 2 ? Color(hex: "#e94560") : .white.opacity(0.5))
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, 16)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 20)
        }
        .ignoresSafeArea(edges: .bottom)
        .sheet(isPresented: $showCreate) {
            CreateView()
        }
    }
}
