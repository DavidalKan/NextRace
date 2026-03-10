//
//  NextRaceListView.swift
//  NextRace
//
//  Created by David Cantú Cabello on 05/03/26.
//

import SwiftUI
import SwiftData

struct NextRaceListView: View {

    @Environment(\.modelContext) private var context
    @Query(sort: \NextRace.raceDate, order: .forward) private var races: [NextRace]

    @State private var isShowingAddSheet = false
    @State private var errorMessage: String?
    @State private var isShowingError = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    headerView
                    content
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $isShowingAddSheet) {
                AddNextRaceView()
            }
            .alert("Error", isPresented: $isShowingError, presenting: errorMessage) { _ in
                Button("OK", role: .cancel) {}
            } message: { message in
                Text(message)
            }
        }
    }

    // Header
    private var headerView: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.13, green: 0.35, blue: 0.91), Color(red: 0.45, green: 0.20, blue: 0.85)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea(edges: .top)

            VStack(spacing: 8) {
                HStack {
                    Spacer()
                    Button {
                        isShowingAddSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.white)
                    }
                }
                .padding(.horizontal)

                Image(systemName: "figure.run.circle.fill")
                    .font(.system(size: 52))
                    .foregroundStyle(.white.opacity(0.9))

                Text("My Marathons")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)

                Text("\(races.count) race\(races.count == 1 ? "" : "s") tracked")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.75))
            }
            .padding(.vertical, 20)
        }
        .frame(maxWidth: .infinity)
    }

    // Content
    @ViewBuilder
    private var content: some View {
        if races.isEmpty {
            VStack(spacing: 16) {
                Spacer()
                Image(systemName: "figure.run")
                    .font(.system(size: 60))
                    .foregroundStyle(.blue.opacity(0.4))
                Text("No marathons yet")
                    .font(.title2.bold())
                    .foregroundStyle(.primary)
                Text("Tap + to add your first marathon.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
            }
        } else {
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(races) { race in
                        NavigationLink(destination: EditNextRaceView(race: race)) {
                            MarathonCardView(race: race)
                        }
                        .buttonStyle(.plain)
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                deleteRace(race)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.top, 16)
                .padding(.bottom, 32)
            }
        }
    }

    // Actions
    private func deleteRace(_ race: NextRace) {
        do {
            try NextRaceService.delete(race, context: context)
        } catch {
            errorMessage = error.localizedDescription
            isShowingError = true
        }
    }
}

// Card View
private struct MarathonCardView: View {
    let race: NextRace

    private var cardAccent: Color {
        race.completed ? .green : .blue
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {

            // Top row: name + distance badge
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(race.name)
                        .font(.headline)
                        .foregroundStyle(.primary)
                    HStack(spacing: 4) {
                        Image(systemName: "mappin.and.ellipse")
                            .font(.caption)
                            .foregroundStyle(cardAccent)
                        Text("\(race.city), \(race.country)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
                Text(race.distanceLabel)
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(cardAccent.opacity(0.15))
                    .foregroundStyle(cardAccent)
                    .clipShape(Capsule())
            }

            Divider()

            // Bottom row: date + status
            HStack {
                Label(race.raceDate.formatted(date: .abbreviated, time: .omitted), systemImage: "calendar")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                if race.completed {
                    Label(race.finishTime.isEmpty ? "Completed" : race.finishTime, systemImage: "checkmark.seal.fill")
                        .font(.caption.bold())
                        .foregroundStyle(.green)
                } else {
                    Label("Upcoming", systemImage: "clock.fill")
                        .font(.caption.bold())
                        .foregroundStyle(.orange)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.06), radius: 6, x: 0, y: 3)
    }
}

#Preview {
    NextRaceListView()
        .modelContainer(for: NextRace.self, inMemory: true)
}
