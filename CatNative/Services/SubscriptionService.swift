//
//  SubscriptionService.swift
//  CatNative
//
//  Created by Ege Erdil on 13.10.2025.
//

import Foundation
import RevenueCat

class SubscriptionService: NSObject, ObservableObject {
    @Published var isPremiumActive = false
    @Published var premiumSource: PremiumSource = .none
    @Published var isLoading = false
    @Published var customerInfo: CustomerInfo?
    
    enum PremiumSource {
        case real
        case sandbox
        case none
    }
    
    private let supabaseService = SupabaseService.shared
    
    override init() {
        super.init()
        configureRevenueCat()
    }
    
    private func configureRevenueCat() {
        // Configure RevenueCat with your API key
        // Replace with your actual RevenueCat API key
        Purchases.configure(withAPIKey: "appl_WHSBovdRppQZmbvXgyrUAuchaEv")
        
        // Set up delegate to listen for customer info updates
        Purchases.shared.delegate = self
        
        // Check initial subscription status
        Task {
            await checkSubscriptionStatus()
        }
    }
    
    func checkSubscriptionStatus() async {
        await MainActor.run {
            isLoading = true
        }
        
        do {
            let customerInfo = try await Purchases.shared.customerInfo()
            
            await MainActor.run {
                self.customerInfo = customerInfo
                updatePremiumStatus(from: customerInfo)
                isLoading = false
            }
            
            print("✅ Subscription status checked: \(isPremiumActive ? "Premium" : "Free")")
            print("🐱 Premium source: \(premiumSource)")
            
        } catch {
            print("❌ Error checking subscription status: \(error)")
            await MainActor.run {
                isLoading = false
            }
        }
    }
    
    private func updatePremiumStatus(from customerInfo: CustomerInfo) {
        // Check if user has active premium entitlement
        let hasPremiumEntitlement = customerInfo.entitlements.active["premium"] != nil
        
        // Check if we're in sandbox environment (development)
        let isDebugBuild: Bool = {
            #if DEBUG
            return true
            #else
            return false
            #endif
        }()
        let isSandbox = ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1" ||
                        ProcessInfo.processInfo.environment["SIMULATOR_DEVICE_NAME"] != nil ||
                        isDebugBuild
        
        // Both real subscribers and sandbox users get premium access
        isPremiumActive = hasPremiumEntitlement || isSandbox
        
        // Determine premium source
        if hasPremiumEntitlement {
            premiumSource = .real
        } else if isSandbox {
            premiumSource = .sandbox
        } else {
            premiumSource = .none
        }
        
        // Log for debugging
        if isSandbox {
            print("🐱 Sandbox mode detected - sandbox users treated as premium users")
        }
    }
    
    func purchaseSubscription(planId: String) async throws {
        await MainActor.run {
            isLoading = true
        }
        
        defer {
            Task { @MainActor in
                isLoading = false
            }
        }
        
        do {
            // Get available offerings
            let offerings = try await Purchases.shared.offerings()
            
            guard let offering = offerings.current else {
                throw SubscriptionError.noOfferingsAvailable
            }
            
            // Find the package with the specified plan ID
            guard let package = offering.availablePackages.first(where: { $0.storeProduct.productIdentifier == planId }) else {
                throw SubscriptionError.packageNotFound
            }
            
            // Purchase the package
            let (_, customerInfo, _) = try await Purchases.shared.purchase(package: package)
            
            await MainActor.run {
                self.customerInfo = customerInfo
                updatePremiumStatus(from: customerInfo)
            }
            
            print("✅ Subscription purchased successfully: \(planId)")
            
        } catch {
            print("❌ Error purchasing subscription: \(error)")
            throw error
        }
    }
    
    func restorePurchases() async throws {
        await MainActor.run {
            isLoading = true
        }
        
        defer {
            Task { @MainActor in
                isLoading = false
            }
        }
        
        do {
            let customerInfo = try await Purchases.shared.restorePurchases()
            
            await MainActor.run {
                self.customerInfo = customerInfo
                updatePremiumStatus(from: customerInfo)
            }
            
            print("✅ Purchases restored successfully")
            
        } catch {
            print("❌ Error restoring purchases: \(error)")
            throw error
        }
    }
    
    func getAvailableOfferings() async throws -> Offerings {
        return try await Purchases.shared.offerings()
    }
}

// MARK: - PurchasesDelegate
extension SubscriptionService: PurchasesDelegate {
    func purchases(_ purchases: Purchases, receivedUpdated customerInfo: CustomerInfo) {
        Task { @MainActor in
            self.customerInfo = customerInfo
            updatePremiumStatus(from: customerInfo)
        }
    }
}

// MARK: - Error Types
enum SubscriptionError: Error, LocalizedError {
    case noOfferingsAvailable
    case packageNotFound
    case purchaseFailed(String)
    
    var errorDescription: String? {
        switch self {
        case .noOfferingsAvailable:
            return "No subscription offerings available"
        case .packageNotFound:
            return "Subscription package not found"
        case .purchaseFailed(let message):
            return "Purchase failed: \(message)"
        }
    }
}
