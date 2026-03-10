//
//  AddNextRace.swift
//  NextRace
//
//  Created by David Cantú Cabello on 05/03/26.
//

import SwiftUI
import SwiftData

struct AddNextRaceView: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @State private var name = ""
    @State private var city = ""
    @State private var country = ""
    @State private var raceDate: Date = .now
    @State private var distanceKm: Double = 42.195
    @State private var completed = false
    @State private var finishTime = ""
    @State private var notes = ""
    @State private var errorMessage: String?
    @State private var isShowingError = false

    private let distances: [Double] = [5.0, 10.0, 21.0975, 42.195]

    var body: some View {
        NavigationStack {
            Form {
                Section("Marathon Info") {
                    TextField("Name (e.g. Boston Marathon)", text: $name)
                    TextField("City", text: $city)
                    TextField("Country", text: $country)
                    DatePicker("Race Date", selection: $raceDate, displayedComponents: .date)
                }
                Section("Distance") {
                    Picker("Distance", selection: $distanceKm) {
                        ForEach(distances, id: \.self) { d in
                            Text(labelFor(d)).tag(d)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                Section("Result") {
                    Toggle("Completed", isOn: $completed)
                    if completed {
                        TextField("Finish time (e.g. 3:45:00)", text: $finishTime)
                    }
                }
                Section("Notes") {
                    TextField("Optional notes...", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Add Marathon")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") { save() }
                        .disabled(!NextRace.isValidName(name))
                }
            }
            .alert("Error", isPresented: $isShowingError, presenting: errorMessage) { _ in
                Button("OK", role: .cancel) {}
            } message: { message in
                Text(message)
            }
        }
    }

    // Helpers

    private func labelFor(_ km: Double) -> String {
        switch km {
        case 5.0:    return "5K"
        case 10.0:   return "10K"
        case 21.0975: return "21K"
        case 42.195:  return "42K"
        default:      return "\(km)K"
        }
    }

    // Actions

    private func save() {
        do {
            try NextRaceService.add(
                name: name,
                city: city,
                country: country,
                raceDate: raceDate,
                distanceKm: distanceKm,
                completed: completed,
                finishTime: finishTime,
                notes: notes,
                context: context
            )
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
            isShowingError = true
        }
    }
}

#Preview {
    AddNextRaceView()
        .modelContainer(for: NextRace.self, inMemory: true)
}
