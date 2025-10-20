//
//  CatMoodCameraScreen.swift
//  CatNative
//
//  Created by Ege Erdil on 13.10.2025.
//

import SwiftUI
import AVFoundation
import PhotosUI

struct CatMoodCameraScreen: View {
    @EnvironmentObject var languageService: LanguageService
    @EnvironmentObject var usageService: UsageService
    @EnvironmentObject var subscriptionService: SubscriptionService
    @StateObject private var aiService = AIService()
    @State private var showingCamera = false
    @State private var showingImagePicker = false
    @State private var selectedImage: UIImage?
    @State private var aiResult: String?
    @State private var isLoading = false
    @State private var cameraPermissionStatus: AVAuthorizationStatus = .notDetermined
    @State private var isRefreshing = false
    @State private var errorMessage: String?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    headerView
                    cameraView
                    analysisButtons
                    usageInfoView
                    resultView
                }
                .padding()
                .refreshable {
                    await refreshData()
                }
            }
            .navigationTitle("📸 \(languageService.translate("pose_mood"))")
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
            checkCameraPermission()
            Task {
                await usageService.loadUsageData(isPremiumActive: subscriptionService.isPremiumActive)
            }
        }
        .sheet(isPresented: $showingCamera) {
            CameraView(selectedImage: $selectedImage)
        }
        .sheet(isPresented: $showingImagePicker) {
            ImagePicker(selectedImage: $selectedImage)
        }
    }
    
    private var headerView: some View {
        VStack {
            Text(languageService.translate("cat_ai"))
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text(languageService.translate("cat_mood_camera_onboarding_desc"))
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
    
    private var cameraView: some View {
        VStack(spacing: 16) {
            if cameraPermissionStatus == .denied {
                VStack(spacing: 12) {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.gray)
                    
                    Text(languageService.translate("camera_permission_required"))
                        .font(.headline)
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.center)
                    
                    Button(languageService.translate("grant_permission")) {
                        openSettings()
                    }
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(16)
            } else {
                VStack(spacing: 12) {
                    if let selectedImage = selectedImage {
                        Image(uiImage: selectedImage)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(height: 200)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.orange, lineWidth: 2)
                            )
                    } else {
                        Rectangle()
                            .fill(Color(.systemGray5))
                            .frame(height: 200)
                            .cornerRadius(12)
                            .overlay(
                                VStack {
                                    Image(systemName: "camera.fill")
                                        .font(.system(size: 40))
                                        .foregroundColor(.gray)
                                    Text(languageService.translate("no_photo_taken"))
                                        .foregroundColor(.gray)
                                }
                            )
                    }
                    
                    HStack(spacing: 16) {
                        Button(action: { showingCamera = true }) {
                            HStack {
                                Image(systemName: "camera")
                                Text(languageService.translate("take_photo"))
                            }
                            .padding()
                            .background(Color.orange)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                        
                        Button(action: { showingImagePicker = true }) {
                            HStack {
                                Image(systemName: "photo")
                                Text(languageService.translate("choose_photo"))
                            }
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(12)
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
    
    private var analysisButtons: some View {
        VStack(spacing: 12) {
            Button(action: { analyzeWithAI(prompt: languageService.translate("what_is_cat_mood")) }) {
                HStack {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Text(languageService.translate("what_is_cat_mood"))
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(selectedImage == nil ? Color.gray : Color.green)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .disabled(selectedImage == nil || isLoading)
            
            Button(action: { analyzeWithAI(prompt: languageService.translate("what_does_cat_want")) }) {
                HStack {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Text(languageService.translate("what_does_cat_want"))
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(selectedImage == nil ? Color.gray : Color.green)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .disabled(selectedImage == nil || isLoading)
            
            Button(action: { analyzeWithAI(prompt: languageService.translate("what_breed_cat")) }) {
                HStack {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Text(languageService.translate("what_breed_cat"))
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(selectedImage == nil ? Color.gray : Color.green)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .disabled(selectedImage == nil || isLoading)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
    
    private var usageInfoView: some View {
        VStack(spacing: 12) {
            let usageLimit = subscriptionService.isPremiumActive ? 5 : 2
            let remainingUsage = usageService.getRemainingUsage(feature: "catMoodCamera", maxFreeUsage: usageLimit)
            
            // Main usage display
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(languageService.translate("cat_mood_camera_heading"))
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
                .progressViewStyle(LinearProgressViewStyle(tint: remainingUsage > 0 ? .blue : .red))
                .scaleEffect(y: 2)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
    
    private var resultView: some View {
        Group {
            if let errorMessage = errorMessage {
                VStack(alignment: .leading, spacing: 12) {
                    Text("\(languageService.translate("error"))")
                        .font(.headline)
                        .foregroundColor(.red)
                    
                    Text(errorMessage)
                        .font(.body)
                        .foregroundColor(.secondary)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
            } else if let aiResult = aiResult {
                VStack(alignment: .leading, spacing: 12) {
                    Text("AI \(languageService.translate("analysis_result"))")
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text(aiResult)
                        .font(.body)
                        .foregroundColor(.secondary)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
            }
        }
    }
    
    private func checkCameraPermission() {
        cameraPermissionStatus = AVCaptureDevice.authorizationStatus(for: .video)
    }
    
    private func openSettings() {
        if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(settingsUrl)
        }
    }
    
    private func analyzeWithAI(prompt: String) {
        guard let selectedImage = selectedImage else { return }
        
        isLoading = true
        aiResult = nil
        errorMessage = nil
        
        Task {
            do {
                let language = languageService.currentLanguage.displayName
                let result: String
                
                switch prompt {
                case languageService.translate("what_is_cat_mood"):
                    result = try await aiService.analyzeCatMood(selectedImage, language: language)
                case languageService.translate("what_does_cat_want"):
                    result = try await aiService.analyzeCatWants(selectedImage, language: language)
                case languageService.translate("what_breed_cat"):
                    result = try await aiService.analyzeCatBreed(selectedImage, language: language)
                default:
                    result = try await aiService.analyzeCatImage(selectedImage, prompt: prompt, language: language)
                }
                
                await MainActor.run {
                    aiResult = result
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    errorMessage = "AI analysis failed: \(error.localizedDescription)"
                    isLoading = false
                }
            }
        }
    }
    
    private func refreshData() async {
        isRefreshing = true
        
        // Reload usage data
        await usageService.loadUsageData(isPremiumActive: subscriptionService.isPremiumActive)
        
        // Reset analysis state
        await MainActor.run {
            selectedImage = nil
            aiResult = nil
            errorMessage = nil
            isRefreshing = false
        }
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

struct CameraView: UIViewControllerRepresentable {
    @Binding var selectedImage: UIImage?
    @Environment(\.dismiss) private var dismiss
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .camera
        picker.allowsEditing = true
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraView
        
        init(_ parent: CameraView) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let editedImage = info[.editedImage] as? UIImage {
                parent.selectedImage = editedImage
            } else if let originalImage = info[.originalImage] as? UIImage {
                parent.selectedImage = originalImage
            }
            parent.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var selectedImage: UIImage?
    @Environment(\.dismiss) private var dismiss
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .photoLibrary
        picker.allowsEditing = true
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let editedImage = info[.editedImage] as? UIImage {
                parent.selectedImage = editedImage
            } else if let originalImage = info[.originalImage] as? UIImage {
                parent.selectedImage = originalImage
            }
            parent.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

#Preview {
    CatMoodCameraScreen()
        .environmentObject(LanguageService())
}
