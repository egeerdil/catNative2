//
//  CatHealthTrackerScreen.swift
//  CatNative
//
//  Created by Ege Erdil on 13.10.2025.
//

import SwiftUI
import Charts

struct CatHealthTrackerScreen: View {
    @EnvironmentObject var languageService: LanguageService
    @StateObject private var catService = CatService.shared
    @StateObject private var healthService: HealthService
    @StateObject private var usageService = UsageService()
    @StateObject private var subscriptionService = SubscriptionService()
    
    init() {
        _healthService = StateObject(wrappedValue: HealthService(catService: CatService.shared))
    }
    
    @State private var foodAmount = ""
    @State private var toiletVisits = ""
    @State private var weight = ""
    @State private var mood = ""
    // New health tracking fields
    @State private var urinationFrequency = ""
    @State private var urineVolumeColor = ""
    @State private var defecationFrequency = ""
    @State private var stoolConsistency = ""
    @State private var waterConsumption = ""
    @State private var appetiteChanges = ""
    @State private var mobilityJumping = ""
    @State private var coatQuality = ""
    @State private var moodChanges = ""
    @State private var isLoading = false
    @State private var showCatSelector = false
    @State private var showEditModal = false
    @State private var showReminderModal = false
    @State private var selectedHealthData: HealthData?
    @State private var editFood = ""
    @State private var editToilet = ""
    @State private var editWeight = ""
    @State private var editMood = ""
    // New health tracking edit fields
    @State private var editUrinationFrequency = ""
    @State private var editUrineVolumeColor = ""
    @State private var editDefecationFrequency = ""
    @State private var editStoolConsistency = ""
    @State private var editWaterConsumption = ""
    @State private var editAppetiteChanges = ""
    @State private var editMobilityJumping = ""
    @State private var editCoatQuality = ""
    @State private var editMoodChanges = ""
    @State private var editLastVaccine: Date?
    @State private var editNextVaccine: Date?
    @State private var editLastParasite: Date?
    @State private var editNextParasite: Date?
    @State private var isRefreshing = false
    @State private var showDatePicker = false
    @State private var selectedDateField = ""
    @State private var message = ""
    @State private var messageType: MessageType = .success
    @State private var aiLoading = false
    @State private var aiFeedback: String?
    
