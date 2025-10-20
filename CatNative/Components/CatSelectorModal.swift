//
//  CatSelectorView.swift
//  CatNative
//
//  Created by Ege Erdil on 13.10.2025.
//

import SwiftUI

struct CatSelectorModal: View {
    @EnvironmentObject var languageService: LanguageService
    @ObservedObject var catService: CatService
    @Environment(\.dismiss) private var dismiss
    @State private var isLoading = false
    @State private var error: String?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                headerView
                
                if isLoading {
                    loadingView
                } else if let error = error {
                    errorView(error)
                } else if catService.cats.isEmpty {
                    emptyStateView
                } else {
                    catsListView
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
        .onAppear {
            loadCats()
        }
    }
    
    private var headerView: some View {
        VStack(spacing: 12) {
            Text("🐱")
                .font(.system(size: 60))
            
            Text(languageService.translate("select_cat"))
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
        }
        .padding()
        .background(Color(.systemGray6))
    }
    
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle())
                .scaleEffect(1.2)
            
            Text(languageService.translate("loading"))
                .font(.body)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }
    
    private func errorView(_ error: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 50))
                .foregroundColor(.red)
            
            Text(languageService.translate("error_loading_cats"))
                .font(.headline)
                .foregroundColor(.primary)
                .multilineTextAlignment(.center)
            
            Text(error)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button(languageService.translate("retry")) {
                loadCats()
            }
            .padding()
            .background(Color.orange)
            .foregroundColor(.white)
            .cornerRadius(12)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "cat")
                .font(.system(size: 80))
                .foregroundColor(.gray)
            
            Text(languageService.translate("no_cats"))
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
                .multilineTextAlignment(.center)
            
            Text(languageService.translate("add_cat_first"))
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button(languageService.translate("add_cat")) {
                // In a real app, this would navigate to add cat screen
                dismiss()
            }
            .padding()
            .background(Color.orange)
            .foregroundColor(.white)
            .cornerRadius(12)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }
    
    private var catsListView: some View {
        List(catService.cats) { cat in
            CatRowView(
                cat: cat,
                isSelected: catService.selectedCat?.id == cat.id,
                onSelect: {
                    selectCat(cat)
                }
            )
        }
        .listStyle(PlainListStyle())
    }
    
    private func selectCat(_ cat: Cat) {
        catService.selectCat(cat)
        dismiss()
    }
    
    private func loadCats() {
        isLoading = true
        error = nil
        
        // Simulate loading cats
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            // In a real app, you would fetch cats from a service
            // For now, we'll use the cats from catService
            isLoading = false
            
            if catService.cats.isEmpty {
                // Simulate no cats scenario
            }
        }
    }
}

struct CatRowView: View {
    @EnvironmentObject var languageService: LanguageService
    let cat: Cat
    let isSelected: Bool
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 16) {
                // Cat Avatar
                ZStack {
                    Circle()
                        .fill(Color.orange.opacity(0.2))
                        .frame(width: 50, height: 50)
                    
                    Text("🐱")
                        .font(.title2)
                }
                
                // Cat Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(cat.name)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text("\(languageService.translate("added_on")) \(cat.createdAt.formatted(date: .abbreviated, time: .omitted))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Selection Indicator
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.orange)
                        .font(.title2)
                }
            }
            .padding()
            .background(
                isSelected ? 
                Color.orange.opacity(0.1) : 
                Color(.systemBackground)
            )
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    CatSelectorModal(catService: CatService.shared)
        .environmentObject(LanguageService())
}
