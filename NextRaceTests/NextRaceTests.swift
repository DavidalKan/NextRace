//
//  NextRaceTests.swift
//  NextRaceTests
//
//  Created by David Cantú Cabello on 09/03/26.
//

import Testing
import Foundation
import SwiftData
@testable import NextRace

struct NextRaceTests {

    // Test 1: Validación de nombre
    @Test("isValidName returns false for empty or whitespace names")
    func testNameValidation() {
        #expect(NextRace.isValidName("Boston Marathon") == true)
        #expect(NextRace.isValidName("   ") == false)
        #expect(NextRace.isValidName("") == false)
    }

    // Test 2: CRUD con SwiftData en memoria
    @Test("CRUD operations work correctly with in-memory SwiftData container")
    func testCRUDOperations() throws {
        // Arrange — contenedor en memoria
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: NextRace.self, configurations: config)
        let context = ModelContext(container)

        // CREATE
        let race = NextRace(
            name: "Boston Marathon",
            city: "Boston",
            country: "USA",
            distanceKm: 42.195,
            completed: false
        )
        context.insert(race)
        try context.save()

        // READ
        let descriptor = FetchDescriptor<NextRace>()
        let results = try context.fetch(descriptor)
        #expect(results.count == 1)
        #expect(results.first?.name == "Boston Marathon")
        #expect(results.first?.city == "Boston")
        #expect(results.first?.distanceKm == 42.195)

        // UPDATE
        results.first?.completed = true
        results.first?.finishTime = "3:45:00"
        try context.save()
        let updated = try context.fetch(descriptor)
        #expect(updated.first?.completed == true)
        #expect(updated.first?.finishTime == "3:45:00")

        // DELETE
        if let toDelete = updated.first {
            context.delete(toDelete)
            try context.save()
        }
        let afterDelete = try context.fetch(descriptor)
        #expect(afterDelete.isEmpty)
    }
}
