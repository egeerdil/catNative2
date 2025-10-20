import SwiftUI

struct ContentView: View {
    @StateObject private var supabaseService = SupabaseService.shared
    @State private var showOnboarding = true
    @State private var isLoading = true
    
    var body: some View {
        Group {
            if isLoading {
                AnyView(
                    VStack {
                        ProgressView()
                            .scaleEffect(1.5)
                        Text("Loading...")
                            .font(.headline)
                            .padding(.top)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color(.systemBackground))
                )
            } else if supabaseService.isAuthenticated {
                if supabaseService.isEmailConfirmed {
                    AnyView(MainTabView())
                } else {
                    AnyView(EmailConfirmationView())
                }
            } else if showOnboarding {
                AnyView(OnboardingView(showOnboarding: $showOnboarding))
            } else {
                AnyView(AuthView())
            }
        }
        .onAppear {
            Task {
                await supabaseService.checkAuthStatus()
                await MainActor.run {
                    isLoading = false
                }
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(LanguageService())
        .environmentObject(UsageService())
        .environmentObject(SubscriptionService())
}
