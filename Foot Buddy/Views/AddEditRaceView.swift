//
//  AddEditRaceView.swift
//  Foot Buddy
//
//  Form for adding or editing a race
//

import SwiftUI

struct AddEditRaceView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var dataManager: DataManager
    
    let existingRace: Race?
    
    @State private var name: String
    @State private var location: String
    @State private var date: Date
    @State private var raceType: RaceType
    @State private var goalHours: Int
    @State private var goalMinutes: Int
    @State private var goalSeconds: Int
    @State private var shoes: String
    @State private var prHours: Int
    @State private var prMinutes: Int
    @State private var prSeconds: Int
    @State private var hasPR: Bool
    @State private var isActive: Bool
    
    @State private var showingDeleteConfirmation = false
    
    init(race: Race?) {
        self.existingRace = race
        
        let r = race ?? Race()
        _name = State(initialValue: r.name)
        _location = State(initialValue: r.location)
        _date = State(initialValue: r.date)
        _raceType = State(initialValue: r.raceType)
        _goalHours = State(initialValue: r.goalTimeSeconds / 3600)
        _goalMinutes = State(initialValue: (r.goalTimeSeconds % 3600) / 60)
        _goalSeconds = State(initialValue: r.goalTimeSeconds % 60)
        _shoes = State(initialValue: r.shoes)
        _hasPR = State(initialValue: r.allTimePRSeconds != nil)
        _prHours = State(initialValue: (r.allTimePRSeconds ?? 0) / 3600)
        _prMinutes = State(initialValue: ((r.allTimePRSeconds ?? 0) % 3600) / 60)
        _prSeconds = State(initialValue: (r.allTimePRSeconds ?? 0) % 60)
        _isActive = State(initialValue: r.isActive)
    }
    
    private var goalTimeSeconds: Int {
        goalHours * 3600 + goalMinutes * 60 + goalSeconds
    }
    
    private var prTimeSeconds: Int? {
        guard hasPR else { return nil }
        let total = prHours * 3600 + prMinutes * 60 + prSeconds
        return total > 0 ? total : nil
    }
    
    private var calculatedPace: String {
        guard goalTimeSeconds > 0 else { return "--:--" }
        let paceSeconds = Int(Double(goalTimeSeconds) / raceType.distanceMiles)
        let minutes = paceSeconds / 60
        let seconds = paceSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    private var isValid: Bool {
        !name.isEmpty && goalTimeSeconds > 0
    }
    
    private var isEditing: Bool {
        existingRace != nil
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                ThemeColors.background
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Pace preview
                        pacePreviewCard
                        
                        // Basic info
                        basicInfoSection
                        
                        // Race type
                        raceTypeSection
                        
                        // Date
                        dateSection
                        
                        // Goal time
                        goalTimeSection
                        
                        // All-time PR
                        prSection
                        
                        // Shoes
                        shoesSection
                        
                        // Active toggle
                        activeSection
                        
                        // Delete button
                        if isEditing {
                            deleteButton
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle(isEditing ? "Edit Race" : "New Race")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(ThemeColors.textSecondary)
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        saveRace()
                    }
                    .fontWeight(.semibold)
                    .foregroundColor(isValid ? ThemeColors.accent : ThemeColors.textTertiary)
                    .disabled(!isValid)
                }
            }
            .alert("Delete Race", isPresented: $showingDeleteConfirmation) {
                Button("Delete", role: .destructive) {
                    if let race = existingRace {
                        dataManager.deleteRace(race)
                    }
                    dismiss()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Are you sure you want to delete this race? This cannot be undone.")
            }
        }
        .presentationDetents([.large])
    }
    
    // MARK: - Pace Preview Card
    private var pacePreviewCard: some View {
        VStack(spacing: 8) {
            Text("Required Pace")
                .font(.caption)
                .foregroundColor(ThemeColors.textSecondary)
            
            Text("\(calculatedPace)/mi")
                .font(.system(size: 36, weight: .bold, design: .monospaced))
                .foregroundColor(isValid ? ThemeColors.accent : ThemeColors.textTertiary)
            
            Text("for \(raceType.rawValue) (\(String(format: "%.1f", raceType.distanceMiles)) mi)")
                .font(.caption)
                .foregroundColor(ThemeColors.textTertiary)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .cardStyle()
    }
    
    // MARK: - Basic Info Section
    private var basicInfoSection: some View {
        VStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Race Name")
                    .font(.subheadline)
                    .foregroundColor(ThemeColors.textSecondary)
                
                TextField("e.g., Austin Half Marathon", text: $name)
                    .foregroundColor(ThemeColors.textPrimary)
                    .padding()
                    .background(ThemeColors.elevatedBackground)
                    .cornerRadius(8)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Location")
                    .font(.subheadline)
                    .foregroundColor(ThemeColors.textSecondary)
                
                TextField("e.g., Austin, TX", text: $location)
                    .foregroundColor(ThemeColors.textPrimary)
                    .padding()
                    .background(ThemeColors.elevatedBackground)
                    .cornerRadius(8)
            }
        }
        .padding()
        .cardStyle()
    }
    
    // MARK: - Race Type Section
    private var raceTypeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Race Type")
                .font(.subheadline)
                .foregroundColor(ThemeColors.textSecondary)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(RaceType.allCases) { type in
                    Button {
                        raceType = type
                    } label: {
                        VStack(spacing: 6) {
                            Text(type.rawValue)
                                .font(.headline)
                            Text("\(String(format: "%.1f", type.distanceMiles)) mi")
                                .font(.caption)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(raceType == type ? ThemeColors.accent : ThemeColors.elevatedBackground)
                        .foregroundColor(raceType == type ? ThemeColors.background : ThemeColors.textSecondary)
                        .cornerRadius(12)
                    }
                }
            }
        }
        .padding()
        .cardStyle()
    }
    
    // MARK: - Date Section
    private var dateSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Race Date")
                .font(.subheadline)
                .foregroundColor(ThemeColors.textSecondary)
            
            DatePicker("", selection: $date, displayedComponents: [.date])
                .datePickerStyle(.graphical)
                .tint(ThemeColors.accent)
        }
        .padding()
        .cardStyle()
    }
    
    // MARK: - Goal Time Section
    private var goalTimeSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Goal Finish Time")
                .font(.subheadline)
                .foregroundColor(ThemeColors.textSecondary)
            
            HStack(spacing: 8) {
                // Hours
                VStack(spacing: 4) {
                    Picker("Hours", selection: $goalHours) {
                        ForEach(0..<12) { h in
                            Text("\(h)").tag(h)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(width: 60, height: 100)
                    .clipped()
                    
                    Text("hr")
                        .font(.caption)
                        .foregroundColor(ThemeColors.textTertiary)
                }
                
                Text(":")
                    .font(.title)
                    .foregroundColor(ThemeColors.textSecondary)
                
                // Minutes
                VStack(spacing: 4) {
                    Picker("Minutes", selection: $goalMinutes) {
                        ForEach(0..<60) { m in
                            Text(String(format: "%02d", m)).tag(m)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(width: 60, height: 100)
                    .clipped()
                    
                    Text("min")
                        .font(.caption)
                        .foregroundColor(ThemeColors.textTertiary)
                }
                
                Text(":")
                    .font(.title)
                    .foregroundColor(ThemeColors.textSecondary)
                
                // Seconds
                VStack(spacing: 4) {
                    Picker("Seconds", selection: $goalSeconds) {
                        ForEach(0..<60) { s in
                            Text(String(format: "%02d", s)).tag(s)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(width: 60, height: 100)
                    .clipped()
                    
                    Text("sec")
                        .font(.caption)
                        .foregroundColor(ThemeColors.textTertiary)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding()
        .cardStyle()
    }
    
    // MARK: - PR Section
    private var prSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle(isOn: $hasPR) {
                HStack {
                    Image(systemName: "star.fill")
                        .foregroundColor(ThemeColors.personalRecord)
                    Text("I have an all-time PR for this distance")
                }
                .foregroundColor(ThemeColors.textPrimary)
            }
            .tint(ThemeColors.accent)
            
            if hasPR {
                HStack(spacing: 8) {
                    // Hours
                    VStack(spacing: 4) {
                        Picker("Hours", selection: $prHours) {
                            ForEach(0..<12) { h in
                                Text("\(h)").tag(h)
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(width: 60, height: 80)
                        .clipped()
                        
                        Text("hr")
                            .font(.caption)
                            .foregroundColor(ThemeColors.textTertiary)
                    }
                    
                    Text(":")
                        .font(.title2)
                        .foregroundColor(ThemeColors.textSecondary)
                    
                    // Minutes
                    VStack(spacing: 4) {
                        Picker("Minutes", selection: $prMinutes) {
                            ForEach(0..<60) { m in
                                Text(String(format: "%02d", m)).tag(m)
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(width: 60, height: 80)
                        .clipped()
                        
                        Text("min")
                            .font(.caption)
                            .foregroundColor(ThemeColors.textTertiary)
                    }
                    
                    Text(":")
                        .font(.title2)
                        .foregroundColor(ThemeColors.textSecondary)
                    
                    // Seconds
                    VStack(spacing: 4) {
                        Picker("Seconds", selection: $prSeconds) {
                            ForEach(0..<60) { s in
                                Text(String(format: "%02d", s)).tag(s)
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(width: 60, height: 80)
                        .clipped()
                        
                        Text("sec")
                            .font(.caption)
                            .foregroundColor(ThemeColors.textTertiary)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding()
        .cardStyle()
    }
    
    // MARK: - Shoes Section
    private var shoesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "shoe.fill")
                    .foregroundColor(ThemeColors.textTertiary)
                Text("Race Shoes")
                    .font(.subheadline)
                    .foregroundColor(ThemeColors.textSecondary)
            }
            
            TextField("e.g., Nike Vaporfly", text: $shoes)
                .foregroundColor(ThemeColors.textPrimary)
                .padding()
                .background(ThemeColors.elevatedBackground)
                .cornerRadius(8)
        }
        .padding()
        .cardStyle()
    }
    
    // MARK: - Active Section
    private var activeSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Toggle(isOn: $isActive) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Active Race")
                        .foregroundColor(ThemeColors.textPrimary)
                    Text("This is the race I'm currently training for")
                        .font(.caption)
                        .foregroundColor(ThemeColors.textSecondary)
                }
            }
            .tint(ThemeColors.accent)
        }
        .padding()
        .cardStyle()
    }
    
    // MARK: - Delete Button
    private var deleteButton: some View {
        Button {
            showingDeleteConfirmation = true
        } label: {
            HStack {
                Image(systemName: "trash")
                Text("Delete Race")
            }
            .foregroundColor(ThemeColors.paceBehind)
            .frame(maxWidth: .infinity)
            .padding()
        }
    }
    
    // MARK: - Save Race
    private func saveRace() {
        let race = Race(
            id: existingRace?.id ?? UUID(),
            name: name,
            location: location,
            date: date,
            raceType: raceType,
            goalTimeSeconds: goalTimeSeconds,
            shoes: shoes,
            allTimePRSeconds: prTimeSeconds,
            isActive: isActive
        )
        
        if isEditing {
            dataManager.updateRace(race)
        } else {
            dataManager.addRace(race)
        }
        
        dismiss()
    }
}

#Preview {
    AddEditRaceView(race: nil)
        .environmentObject(DataManager.shared)
}

