//
//  EmailConfirmationView.swift
//  CatNative
//
//  Created by Ege Erdil on 13.10.2025.
//

import SwiftUI

struct EmailConfirmationView: View {
    @EnvironmentObject var languageService: LanguageService
    @StateObject private var supabaseService = SupabaseService.shared
    @State private var isResending = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var alertTitle = ""
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            // Icon
            Image(systemName: "envelope.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.blue)
            
            // Title
            Text(languageService.translate("confirm_your_email"))
                .font(.largeTitle)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
            
            // Description
            VStack(spacing: 16) {
                Text(languageService.translate("confirmation_email_sent"))
                    .font(.body)
                    .foregroundColor(.secondary)
                
                Text(supabaseService.currentUser?.email ?? "")
                    .font(.headline)
                    .foregroundColor(.primary)
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                
                Text(languageService.translate("check_email_instructions"))
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            Spacer()
            
            // Resend button
            Button(action: resendConfirmation) {
                HStack {
                    if isResending {
                        ProgressView()
                            .scaleEffect(0.8)
                            .foregroundColor(.white)
                    }
                    Text(isResending ? "Sending..." : "Resend Confirmation Email")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .disabled(isResending)
            .padding(.horizontal)
            
            // Sign out button
            Button(action: signOut) {
                Text(languageService.translate("sign_out"))
                    .foregroundColor(.red)
                    .padding()
            }
            
            Spacer()
        }
        .padding()
        .alert(alertTitle, isPresented: $showAlert) {
            Button(languageService.translate("ok")) { }
        } message: {
            Text(alertMessage)
        }
        .onAppear {
            // Check email confirmation status periodically
            startEmailCheckTimer()
        }
    }
    
    private func resendConfirmation() {
        Task {
            await MainActor.run {
                isResending = true
            }
            
            do {
                try await supabaseService.resendEmailConfirmation()
                await MainActor.run {
                    alertTitle = "Email Sent"
                    alertMessage = "Confirmation email has been sent. Please check your inbox."
                    showAlert = true
                    isResending = false
                }
            } catch {
                await MainActor.run {
                    alertTitle = "Error"
                    alertMessage = "Failed to send confirmation email: \(error.localizedDescription)"
                    showAlert = true
                    isResending = false
                }
            }
        }
    }
    
    private func signOut() {
        Task {
            do {
                try await supabaseService.signOut()
            } catch {
                await MainActor.run {
                    alertTitle = "Error"
                    alertMessage = "Failed to sign out: \(error.localizedDescription)"
                    showAlert = true
                }
            }
        }
    }
    
    private func startEmailCheckTimer() {
        Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { _ in
            Task {
                await supabaseService.checkAuthStatus()
            }
        }
    }
}

#Preview {
    EmailConfirmationView()
}
