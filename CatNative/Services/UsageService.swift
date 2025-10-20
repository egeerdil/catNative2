//
//  UsageService.swift
//  CatNative
//
//  Created by Ege Erdil on 13.10.2025.
//

import Foundation

struct UsageData: Codable {
    let id: Int?
    let user_id: String
    let date: String
    let catTranslatorCount: Int
    let catMoodCameraCount: Int
    let catHealthTrackerCount: Int
    let created_at: String?
    let updated_at: String?
}

class UsageService: ObservableObject {
    @Published var usageData: UsageData?
    @Published var isLoading = false
    
    private let supabaseService = SupabaseService.shared
    
    func getCurrentDate() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }
    
    func loadUsageData(isPremiumActive: Bool) async {
        await MainActor.run {
            isLoading = true
        }
        
        do {
            let currentDate = getCurrentDate()
            print("🔄 Loading usage data for date: \(currentDate)")
            
            guard let user = supabaseService.currentUser else {
                print("⚠️ No user found, skipping usage data load")
                await MainActor.run {
                    isLoading = false
                }
                return
            }
            
            print("✅ User found: \(user.id) Email: \(user.email ?? "No email")")
            print("🔍 User premium status: \(isPremiumActive)")
            
            if isPremiumActive {
                // Premium users: Daily reset logic
                print("👑 Premium user - using daily reset logic")
                
                let response: [UsageData] = try await supabaseService.client
                    .from("user_usage")
                    .select("*")
                    .eq("user_id", value: user.id.uuidString)
                    .eq("date", value: currentDate)
                    .execute()
                    .value
                
                if let existingData = response.first {
                    print("✅ Found existing usage data for today: \(existingData)")
                    await MainActor.run {
                        usageData = existingData
                        isLoading = false
                    }
                } else {
                    // Create new usage record for today (daily reset)
                    let newData = UsageData(
                        id: nil,
                        user_id: user.id.uuidString,
                        date: currentDate,
                        catTranslatorCount: 0,
                        catMoodCameraCount: 0,
                        catHealthTrackerCount: 0,
                        created_at: nil,
                        updated_at: nil
                    )
                    
                    print("📝 Creating new usage record for premium user: \(newData)")
                    
                    let insertedData: UsageData = try await supabaseService.client
                        .from("user_usage")
                        .insert(newData)
                        .select()
                        .single()
                        .execute()
                        .value
                    
                    print("✅ Daily reset: Created new usage data for premium user: \(insertedData)")
                    await MainActor.run {
                        usageData = insertedData
                        isLoading = false
                    }
                }
            } else {
                // Non-premium users: Permanent limit logic
                print("👤 Non-premium user - using permanent limit logic")
                
                let response: [UsageData] = try await supabaseService.client
                    .from("user_usage")
                    .select("*")
                    .eq("user_id", value: user.id.uuidString)
                    .order("created_at", ascending: true)
                    .limit(1)
                    .execute()
                    .value
                
                if let permanentData = response.first {
                    print("✅ Found permanent usage data: \(permanentData)")
                    await MainActor.run {
                        usageData = permanentData
                        isLoading = false
                    }
                } else {
                    // Create first usage record for non-premium user (never resets)
                    let newData = UsageData(
                        id: nil,
                        user_id: user.id.uuidString,
                        date: currentDate,
                        catTranslatorCount: 0,
                        catMoodCameraCount: 0,
                        catHealthTrackerCount: 0,
                        created_at: nil,
                        updated_at: nil
                    )
                    
                    print("📝 Creating permanent usage record for non-premium user: \(newData)")
                    
                    let insertedData: UsageData = try await supabaseService.client
                        .from("user_usage")
                        .insert(newData)
                        .select()
                        .single()
                        .execute()
                        .value
                    
                    print("✅ Created permanent usage record for non-premium user: \(insertedData)")
                    await MainActor.run {
                        usageData = insertedData
                        isLoading = false
                    }
                }
            }
        } catch {
            print("❌ Error loading usage data: \(error)")
            await MainActor.run {
                isLoading = false
            }
        }
    }
    
    func getDailyUsage(feature: String) -> Int {
        guard let usageData = usageData else { return 0 }
        
        switch feature {
        case "catTranslator":
            return usageData.catTranslatorCount
        case "catMoodCamera":
            return usageData.catMoodCameraCount
        case "catHealthTracker":
            return usageData.catHealthTrackerCount
        default:
            return 0
        }
    }
    
    func incrementUsage(feature: String) async {
        guard let usageData = usageData else {
            print("No usage data available, cannot increment")
            return
        }
        
        let newCount: Int
        let updateData: UsageDataUpdateRequest
        
        switch feature {
        case "catTranslator":
            newCount = usageData.catTranslatorCount + 1
            updateData = UsageDataUpdateRequest(catTranslatorCount: newCount)
        case "catMoodCamera":
            newCount = usageData.catMoodCameraCount + 1
            updateData = UsageDataUpdateRequest(catMoodCameraCount: newCount)
        case "catHealthTracker":
            newCount = usageData.catHealthTrackerCount + 1
            updateData = UsageDataUpdateRequest(catHealthTrackerCount: newCount)
        default:
            print("Unknown feature: \(feature)")
            return
        }
        
        let currentCount: Int
        switch feature {
        case "catTranslator":
            currentCount = usageData.catTranslatorCount
        case "catMoodCamera":
            currentCount = usageData.catMoodCameraCount
        case "catHealthTracker":
            currentCount = usageData.catHealthTrackerCount
        default:
            currentCount = 0
        }
        
        print("Incrementing \(feature) usage from \(currentCount) to \(newCount)")
        print("Update data: \(updateData)")
        print("Usage data ID: \(usageData.id ?? -1)")
        print("User ID: \(usageData.user_id)")
        print("Date: \(usageData.date)")
        
        do {
            print("Sending update to Supabase...")
            
            let updatedData: UsageData =             try await supabaseService.client
                .from("user_usage")
                .update(updateData)
                .eq("id", value: usageData.id!)
                .select()
                .single()
                .execute()
                .value
            
            print("Usage updated successfully in Supabase: \(updatedData)")
            print("Previous count: \(currentCount)")
            
            let newCountFromResponse: Int
            switch feature {
            case "catTranslator":
                newCountFromResponse = updatedData.catTranslatorCount
            case "catMoodCamera":
                newCountFromResponse = updatedData.catMoodCameraCount
            case "catHealthTracker":
                newCountFromResponse = updatedData.catHealthTrackerCount
            default:
                newCountFromResponse = 0
            }
            print("New count: \(newCountFromResponse)")
            
            await MainActor.run {
                self.usageData = updatedData
            }
        } catch {
            print("❌ Error updating usage data: \(error)")
        }
    }
    
    func canUseFeature(feature: String, maxFreeUsage: Int) -> Bool {
        let currentUsage = getDailyUsage(feature: feature)
        return currentUsage < maxFreeUsage
    }
    
    func getRemainingUsage(feature: String, maxFreeUsage: Int) -> Int {
        let currentUsage = getDailyUsage(feature: feature)
        return max(0, maxFreeUsage - currentUsage)
    }
    
    func checkRemainingUsageFromSupabase() async -> String {
        do {
            guard let user = supabaseService.currentUser else {
                return "❌ No user found"
            }
            
            let currentDate = getCurrentDate()
            print("🔍 Checking usage for user: \(user.id.uuidString) on date: \(currentDate)")
            
            // Query the user_usage table
            let response: [UsageData] = try await supabaseService.client
                .from("user_usage")
                .select("*")
                .eq("user_id", value: user.id.uuidString)
                .eq("date", value: currentDate)
                .execute()
                .value
            
            if let usageData = response.first {
                let translatorRemaining = max(0, 5 - usageData.catTranslatorCount)
                let moodCameraRemaining = max(0, 5 - usageData.catMoodCameraCount)
                let healthTrackerRemaining = max(0, 5 - usageData.catHealthTrackerCount)
                
                return """
                📊 Kalan Kullanım (Bugün - \(currentDate)):
                
                🎤 Cat Translator: \(translatorRemaining)/5 kaldı
                📸 Cat Mood Camera: \(moodCameraRemaining)/5 kaldı
                🏥 Health Tracker: \(healthTrackerRemaining)/5 kaldı
                
                📈 Mevcut Kullanım:
                • Translator: \(usageData.catTranslatorCount) kez
                • Mood Camera: \(usageData.catMoodCameraCount) kez
                • Health Tracker: \(usageData.catHealthTrackerCount) kez
                
                🕐 Son güncelleme: \(usageData.updated_at ?? "Bilinmiyor")
                """
            } else {
                return "📝 Bugün için henüz kullanım kaydı bulunamadı. İlk kullanımda kayıt oluşturulacak."
            }
            
        } catch {
            print("❌ Error checking usage from Supabase: \(error)")
            return "❌ Kullanım verileri alınırken hata oluştu: \(error.localizedDescription)"
        }
    }
    
    func checkUserUsageHistory() async -> String {
        do {
            guard let user = supabaseService.currentUser else {
                return "❌ No user found"
            }
            
            print("🔍 Checking complete usage history for user: \(user.id.uuidString)")
            
            // Query all usage records for this user
            let response: [UsageData] = try await supabaseService.client
                .from("user_usage")
                .select("*")
                .eq("user_id", value: user.id.uuidString)
                .order("created_at", ascending: false)
                .execute()
                .value
            
            if response.isEmpty {
                return "📝 Bu kullanıcı için henüz hiç kullanım kaydı bulunamadı. İlk kullanımda kayıt oluşturulacak."
            }
            
            // Calculate total usage across all records
            let totalTranslator = response.reduce(0) { $0 + $1.catTranslatorCount }
            let totalMoodCamera = response.reduce(0) { $0 + $1.catMoodCameraCount }
            let totalHealthTracker = response.reduce(0) { $0 + $1.catHealthTrackerCount }
            
            let totalUsage = totalTranslator + totalMoodCamera + totalHealthTracker
            let maxFreeUsage = 6 // 2 per feature * 3 features
            let remainingHak = max(0, maxFreeUsage - totalUsage)
            
            var result = """
            📊 Kullanıcı Kullanım Geçmişi:
            
            🎯 Toplam Kullanım: \(totalUsage)/\(maxFreeUsage)
            🎤 Cat Translator: \(totalTranslator) kez
            📸 Cat Mood Camera: \(totalMoodCamera) kez
            🏥 Health Tracker: \(totalHealthTracker) kez
            
            """
            
            if remainingHak > 0 {
                result += "✅ Kalan Hak: \(remainingHak) kullanım hakkınız var!"
            } else {
                result += "⚠️ Ücretsiz kullanım hakkınız doldu. Premium'a geçin!"
            }
            
            result += "\n\n📅 Kayıt Sayısı: \(response.count) gün"
            
            if let latestRecord = response.first {
                result += "\n🕐 Son Kullanım: \(latestRecord.updated_at ?? "Bilinmiyor")"
            }
            
            return result
            
        } catch {
            print("❌ Error checking usage history: \(error)")
            return "❌ Kullanım geçmişi alınırken hata oluştu: \(error.localizedDescription)"
        }
    }
    
    func getNextResetTime(isPremiumActive: Bool) -> Date {
        if !isPremiumActive {
            // Non-premium users never reset, return a far future date
            var farFuture = Date()
            farFuture.addTimeInterval(100 * 365 * 24 * 60 * 60) // 100 years
            return farFuture
        }
        
        // Premium users reset daily at midnight
        let now = Date()
        let calendar = Calendar.current
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: now) ?? now
        let midnight = calendar.startOfDay(for: tomorrow)
        return midnight
    }
    
    func checkAuthStatus() async {
        print("🔍 Checking authentication status...")
        do {
            let session = try await supabaseService.client.auth.session
            print("✅ Session found: user_id: \(session.user.id), email: \(session.user.email ?? "No email")")
        } catch {
            print("❌ Error getting session: \(error)")
        }
    }
}

// MARK: - Update Request Models

struct UsageDataUpdateRequest: Codable {
    let catTranslatorCount: Int?
    let catMoodCameraCount: Int?
    let catHealthTrackerCount: Int?
    
    init(catTranslatorCount: Int? = nil, catMoodCameraCount: Int? = nil, catHealthTrackerCount: Int? = nil) {
        self.catTranslatorCount = catTranslatorCount
        self.catMoodCameraCount = catMoodCameraCount
        self.catHealthTrackerCount = catHealthTrackerCount
    }
}
