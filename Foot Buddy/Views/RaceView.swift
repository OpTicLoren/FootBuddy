//
//  RaceView.swift
//  Foot Buddy
//
//  Race management and countdown
//

import SwiftUI

struct RaceView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var showingAddRace = false
    @State private var selectedRace: Race?
    
    var body: some View {
        NavigationStack {
            ZStack {
                ThemeColors.backgroundGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Active race countdown card
                        if let race = dataManager.activeRace {
                            activeRaceCard(race: race)
                        } else {
                            noActiveRaceCard
                        }
                        
                        // All races list
                        if !dataManager.races.isEmpty {
                            racesListSection
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Race")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddRace = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(ThemeColors.accent)
                    }
                }
            }
            .sheet(isPresented: $showingAddRace) {
                AddEditRaceView(race: nil)
            }
            .sheet(item: $selectedRace) { race in
                AddEditRaceView(race: race)
            }
        }
    }
    
    // MARK: - Active Race Card
    private func activeRaceCard(race: Race) -> some View {
        VStack(spacing: 20) {
            // Countdown
            VStack(spacing: 8) {
                Text(race.countdownDisplay)
                    .font(.system(size: 56, weight: .bold, design: .rounded))
                    .foregroundColor(ThemeColors.accent)
                
                Text("until race day")
                    .font(.subheadline)
                    .foregroundColor(ThemeColors.textSecondary)
            }
            
            Divider()
                .background(ThemeColors.border)
            
            // Race details
            VStack(spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(race.name)
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(ThemeColors.textPrimary)
                        
                        Text(race.location)
                            .font(.subheadline)
                            .foregroundColor(ThemeColors.textSecondary)
                    }
                    
                    Spacer()
                    
                    Text(race.raceType.shortName)
                        .font(.caption)
                        .fontWeight(.bold)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(ThemeColors.twilight)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }
                
                // Date
                HStack {
                    Image(systemName: "calendar")
                        .foregroundColor(ThemeColors.textTertiary)
                    Text(race.dateFormatted)
                        .foregroundColor(ThemeColors.textSecondary)
                    Spacer()
                }
                .font(.subheadline)
                
                // Goal pace card
                HStack(spacing: 20) {
                    VStack(spacing: 4) {
                        Text("Goal Time")
                            .font(.caption)
                            .foregroundColor(ThemeColors.textTertiary)
                        Text(race.goalTimeFormatted)
                            .font(.headline)
                            .foregroundColor(ThemeColors.textPrimary)
                    }
                    
                    Rectangle()
                        .fill(ThemeColors.border)
                        .frame(width: 1, height: 40)
                    
                    VStack(spacing: 4) {
                        Text("Required Pace")
                            .font(.caption)
                            .foregroundColor(ThemeColors.textTertiary)
                        Text("\(race.goalPaceFormatted)/mi")
                            .font(.system(.headline, design: .monospaced))
                            .fontWeight(.bold)
                            .foregroundColor(ThemeColors.accent)
                    }
                    
                    if let prTime = race.prTimeFormatted {
                        Rectangle()
                            .fill(ThemeColors.border)
                            .frame(width: 1, height: 40)
                        
                        VStack(spacing: 4) {
                            Text("All-Time PR")
                                .font(.caption)
                                .foregroundColor(ThemeColors.textTertiary)
                            Text(prTime)
                                .font(.headline)
                                .foregroundColor(ThemeColors.personalRecord)
                        }
                    }
                }
                .padding()
                .background(ThemeColors.elevatedBackground)
                .cornerRadius(12)
                
                // Shoes
                if !race.shoes.isEmpty {
                    HStack {
                        Image(systemName: "shoe.fill")
                            .foregroundColor(ThemeColors.textTertiary)
                        Text(race.shoes)
                            .foregroundColor(ThemeColors.textSecondary)
                        Spacer()
                    }
                    .font(.subheadline)
                }
            }
            
            // Edit button
            Button {
                selectedRace = race
            } label: {
                Text("Edit Race")
                    .font(.subheadline)
                    .foregroundColor(ThemeColors.accent)
            }
        }
        .padding(24)
        .background(ThemeColors.cardBackground)
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(ThemeColors.accent.opacity(0.3), lineWidth: 1)
        )
    }
    
    // MARK: - No Active Race Card
    private var noActiveRaceCard: some View {
        VStack(spacing: 20) {
            Image(systemName: "flag.checkered")
                .font(.system(size: 50))
                .foregroundColor(ThemeColors.textTertiary)
            
            VStack(spacing: 8) {
                Text("No Active Race")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(ThemeColors.textPrimary)
                
                Text("Set up your next race to start tracking your goal")
                    .font(.subheadline)
                    .foregroundColor(ThemeColors.textSecondary)
                    .multilineTextAlignment(.center)
            }
            
            Button {
                showingAddRace = true
            } label: {
                HStack {
                    Image(systemName: "plus")
                    Text("Add Race")
                }
                .font(.headline)
                .foregroundColor(ThemeColors.background)
                .padding(.horizontal, 24)
                .padding(.vertical, 14)
                .background(ThemeColors.accentGradient)
                .cornerRadius(12)
            }
        }
        .padding(32)
        .frame(maxWidth: .infinity)
        .cardStyle()
    }
    
    // MARK: - Races List Section
    private var racesListSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("All Races")
                .font(.headline)
                .foregroundColor(ThemeColors.textSecondary)
            
            ForEach(dataManager.races) { race in
                RaceRowView(race: race)
                    .onTapGesture {
                        selectedRace = race
                    }
            }
        }
    }
}

// MARK: - Race Row View
struct RaceRowView: View {
    @EnvironmentObject var dataManager: DataManager
    let race: Race
    
    var body: some View {
        HStack(spacing: 16) {
            // Race type badge
            VStack {
                Text(race.raceType.shortName)
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            .frame(width: 50, height: 50)
            .background(race.isActive ? ThemeColors.accent : ThemeColors.twilight.opacity(0.6))
            .cornerRadius(12)
            
            // Race info
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(race.name)
                        .font(.headline)
                        .foregroundColor(ThemeColors.textPrimary)
                    
                    if race.isActive {
                        Text("ACTIVE")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(ThemeColors.paceAhead)
                            .foregroundColor(.white)
                            .cornerRadius(4)
                    }
                }
                
                Text(race.location)
                    .font(.subheadline)
                    .foregroundColor(ThemeColors.textSecondary)
                
                Text(race.dateFormatted)
                    .font(.caption)
                    .foregroundColor(ThemeColors.textTertiary)
            }
            
            Spacer()
            
            // Countdown or status
            VStack(alignment: .trailing, spacing: 4) {
                if race.isPast {
                    Text("Completed")
                        .font(.caption)
                        .foregroundColor(ThemeColors.textTertiary)
                } else {
                    Text(race.countdownDisplay)
                        .font(.headline)
                        .foregroundColor(race.isActive ? ThemeColors.accent : ThemeColors.textSecondary)
                }
                
                Text("Goal: \(race.goalTimeFormatted)")
                    .font(.caption)
                    .foregroundColor(ThemeColors.textTertiary)
            }
        }
        .padding()
        .background(race.isActive ? ThemeColors.accent.opacity(0.1) : ThemeColors.cardBackground)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(race.isActive ? ThemeColors.accent.opacity(0.3) : ThemeColors.border, lineWidth: race.isActive ? 1 : 0.5)
        )
    }
}

#Preview {
    RaceView()
        .environmentObject(DataManager.shared)
}