    enum MessageType {
        case success, error
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    headerView
                    catSelectorView
                    dataEntryView
                    averagesView
                    remindersView
                    healthDataListView
                    chartView
                    aiAnalysisView
                }
                .refreshable {
                    await refreshData()
                }
                .padding()
            }
            .navigationTitle("🐾 \(languageService.translate("health_tracker"))")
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
            Task {
                await catService.fetchCats()
                await usageService.loadUsageData(isPremiumActive: subscriptionService.isPremiumActive)
                // Fetch health data and reminders for selected cat if available
                if let selectedCat = catService.selectedCat {
                    await healthService.fetchHealthData(for: selectedCat.id)
                    await healthService.fetchReminders(for: selectedCat.id)
                }
            }
        }
        .onChange(of: catService.selectedCat?.id) { _, newCatId in
            Task {
                if let catId = newCatId {
                    await healthService.fetchHealthData(for: catId)
                    await healthService.fetchReminders(for: catId)
                }
            }
        }
        .sheet(isPresented: $showCatSelector) {
            CatSelectorView(catService: catService)
        }
        .sheet(isPresented: $showEditModal) {
            EditHealthDataModal(
                healthData: selectedHealthData,
                food: $editFood,
                toilet: $editToilet,
                weight: $editWeight,
                mood: $editMood,
                urinationFrequency: $editUrinationFrequency,
                urineVolumeColor: $editUrineVolumeColor,
                defecationFrequency: $editDefecationFrequency,
                stoolConsistency: $editStoolConsistency,
                waterConsumption: $editWaterConsumption,
                appetiteChanges: $editAppetiteChanges,
                mobilityJumping: $editMobilityJumping,
                coatQuality: $editCoatQuality,
                moodChanges: $editMoodChanges,
                onSave: saveEditedData,
                onCancel: { showEditModal = false }
            )
        }
        .sheet(isPresented: $showReminderModal) {
            ReminderModal(
                cat: catService.selectedCat,
                lastVaccine: $editLastVaccine,
                nextVaccine: $editNextVaccine,
                lastParasite: $editLastParasite,
                nextParasite: $editNextParasite,
                onSave: saveReminder,
                onCancel: { showReminderModal = false }
            )
        }
        .alert(languageService.translate("message"), isPresented: .constant(!message.isEmpty)) {
            Button(languageService.translate("ok")) { message = "" }
        } message: {
            Text(message)
        }
    }
    
    private var headerView: some View {
        VStack {
            Text(languageService.translate("cat_ai"))
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.primary)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
    
    private var catSelectorView: some View {
        HStack {
            Button(action: { showCatSelector = true }) {
                HStack {
                    Text(catService.selectedCat?.name ?? languageService.translate("select_cat"))
                        .foregroundColor(.primary)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
            }
            
            if catService.selectedCat != nil {
                Button(action: reloadData) {
                    HStack {
                        Image(systemName: "arrow.clockwise")
                        Text(languageService.translate("reload"))
                    }
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(12)
                }
                .disabled(isLoading)
            }
        }
    }
    
    private var dataEntryView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(languageService.translate("data_entry"))
                .font(.headline)
                .foregroundColor(.primary)
            
            VStack(spacing: 12) {
                TextField(languageService.translate("food_amount"), text: $foodAmount)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .disabled(catService.selectedCat == nil)
                
                TextField(languageService.translate("toilet_visits"), text: $toiletVisits)
                    .keyboardType(.numberPad)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .disabled(catService.selectedCat == nil)
                
                TextField(languageService.translate("weight"), text: $weight)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .disabled(catService.selectedCat == nil)
                
                TextField(languageService.translate("mood"), text: $mood)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .disabled(catService.selectedCat == nil)
                
                // New health tracking fields
                TextField(languageService.translate("urination_frequency"), text: $urinationFrequency)
                    .keyboardType(.numberPad)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .disabled(catService.selectedCat == nil)
                
                TextField(languageService.translate("urine_volume_color"), text: $urineVolumeColor)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .disabled(catService.selectedCat == nil)
                
                TextField(languageService.translate("defecation_frequency"), text: $defecationFrequency)
                    .keyboardType(.numberPad)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .disabled(catService.selectedCat == nil)
                
                TextField(languageService.translate("stool_consistency"), text: $stoolConsistency)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .disabled(catService.selectedCat == nil)
                
                TextField(languageService.translate("water_consumption"), text: $waterConsumption)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .disabled(catService.selectedCat == nil)
                
                TextField(languageService.translate("appetite_changes"), text: $appetiteChanges)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .disabled(catService.selectedCat == nil)
                
                TextField(languageService.translate("mobility_jumping"), text: $mobilityJumping)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .disabled(catService.selectedCat == nil)
                
                TextField(languageService.translate("coat_quality"), text: $coatQuality)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .disabled(catService.selectedCat == nil)
                
                TextField(languageService.translate("mood_changes"), text: $moodChanges)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .disabled(catService.selectedCat == nil)
                
                Button(action: saveHealthData) {
                    HStack {
                        if isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        } else {
                            Text(languageService.translate("save"))
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(catService.selectedCat == nil ? Color.gray : Color.orange)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                .disabled(isLoading || catService.selectedCat == nil)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
        .onTapGesture {
            // Dismiss keyboard when tapping outside text fields
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
    
    private var averagesView: some View {
        Group {
            if let selectedCat = catService.selectedCat {
                let averages = healthService.getAveragesForCat(selectedCat.id)
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("\(languageService.translate("average")) \(languageService.translate("values"))")
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("\(languageService.translate("food_amount")): \(averages.food, specifier: "%.1f") gr")
                        Text("\(languageService.translate("toilet_visits")): \(averages.toilet, specifier: "%.1f") /gün")
                        Text("\(languageService.translate("weight")): \(averages.weight, specifier: "%.2f") kg")
                        
                        // New numerical averages
                        if averages.urinationFrequency > 0 {
                            Text("\(languageService.translate("urination_frequency")): \(averages.urinationFrequency, specifier: "%.1f") /gün")
                        }
                        if averages.defecationFrequency > 0 {
                            Text("\(languageService.translate("defecation_frequency")): \(averages.defecationFrequency, specifier: "%.1f") /gün")
                        }
                        if averages.waterConsumption > 0 {
                            Text("\(languageService.translate("water_consumption")): \(averages.waterConsumption, specifier: "%.0f") mL/gün")
                        }
                    }
                    .foregroundColor(.secondary)
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
            }
        }
    }
    
    private var remindersView: some View {
        Group {
            if let selectedCat = catService.selectedCat {
                let reminder = healthService.getReminderForCat(selectedCat.id)
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("\(languageService.translate("reminders")) - \(selectedCat.name)")
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("\(languageService.translate("last_vaccine")): \(reminder?.lastVaccine?.formatted(date: .abbreviated, time: .omitted) ?? "-")")
                        Text("\(languageService.translate("last_parasite")): \(reminder?.lastParasite?.formatted(date: .abbreviated, time: .omitted) ?? "-")")
                        Text("\(languageService.translate("next_vaccine")): \(reminder?.nextVaccine?.formatted(date: .abbreviated, time: .omitted) ?? "-")")
                        Text("\(languageService.translate("next_parasite")): \(reminder?.nextParasite?.formatted(date: .abbreviated, time: .omitted) ?? "-")")
                    }
                    .foregroundColor(.secondary)
                    
                    Button(languageService.translate("edit")) {
                        editLastVaccine = reminder?.lastVaccine
                        editNextVaccine = reminder?.nextVaccine
                        editLastParasite = reminder?.lastParasite
                        editNextParasite = reminder?.nextParasite
                        showReminderModal = true
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.orange)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
            }
        }
    }
    
    private var healthDataListView: some View {
        Group {
            if let selectedCat = catService.selectedCat {
                let catHealthData = healthService.getHealthDataForCat(selectedCat.id)
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("\(languageService.translate("entries")) (\(languageService.translate("editable")))")
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    if catHealthData.isEmpty {
                        Text(languageService.translate("no_entries"))
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding()
                    } else {
                        LazyVStack(spacing: 8) {
                            ForEach(catHealthData) { data in
                                Button(action: {
                                    selectedHealthData = data
                                    editFood = String(data.food)
                                    editToilet = String(data.toilet)
                                    editWeight = String(data.weight)
                                    editMood = data.mood
                                    editUrinationFrequency = data.urinationFrequency != nil ? String(data.urinationFrequency!) : ""
                                    editUrineVolumeColor = data.urineVolumeColor ?? ""
                                    editDefecationFrequency = data.defecationFrequency != nil ? String(data.defecationFrequency!) : ""
                                    editStoolConsistency = data.stoolConsistency ?? ""
                                    editWaterConsumption = data.waterConsumption != nil ? String(data.waterConsumption!) : ""
                                    editAppetiteChanges = data.appetiteChanges ?? ""
                                    editMobilityJumping = data.mobilityJumping ?? ""
                                    editCoatQuality = data.coatQuality ?? ""
                                    editMoodChanges = data.moodChanges ?? ""
                                    showEditModal = true
                                }) {
                                    VStack(alignment: .leading, spacing: 8) {
                                        HStack {
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(data.createdAt.formatted(date: .abbreviated, time: .omitted))
                                                    .font(.headline)
                                                    .foregroundColor(.primary)
                                                
                                                Text(data.createdAt.formatted(date: .omitted, time: .shortened))
                                                    .font(.caption2)
                                                    .foregroundColor(.secondary)
                                                
                                                // Debug: Show raw date for troubleshooting
                                                
                                            }
                                            Spacer()
                                            Image(systemName: "chevron.right")
                                                .foregroundColor(.secondary)
                                        }
                                        
                                        // Basic health data
                                        HStack {
                                            Text("Mama: \(data.food, specifier: "%.1f") kg")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                            Spacer()
                                            Text("Tuvalet: \(data.toilet)")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                        
                                        HStack {
                                            Text("Kilo: \(data.weight, specifier: "%.2f") kg")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                            Spacer()
                                            Text("Ruh hali: \(data.mood)")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                    .padding()
                                    .background(Color(.systemGray6))
                                    .cornerRadius(8)
                                }
                            }
                        }
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
            }
        }
    }
    
    private var chartView: some View {
        Group {
            if let selectedCat = catService.selectedCat {
                let catHealthData = healthService.getHealthDataForCat(selectedCat.id)
                
                VStack(alignment: .leading, spacing: 12) {
                    Text(languageService.translate("chart_title"))
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    if !catHealthData.isEmpty {
                        Chart(catHealthData) { data in
                            LineMark(
                                x: .value(languageService.translate("date"), data.createdAt),
                                y: .value(languageService.translate("weight_chart"), data.weight)
                            )
                            .foregroundStyle(.orange)
                            .lineStyle(StrokeStyle(lineWidth: 2))
                        }
                        .frame(height: 200)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    } else {
                        Text(languageService.translate("no_entries"))
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding()
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
            }
        }
    }
    
    private var aiAnalysisView: some View {
        Group {
            if let selectedCat = catService.selectedCat {
                VStack(spacing: 16) {
                    // Usage Information
                    VStack(spacing: 12) {
                        let usageLimit = subscriptionService.isPremiumActive ? 5 : 2
                        let remainingUsage = usageService.getRemainingUsage(feature: "catHealthTracker", maxFreeUsage: usageLimit)
                        
                        // Main usage display
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(languageService.translate("health_tracker_heading"))
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                
                                Text("\(languageService.translate("remaining_usage_colon")) \(remainingUsage)/\(usageLimit)")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(remainingUsage > 0 ? .green : .red)
                            }
                            
                            Spacer()
                            
                            VStack(alignment: .trailing, spacing: 4) {
                                if subscriptionService.isPremiumActive {
                                    Text(languageService.translate("premium"))
                                        .font(.caption)
                                        .foregroundColor(.orange)
                                    Text("\(languageService.translate("reset")): \(formatTimeRemaining())")
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                } else {
                                    Text(languageService.translate("free"))
                                        .font(.caption)
                                        .foregroundColor(.blue)
                                    Text(languageService.translate("permanent_limit"))
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        
                        // Progress bar
                        ProgressView(value: Double(usageLimit - remainingUsage), total: Double(usageLimit))
                            .progressViewStyle(LinearProgressViewStyle(tint: remainingUsage > 0 ? .green : .red))
                            .scaleEffect(y: 2)
                    }
                    
                    // AI Analysis Button
                    Button(action: {
                        Task {
                            await analyzeWithAI()
                        }
                    }) {
                        HStack {
                            if aiLoading {
                                ProgressView()
                                    .scaleEffect(0.8)
                                    .foregroundColor(.white)
                            }
                            Text(aiLoading ? languageService.translate("analyzing") : languageService.translate("ai_analysis"))
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    .disabled(aiLoading || !usageService.canUseFeature(feature: "catHealthTracker", maxFreeUsage: subscriptionService.isPremiumActive ? 5 : 2))
                    .opacity(usageService.canUseFeature(feature: "catHealthTracker", maxFreeUsage: subscriptionService.isPremiumActive ? 5 : 2) ? 1.0 : 0.6)
                    
                    // AI Feedback
                    if let feedback = aiFeedback {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("AI \(languageService.translate("analysis_result")) - \(selectedCat.name)")
                                .font(.headline)
                                .foregroundColor(.primary)
                            
                            Text(feedback)
                                .font(.body)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.leading)
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(16)
                        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
            }
        }
    }
    
    private func saveHealthData() {
        guard let selectedCat = catService.selectedCat else { return }
        
        Task {
            await MainActor.run {
                isLoading = true
            }
            
            let food = Double(foodAmount) ?? 0
            let toilet = Int(toiletVisits) ?? 0
            let weightValue = Double(weight) ?? 0
            let urinationFreq = Int(urinationFrequency) ?? nil
            let defecationFreq = Int(defecationFrequency) ?? nil
            let waterCons = Double(waterConsumption) ?? nil
            
            await healthService.addHealthData(
                catId: selectedCat.id,
                userId: UUID(), // This will be overridden by SupabaseService with current user
                food: food,
                toilet: toilet,
                weight: weightValue,
                mood: mood,
                urinationFrequency: urinationFreq,
                urineVolumeColor: urineVolumeColor.isEmpty ? nil : urineVolumeColor,
                defecationFrequency: defecationFreq,
                stoolConsistency: stoolConsistency.isEmpty ? nil : stoolConsistency,
                waterConsumption: waterCons,
                appetiteChanges: appetiteChanges.isEmpty ? nil : appetiteChanges,
                mobilityJumping: mobilityJumping.isEmpty ? nil : mobilityJumping,
                coatQuality: coatQuality.isEmpty ? nil : coatQuality,
                moodChanges: moodChanges.isEmpty ? nil : moodChanges
            )
            
            await MainActor.run {
                // Clear form
                foodAmount = ""
                toiletVisits = ""
                weight = ""
                mood = ""
                urinationFrequency = ""
                urineVolumeColor = ""
                defecationFrequency = ""
                stoolConsistency = ""
                waterConsumption = ""
                appetiteChanges = ""
                mobilityJumping = ""
                coatQuality = ""
                moodChanges = ""
                
                isLoading = false
                showMessage(languageService.translate("save_success"), type: .success)
            }
            
            // Refresh data from server to get the correct timestamps
            await refreshData()
        }
    }
    
    private func saveEditedData() {
        guard let data = selectedHealthData else { return }
        
        Task {
            let food = Double(editFood) ?? 0
            let toilet = Int(editToilet) ?? 0
            let weightValue = Double(editWeight) ?? 0
            let urinationFreq = Int(editUrinationFrequency) ?? nil
            let defecationFreq = Int(editDefecationFrequency) ?? nil
            let waterCons = Double(editWaterConsumption) ?? nil
            
            await healthService.updateHealthData(
                data, 
                food: food, 
                toilet: toilet, 
                weight: weightValue, 
                mood: editMood,
                urinationFrequency: urinationFreq,
                urineVolumeColor: editUrineVolumeColor.isEmpty ? nil : editUrineVolumeColor,
                defecationFrequency: defecationFreq,
                stoolConsistency: editStoolConsistency.isEmpty ? nil : editStoolConsistency,
                waterConsumption: waterCons,
                appetiteChanges: editAppetiteChanges.isEmpty ? nil : editAppetiteChanges,
                mobilityJumping: editMobilityJumping.isEmpty ? nil : editMobilityJumping,
                coatQuality: editCoatQuality.isEmpty ? nil : editCoatQuality,
                moodChanges: editMoodChanges.isEmpty ? nil : editMoodChanges
            )
            
            await MainActor.run {
                showEditModal = false
                showMessage(languageService.translate("update_success"), type: .success)
            }
        }
    }
    
    private func saveReminder() {
        guard let selectedCat = catService.selectedCat else { return }
        
        Task {
            await healthService.addOrUpdateReminder(
                catId: selectedCat.id,
                userId: selectedCat.userId,
                lastVaccine: editLastVaccine,
                nextVaccine: editNextVaccine,
                lastParasite: editLastParasite,
                nextParasite: editNextParasite
            )
            
            await MainActor.run {
                showReminderModal = false
                if let error = healthService.error {
                    showMessage(error, type: .error)
                } else {
                    showMessage(languageService.translate("reminder_save_success"), type: .success)
                }
            }
        }
    }
    
    private func reloadData() {
        Task {
            await refreshData()
        }
    }
    
    private func refreshData() async {
        isRefreshing = true
        
        // Refresh cats
        await catService.fetchCats()
        
        // Reload usage data
        await usageService.loadUsageData(isPremiumActive: subscriptionService.isPremiumActive)
        
        // Refresh health data and reminders if a cat is selected
        if let selectedCat = catService.selectedCat {
            await healthService.fetchHealthData(for: selectedCat.id)
            await healthService.fetchReminders(for: selectedCat.id)
        }
        
        await MainActor.run {
            isRefreshing = false
            showMessage(languageService.translate("data_refreshed"), type: .success)
        }
    }
    
    private func showMessage(_ text: String, type: MessageType) {
        message = text
        messageType = type
    }
    
    private func analyzeWithAI() async {
        // Ensure we have a selected cat
        guard let selectedCat = catService.selectedCat else {
            await MainActor.run {
                showMessage("Lütfen önce bir kedi seçin.", type: .error)
            }
            return
        }
        
        // Check usage limit before proceeding
        let usageLimit = subscriptionService.isPremiumActive ? 5 : 2
        let canUseFeature = usageService.canUseFeature(feature: "catHealthTracker", maxFreeUsage: usageLimit)
        
        if !canUseFeature {
            await MainActor.run {
                let errorMessage = subscriptionService.isPremiumActive 
                    ? "\(languageService.translate("premium_usage")). \(languageService.translate("next_reset")) \(formatTimeRemaining())"
                    : "\(languageService.translate("free_usage")). \(languageService.translate("upgrade_to_premium")) for more usage."
                
                showMessage("\(languageService.translate("usage_limit_reached"))\n\(errorMessage)", type: .error)
            }
            return
        }
        
        await MainActor.run {
            aiLoading = true
            aiFeedback = nil
        }
        
        do {
            // Increment usage before making the API call
            await usageService.incrementUsage(feature: "catHealthTracker")
            
            // Fetch fresh data from Supabase for accurate averages
            await healthService.fetchHealthData(for: selectedCat.id)
            
            // Get the last 7 health data entries
            let recentData = healthService.healthData.suffix(7)
            
            // Calculate averages
            let averages = calculateAverages(from: Array(recentData))
            
            let summary = recentData.map { data in
                let dateFormatter = DateFormatter()
                dateFormatter.dateFormat = "dd.MM.yyyy"
                var dataString = "Tarih: \(dateFormatter.string(from: data.createdAt)), Mama: \(data.food) kilogram, Tuvalet: \(data.toilet) kez, Kilo: \(data.weight) kg, Ruh hali: \(data.mood)"
                
                // Add new health fields if available
                if let urinationFreq = data.urinationFrequency {
                    dataString += ", İdrar sıklığı: \(urinationFreq) kez"
                }
                if let urineVolColor = data.urineVolumeColor, !urineVolColor.isEmpty {
                    dataString += ", İdrar miktarı/rengi: \(urineVolColor)"
                }
                if let defecationFreq = data.defecationFrequency {
                    dataString += ", Dışkılama sıklığı: \(defecationFreq) kez"
                }
                if let stoolCons = data.stoolConsistency, !stoolCons.isEmpty {
                    dataString += ", Dışkı kıvamı: \(stoolCons)"
                }
                if let waterCons = data.waterConsumption {
                    dataString += ", Su tüketimi: \(waterCons) mL"
                }
                if let appetite = data.appetiteChanges, !appetite.isEmpty {
                    dataString += ", İştah değişiklikleri: \(appetite)"
                }
                if let mobility = data.mobilityJumping, !mobility.isEmpty {
                    dataString += ", Hareketlilik/atlama: \(mobility)"
                }
                if let coat = data.coatQuality, !coat.isEmpty {
                    dataString += ", Tüy kalitesi: \(coat)"
                }
                if let moodChanges = data.moodChanges, !moodChanges.isEmpty {
                    dataString += ", Ruh hali değişiklikleri: \(moodChanges)"
                }
                
                return dataString
            }.joined(separator: "\n")
            
            let averagesText = """
            Ortalama Değerler (Son \(recentData.count) gün):
            - Ortalama Mama: \(String(format: "%.1f", averages.food)) gram
            - Ortalama Tuvalet: \(String(format: "%.1f", averages.toilet)) kez/gün
            - Ortalama Kilo: \(String(format: "%.1f", averages.weight)) kg
            """
            
            let catName = selectedCat.name
            let prompt = "\nKedim '\(catName)' için son sağlık verileri:\n\(summary)\n\n\(averagesText)\n\nBu verilere göre '\(catName)' adlı kedimin sağlığı hakkında bana Türkçe olarak kısa bir analiz ve öneri verir misin? Kedimin adını analizde belirt. ÖNEMLİ: Mama miktarı GRAM cinsinden, kilo KG cinsindendir.\n\nAşağıdaki sağlık göstergelerine özellikle dikkat et:\n- İdrar sıklığı artışı: diyabet veya böbrek sorunları\n- İdrar rengi: koyu renk = dehidrasyon, kırmızı = enfeksiyon\n- Dışkılama sıklığı: normal = 1-2/gün, kabızlık/ishal\n- Dışkı kıvamı: sindirim veya beslenme sorunları\n- Su tüketimi: fazla = diyabet/böbrek, az = dehidrasyon\n- İştah değişiklikleri: gastrointestinal veya sistemik sorun\n- Hareketlilik/atlama: artrit veya yaralanma\n- Tüy kalitesi: beslenme veya cilt sorunları\n- Ruh hali değişiklikleri: ağrı, stres veya hastalık"
            
            guard let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=AIzaSyCBmNX_IPswJFNsOHytNl2Fjj9DvMQdm4c") else {
                throw NSError(domain: "Invalid URL", code: 0)
            }
            
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            
            let requestBody = [
                "contents": [
                    [
                        "parts": [
                            ["text": prompt]
                        ]
                    ]
                ]
            ]
            
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                throw NSError(domain: "HTTP Error", code: 0)
            }
            
            let jsonResponse = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            
            if let candidates = jsonResponse?["candidates"] as? [[String: Any]],
               let firstCandidate = candidates.first,
               let content = firstCandidate["content"] as? [String: Any],
               let parts = content["parts"] as? [[String: Any]],
               let firstPart = parts.first,
               let text = firstPart["text"] as? String {
                
                await MainActor.run {
                    aiFeedback = text
                    aiLoading = false
                }
            } else {
                await MainActor.run {
                    aiFeedback = "AI yanıtı alınamadı."
                    aiLoading = false
                }
            }
            
        } catch {
            await MainActor.run {
                aiFeedback = "AI servisine bağlanırken hata oluştu: \(error.localizedDescription)"
                aiLoading = false
            }
        }
    }
    
    private func formatTimeRemaining() -> String {
        let nextReset = usageService.getNextResetTime(isPremiumActive: subscriptionService.isPremiumActive)
        let now = Date()
        let timeRemaining = nextReset.timeIntervalSince(now)
        
        let hours = Int(timeRemaining) / 3600
        let minutes = (Int(timeRemaining) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
    
    // MARK: - Helper Methods
    
    private func calculateAverages(from data: [HealthData]) -> (food: Double, toilet: Double, weight: Double) {
        guard !data.isEmpty else {
            return (food: 0, toilet: 0, weight: 0)
        }
        
        let totalFood = data.reduce(0) { $0 + $1.food }
        let totalToilet = data.reduce(0) { $0 + $1.toilet }
        let totalWeight = data.reduce(0) { $0 + $1.weight }
        
        let count = Double(data.count)
        
        return (
            food: totalFood / count,
            toilet: Double(totalToilet) / count,
            weight: totalWeight / count
        )
    }
}

struct CatSelectorView: View {
    @EnvironmentObject var languageService: LanguageService
    @ObservedObject var catService: CatService
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List(catService.cats) { cat in
                Button(action: {
                    catService.selectCat(cat)
                    dismiss()
                }) {
                    HStack {
                        Text("🐱 \(cat.name)")
                            .foregroundColor(.primary)
                        Spacer()
                        if catService.selectedCat?.id == cat.id {
                            Image(systemName: "checkmark")
                                .foregroundColor(.blue)
                        }
                    }
                }
            }
            .navigationTitle(languageService.translate("select_cat"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(languageService.translate("cancel")) {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct EditHealthDataModal: View {
    @EnvironmentObject var languageService: LanguageService
    let healthData: HealthData?
    @Binding var food: String
    @Binding var toilet: String
    @Binding var weight: String
    @Binding var mood: String
    // New health tracking fields
    @Binding var urinationFrequency: String
    @Binding var urineVolumeColor: String
    @Binding var defecationFrequency: String
    @Binding var stoolConsistency: String
    @Binding var waterConsumption: String
    @Binding var appetiteChanges: String
    @Binding var mobilityJumping: String
    @Binding var coatQuality: String
    @Binding var moodChanges: String
    let onSave: () -> Void
    let onCancel: () -> Void
    
    var body: some View {
        NavigationView {
            VStack(spacing: 16) {
                if let data = healthData {
                    Text(data.createdAt.formatted(date: .abbreviated, time: .omitted))
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
                
                TextField(languageService.translate("food_amount_gr"), text: $food)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                TextField(languageService.translate("toilet_visits"), text: $toilet)
                    .keyboardType(.numberPad)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                TextField(languageService.translate("weight_kg"), text: $weight)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                TextField(languageService.translate("mood"), text: $mood)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                // New health tracking fields
                TextField(languageService.translate("urination_frequency"), text: $urinationFrequency)
                    .keyboardType(.numberPad)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                TextField(languageService.translate("urine_volume_color"), text: $urineVolumeColor)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                TextField(languageService.translate("defecation_frequency"), text: $defecationFrequency)
                    .keyboardType(.numberPad)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                TextField(languageService.translate("stool_consistency"), text: $stoolConsistency)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                TextField(languageService.translate("water_consumption"), text: $waterConsumption)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                TextField(languageService.translate("appetite_changes"), text: $appetiteChanges)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                TextField(languageService.translate("mobility_jumping"), text: $mobilityJumping)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                TextField(languageService.translate("coat_quality"), text: $coatQuality)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                TextField(languageService.translate("mood_changes"), text: $moodChanges)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                Spacer()
            }
            .padding()
            .navigationTitle(languageService.translate("edit_entry"))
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
                }
            }
            .onTapGesture {
                // Dismiss keyboard when tapping outside text fields
                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
            }
        }
    }
}

struct ReminderModal: View {
    @EnvironmentObject var languageService: LanguageService
    let cat: Cat?
    @Binding var lastVaccine: Date?
    @Binding var nextVaccine: Date?
    @Binding var lastParasite: Date?
    @Binding var nextParasite: Date?
    let onSave: () -> Void
    let onCancel: () -> Void
    
    var body: some View {
        NavigationView {
            VStack(spacing: 16) {
                if let cat = cat {
                    Text("\(languageService.translate("edit_reminders_for")) \(cat.name)")
                        .font(.headline)
                        .foregroundColor(.primary)
                }
                
                VStack(spacing: 12) {
                    DatePicker(languageService.translate("last_vaccine"), selection: Binding(
                        get: { lastVaccine ?? Date() },
                        set: { lastVaccine = $0 }
                    ), displayedComponents: .date)
                    
                    DatePicker(languageService.translate("next_vaccine"), selection: Binding(
                        get: { nextVaccine ?? Date() },
                        set: { nextVaccine = $0 }
                    ), displayedComponents: .date)
                    
                    DatePicker(languageService.translate("last_parasite"), selection: Binding(
                        get: { lastParasite ?? Date() },
                        set: { lastParasite = $0 }
                    ), displayedComponents: .date)
                    
                    DatePicker(languageService.translate("next_parasite"), selection: Binding(
                        get: { nextParasite ?? Date() },
                        set: { nextParasite = $0 }
                    ), displayedComponents: .date)
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle(languageService.translate("edit_reminders"))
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
                }
            }
        }
    }
}

#Preview {
    CatHealthTrackerScreen()
        .environmentObject(LanguageService())
}
