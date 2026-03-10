//
//  EditNextRaceView.swift
//  NextRace
//
//  Created by David Cantú Cabello on 09/03/26.
//

import SwiftUI
import SwiftData
import FoundationModels

struct EditNextRaceView: View {

    @Environment(\.modelContext) private var context
    @Bindable var race: NextRace

    @State private var errorMessage: String?
    @State private var isShowingError = false
    @State private var aiSuggestion: String = ""
    @State private var suggestionError: String?
    @State private var isLoadingWeather = false
    @State private var isShowingDeleteConfirmation = false

    private let distances: [Double] = [5.0, 10.0, 21.0975, 42.195]
    private let model = SystemLanguageModel.default

    var body: some View {
        Form {
            Section("Marathon Info") {
                TextField("Name", text: $race.name)
                TextField("City", text: $race.city)
                TextField("Country", text: $race.country)
                DatePicker("Race Date", selection: $race.raceDate, displayedComponents: .date)
            }

            Section("Distance") {
                Picker("Distance", selection: $race.distanceKm) {
                    ForEach(distances, id: \.self) { d in
                        Text(labelFor(d)).tag(d)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section("Result") {
                Toggle("Completed", isOn: $race.completed)
                if race.completed {
                    TextField("Finish time (e.g. 3:45:00)", text: $race.finishTime)
                }
            }

            Section("Notes") {
                TextField("Notes...", text: $race.notes, axis: .vertical)
                    .lineLimit(3...6)
            }

            // AI Section
            Section {
                switch model.availability {
                case .available:
                    // Weather advice
                    Button {
                        Task { await suggestWeatherAdvice() }
                    } label: {
                        if isLoadingWeather {
                            HStack(spacing: 10) {
                                ProgressView()
                                Text("Getting weather advice...")
                            }
                        } else {
                            Label("Weather advice", systemImage: "cloud.sun")
                        }
                    }
                    .disabled(isLoadingWeather)

                case .unavailable(.deviceNotEligible):
                    Label("Apple Intelligence not supported on this device.", systemImage: "xmark.circle")
                        .foregroundStyle(.secondary)
                        .font(.callout)

                case .unavailable(.appleIntelligenceNotEnabled):
                    Label("Enable Apple Intelligence in Settings to use AI features.", systemImage: "exclamationmark.circle")
                        .foregroundStyle(.orange)
                        .font(.callout)

                case .unavailable(.modelNotReady):
                    Label("AI model is downloading, please wait...", systemImage: "arrow.down.circle")
                        .foregroundStyle(.secondary)
                        .font(.callout)

                case .unavailable(_):
                    Label("AI features are not available right now.", systemImage: "xmark.circle")
                        .foregroundStyle(.secondary)
                        .font(.callout)
                }

                if let suggestionError {
                    Text(suggestionError)
                        .font(.caption)
                        .foregroundStyle(.red)
                }

                if !aiSuggestion.isEmpty {
                    Text(aiSuggestion)
                        .font(.callout)
                        .foregroundStyle(.primary)
                        .padding(.vertical, 4)

                    Button("Use as notes") {
                        race.notes = aiSuggestion
                        aiSuggestion = ""
                    }
                    .font(.caption)
                }
            } header: {
                Label("AI Suggestions", systemImage: "sparkles")
            } footer: {
                Text("Suggestions are approximate. Verify official sources.")
                    .font(.caption2)
            }
        }
        .navigationTitle("Edit Marathon")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Save") { save() }
                    .disabled(!NextRace.isValidName(race.name))
            }
        }
        .safeAreaInset(edge: .bottom) {
            Button(role: .destructive) {
                isShowingDeleteConfirmation = true
            } label: {
                Label("Delete Marathon", systemImage: "trash")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.red.opacity(0.1))
                    .foregroundStyle(.red)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding(.horizontal)
            .padding(.bottom, 8)
        }
        .confirmationDialog("Delete this marathon?", isPresented: $isShowingDeleteConfirmation, titleVisibility: .visible) {
            Button("Delete", role: .destructive) { delete() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This action cannot be undone.")
        }
        .alert("Error", isPresented: $isShowingError, presenting: errorMessage) { _ in
            Button("OK", role: .cancel) {}
        } message: { message in
            Text(message)
        }
    }

    // Helpers

    private func labelFor(_ km: Double) -> String {
        switch km {
        case 5.0:     return "5K"
        case 10.0:    return "10K"
        case 21.0975: return "21K"
        case 42.195:  return "42K"
        default:      return "\(km)K"
        }
    }

    // Actions

    private func save() {
        do {
            try NextRaceService.update(race, context: context)
        } catch {
            errorMessage = error.localizedDescription
            isShowingError = true
        }
    }

    private func delete() {
        do {
            try NextRaceService.delete(race, context: context)
        } catch {
            errorMessage = error.localizedDescription
            isShowingError = true
        }
    }

    private func suggestWeatherAdvice() async {
        isLoadingWeather = true
        aiSuggestion = ""
        suggestionError = nil
        defer { isLoadingWeather = false }

        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM"
        let month = formatter.string(from: race.raceDate)
        let distance = labelFor(race.distanceKm)

        let prompt = """
        Give me weather advice for a runner doing a \(distance) race in \
        \(race.city.isEmpty ? "an unknown city" : race.city), \(race.country.isEmpty ? "unknown country" : race.country) \
        during \(month). Include typical temperature range, what clothing to wear, \
        and any weather-related tips for race day. Be concise and practical.
        """

        do {
            let session = LanguageModelSession()
            let response = try await session.respond(to: prompt)
            aiSuggestion = response.content
        } catch {
            suggestionError = "AI error: \(error.localizedDescription)"
        }
    }
}

#Preview {
    let race = NextRace(name: "Boston Marathon", city: "Boston", country: "USA")
    return NavigationStack {
        EditNextRaceView(race: race)
    }
    .modelContainer(for: NextRace.self, inMemory: true)
}
