//
//  ProfileScreen.swift
//  CatNative
//
//  Created by Ege Erdil on 13.10.2025.
//

import SwiftUI

struct ProfileScreen: View {
    @EnvironmentObject var languageService: LanguageService
    @EnvironmentObject var usageService: UsageService
    @EnvironmentObject var subscriptionService: SubscriptionService
    @ObservedObject private var catService = CatService.shared
    @State private var user: User?
    @State private var isLoading = false
    @State private var showAddCatModal = false
    @State private var showEditCatModal = false
    @State private var selectedCat: Cat?
    @State private var newCatName = ""
    @State private var editCatName = ""
    @State private var showDeleteAlert = false
    @State private var showLogoutAlert = false
    @State private var isRefreshing = false
    @State private var errorMessage = ""
    @State private var showErrorAlert = false
    @State private var usageInfo = ""
    @State private var showUsageInfo = false
    @State private var showSubscriptionScreen = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    headerView
                    userInfoView
                    languageSettingsView
                    subscriptionView
                    usageOverviewView
                    catsView
                    actionButtons
                }
                .padding()
                .refreshable {
                    await refreshData()
                }
            }
            .navigationTitle(languageService.translate("profile"))
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        Task {
                            await refreshData()
                        }
                    }) {
                        Image(systemName: "arrow.clockwise")
                            .foregroundColor(.blue)
                    }
                    .disabled(isRefreshing)
                }
            }
        }
        .onAppear {
            loadUserData()
            Task {
                await catService.fetchCats()
            }
        }
        .sheet(isPresented: $showAddCatModal) {
            AddCatModal(
                catName: $newCatName,
                onSave: addCat,
                onCancel: { showAddCatModal = false }
            )
        }
        .sheet(isPresented: $showEditCatModal) {
            EditCatModal(
                cat: selectedCat,
                catName: $editCatName,
                onSave: updateCat,
                onCancel: { showEditCatModal = false }
            )
        }
        .alert(languageService.translate("delete_cat"), isPresented: $showDeleteAlert) {
            Button(languageService.translate("cancel"), role: .cancel) { }
            Button(languageService.translate("delete"), role: .destructive) {
                if let cat = selectedCat {
                    deleteCat(cat)
                }
            }
        } message: {
            Text(languageService.translate("are_you_sure_delete_cat"))
        }
        .alert(languageService.translate("logout"), isPresented: $showLogoutAlert) {
            Button(languageService.translate("cancel"), role: .cancel) { }
            Button(languageService.translate("logout"), role: .destructive) {
                logout()
            }
        } message: {
            Text(languageService.translate("are_you_sure_logout"))
        }
        .alert(languageService.translate("error"), isPresented: $showErrorAlert) {
            Button(languageService.translate("ok")) { 
                errorMessage = ""
                showErrorAlert = false
            }
        } message: {
            Text(errorMessage)
        }
    }
    
    private var headerView: some View {
        VStack {
            Text(languageService.translate("profile"))
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.primary)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
    
    private var userInfoView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(languageService.translate("user"))
                .font(.headline)
                .foregroundColor(.primary)
            
            if let user = user {
                Text(user.email)
                    .font(.body)
                    .foregroundColor(.secondary)
            } else {
                HStack {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle())
                    Text(languageService.translate("loading"))
                        .foregroundColor(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
    
    private var languageSettingsView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(languageService.translate("language_settings"))
                .font(.headline)
                .foregroundColor(.primary)
            
            Text(languageService.translate("app_language"))
                .font(.body)
                .foregroundColor(.secondary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(Language.allCases, id: \.self) { language in
                        Button(action: {
                            languageService.setLanguage(language)
                        }) {
                            VStack {
                                Text(language.flag)
                                    .font(.title2)
                                Text(language.displayName)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .frame(width: 60, height: 60)
                            .background(
                                languageService.currentLanguage == language ? 
                                Color.blue.opacity(0.2) : Color(.systemGray6)
                            )
                            .cornerRadius(30)
                            .overlay(
                                RoundedRectangle(cornerRadius: 30)
                                    .stroke(
                                        languageService.currentLanguage == language ? 
                                        Color.blue : Color.clear, 
                                        lineWidth: 2
                                    )
                            )
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
    
    private var subscriptionView: some View {
        Button(action: { showSubscriptionScreen = true }) {
            HStack {
                Image(systemName: "star.fill")
                    .foregroundColor(.orange)
                    .font(.title2)
                
                VStack(alignment: .leading) {
                    Text(languageService.translate("premium_subscription"))
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text(subscriptionService.isPremiumActive ? "Premium Active" : languageService.translate("upgrade_to_premium"))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
        }
        .sheet(isPresented: $showSubscriptionScreen) {
            SubscriptionScreen()
        }
    }
    
    private var usageOverviewView: some View {
        VStack(spacing: 16) {
            Text(languageService.translate("usage_summary"))
                .font(.headline)
                .foregroundColor(.primary)
            
            VStack(spacing: 12) {
                // Cat Translator Usage
                HStack {
                    Text(languageService.translate("cat_translator_heading"))
                        .font(.subheadline)
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    let translatorLimit = subscriptionService.isPremiumActive ? 5 : 2
                    let translatorRemaining = usageService.getRemainingUsage(feature: "catTranslator", maxFreeUsage: translatorLimit)
                    
                    Text("\(translatorRemaining)/\(translatorLimit)")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(translatorRemaining > 0 ? .green : .red)
                }
                
                // Cat Mood Camera Usage
                HStack {
                    Text(languageService.translate("cat_mood_camera_heading"))
                        .font(.subheadline)
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    let cameraLimit = subscriptionService.isPremiumActive ? 5 : 2
                    let cameraRemaining = usageService.getRemainingUsage(feature: "catMoodCamera", maxFreeUsage: cameraLimit)
                    
                    Text("\(cameraRemaining)/\(cameraLimit)")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(cameraRemaining > 0 ? .green : .red)
                }
                
                // Health Tracker Usage
                HStack {
                    Text(languageService.translate("health_tracker_heading"))
                        .font(.subheadline)
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    let healthLimit = subscriptionService.isPremiumActive ? 5 : 2
                    let healthRemaining = usageService.getRemainingUsage(feature: "catHealthTracker", maxFreeUsage: healthLimit)
                    
                    Text("\(healthRemaining)/\(healthLimit)")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(healthRemaining > 0 ? .green : .red)
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
            
            if subscriptionService.isPremiumActive {
                Text(languageService.translate("premium_daily_reset"))
                    .font(.caption)
                    .foregroundColor(.orange)
            } else {
                Text(languageService.translate("free_permanent_limit"))
                    .font(.caption)
                    .foregroundColor(.blue)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
    
    private var catsView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(languageService.translate("my_cats"))
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Button(action: { showAddCatModal = true }) {
                    Text("+ \(languageService.translate("add_cat"))")
                        .font(.caption)
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.orange)
                        .cornerRadius(12)
                }
            }
            
            if catService.cats.isEmpty {
                Text(languageService.translate("no_cats_yet"))
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(catService.cats) { cat in
                        HStack {
                            Text("🐱 \(cat.name)")
                                .font(.body)
                                .foregroundColor(.primary)
                            
                            Spacer()
                            
                            HStack(spacing: 8) {
                                Button(action: {
                                    selectedCat = cat
                                    editCatName = cat.name
                                    showEditCatModal = true
                                }) {
                                    Text(languageService.translate("edit"))
                                        .font(.caption)
                                        .foregroundColor(.primary)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Color(.systemGray5))
                                        .cornerRadius(8)
                                }
                                
                                Button(action: {
                                    selectedCat = cat
                                    showDeleteAlert = true
                                }) {
                                    Text(languageService.translate("delete"))
                                        .font(.caption)
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Color.red)
                                        .cornerRadius(8)
                                }
                            }
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
    
    private var actionButtons: some View {
        VStack(spacing: 12) {
            Button(action: {
                Task {
                    usageInfo = await usageService.checkRemainingUsageFromSupabase()
                    showUsageInfo = true
                }
            }) {
                HStack {
                    Image(systemName: "chart.bar.fill")
                    Text(languageService.translate("todays_usage"))
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            
            Button(action: {
                Task {
                    usageInfo = await usageService.checkUserUsageHistory()
                    showUsageInfo = true
                }
            }) {
                HStack {
                    Image(systemName: "clock.fill")
                    Text(languageService.translate("all_usage_history"))
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.green)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            
            Button(action: { showLogoutAlert = true }) {
                HStack {
                    Image(systemName: "arrow.right.square")
                    Text(languageService.translate("logout"))
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color(.systemGray4))
                .foregroundColor(.primary)
                .cornerRadius(12)
            }
            
            Button(action: {
                // Handle delete account
            }) {
                HStack {
                    Image(systemName: "trash")
                    Text(languageService.translate("delete_account"))
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.red)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
        }
        .alert(languageService.translate("usage_info"), isPresented: $showUsageInfo) {
            Button(languageService.translate("tamam")) { }
        } message: {
            Text(usageInfo)
        }
    }
    
    private func loadUserData() {
        isLoading = true
        
        if let currentUser = SupabaseService.shared.currentUser {
            user = User(
                id: currentUser.id,
                email: currentUser.email ?? "No email",
                createdAt: currentUser.createdAt
            )
        }
        
        isLoading = false
    }
    
    private func addCat() {
        guard !newCatName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { 
            errorMessage = languageService.translate("cat_name_required")
            showErrorAlert = true
            return 
        }
        
        Task {
            await catService.addCat(name: newCatName.trimmingCharacters(in: .whitespacesAndNewlines))
            
            await MainActor.run {
                if let error = catService.error {
                    errorMessage = error
                    showErrorAlert = true
                } else {
                    newCatName = ""
                    showAddCatModal = false
                }
            }
        }
    }
    
    private func updateCat() {
        guard let cat = selectedCat, !editCatName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        Task {
            await catService.updateCat(cat, newName: editCatName.trimmingCharacters(in: .whitespacesAndNewlines))
            await MainActor.run {
                showEditCatModal = false
            }
        }
    }
    
    private func deleteCat(_ cat: Cat) {
        Task {
            await catService.deleteCat(cat)
        }
    }
    
    private func logout() {
        Task {
            do {
                try await SupabaseService.shared.signOut()
                await MainActor.run {
                    user = nil
                }
            } catch {
                print("Error signing out: \(error)")
            }
        }
    }
    
    private func refreshData() async {
        isRefreshing = true
        
        // Refresh user data
        loadUserData()
        
        // Refresh cats
        await catService.fetchCats()
        
        await MainActor.run {
            isRefreshing = false
        }
    }
}

struct AddCatModal: View {
    @EnvironmentObject var languageService: LanguageService
    @Binding var catName: String
    let onSave: () -> Void
    let onCancel: () -> Void
    
    var body: some View {
        NavigationView {
            VStack(spacing: 16) {
                TextField(languageService.translate("cat_name"), text: $catName)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .autocapitalization(.words)
                
                Spacer()
            }
            .padding()
            .onTapGesture {
                // Dismiss keyboard when tapping outside text fields
                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
            }
            .navigationTitle(languageService.translate("add_cat"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(languageService.translate("cancel")) {
                        onCancel()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(languageService.translate("save")) {
                        onSave()
                    }
                    .disabled(catName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

struct EditCatModal: View {
    @EnvironmentObject var languageService: LanguageService
    let cat: Cat?
    @Binding var catName: String
    let onSave: () -> Void
    let onCancel: () -> Void
    
    var body: some View {
        NavigationView {
            VStack(spacing: 16) {
                TextField(languageService.translate("cat_name"), text: $catName)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .autocapitalization(.words)
                
                Spacer()
            }
            .padding()
            .onTapGesture {
                // Dismiss keyboard when tapping outside text fields
                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
            }
            .navigationTitle(languageService.translate("edit_cat"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(languageService.translate("cancel")) {
                        onCancel()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(languageService.translate("save")) {
                        onSave()
                    }
                    .disabled(catName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

#Preview {
    ProfileScreen()
        .environmentObject(LanguageService())
}
