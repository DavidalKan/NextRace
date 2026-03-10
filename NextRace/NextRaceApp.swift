//
//  NextRaceApp.swift
//  NextRace
//
//  Created by David Cantú Cabello on 05/03/26.
//

import SwiftUI
import SwiftData

@main
struct NextRaceApp: App {
    var body: some Scene {
        WindowGroup {
            NextRaceListView()
        }
        .modelContainer(for: [NextRace.self])
    }
}
