//
//  HealthData.swift
//  CatNative
//
//  Created by Ege Erdil on 13.10.2025.
//

import Foundation

struct HealthData: Identifiable, Codable {
    let id: UUID
    let catId: UUID
    let userId: UUID
    let catDatabaseId: Int? // Store the cat's database ID for inserts
    let food: Double
    let toilet: Int
    let weight: Double
    let mood: String
    // New health tracking fields
    let urinationFrequency: Int?
    let urineVolumeColor: String?
    let defecationFrequency: Int?
    let stoolConsistency: String?
    let waterConsumption: Double?
    let appetiteChanges: String?
    let mobilityJumping: String?
    let coatQuality: String?
    let moodChanges: String?
    let createdAt: Date
    let databaseId: Int? // Store the actual database ID for updates/deletes
    
    init(
        id: UUID = UUID(),
        catId: UUID,
        userId: UUID,
        catDatabaseId: Int? = nil,
        food: Double,
        toilet: Int,
        weight: Double,
        mood: String,
        urinationFrequency: Int? = nil,
        urineVolumeColor: String? = nil,
        defecationFrequency: Int? = nil,
        stoolConsistency: String? = nil,
        waterConsumption: Double? = nil,
        appetiteChanges: String? = nil,
        mobilityJumping: String? = nil,
        coatQuality: String? = nil,
        moodChanges: String? = nil,
        createdAt: Date = Date(),
        databaseId: Int? = nil
    ) {
        self.id = id
        self.catId = catId
        self.userId = userId
        self.catDatabaseId = catDatabaseId
        self.food = food
        self.toilet = toilet
        self.weight = weight
        self.mood = mood
        self.urinationFrequency = urinationFrequency
        self.urineVolumeColor = urineVolumeColor
        self.defecationFrequency = defecationFrequency
        self.stoolConsistency = stoolConsistency
        self.waterConsumption = waterConsumption
        self.appetiteChanges = appetiteChanges
        self.mobilityJumping = mobilityJumping
        self.coatQuality = coatQuality
        self.moodChanges = moodChanges
        self.createdAt = createdAt
        self.databaseId = databaseId
    }
}

struct CatReminder: Identifiable, Codable {
    let id: UUID
    let catId: UUID
    let userId: UUID
    let lastVaccine: Date?
    let nextVaccine: Date?
    let lastParasite: Date?
    let nextParasite: Date?
    let databaseId: Int? // Store the actual database ID for updates/deletes
    let catDatabaseId: Int // Store the cat's database ID
    
    init(
        id: UUID = UUID(),
        catId: UUID,
        userId: UUID,
        lastVaccine: Date? = nil,
        nextVaccine: Date? = nil,
        lastParasite: Date? = nil,
        nextParasite: Date? = nil,
        databaseId: Int? = nil,
        catDatabaseId: Int
    ) {
        self.id = id
        self.catId = catId
        self.userId = userId
        self.lastVaccine = lastVaccine
        self.nextVaccine = nextVaccine
        self.lastParasite = lastParasite
        self.nextParasite = nextParasite
        self.databaseId = databaseId
               self.catDatabaseId = catDatabaseId
           }
       }
