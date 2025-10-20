//
//  MainTabView.swift
//  CatNative
//
//  Created by Ege Erdil on 13.10.2025.
//

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var languageService: LanguageService
    @StateObject private var catService = CatService.shared
    
    var body: some View {
        TabView {
            CatHealthTrackerScreen()
                .tabItem {
                    Image(systemName: "heart.fill")
                    Text(languageService.translate("health_tracker"))
                }
            
            CatMoodCameraScreen()
                .tabItem {
                    Image(systemName: "camera.fill")
                    Text(languageService.translate("pose_mood"))
                }
            
            CatTranslatorScreen()
                .tabItem {
                    Image(systemName: "mic.fill")
                    Text(languageService.translate("cat_translator"))
                }
            
            ProfileScreen()
                .tabItem {
                    Image(systemName: "person.fill")
                    Text(languageService.translate("profile"))
                }
        }
        .accentColor(.orange)
    }
}

#Preview {
    MainTabView()
        .environmentObject(LanguageService())
}
