//
//  SupabaseService.swift
//  CatNative
//
//  Created by Ege Erdil on 13.10.2025.
//

import Foundation
import Supabase


class SupabaseService: ObservableObject {
    static let shared = SupabaseService()
    
    private let supabaseUrl = "https://ohietfcmveaagdnkqdft.supabase.co"
    private let supabaseAnonKey = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9oaWV0ZmNtdmVhYWdkbmtxZGZ0Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTI3NTU0NTIsImV4cCI6MjA2ODMzMTQ1Mn0.M9YAyJSqL2iqx-h-1iCVOtlYwkM5Ap3y23ML9UlhCyo"
    
    let client: SupabaseClient
    
    @Published var currentUser: User?
    @Published var isAuthenticated = false
    @Published var isEmailConfirmed = false
    @Published var isLoading = false
    
    private init() {
        client = SupabaseClient(
            supabaseURL: URL(string: supabaseUrl)!,
            supabaseKey: supabaseAnonKey
        )
        
        // Check for existing session
        Task {
            await checkAuthStatus()
        }
        
        // Listen for auth state changes
        setupAuthListener()
    }
    
    // MARK: - Authentication
    
    func signIn(email: String, password: String) async throws {
        isLoading = true
        defer { isLoading = false }
        
        do {
            let session = try await client.auth.signIn(
                email: email,
                password: password
            )
            
            await MainActor.run {
                // Convert Supabase Auth.User to our User model
                currentUser = User(
                    id: session.user.id,
                    email: session.user.email ?? "",
                    createdAt: session.user.createdAt
                )
                isAuthenticated = true
            }
        } catch {
            throw error
        }
    }
    
    func signUp(email: String, password: String) async throws {
        isLoading = true
        defer { isLoading = false }
        
        do {
            let session = try await client.auth.signUp(
                email: email,
                password: password
            )
            
            await MainActor.run {
                // Convert Supabase Auth.User to our User model
                currentUser = User(
                    id: session.user.id,
                    email: session.user.email ?? "",
                    createdAt: session.user.createdAt
                )
                // After sign up, require email confirmation first.
                isAuthenticated = false
                isEmailConfirmed = false
            }
        } catch {
            throw error
        }
    }
    
    func resendEmailConfirmation() async throws {
        guard let user = currentUser else {
            throw SupabaseError.notAuthenticated
        }
        
        try await client.auth.resend(
            email: user.email,
            type: .signup
        )
    }
    
    func signOut() async throws {
        isLoading = true
        defer { isLoading = false }
        
        do {
            try await client.auth.signOut()
            
            await MainActor.run {
                currentUser = nil
                isAuthenticated = false
            }
        } catch {
            throw error
        }
    }
    
    func resetPassword(email: String) async throws {
        isLoading = true
        defer { isLoading = false }
        
        do {
            try await client.auth.resetPasswordForEmail(
                email,
                redirectTo: URL(string: "catnative://reset-password")
            )
        } catch {
            throw error
        }
    }
    
    func setSession(accessToken: String, refreshToken: String) async throws {
        do {
            let session = try await client.auth.setSession(
                accessToken: accessToken,
                refreshToken: refreshToken
            )
            
            await MainActor.run {
                // Convert Supabase Auth.User to our User model
                currentUser = User(
                    id: session.user.id,
                    email: session.user.email ?? "",
                    createdAt: session.user.createdAt
                )
                isAuthenticated = true
                isEmailConfirmed = session.user.emailConfirmedAt != nil
            }
        } catch {
            throw error
        }
    }
    
    func refreshSession() async throws {
        do {
            let session = try await client.auth.refreshSession()
            
            await MainActor.run {
                // Convert Supabase Auth.User to our User model
                currentUser = User(
                    id: session.user.id,
                    email: session.user.email ?? "",
                    createdAt: session.user.createdAt
                )
                isAuthenticated = true
                isEmailConfirmed = session.user.emailConfirmedAt != nil
            }
        } catch {
            throw error
        }
    }
    
    func updatePassword(newPassword: String) async throws {
        isLoading = true
        defer { isLoading = false }
        
        do {
            try await client.auth.update(
                user: UserAttributes(password: newPassword)
            )
        } catch {
            throw error
        }
    }
    
