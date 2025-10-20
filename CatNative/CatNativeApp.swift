//
//  CatNativeApp.swift
//  CatNative
//
//  Created by Ege Erdil on 13.10.2025.
//

import SwiftUI

@main
struct CatNativeApp: App {
    @StateObject private var languageService = LanguageService()
    @StateObject private var usageService = UsageService()
    @StateObject private var subscriptionService = SubscriptionService()
    @State private var showPasswordReset = false
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(languageService)
                .environmentObject(usageService)
                .environmentObject(subscriptionService)
                .onOpenURL { url in
                    handlePasswordResetURL(url)
                }
                .sheet(isPresented: $showPasswordReset) {
                    PasswordResetView()
                        .environmentObject(languageService)
                }
        }
    }
    
    private func handlePasswordResetURL(_ url: URL) {
        print("🔗 Received URL: \(url)")
        
        if url.scheme == "catnative" && url.host == "reset-password" {
            // Use Supabase's built-in URL handling for authentication
            Task {
                do {
                    print("🔄 Handling URL with Supabase auth...")
                    try await SupabaseService.shared.client.auth.handle(url)
                    print("✅ URL handled successfully!")
                    
                    await MainActor.run {
                        showPasswordReset = true
                    }
                } catch {
                    print("❌ Failed to handle URL: \(error)")
                    // Still show the reset screen even if URL handling fails
                    await MainActor.run {
                        showPasswordReset = true
                    }
                }
            }
        }
    }
}
