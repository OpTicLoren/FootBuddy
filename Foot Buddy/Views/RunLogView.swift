//
//  RunLogView.swift
//  Foot Buddy
//
//  List of all runs with pace indicators
//

import SwiftUI

struct RunLogView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var showingAddRun = false
    @State private var showingHealthKitImport = false
    @State private var selectedRun: Run?
    @State private var filterType: RunType?
    
    var filteredRuns: [Run] {
        if let type = filterType {
            return dataManager.runs.filter { $0.runType == type }
        }
        return dataManager.runs
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                ThemeColors.backgroundGradient
                    .ignoresSafeArea()
                
                if dataManager.runs.isEmpty {
                    emptyState
                } else {
                    runsList
                }
            }
            .navigationTitle("Runs")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: 16) {
                        Button {
                            showingHealthKitImport = true
                        } label: {
                            Image(systemName: "heart.text.square")
                                .font(.title3)
                                .foregroundColor(ThemeColors.twilight)
                        }
                        
                        Button {
                            showingAddRun = true
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                                .foregroundColor(ThemeColors.accent)
                        }
                    }
                }
                
                ToolbarItem(placement: .topBarLeading) {
                    filterMenu
                }
            }
            .sheet(isPresented: $showingAddRun) {
                AddEditRunView(run: nil)
            }
            .sheet(isPresented: $showingHealthKitImport) {
                HealthKitImportView()
            }
            .sheet(item: $selectedRun) { run in
                AddEditRunView(run: run)
            }
        }
    }
    
    // MARK: - Filter Menu
    private var filterMenu: some View {
        Menu {
            Button {
                filterType = nil
            } label: {
                HStack {
                    Text("All Runs")
                    if filterType == nil {
                        Image(systemName: "checkmark")
                    }
                }
            }
            
            Divider()
            
            ForEach(RunType.allCases) { type in
                Button {
                    filterType = type
                } label: {
                    HStack {
                        Image(systemName: type.icon)
                        Text(type.rawValue)
                        if filterType == type {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "line.3.horizontal.decrease.circle")
                if let type = filterType {
                    Text(type.rawValue)
                        .font(.caption)
                }
            }
            .foregroundColor(ThemeColors.textSecondary)
        }
    }
    
    // MARK: - Empty State
    private var emptyState: some View {
        VStack(spacing: 24) {
            Image(systemName: "figure.run")
                .font(.system(size: 60))
                .foregroundColor(ThemeColors.textTertiary)
            
            VStack(spacing: 8) {
                Text("No runs yet")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(ThemeColors.textPrimary)
                
                Text("Start tracking your runs to see them here")
                    .font(.subheadline)
                    .foregroundColor(ThemeColors.textSecondary)
                    .multilineTextAlignment(.center)
            }
            
            Button {
                showingAddRun = true
            } label: {
                HStack {
                    Image(systemName: "plus")
                    Text("Add Your First Run")
                }
                .font(.headline)
                .foregroundColor(ThemeColors.background)
                .padding(.horizontal, 24)
                .padding(.vertical, 14)
                .background(ThemeColors.accentGradient)
                .cornerRadius(12)
            }
        }
        .padding()
    }
    
    // MARK: - Runs List
    private var runsList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                // Summary card at top
                if let race = dataManager.activeRace {
                    goalPaceCard(race: race)
                }
                
                ForEach(filteredRuns) { run in
                    RunRowView(run: run)
                        .onTapGesture {
                            selectedRun = run
                        }
                }
            }
            .padding()
        }
    }
    
    // MARK: - Goal Pace Card
    private func goalPaceCard(race: Race) -> some View {
        VStack(spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Goal Pace")
                        .font(.caption)
                        .foregroundColor(ThemeColors.textSecondary)
                    
                    Text("\(race.goalPaceFormatted)/mi")
                        .font(.system(size: 28, weight: .bold, design: .monospaced))
                        .foregroundColor(ThemeColors.accent)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(race.raceType.rawValue)
                        .font(.caption)
                        .foregroundColor(ThemeColors.textSecondary)
                    
                    Text(race.goalTimeFormatted)
                        .font(.headline)
                        .foregroundColor(ThemeColors.textPrimary)
                }
            }
        }
        .padding()
        .cardStyle()
    }
}

// MARK: - Run Row View
struct RunRowView: View {
    @EnvironmentObject var dataManager: DataManager
    let run: Run
    
    var paceComparison: PaceComparison? {
        dataManager.paceComparison(for: run)
    }
    
    var isPR: Bool {
        dataManager.isPersonalRecord(run) && dataManager.runs(ofType: run.runType).count > 1
    }
    
    var body: some View {
        HStack(spacing: 16) {
            // Left side - Date and type
            VStack(alignment: .leading, spacing: 4) {
                Text(run.shortDateFormatted)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(ThemeColors.textPrimary)
                
                HStack(spacing: 6) {
                    Image(systemName: run.runType.icon)
                        .font(.caption2)
                    Text(run.runType.rawValue)
                        .font(.caption)
                }
                .foregroundColor(ThemeColors.textSecondary)
                
                if run.walkData.didWalk {
                    HStack(spacing: 4) {
                        Image(systemName: "figure.walk")
                            .font(.caption2)
                        Text("walked")
                            .font(.caption2)
                    }
                    .foregroundColor(ThemeColors.textTertiary)
                }
            }
            
            Spacer()
            
            // Middle - Distance and time
            VStack(alignment: .trailing, spacing: 4) {
                Text(run.distanceFormatted)
                    .font(.headline)
                    .foregroundColor(ThemeColors.textPrimary)
                
                Text(run.totalTimeFormatted)
                    .font(.caption)
                    .foregroundColor(ThemeColors.textSecondary)
            }
            
            // Right side - Pace with indicator
            VStack(alignment: .trailing, spacing: 4) {
                HStack(spacing: 4) {
                    if isPR {
                        Image(systemName: "star.fill")
                            .font(.caption)
                            .foregroundColor(ThemeColors.personalRecord)
                    }
                    
                    Text(run.paceFormatted)
                        .font(.system(.title3, design: .monospaced))
                        .fontWeight(.bold)
                        .foregroundColor(isPR ? ThemeColors.personalRecord : ThemeColors.textPrimary)
                }
                
                Text("/mi")
                    .font(.caption2)
                    .foregroundColor(ThemeColors.textTertiary)
                
                // Pace comparison indicator
                if let comparison = paceComparison, !isPR {
                    Text(comparison.label)
                        .font(.caption2)
                        .fontWeight(.medium)
                        .foregroundColor(comparison.color)
                } else if isPR {
                    Text("★ PR")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(ThemeColors.personalRecord)
                }
            }
        }
        .padding()
        .background(isPR ? ThemeColors.personalRecord.opacity(0.1) : ThemeColors.cardBackground)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(isPR ? ThemeColors.personalRecord.opacity(0.3) : ThemeColors.border, lineWidth: isPR ? 1 : 0.5)
        )
    }
}

#Preview {
    RunLogView()
        .environmentObject(DataManager.shared)
}