    func checkAuthStatus() async {
        do {
            let session = try await client.auth.session
            
            await MainActor.run {
                // Convert Supabase Auth.User to our User model
                currentUser = User(
                    id: session.user.id,
                    email: session.user.email ?? "",
                    createdAt: session.user.createdAt
                )
                isAuthenticated = true
                isEmailConfirmed = session.user.emailConfirmedAt != nil
            }
        } catch {
            await MainActor.run {
                currentUser = nil
                isAuthenticated = false
                isEmailConfirmed = false
            }
        }
    }
    
    private func setupAuthListener() {
        Task {
            for await (event, session) in client.auth.authStateChanges {
                await MainActor.run {
                    switch event {
                    case .signedIn:
                        if let user = session?.user {
                            // Convert Supabase Auth.User to our User model
                            currentUser = User(
                                id: user.id,
                                email: user.email ?? "",
                                createdAt: user.createdAt
                            )
                            isEmailConfirmed = user.emailConfirmedAt != nil
                        }
                        isAuthenticated = true
                    case .signedOut:
                        currentUser = nil
                        isAuthenticated = false
                        isEmailConfirmed = false
                    case .tokenRefreshed:
                        if let user = session?.user {
                            // Convert Supabase Auth.User to our User model
                            currentUser = User(
                                id: user.id,
                                email: user.email ?? "",
                                createdAt: user.createdAt
                            )
                            isEmailConfirmed = user.emailConfirmedAt != nil
                        }
                        isAuthenticated = session?.user != nil
                    default:
                        break
                    }
                }
            }
        }
    }
    
    // MARK: - Database Operations
    
    func fetchCats() async throws -> [Cat] {
        guard let user = currentUser else {
            print("❌ fetchCats: User not authenticated")
            throw SupabaseError.notAuthenticated
        }
        
        print("🔍 fetchCats: Fetching cats for user - \(user.id.uuidString)")
        
        let response: [CatResponse] = try await client
            .from("cats")
            .select("id, name")
            .eq("user_id", value: user.id.uuidString)
            .order("name", ascending: true)
            .execute()
            .value
        
        print("✅ fetchCats: Found \(response.count) cats")
        
        return response.map { catResponse in
            Cat(
                id: UUID(), // Generate new UUID for internal use
                name: catResponse.name,
                userId: user.id,
                createdAt: Date(),
                databaseId: catResponse.id // Store the actual database ID
            )
        }
    }
    
    func addCat(name: String) async throws -> Cat {
        guard let user = currentUser else {
            print("❌ addCat: User not authenticated")
            throw SupabaseError.notAuthenticated
        }
        
        print("✅ addCat: User authenticated - \(user.email ?? "No email")")
        
        print("🔍 Debug: User ID type - \(type(of: user.id))")
        print("🔍 Debug: User ID value - \(user.id)")
        print("🔍 Debug: User ID UUID string - \(user.id.uuidString)")
        
        print("📝 addCat: Inserting cat - \(name) for user \(user.id)")
        
        let newCat = CatRequest(
            name: name,
            user_id: user.id.uuidString
        )
        
        // Insert using proper struct
        try await client
            .from("cats")
            .insert(newCat)
            .execute()
        
        print("✅ addCat: Successfully inserted cat - \(name)")
        
        // Return a simple Cat object
        return Cat(
            id: UUID(),
            name: name,
            userId: user.id,
            createdAt: Date()
        )
    }
    
    func updateCat(_ cat: Cat) async throws {
        guard let user = currentUser else {
            throw SupabaseError.notAuthenticated
        }
        
        let updateData = CatUpdateRequest(
            name: cat.name
        )
        
        guard let databaseId = cat.databaseId else {
            throw SupabaseError.unknown
        }
        
        try await client
            .from("cats")
            .update(updateData)
            .eq("id", value: databaseId)
            .eq("user_id", value: user.id.uuidString)
            .execute()
    }
    
    func deleteCat(_ cat: Cat) async throws {
        guard let user = currentUser else {
            throw SupabaseError.notAuthenticated
        }
        
        guard let databaseId = cat.databaseId else {
            throw SupabaseError.unknown
        }
        
        try await client
            .from("cats")
            .delete()
            .eq("id", value: databaseId)
            .eq("user_id", value: user.id.uuidString)
            .execute()
    }
    
