//
//  CatTranslatorScreen.swift
//  CatNative
//
//  Created by Ege Erdil on 13.10.2025.
//

import SwiftUI
import AVFoundation

struct CatTranslatorScreen: View {
    @EnvironmentObject var languageService: LanguageService
    @EnvironmentObject var usageService: UsageService
    @EnvironmentObject var subscriptionService: SubscriptionService
    @StateObject private var aiService = AIService()
    @State private var isRecording = false
    @State private var isAnalyzing = false
    @State private var translation: String?
    @State private var selectedBehavior: CatBehavior?
    @State private var audioRecorder: AVAudioRecorder?
    @State private var audioPlayer: AVAudioPlayer?
    @State private var recordingTime: TimeInterval = 0
    @State private var timer: Timer?
    @State private var isRefreshing = false
    @State private var errorMessage: String?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    headerView
                    recordingView
                    usageInfoView
                    loadingView
                    errorView
                    resultView
                    educationalInfoView
                }
                .padding()
                .refreshable {
                    await refreshData()
                }
            }
            .navigationTitle("🎤 \(languageService.translate("cat_translator"))")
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
            requestMicrophonePermission()
            Task {
                await usageService.loadUsageData(isPremiumActive: subscriptionService.isPremiumActive)
            }
        }
    }
    
    private var headerView: some View {
        VStack {
            Text(languageService.translate("cat_ai"))
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text(languageService.translate("cat_translator_onboarding_desc"))
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
    
    private var recordingView: some View {
        VStack(spacing: 16) {
            Button(action: startRecording) {
                HStack {
                    Image(systemName: isRecording ? "stop.circle.fill" : "mic.circle.fill")
                        .font(.system(size: 30))
                    Text(isRecording ? "\(Int(recordingTime))s Recording..." : languageService.translate("listen_real_meow"))
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(isRecording ? Color.red : Color.orange)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .disabled(isAnalyzing || !canUseFeature())
            .opacity(canUseFeature() ? 1.0 : 0.6)
            
            if isRecording {
                Text(languageService.translate("recording_for_10_seconds"))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
    
    private var usageInfoView: some View {
        VStack(spacing: 12) {
            let usageLimit = subscriptionService.isPremiumActive ? 5 : 2
            let remainingUsage = usageService.getRemainingUsage(feature: "catTranslator", maxFreeUsage: usageLimit)
            
            // Main usage display
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(languageService.translate("cat_translator_heading"))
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
                .progressViewStyle(LinearProgressViewStyle(tint: remainingUsage > 0 ? .orange : .red))
                .scaleEffect(y: 2)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
    
    private var loadingView: some View {
        Group {
            if isAnalyzing {
                VStack(spacing: 12) {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle())
                        .scaleEffect(1.5)
                    
                    Text(languageService.translate("ai_analyzing"))
                        .font(.body)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
            }
        }
    }
    
    private var errorView: some View {
        Group {
            if let errorMessage = errorMessage {
                VStack(alignment: .leading, spacing: 12) {
                    Text("❌ \(languageService.translate("error"))")
                        .font(.headline)
                        .foregroundColor(.red)
                    
                    Text(errorMessage)
                        .font(.body)
                        .foregroundColor(.secondary)
                        .padding()
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(12)
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
            }
        }
    }
    
    private var resultView: some View {
        Group {
            if let translation = translation {
                VStack(alignment: .leading, spacing: 12) {
                    Text(languageService.translate("translation"))
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("🐱 \(languageService.translate("what_cat_saying"))")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.orange)
                        
                        Text(translation)
                            .font(.body)
                            .foregroundColor(.primary)
                            .padding()
                            .background(Color.orange.opacity(0.1))
                            .cornerRadius(12)
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
            }
        }
    }
    
    private var educationalInfoView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("📚 \(languageService.translate("educational_info"))")
                .font(.headline)
                .foregroundColor(.primary)
            
            Text(languageService.translate("educational_desc"))
                .font(.body)
                .foregroundColor(.secondary)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("💡 \(languageService.translate("tips_title"))")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("• \(languageService.translate("tip_1"))")
                    Text("• \(languageService.translate("tip_2"))")
                    Text("• \(languageService.translate("tip_3"))")
                    Text("• \(languageService.translate("tip_4"))")
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
    
    private func requestMicrophonePermission() {
        AVAudioSession.sharedInstance().requestRecordPermission { granted in
            // Handle permission result
        }
    }
    
    private func startRecording() {
        if isRecording {
            stopRecording()
        } else {
            startAudioRecording()
        }
    }
    
    private func startAudioRecording() {
        let audioSession = AVAudioSession.sharedInstance()
        
        do {
            try audioSession.setCategory(.record, mode: .default)
            try audioSession.setActive(true)
            
            let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let audioFilename = documentsPath.appendingPathComponent("recording.m4a")
            
            let settings = [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                AVSampleRateKey: 12000,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
            ]
            
            audioRecorder = try AVAudioRecorder(url: audioFilename, settings: settings)
            audioRecorder?.record()
            
            isRecording = true
            recordingTime = 0
            
            timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
                recordingTime += 1
                if recordingTime >= 10 {
                    stopRecording()
                }
            }
            
        } catch {
            print("Could not start recording: \(error)")
        }
    }
    
    private func stopRecording() {
        audioRecorder?.stop()
        timer?.invalidate()
        timer = nil
        isRecording = false
        
        analyzeRecording()
    }
    
    private func analyzeRecording() {
        // Check usage limit before proceeding
        let usageLimit = subscriptionService.isPremiumActive ? 5 : 2
        let canUseFeature = usageService.canUseFeature(feature: "catTranslator", maxFreeUsage: usageLimit)
        
        if !canUseFeature {
            errorMessage = subscriptionService.isPremiumActive 
                ? "\(languageService.translate("premium_usage")). \(languageService.translate("next_reset")) \(formatTimeRemaining())"
                : "\(languageService.translate("free_usage")). \(languageService.translate("upgrade_to_premium")) for more usage."
            return
        }
        
        isAnalyzing = true
        translation = nil
        selectedBehavior = nil
        errorMessage = nil
        
        Task {
            do {
                // Increment usage before making the API call
                await usageService.incrementUsage(feature: "catTranslator")
                
                // Get the recorded audio file
                let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                let audioFileURL = documentsPath.appendingPathComponent("recording.m4a")
                
                guard FileManager.default.fileExists(atPath: audioFileURL.path) else {
                    throw NSError(domain: "Audio file not found", code: 0)
                }
                
                let audioData = try Data(contentsOf: audioFileURL)
                let language = languageService.currentLanguage.displayName
                
                // Analyze with AI
                let aiTranslation = try await aiService.analyzeCatAudio(audioData, language: language)
                
                await MainActor.run {
                    translation = aiTranslation
                    isAnalyzing = false
                }
                
            } catch {
                await MainActor.run {
                    errorMessage = "AI analysis failed: \(error.localizedDescription)"
                    isAnalyzing = false
                    
                    // Fallback to mock data if AI fails
                    let mockTranslations = [
                        "I'm hungry! Feed me right now, human!",
                        "Let me outside! I need to explore the world!",
                        "Pet me more! I'm not done with the attention yet!",
                        "My litter box is disgusting! Clean it immediately!",
                        "I'm bored! Play with me or I'll knock things over!",
                        "I love you, but I'm also plotting your demise... maybe.",
                        "The red dot! I must catch the red dot!",
                        "Why did you stop petting me? Continue immediately!"
                    ]
                    
                    let mockBehaviors = [
                        CatBehavior(
                            category: "🍽️ Request and Need Communication",
                            description: "Cats vocalize to express specific needs like hunger, thirst, or wanting to go outside.",
                            examples: ["Hunger → Asking for food or water", "Dirty litter box → Warning to clean it"]
                        ),
                        CatBehavior(
                            category: "🧠 Communication and Attention Seeking",
                            description: "Cats usually meow to communicate with humans and get attention.",
                            examples: ["Notice me! → Asking for attention, love, or play", "Hello! → Greeting their humans"]
                        ),
                        CatBehavior(
                            category: "😸 Happiness, Greeting, and Socialization",
                            description: "Some meows mean the cat is happy and friendly.",
                            examples: ["Welcome home! → Greeting at entrance door", "Light meows while being petted"]
                        )
                    ]
                    
                    translation = mockTranslations.randomElement()
                    selectedBehavior = mockBehaviors.randomElement()
                }
            }
        }
    }
    
    private func refreshData() async {
        isRefreshing = true
        
        // Reload usage data
        await usageService.loadUsageData(isPremiumActive: subscriptionService.isPremiumActive)
        
        // Reset translation state
        await MainActor.run {
            translation = nil
            selectedBehavior = nil
            errorMessage = nil
            isRefreshing = false
        }
    }
    
    private func canUseFeature() -> Bool {
        let usageLimit = subscriptionService.isPremiumActive ? 5 : 2
        return usageService.canUseFeature(feature: "catTranslator", maxFreeUsage: usageLimit)
    }
    
    private func formatTimeRemaining() -> String {
        let nextReset = usageService.getNextResetTime(isPremiumActive: subscriptionService.isPremiumActive)
        let timeInterval = nextReset.timeIntervalSinceNow
        
        if timeInterval <= 0 {
            return "Now"
        }
        
        let hours = Int(timeInterval) / 3600
        let minutes = Int(timeInterval.truncatingRemainder(dividingBy: 3600)) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

struct CatBehavior {
    let category: String
    let description: String
    let examples: [String]
}

#Preview {
    CatTranslatorScreen()
        .environmentObject(LanguageService())
        .environmentObject(UsageService())
        .environmentObject(SubscriptionService())
}
