//
//  PasswordResetView.swift
//  CatNative
//
//  Created by Ege Erdil on 13.10.2025.
//

import SwiftUI

enum PasswordResetError: Error, LocalizedError {
    case noValidSession
    case invalidPassword
    case networkError
    
    var errorDescription: String? {
        switch self {
        case .noValidSession:
            return "No valid session found. Please request a new password reset link."
        case .invalidPassword:
            return "Invalid password. Please check the password requirements."
        case .networkError:
            return "Network error. Please check your connection and try again."
        }
    }
}

struct PasswordResetView: View {
    @EnvironmentObject var languageService: LanguageService
    @Environment(\.dismiss) private var dismiss
    
    @State private var newPassword = ""
    @State private var confirmPassword = ""
    @State private var isLoading = false
    @State private var message: String?
    @State private var messageType: MessageType = .success
    @State private var showPassword = false
    @State private var showConfirmPassword = false
    @State private var passwordValidation = PasswordValidation()
    
    enum MessageType {
        case error, success
    }
    
    struct PasswordValidation {
        var length = false
        var letter = false
        var number = false
        var special = false
        
        var isValid: Bool {
            length && letter && number && special
        }
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 30) {
                    headerView
                    passwordFormView
                    messageView
                    actionButtons
                }
                .padding()
            }
            .navigationTitle("")
            .navigationBarHidden(true)
            .onTapGesture {
                // Dismiss keyboard when tapping outside text fields
                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
            }
        }
    }
    
    private var headerView: some View {
        VStack(spacing: 20) {
            // App Logo/Title
            VStack {
                Text("🔐")
                    .font(.system(size: 80))
                
                Text(languageService.translate("reset_password"))
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Text("Enter your new password")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
    }
    
    private var passwordFormView: some View {
        VStack(spacing: 20) {
            // New Password Field
            VStack(alignment: .leading, spacing: 8) {
                Text("New Password")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                HStack {
                    if showPassword {
                        TextField("Enter new password", text: $newPassword)
                            .onChange(of: newPassword) { _, newValue in
                                validatePassword(newValue)
                            }
                    } else {
                        SecureField("Enter new password", text: $newPassword)
                            .onChange(of: newPassword) { _, newValue in
                                validatePassword(newValue)
                            }
                    }
                    
                    Button(action: { showPassword.toggle() }) {
                        Image(systemName: showPassword ? "eye.slash" : "eye")
                            .foregroundColor(.secondary)
                    }
                }
                .textFieldStyle(RoundedBorderTextFieldStyle())
                
                // Password validation indicators
                if !newPassword.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        PasswordRequirementView(
                            text: "At least 8 characters",
                            isMet: passwordValidation.length
                        )
                        PasswordRequirementView(
                            text: "At least one letter",
                            isMet: passwordValidation.letter
                        )
                        PasswordRequirementView(
                            text: "At least one number",
                            isMet: passwordValidation.number
                        )
                        PasswordRequirementView(
                            text: "At least one special character",
                            isMet: passwordValidation.special
                        )
                    }
                    .padding(.top, 4)
                }
            }
            
            // Confirm Password Field
            VStack(alignment: .leading, spacing: 8) {
                Text("Confirm Password")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                HStack {
                    if showConfirmPassword {
                        TextField("Confirm new password", text: $confirmPassword)
                    } else {
                        SecureField("Confirm new password", text: $confirmPassword)
                    }
                    
                    Button(action: { showConfirmPassword.toggle() }) {
                        Image(systemName: showConfirmPassword ? "eye.slash" : "eye")
                            .foregroundColor(.secondary)
                    }
                }
                .textFieldStyle(RoundedBorderTextFieldStyle())
                
                // Password match indicator
                if !confirmPassword.isEmpty {
                    HStack {
                        Image(systemName: passwordsMatch ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .foregroundColor(passwordsMatch ? .green : .red)
                        Text(passwordsMatch ? "Passwords match" : "Passwords don't match")
                            .font(.caption)
                            .foregroundColor(passwordsMatch ? .green : .red)
                    }
                    .padding(.top, 4)
                }
            }
        }
    }
    
    private var messageView: some View {
        Group {
            if let message = message {
                HStack {
                    Image(systemName: messageType == .success ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                        .foregroundColor(messageType == .success ? .green : .red)
                    
                    Text(message)
                        .foregroundColor(messageType == .success ? .green : .red)
                        .font(.subheadline)
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(messageType == .success ? Color.green.opacity(0.1) : Color.red.opacity(0.1))
                )
            }
        }
    }
    
    private var actionButtons: some View {
        VStack(spacing: 15) {
            // Reset Password Button
            Button(action: resetPassword) {
                HStack {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    }
                    
                    Text(isLoading ? "Updating..." : "Update Password")
                        .fontWeight(.semibold)
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(canResetPassword ? Color.orange : Color.gray)
                )
            }
            .disabled(!canResetPassword || isLoading)
            
            // Request New Reset Link Button
            Button(action: requestNewResetLink) {
                Text("Request New Reset Link")
                    .foregroundColor(.orange)
                    .fontWeight(.medium)
            }
            
            // Cancel Button
            Button(action: { dismiss() }) {
                Text("Cancel")
                    .foregroundColor(.secondary)
                    .fontWeight(.medium)
            }
        }
    }
    
    // MARK: - Computed Properties
    
    private var passwordsMatch: Bool {
        !newPassword.isEmpty && !confirmPassword.isEmpty && newPassword == confirmPassword
    }
    
    private var canResetPassword: Bool {
        passwordValidation.isValid && passwordsMatch
    }
    
    // MARK: - Actions
    
    private func resetPassword() {
        isLoading = true
        message = nil
        
        Task {
            do {
                print("🔄 Attempting to update password...")
                print("🔍 Current auth status: \(SupabaseService.shared.isAuthenticated)")
                
                // For password reset, we should have a valid session from the reset link
                // If not, the user needs to request a new reset link
                guard SupabaseService.shared.isAuthenticated else {
                    throw PasswordResetError.noValidSession
                }
                
                try await SupabaseService.shared.updatePassword(newPassword: newPassword)
                print("✅ Password updated successfully!")
                
                await MainActor.run {
                    message = "Password updated successfully!"
                    messageType = .success
                    isLoading = false
                    
                    // Dismiss after a short delay
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        dismiss()
                    }
                }
            } catch {
                print("❌ Password update failed: \(error)")
                await MainActor.run {
                    let errorMessage = getDetailedErrorMessage(error)
                    message = errorMessage
                    messageType = .error
                    isLoading = false
                }
            }
        }
    }
    
    private func getDetailedErrorMessage(_ error: Error) -> String {
        // Handle our custom password reset errors first
        if let passwordResetError = error as? PasswordResetError {
            return passwordResetError.localizedDescription
        }
        
        let errorString = error.localizedDescription
        
        if errorString.contains("session") || errorString.contains("auth") {
            return "Authentication error. Please try requesting a new password reset link."
        } else if errorString.contains("password") {
            return "Password update failed. Please check your password requirements."
        } else if errorString.contains("network") || errorString.contains("connection") {
            return "Network error. Please check your connection and try again."
        } else {
            return "Failed to update password: \(errorString)"
        }
    }
    
    private func requestNewResetLink() {
        message = "Please go back to the sign-in screen and tap 'Forgot Password' to request a new reset link."
        messageType = .error
    }
    
    private func validatePassword(_ password: String) {
        passwordValidation = PasswordValidation(
            length: password.count >= 8,
            letter: password.range(of: "[a-zA-Z]", options: .regularExpression) != nil,
            number: password.range(of: "[0-9]", options: .regularExpression) != nil,
            special: password.range(of: "[!@#$%^&*(),.?\":{}|<>]", options: .regularExpression) != nil
        )
    }
}

struct PasswordRequirementView: View {
    let text: String
    let isMet: Bool
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: isMet ? "checkmark.circle.fill" : "circle")
                .foregroundColor(isMet ? .green : .gray)
                .font(.caption)
            
            Text(text)
                .font(.caption)
                .foregroundColor(isMet ? .green : .gray)
        }
    }
}

#Preview {
    PasswordResetView()
        .environmentObject(LanguageService())
}
