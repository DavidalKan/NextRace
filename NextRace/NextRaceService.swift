//
//  NextRaceService.swift
//  NextRace
//
//  Created by David Cantú Cabello on 05/03/26.
//

import Foundation
import SwiftData

// Error Types
enum NextRaceError: LocalizedError {
    case invalidName
    case saveFailed(Error)
    case deleteFailed(Error)

    var errorDescription: String? {
        switch self {
        case .invalidName:
            return "The marathon name cannot be empty."
        case .saveFailed(let error):
            return "Failed to save: \(error.localizedDescription)"
        case .deleteFailed(let error):
            return "Failed to delete: \(error.localizedDescription)"
        }
    }
}

// Service
struct NextRaceService {

    // Create
    static func add(
        name: String,
        city: String,
        country: String,
        raceDate: Date,
        distanceKm: Double,
        completed: Bool,
        finishTime: String,
        notes: String,
        context: ModelContext
    ) throws {
        guard NextRace.isValidName(name) else {
            throw NextRaceError.invalidName
        }
        let race = NextRace(
            name: name,
            city: city,
            country: country,
            raceDate: raceDate,
            distanceKm: distanceKm,
            completed: completed,
            finishTime: finishTime,
            notes: notes
        )
        context.insert(race)
        do {
            try context.save()
        } catch {
            throw NextRaceError.saveFailed(error)
        }
    }

    // Update
    static func update(_ race: NextRace, context: ModelContext) throws {
        guard NextRace.isValidName(race.name) else {
            throw NextRaceError.invalidName
        }
        do {
            try context.save()
        } catch {
            throw NextRaceError.saveFailed(error)
        }
    }

    // Delete
    static func delete(_ race: NextRace, context: ModelContext) throws {
        context.delete(race)
        do {
            try context.save()
        } catch {
            throw NextRaceError.deleteFailed(error)
        }
    }
}
