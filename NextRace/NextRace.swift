//
//  NextRace.swift
//  NextRace
//
//  Created by David Cantú Cabello on 05/03/26.
//

import Foundation
import SwiftData

@Model
final class NextRace {
    var name: String
    var city: String
    var country: String
    var raceDate: Date
    var distanceKm: Double
    var completed: Bool
    var finishTime: String
    var notes: String

    init(
        name: String,
        city: String = "",
        country: String = "",
        raceDate: Date = .now,
        distanceKm: Double = 42.195,
        completed: Bool = false,
        finishTime: String = "",
        notes: String = ""
    ) {
        self.name = name
        self.city = city
        self.country = country
        self.raceDate = raceDate
        self.distanceKm = distanceKm
        self.completed = completed
        self.finishTime = finishTime
        self.notes = notes
    }
}

// Validation
extension NextRace {
    static func isValidName(_ name: String) -> Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var distanceLabel: String {
        distanceKm == 42.195 ? "Marathon (42K)" :
        distanceKm == 21.0975 ? "Half Marathon (21K)" :
        distanceKm == 10.0 ? "10K" :
        distanceKm == 5.0 ? "5K" :
        String(format: "%.1f km", distanceKm)
    }
}
