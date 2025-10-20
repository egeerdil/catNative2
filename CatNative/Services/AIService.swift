//
//  AIService.swift
//  CatNative
//
//  Created by Ege Erdil on 13.10.2025.
//

import Foundation
import UIKit

class AIService: ObservableObject {
    private let apiKey = "AIzaSyCBmNX_IPswJFNsOHytNl2Fjj9DvMQdm4c"
    private let baseURL = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent"
    
    func analyzeCatImage(_ image: UIImage, prompt: String, language: String = "Turkish") async throws -> String {
        // Resize image if it's too large to avoid API limits
        let resizedImage = resizeImageIfNeeded(image, maxSize: 1024)
        
        guard let imageData = resizedImage.pngData() else {
            throw AIServiceError.imageProcessingFailed
        }
        
        let base64Image = imageData.base64EncodedString()
        
        // Debug: Print image info
        print("🖼️ Image Debug:")
        print("Original image size: \(image.size)")
        print("Resized image size: \(resizedImage.size)")
        print("Image data size: \(imageData.count) bytes")
        print("Base64 length: \(base64Image.count) characters")
        
        guard let url = URL(string: "\(baseURL)?key=\(apiKey)") else {
            throw AIServiceError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let requestBody: [String: Any] = [
            "contents": [
                [
                    "parts": [
                        [
                            "text": "\(prompt) Please respond in \(language)."
                        ],
                        [
                            "inline_data": [
                                "mime_type": "image/png",
                                "data": base64Image
                            ]
                        ]
                    ]
                ]
            ]
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        // Debug: Print request info
        print("📤 Request Debug:")
        print("URL: \(url)")
        print("Request body size: \(request.httpBody?.count ?? 0) bytes")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw AIServiceError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 else {
            print("❌ API Error: Status code \(httpResponse.statusCode)")
            if let errorData = String(data: data, encoding: .utf8) {
                print("❌ Error response: \(errorData)")
            }
            
            // Try to parse error details
            if let errorJson = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let error = errorJson["error"] as? [String: Any],
               let message = error["message"] as? String {
                print("❌ API Error Message: \(message)")
            }
            
            throw AIServiceError.apiError(httpResponse.statusCode)
        }
        
        let jsonResponse = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        
        // Debug: Print the full response to understand the structure
        print("🔍 AI Response Debug:")
        print("Full response: \(jsonResponse ?? [:])")
        
        // Check if there's an error in the response
        if let error = jsonResponse?["error"] as? [String: Any] {
            let errorMessage = error["message"] as? String ?? "Unknown API error"
            print("❌ API Error: \(errorMessage)")
            throw AIServiceError.apiError(400)
        }
        
        guard let candidates = jsonResponse?["candidates"] as? [[String: Any]] else {
            print("❌ No candidates found in response")
            throw AIServiceError.invalidResponseFormat
        }
        
        guard let firstCandidate = candidates.first else {
            print("❌ Empty candidates array")
            throw AIServiceError.invalidResponseFormat
        }
        
        // Check if the candidate was blocked or filtered
        if let finishReason = firstCandidate["finishReason"] as? String {
            if finishReason != "STOP" {
                print("⚠️ Response blocked or filtered: \(finishReason)")
                throw AIServiceError.apiError(400)
            }
        }
        
        guard let content = firstCandidate["content"] as? [String: Any] else {
            print("❌ No content in candidate")
            throw AIServiceError.invalidResponseFormat
        }
        
        guard let parts = content["parts"] as? [[String: Any]] else {
            print("❌ No parts in content")
            throw AIServiceError.invalidResponseFormat
        }
        
        guard let firstPart = parts.first else {
            print("❌ Empty parts array")
            throw AIServiceError.invalidResponseFormat
        }
        
        guard let text = firstPart["text"] as? String else {
            print("❌ No text in first part")
            print("First part content: \(firstPart)")
            throw AIServiceError.invalidResponseFormat
        }
        
        print("✅ Successfully extracted text: \(text)")
        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    func analyzeCatMood(_ image: UIImage, language: String = "Turkish") async throws -> String {
        let prompt = """
        Analyze this cat's mood and body language. Look at:
        - Facial expression and eyes
        - Ear position
        - Tail position and movement
        - Body posture
        - Overall demeanor
        
        Provide a detailed analysis of what the cat's mood appears to be and what it might be feeling or wanting.
        """
        
        return try await analyzeCatImage(image, prompt: prompt, language: language)
    }
    
    func analyzeCatWants(_ image: UIImage, language: String = "Turkish") async throws -> String {
        let prompt = """
        Analyze this cat's body language and behavior to determine what it might want or need. Consider:
        - Eye contact and gaze direction
        - Body positioning and posture
        - Tail movement and position
        - Ear orientation
        - Overall behavior cues
        
        Provide suggestions for what the cat might be asking for or needing.
        """
        
        return try await analyzeCatImage(image, prompt: prompt, language: language)
    }
    
    func analyzeCatBreed(_ image: UIImage, language: String = "Turkish") async throws -> String {
        let prompt = """
        Analyze this cat's physical characteristics to identify its breed or breed mix. Look at:
        - Coat color, pattern, and texture
        - Body size and shape
        - Facial features and structure
        - Ear shape and size
        - Eye color and shape
        - Tail characteristics
        
        Provide information about the likely breed or breed mix, including distinctive features.
        """
        
        return try await analyzeCatImage(image, prompt: prompt, language: language)
    }
    
    func analyzeCatAudio(_ audioData: Data, language: String = "Turkish") async throws -> String {
        // Convert audio to base64 for API
        let base64Audio = audioData.base64EncodedString()
        
        guard let url = URL(string: "\(baseURL)?key=\(apiKey)") else {
            throw AIServiceError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let prompt = """
        Analyze this cat audio recording and translate what the cat might be saying. Consider:
        - The tone and pitch of the meow
        - The length and rhythm of the vocalization
        - Any patterns or repetitions
        - The emotional context that might be conveyed
        
        Provide a translation of what the cat is likely communicating, including:
        1. The main message/request
        2. The emotional state
        3. Possible behavioral context
        
        Be creative but realistic in your interpretation, keeping in mind common cat communication patterns.
        """
        
        let requestBody: [String: Any] = [
            "contents": [
                [
                    "parts": [
                        [
                            "text": "\(prompt) Please respond in \(language)."
                        ],
                        [
                            "inline_data": [
                                "mime_type": "audio/mp4",
                                "data": base64Audio
                            ]
                        ]
                    ]
                ]
            ]
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw AIServiceError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 else {
            print("❌ Audio Analysis API Error: Status code \(httpResponse.statusCode)")
            if let errorData = String(data: data, encoding: .utf8) {
                print("❌ Error response: \(errorData)")
            }
            throw AIServiceError.apiError(httpResponse.statusCode)
        }
        
        let jsonResponse = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        
        guard let candidates = jsonResponse?["candidates"] as? [[String: Any]],
              let firstCandidate = candidates.first,
              let content = firstCandidate["content"] as? [String: Any],
              let parts = content["parts"] as? [[String: Any]],
              let firstPart = parts.first,
              let text = firstPart["text"] as? String else {
            throw AIServiceError.invalidResponseFormat
        }
        
        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    // MARK: - Helper Methods
    
    private func resizeImageIfNeeded(_ image: UIImage, maxSize: CGFloat) -> UIImage {
        let size = image.size
        let maxDimension = max(size.width, size.height)
        
        if maxDimension <= maxSize {
            return image
        }
        
        let scale = maxSize / maxDimension
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        
        UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
        image.draw(in: CGRect(origin: .zero, size: newSize))
        let resizedImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return resizedImage ?? image
    }
}

enum AIServiceError: Error, LocalizedError {
    case imageProcessingFailed
    case invalidURL
    case invalidResponse
    case invalidResponseFormat
    case apiError(Int)
    
    var errorDescription: String? {
        switch self {
        case .imageProcessingFailed:
            return "Failed to process the image"
        case .invalidURL:
            return "Invalid API URL"
        case .invalidResponse:
            return "Invalid response from AI service"
        case .invalidResponseFormat:
            return "Unexpected response format from AI service"
        case .apiError(let code):
            return "API error with status code: \(code)"
        }
    }
}
