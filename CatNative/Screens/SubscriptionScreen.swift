//
//  SubscriptionScreen.swift
//  CatNative
//
//  Created by Ege Erdil on 13.10.2025.
//

import SwiftUI
import RevenueCat

struct SubscriptionScreen: View {
    @EnvironmentObject var languageService: LanguageService
    @EnvironmentObject var subscriptionService: SubscriptionService
    @Environment(\.dismiss) private var dismiss
    
    @State private var offerings: Offerings?
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showError = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    headerView
                    
                    if subscriptionService.isPremiumActive {
                        activeSubscriptionView
                    } else {
                        benefitsView
                        pricingView
                        purchaseButtons
                    }
                    
                    restoreButton
                }
                .padding()
            }
            .navigationTitle(languageService.translate("premium_title"))
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(languageService.translate("done")) {
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            loadOfferings()
        }
        .alert(languageService.translate("error"), isPresented: $showError) {
            Button(languageService.translate("ok")) { }
        } message: {
            Text(errorMessage ?? "Unknown error")
        }
    }
    
    private var headerView: some View {
        VStack(spacing: 16) {
            Image(systemName: "crown.fill")
                .font(.system(size: 60))
                .foregroundColor(.orange)
            
            Text(languageService.translate("unlock_premium_features"))
                .font(.largeTitle)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
            
            Text(languageService.translate("get_unlimited_access"))
                .font(.title3)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
    
    private var activeSubscriptionView: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 50))
                .foregroundColor(.green)
            
            Text(languageService.translate("premium_active"))
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.green)
            
            Text(languageService.translate("unlimited_access_message"))
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            if subscriptionService.premiumSource == .sandbox {
                Text(languageService.translate("sandbox_mode"))
                    .font(.caption)
                    .foregroundColor(.orange)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.orange.opacity(0.1))
                    .cornerRadius(8)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
    
    private var benefitsView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(languageService.translate("premium_benefits"))
                .font(.title2)
                .fontWeight(.bold)
            
            VStack(spacing: 12) {
                BenefitRow(icon: "infinity", title: "Unlimited AI Analysis", description: "No daily limits on any feature")
                BenefitRow(icon: "arrow.clockwise", title: "Daily Reset", description: "Usage resets every day at midnight")
                BenefitRow(icon: "star.fill", title: "Priority Support", description: "Get help faster with premium support")
                BenefitRow(icon: "sparkles", title: "Early Access", description: "Try new features before everyone else")
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
    
    private var pricingView: some View {
        VStack(spacing: 16) {
            Text(languageService.translate("choose_your_plan"))
                .font(.title2)
                .fontWeight(.bold)
            
            if let offerings = offerings, let currentOffering = offerings.current {
                ForEach(currentOffering.availablePackages, id: \.identifier) { package in
                    PricingCard(package: package) {
                        purchasePackage(package)
                    }
                }
            } else if isLoading {
                ProgressView("Loading plans...")
                    .frame(height: 100)
            } else {
                Text(languageService.translate("no_subscription_plans"))
                    .foregroundColor(.secondary)
                    .frame(height: 100)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
    
    private var purchaseButtons: some View {
        VStack(spacing: 12) {
            if subscriptionService.isLoading {
                ProgressView()
                    .frame(height: 50)
            }
        }
    }
    
    private var restoreButton: some View {
        Button(action: restorePurchases) {
            Text(languageService.translate("restore_purchases"))
                .font(.body)
                .foregroundColor(.blue)
        }
        .disabled(subscriptionService.isLoading)
    }
    
    private func loadOfferings() {
        Task {
            do {
                isLoading = true
                let offerings = try await subscriptionService.getAvailableOfferings()
                await MainActor.run {
                    self.offerings = offerings
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                    showError = true
                    isLoading = false
                }
            }
        }
    }
    
    private func purchasePackage(_ package: Package) {
        Task {
            do {
                try await subscriptionService.purchaseSubscription(planId: package.storeProduct.productIdentifier)
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                    showError = true
                }
            }
        }
    }
    
    private func restorePurchases() {
        Task {
            do {
                try await subscriptionService.restorePurchases()
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                    showError = true
                }
            }
        }
    }
}

struct BenefitRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.orange)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
    }
}

struct PricingCard: View {
    @EnvironmentObject var languageService: LanguageService
    let package: Package
    let onPurchase: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(package.storeProduct.localizedTitle)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text(package.storeProduct.localizedDescription)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(package.storeProduct.localizedPriceString)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                    
                    Text(package.packageType.displayName)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Button(action: onPurchase) {
                Text(languageService.translate("subscribe"))
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.orange)
                    .cornerRadius(12)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

extension PackageType {
    var displayName: String {
        switch self {
        case .monthly:
            return "Monthly"
        case .annual:
            return "Annual"
        case .weekly:
            return "Weekly"
        case .twoMonth:
            return "2 Months"
        case .threeMonth:
            return "3 Months"
        case .sixMonth:
            return "6 Months"
        case .custom:
            return "Custom"
        case .lifetime:
            return "Lifetime"
        @unknown default:
            return "Unknown"
        }
    }
}

#Preview {
    SubscriptionScreen()
        .environmentObject(LanguageService())
        .environmentObject(SubscriptionService())
}