    func fetchHealthData(for catDatabaseId: Int) async throws -> [HealthData] {
        guard let user = currentUser else {
            throw SupabaseError.notAuthenticated
        }
        
        let response: [HealthDataResponse] = try await client
            .from("cat_health")
            .select("id, cat_id, user_id, food, toilet, weight, mood, urination_frequency, urine_volume_color, defecation_frequency, stool_consistency, water_consumption, appetite_changes, mobility_jumping, coat_quality, mood_changes, created_at")
            .eq("cat_id", value: catDatabaseId) // Use the cat's database ID (bigint)
            .eq("user_id", value: user.id.uuidString)
            .order("created_at", ascending: true)
            .execute()
            .value
        
        return response.map { healthResponse in
            // Debug: Print the raw created_at string from Supabase
            print("🔍 Raw created_at from Supabase: '\(healthResponse.created_at)'")
            
            // Parse the date with proper timezone handling
            let dateFormatter = ISO8601DateFormatter()
            dateFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            let parsedDate = dateFormatter.date(from: healthResponse.created_at) ?? Date()
            
            print("🔍 Parsed date: \(parsedDate)")
            
            return HealthData(
                id: UUID(), // Generate new UUID for internal use
                catId: UUID(), // We'll set this properly in HealthService
                userId: UUID(uuidString: healthResponse.user_id) ?? UUID(),
                food: healthResponse.food,
                toilet: healthResponse.toilet,
                weight: healthResponse.weight,
                mood: healthResponse.mood,
                urinationFrequency: healthResponse.urination_frequency,
                urineVolumeColor: healthResponse.urine_volume_color,
                defecationFrequency: healthResponse.defecation_frequency,
                stoolConsistency: healthResponse.stool_consistency,
                waterConsumption: healthResponse.water_consumption,
                appetiteChanges: healthResponse.appetite_changes,
                mobilityJumping: healthResponse.mobility_jumping,
                coatQuality: healthResponse.coat_quality,
                moodChanges: healthResponse.mood_changes,
                createdAt: parsedDate,
                databaseId: healthResponse.id // Store the actual database ID
            )
        }
    }
    
    func addHealthData(_ healthData: HealthData) async throws {
        guard let user = currentUser else {
            print("❌ addHealthData: User not authenticated")
            throw SupabaseError.notAuthenticated
        }
        
        guard let catDatabaseId = healthData.catDatabaseId else {
            print("❌ Cat database ID not found for health data")
            throw SupabaseError.unknown
        }
        
        print("✅ addHealthData: User authenticated - \(user.email ?? "No email")")
        
        let newHealthData = HealthDataRequest(
            cat_id: catDatabaseId, // Use cat's database ID (bigint)
            user_id: user.id.uuidString, // Use UUID string
            food: healthData.food,
            toilet: healthData.toilet,
            weight: healthData.weight,
            mood: healthData.mood,
            urination_frequency: healthData.urinationFrequency,
            urine_volume_color: healthData.urineVolumeColor,
            defecation_frequency: healthData.defecationFrequency,
            stool_consistency: healthData.stoolConsistency,
            water_consumption: healthData.waterConsumption,
            appetite_changes: healthData.appetiteChanges,
            mobility_jumping: healthData.mobilityJumping,
            coat_quality: healthData.coatQuality,
            mood_changes: healthData.moodChanges
        )
        
        print("📝 addHealthData: Inserting health data - Cat DB ID: \(catDatabaseId), Food: \(healthData.food), Toilet: \(healthData.toilet), Weight: \(healthData.weight), Mood: \(healthData.mood)")
        
        try await client
            .from("cat_health")
            .insert(newHealthData)
            .execute()
        
        print("✅ addHealthData: Successfully inserted health data")
    }
    
