//
//  CatService.swift
//  CatNative
//
//  Created by Ege Erdil on 13.10.2025.
//

import Foundation

class CatService: ObservableObject {
    static let shared = CatService()
    
    @Published var cats: [Cat] = []
    @Published var selectedCat: Cat?
    @Published var isLoading = false
    @Published var error: String?
    
    private let supabaseService = SupabaseService.shared
    
    private init() {}
    
    func fetchCats() async {
        await MainActor.run {
            isLoading = true
            error = nil
        }
        
        do {
            let fetchedCats = try await supabaseService.fetchCats()
            
            await MainActor.run {
                cats = fetchedCats
                
                // Auto-select the first cat if no cat is selected
                if !cats.isEmpty && selectedCat == nil {
                    selectedCat = cats.first
                } else if cats.isEmpty {
                    selectedCat = nil
                }
                
                isLoading = false
            }
            
            print("✅ Cats fetched successfully: \(fetchedCats.count) cats")
            for cat in fetchedCats {
                print("  - Cat: \(cat.name) (ID: \(cat.id))")
            }
        } catch let fetchError {
            await MainActor.run {
                error = "Failed to fetch cats: \(fetchError.localizedDescription)"
                cats = []
                selectedCat = nil
                isLoading = false
            }
            
            print("❌ Error fetching cats: \(fetchError)")
        }
    }
    
    func addCat(name: String) async {
        await MainActor.run {
            isLoading = true
            error = nil
        }
        
        do {
            let newCat = try await supabaseService.addCat(name: name)
            
            await MainActor.run {
                cats.append(newCat)
                isLoading = false
            }
            
            print("✅ Cat added successfully: \(newCat.name)")
        } catch let addError {
            await MainActor.run {
                error = "Failed to add cat: \(addError.localizedDescription)"
                isLoading = false
            }
            
            print("❌ Error adding cat: \(addError)")
        }
    }
    
    func updateCat(_ cat: Cat, newName: String) async {
        await MainActor.run {
            isLoading = true
            error = nil
        }
        
        do {
            let updatedCat = Cat(id: cat.id, name: newName, userId: cat.userId, createdAt: cat.createdAt)
            try await supabaseService.updateCat(updatedCat)
            
            await MainActor.run {
                if let index = cats.firstIndex(where: { $0.id == cat.id }) {
                    cats[index] = updatedCat
                }
                
                if selectedCat?.id == cat.id {
                    selectedCat = updatedCat
                }
                
                isLoading = false
            }
            
            print("✅ Cat updated successfully: \(updatedCat.name)")
        } catch let updateError {
            await MainActor.run {
                error = "Failed to update cat: \(updateError.localizedDescription)"
                isLoading = false
            }
            
            print("❌ Error updating cat: \(updateError)")
        }
    }
    
    func deleteCat(_ cat: Cat) async {
        await MainActor.run {
            isLoading = true
            error = nil
        }
        
        do {
            try await supabaseService.deleteCat(cat)
            
            await MainActor.run {
                cats.removeAll { $0.id == cat.id }
                if selectedCat?.id == cat.id {
                    selectedCat = cats.first
                }
                isLoading = false
            }
            
            print("✅ Cat deleted successfully: \(cat.name)")
        } catch let deleteError {
            await MainActor.run {
                error = "Failed to delete cat: \(deleteError.localizedDescription)"
                isLoading = false
            }
            
            print("❌ Error deleting cat: \(deleteError)")
        }
    }
    
    func selectCat(_ cat: Cat) {
        selectedCat = cat
    }
}
