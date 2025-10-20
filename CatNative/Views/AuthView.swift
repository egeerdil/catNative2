//
//  AuthView.swift
//  CatNative
//
//  Created by Ege Erdil on 13.10.2025.
//

import SwiftUI

struct AuthView: View {
    @EnvironmentObject var languageService: LanguageService
    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var mode: AuthMode = .signIn
    @State private var message: String?
    @State private var messageType: MessageType = .success
    @State private var showPassword = false
    @State private var passwordValidation = PasswordValidation()
    
    enum AuthMode {
        case signIn, signUp, forgotPassword
    }
    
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
                    authFormView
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
                Text("🐱")
                    .font(.system(size: 80))
                
                Text(languageService.translate("app_title"))
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Text(languageService.translate("app_subtitle"))
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            // Mode Selector
            Picker("Auth Mode", selection: $mode) {
                Text(languageService.translate("sign_in")).tag(AuthMode.signIn)
                Text(languageService.translate("sign_up")).tag(AuthMode.signUp)
                Text(languageService.translate("forgot_password")).tag(AuthMode.forgotPassword)
            }
            .pickerStyle(SegmentedPickerStyle())
            .padding(.horizontal)
        }
    }
    
    private var authFormView: some View {
        VStack(spacing: 20) {
            // Email Field
            VStack(alignment: .leading, spacing: 8) {
                Text(languageService.translate("email"))
                    .font(.headline)
                    .foregroundColor(.primary)
                
                TextField(languageService.translate("email_placeholder"), text: $email)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
            }
            
            // Password Field (only for sign in and sign up)
            if mode != .forgotPassword {
                VStack(alignment: .leading, spacing: 8) {
                    Text(languageService.translate("password"))
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    HStack {
                        if showPassword {
                            TextField(languageService.translate("password_placeholder"), text: $password)
                        } else {
                            SecureField(languageService.translate("password_placeholder"), text: $password)
                        }
                        
                        Button(action: { showPassword.toggle() }) {
                            Image(systemName: showPassword ? "eye.slash" : "eye")
                                .foregroundColor(.secondary)
                        }
                    }
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .onChange(of: password) { newValue in
                        validatePassword(newValue)
                    }
                    
                    // Password validation (only for sign up)
                    if mode == .signUp {
                        passwordValidationView
                    }
                }
            }
        }
    }
    
    private var passwordValidationView: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(languageService.translate("password_requirements"))
                .font(.caption)
                .foregroundColor(.secondary)
            
            VStack(alignment: .leading, spacing: 2) {
                validationRow(
                    isValid: passwordValidation.length,
                    text: languageService.translate("password_length")
                )
                validationRow(
                    isValid: passwordValidation.letter,
                    text: languageService.translate("password_letter")
                )
                validationRow(
                    isValid: passwordValidation.number,
                    text: languageService.translate("password_number")
                )
                validationRow(
                    isValid: passwordValidation.special,
                    text: languageService.translate("password_special")
                )
            }
        }
    }
    
    private func validationRow(isValid: Bool, text: String) -> some View {
        HStack {
            Image(systemName: isValid ? "checkmark.circle.fill" : "circle")
                .foregroundColor(isValid ? .green : .gray)
                .font(.caption)
            
            Text(text)
                .font(.caption)
                .foregroundColor(isValid ? .green : .gray)
        }
    }
    
    private var messageView: some View {
        Group {
            if let message = message {
                HStack {
                    Image(systemName: messageType == .error ? "exclamationmark.triangle" : "checkmark.circle")
                        .foregroundColor(messageType == .error ? .red : .green)
                    
                    Text(message)
                        .foregroundColor(messageType == .error ? .red : .green)
                        .font(.body)
                }
                .padding()
                .background(
                    (messageType == .error ? Color.red : Color.green)
                        .opacity(0.1)
                )
                .cornerRadius(8)
            }
        }
    }
    
    private var actionButtons: some View {
        VStack(spacing: 16) {
            // Primary Action Button
            Button(action: performAuthAction) {
                HStack {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Text(getActionButtonText())
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    (mode == .signUp && !passwordValidation.isValid) ? 
                    Color.gray : Color.orange
                )
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .disabled(isLoading || (mode == .signUp && !passwordValidation.isValid))
            
            // Secondary Action Button
            if mode == .signIn {
                Button(action: { mode = .forgotPassword }) {
                    Text(languageService.translate("forgot_password"))
                        .foregroundColor(.orange)
                        .font(.body)
                }
            }
        }
    }
    
    private func getActionButtonText() -> String {
        switch mode {
        case .signIn:
            return languageService.translate("sign_in")
        case .signUp:
            return languageService.translate("sign_up")
        case .forgotPassword:
            return languageService.translate("reset_password")
        }
    }
    
    private func performAuthAction() {
        isLoading = true
        message = nil
        
        switch mode {
        case .signIn:
            signInWithEmail()
        case .signUp:
            signUpWithEmail()
        case .forgotPassword:
            resetPassword()
        }
    }
    
    private func signInWithEmail() {
        Task {
            do {
                if email.isEmpty || password.isEmpty {
                    await MainActor.run {
                        message = languageService.translate("fill_all_fields")
                        messageType = .error
                        isLoading = false
                    }
                    return
                }
                
                try await SupabaseService.shared.signIn(email: email, password: password)
                
                await MainActor.run {
                    message = languageService.translate("sign_in_success")
                    messageType = .success
                    isLoading = false
                    // In a real app, you would navigate to the main app here
                }
            } catch {
                await MainActor.run {
                    message = error.localizedDescription
                    messageType = .error
                    isLoading = false
                }
            }
        }
    }
    
    private func signUpWithEmail() {
        Task {
            do {
                if email.isEmpty || password.isEmpty {
                    await MainActor.run {
                        message = languageService.translate("fill_all_fields")
                        messageType = .error
                        isLoading = false
                    }
                    return
                }
                
                if !passwordValidation.isValid {
                    await MainActor.run {
                        message = languageService.translate("password_requirements_not_met")
                        messageType = .error
                        isLoading = false
                    }
                    return
                }
                
                try await SupabaseService.shared.signUp(email: email, password: password)
                
                await MainActor.run {
                    // Show a blocking alert that asks the user to confirm email
                    message = languageService.translate("We sent a confirmation email. Please confirm to continue.")
                    messageType = .success
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    message = error.localizedDescription
                    messageType = .error
                    isLoading = false
                }
            }
        }
    }
    
    private func resetPassword() {
        Task {
            do {
                if email.isEmpty {
                    await MainActor.run {
                        message = languageService.translate("enter_email")
                        messageType = .error
                        isLoading = false
                    }
                    return
                }
                
                try await SupabaseService.shared.resetPassword(email: email)
                
                await MainActor.run {
                    message = languageService.translate("reset_password_sent")
                    messageType = .success
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    message = error.localizedDescription
                    messageType = .error
                    isLoading = false
                }
            }
        }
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

#Preview {
    AuthView()
        .environmentObject(LanguageService())
}