    func updateHealthData(_ healthData: HealthData) async throws {
        guard let user = currentUser else {
            throw SupabaseError.notAuthenticated
        }
        
        let updateData = HealthDataUpdateRequest(
            food: healthData.food,
            toilet: healthData.toilet,
            weight: healthData.weight,
            mood: healthData.mood,
            urination_frequency: healthData.urinationFrequency,
            urine_volume_color: healthData.urineVolumeColor,
            defecation_frequency: healthData.defecationFrequency,
            stool_consistency: healthData.stoolConsistency,
            water_consumption: healthData.waterConsumption,
            appetite_changes: healthData.appetiteChanges,
            mobility_jumping: healthData.mobilityJumping,
            coat_quality: healthData.coatQuality,
            mood_changes: healthData.moodChanges
        )
        
        guard let databaseId = healthData.databaseId else {
            throw SupabaseError.unknown
        }
        
        try await client
            .from("cat_health")
            .update(updateData)
            .eq("id", value: databaseId)
            .eq("user_id", value: user.id.uuidString)
            .execute()
    }
    
    func deleteHealthData(_ healthData: HealthData) async throws {
        guard let user = currentUser else {
            throw SupabaseError.notAuthenticated
        }
        
        guard let databaseId = healthData.databaseId else {
            throw SupabaseError.unknown
        }
        
        try await client
            .from("cat_health")
            .delete()
            .eq("id", value: databaseId)
            .eq("user_id", value: user.id.uuidString)
            .execute()
    }
    
    // MARK: - Cat Reminders
    
    func fetchReminders(for catDatabaseId: Int) async throws -> [CatReminder] {
        guard let user = currentUser else {
            throw SupabaseError.notAuthenticated
        }
        
        let response: [CatReminderResponse] = try await client
            .from("cat_reminders")
            .select("id, cat_id, user_id, last_vaccine, next_vaccine, last_parasite, next_parasite, created_at, updated_at")
            .eq("cat_id", value: catDatabaseId) // Use the cat's database ID (bigint)
            .eq("user_id", value: user.id.uuidString)
            .order("created_at", ascending: true)
            .execute()
            .value
        
        return response.map { reminderResponse in
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyy-MM-dd"
            
            return CatReminder(
                id: UUID(), // Generate new UUID for internal use
                catId: UUID(), // We'll set this properly in HealthService
                userId: UUID(uuidString: reminderResponse.user_id) ?? UUID(),
                lastVaccine: reminderResponse.last_vaccine != nil ? dateFormatter.date(from: reminderResponse.last_vaccine!) : nil,
                nextVaccine: reminderResponse.next_vaccine != nil ? dateFormatter.date(from: reminderResponse.next_vaccine!) : nil,
                lastParasite: reminderResponse.last_parasite != nil ? dateFormatter.date(from: reminderResponse.last_parasite!) : nil,
                nextParasite: reminderResponse.next_parasite != nil ? dateFormatter.date(from: reminderResponse.next_parasite!) : nil,
                databaseId: reminderResponse.id,
                catDatabaseId: reminderResponse.cat_id
            )
        }
    }
    
    func addOrUpdateReminder(_ reminder: CatReminder) async throws {
        guard let user = currentUser else {
            throw SupabaseError.notAuthenticated
        }
        
        guard let catDatabaseId = reminder.catDatabaseId else {
            print("❌ Cat database ID not found for reminder")
            throw SupabaseError.unknown
        }
        
        // Check if reminder already exists for this cat
        let existingReminders: [CatReminderExistsResponse] = try await client
            .from("cat_reminders")
            .select("id")
            .eq("cat_id", value: catDatabaseId) // Use cat's database ID (bigint)
            .eq("user_id", value: user.id.uuidString)
            .execute()
            .value
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd" // Date-only format for database
        
        print("🔍 Debug reminder data:")
        print("  - catDatabaseId: \(catDatabaseId)")
        print("  - user_id: \(user.id.uuidString)")
        print("  - lastVaccine: \(reminder.lastVaccine?.description ?? "nil")")
        print("  - nextVaccine: \(reminder.nextVaccine?.description ?? "nil")")
        print("  - lastParasite: \(reminder.lastParasite?.description ?? "nil")")
        print("  - nextParasite: \(reminder.nextParasite?.description ?? "nil")")
        
        if let existingReminder = existingReminders.first {
            // Update existing reminder
            let updateData = CatReminderUpdateRequest(
                last_vaccine: reminder.lastVaccine != nil ? dateFormatter.string(from: reminder.lastVaccine!) : nil,
                next_vaccine: reminder.nextVaccine != nil ? dateFormatter.string(from: reminder.nextVaccine!) : nil,
                last_parasite: reminder.lastParasite != nil ? dateFormatter.string(from: reminder.lastParasite!) : nil,
                next_parasite: reminder.nextParasite != nil ? dateFormatter.string(from: reminder.nextParasite!) : nil
            )
            
            print("📝 Updating reminder with data: \(updateData)")
            
            try await client
                .from("cat_reminders")
                .update(updateData)
                .eq("id", value: existingReminder.id)
                .execute()
        } else {
            // Create new reminder
            let newReminder = CatReminderRequest(
                cat_id: catDatabaseId, // Use cat's database ID (bigint)
                user_id: user.id.uuidString,
                last_vaccine: reminder.lastVaccine != nil ? dateFormatter.string(from: reminder.lastVaccine!) : nil,
                next_vaccine: reminder.nextVaccine != nil ? dateFormatter.string(from: reminder.nextVaccine!) : nil,
                last_parasite: reminder.lastParasite != nil ? dateFormatter.string(from: reminder.lastParasite!) : nil,
                next_parasite: reminder.nextParasite != nil ? dateFormatter.string(from: reminder.nextParasite!) : nil
            )
            
            print("📝 Creating new reminder with data: \(newReminder)")
            
            try await client
                .from("cat_reminders")
                .insert(newReminder)
                .execute()
        }
    }
}

// MARK: - Response Models

struct CatResponse: Codable {
    let id: Int
    let name: String
}

struct CatUpdateRequest: Codable {
    let name: String
}

struct HealthDataResponse: Codable {
    let id: Int
    let cat_id: Int // Changed to Int for bigint database column
    let user_id: String
    let food: Double
    let toilet: Int
    let weight: Double
    let mood: String
    // New health tracking fields
    let urination_frequency: Int?
    let urine_volume_color: String?
    let defecation_frequency: Int?
    let stool_consistency: String?
    let water_consumption: Double?
    let appetite_changes: String?
    let mobility_jumping: String?
    let coat_quality: String?
    let mood_changes: String?
    let created_at: String
}

struct CatRequest: Codable {
    let name: String
    let user_id: String // Reverted to String for UUID database column
}

struct HealthDataRequest: Codable {
    let cat_id: Int // Changed to Int for bigint database column
    let user_id: String // Reverted to String for UUID database column
    let food: Double
    let toilet: Int
    let weight: Double
    let mood: String
    // New health tracking fields
    let urination_frequency: Int?
    let urine_volume_color: String?
    let defecation_frequency: Int?
    let stool_consistency: String?
    let water_consumption: Double?
    let appetite_changes: String?
    let mobility_jumping: String?
    let coat_quality: String?
    let mood_changes: String?
}

struct HealthDataUpdateRequest: Codable {
    let food: Double
    let toilet: Int
    let weight: Double
    let mood: String
    // New health tracking fields
    let urination_frequency: Int?
    let urine_volume_color: String?
    let defecation_frequency: Int?
    let stool_consistency: String?
    let water_consumption: Double?
    let appetite_changes: String?
    let mobility_jumping: String?
    let coat_quality: String?
    let mood_changes: String?
}

struct CatReminderResponse: Codable {
    let id: Int
    let cat_id: Int // Changed to Int for bigint database column
    let user_id: String
    let last_vaccine: String?
    let next_vaccine: String?
    let last_parasite: String?
    let next_parasite: String?
    let created_at: String
    let updated_at: String?
}

struct CatReminderRequest: Codable {
    let cat_id: Int // Changed to Int for bigint database column
    let user_id: String
    let last_vaccine: String?
    let next_vaccine: String?
    let last_parasite: String?
    let next_parasite: String?
}

struct CatReminderUpdateRequest: Codable {
    let last_vaccine: String?
    let next_vaccine: String?
    let last_parasite: String?
    let next_parasite: String?
}

struct CatReminderExistsResponse: Codable {
    let id: Int
}

// MARK: - Errors

enum SupabaseError: Error, LocalizedError {
    case notAuthenticated
    case networkError
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .notAuthenticated:
            return "User not authenticated"
        case .networkError:
            return "Network error occurred"
        case .unknown:
            return "Unknown error occurred"
        }
    }
}
