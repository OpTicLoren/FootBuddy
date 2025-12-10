//
//  AddEditRunView.swift
//  Foot Buddy
//
//  Form for adding or editing a run
//

import SwiftUI
import UIKit

struct AddEditRunView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var dataManager: DataManager
    
    let existingRun: Run?
    let isFromTimer: Bool
    let onSave: (() -> Void)?
    
    @State private var date: Date
    @State private var distanceString: String
    @State private var hours: Int
    @State private var minutes: Int
    @State private var seconds: Int
    @State private var runType: RunType
    @State private var didWalk: Bool
    @State private var walkMinutesString: String
    @State private var walkDistanceString: String
    @State private var walkInputType: WalkInputType = .minutes
    @State private var notes: String
    
    @State private var showingDeleteConfirmation = false
    @State private var showingPRCelebration = false
    
    enum WalkInputType: String, CaseIterable {
        case minutes = "Minutes"
        case distance = "Distance"
    }
    
    init(run: Run?, isFromTimer: Bool = false, onSave: (() -> Void)? = nil) {
        self.existingRun = run
        self.isFromTimer = isFromTimer
        self.onSave = onSave
        
        let r = run ?? Run()
        _date = State(initialValue: r.date)
        _distanceString = State(initialValue: r.distanceMiles > 0 ? String(format: "%.2f", r.distanceMiles) : "")
        _hours = State(initialValue: r.totalTimeSeconds / 3600)
        _minutes = State(initialValue: (r.totalTimeSeconds % 3600) / 60)
        _seconds = State(initialValue: r.totalTimeSeconds % 60)
        _runType = State(initialValue: r.runType)
        _didWalk = State(initialValue: r.walkData.didWalk)
        _walkMinutesString = State(initialValue: r.walkData.minutesWalked != nil ? String(format: "%.1f", r.walkData.minutesWalked!) : "")
        _walkDistanceString = State(initialValue: r.walkData.distanceWalked != nil ? String(format: "%.2f", r.walkData.distanceWalked!) : "")
        _notes = State(initialValue: r.notes)
    }
    
    private var totalTimeSeconds: Int {
        hours * 3600 + minutes * 60 + seconds
    }
    
    private var distance: Double {
        Double(distanceString) ?? 0
    }
    
    private var calculatedPace: String {
        guard distance > 0, totalTimeSeconds > 0 else { return "--:--" }
        let paceSeconds = Int(Double(totalTimeSeconds) / distance)
        let mins = paceSeconds / 60
        let secs = paceSeconds % 60
        return String(format: "%d:%02d", mins, secs)
    }
    
    private var isValid: Bool {
        distance > 0 && totalTimeSeconds > 0
    }
    
    private var isEditing: Bool {
        existingRun != nil && !isFromTimer
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                ThemeColors.background
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Pace preview card
                        pacePreviewCard
                        
                        // Date picker
                        dateSection
                        
                        // Distance input
                        distanceSection
                        
                        // Time input
                        timeSection
                        
                        // Run type
                        runTypeSection
                        
                        // Walk tracking
                        walkSection
                        
                        // Notes
                        notesSection
                        
                        // Delete button for existing runs
                        if isEditing {
                            deleteButton
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle(isEditing ? "Edit Run" : "Add Run")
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
                        saveRun()
                    }
                    .fontWeight(.semibold)
                    .foregroundColor(isValid ? ThemeColors.accent : ThemeColors.textTertiary)
                    .disabled(!isValid)
                }
            }
            .alert("Delete Run", isPresented: $showingDeleteConfirmation) {
                Button("Delete", role: .destructive) {
                    if let run = existingRun {
                        dataManager.deleteRun(run)
                    }
                    dismiss()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Are you sure you want to delete this run? This cannot be undone.")
            }
            .overlay {
                if showingPRCelebration {
                    PRCelebrationView {
                        showingPRCelebration = false
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.large])
    }
    
    // MARK: - Pace Preview Card
    private var pacePreviewCard: some View {
        VStack(spacing: 8) {
            Text("Pace")
                .font(.caption)
                .foregroundColor(ThemeColors.textSecondary)
            
            Text("\(calculatedPace)/mi")
                .font(.system(size: 36, weight: .bold, design: .monospaced))
                .foregroundColor(isValid ? ThemeColors.accent : ThemeColors.textTertiary)
            
            if let race = dataManager.activeRace, isValid {
                let goalPace = race.goalPaceSecondsPerMile
                let actualPace = Int(Double(totalTimeSeconds) / distance)
                let difference = abs(actualPace - goalPace)
                let diffMins = difference / 60
                let diffSecs = difference % 60
                let diffString = diffMins > 0 ? String(format: "%d:%02d", diffMins, diffSecs) : String(format: "0:%02d", diffSecs)
                
                if actualPace < goalPace {
                    Text("▲ \(diffString) faster than goal")
                        .font(.subheadline)
                        .foregroundColor(ThemeColors.paceAhead)
                } else if actualPace > goalPace {
                    Text("▼ \(diffString) slower than goal")
                        .font(.subheadline)
                        .foregroundColor(ThemeColors.paceBehind)
                } else {
                    Text("On pace!")
                        .font(.subheadline)
                        .foregroundColor(ThemeColors.textSecondary)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .cardStyle()
    }
    
    // MARK: - Date Section
    private var dateSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Date")
                .font(.subheadline)
                .foregroundColor(ThemeColors.textSecondary)
            
            DatePicker("", selection: $date, displayedComponents: [.date])
                .datePickerStyle(.compact)
                .labelsHidden()
                .tint(ThemeColors.accent)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .cardStyle()
    }
    
    // MARK: - Distance Section
    private var distanceSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Distance")
                .font(.subheadline)
                .foregroundColor(ThemeColors.textSecondary)
            
            HStack {
                TextField("0.00", text: $distanceString)
                    .keyboardType(.decimalPad)
                    .font(.system(size: 24, weight: .medium, design: .monospaced))
                    .foregroundColor(ThemeColors.textPrimary)
                
                Text("miles")
                    .font(.headline)
                    .foregroundColor(ThemeColors.textSecondary)
            }
        }
        .padding()
        .cardStyle()
    }
    
    // MARK: - Time Section
    private var timeSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Total Time")
                .font(.subheadline)
                .foregroundColor(ThemeColors.textSecondary)
            
            HStack(spacing: 8) {
                // Hours
                VStack(spacing: 4) {
                    Picker("Hours", selection: $hours) {
                        ForEach(0..<24) { h in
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
                    Picker("Minutes", selection: $minutes) {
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
                    Picker("Seconds", selection: $seconds) {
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
    
    // MARK: - Run Type Section
    private var runTypeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Run Type")
                .font(.subheadline)
                .foregroundColor(ThemeColors.textSecondary)
            
            HStack(spacing: 8) {
                ForEach(RunType.allCases) { type in
                    Button {
                        runType = type
                    } label: {
                        VStack(spacing: 6) {
                            Image(systemName: type.icon)
                                .font(.title2)
                            Text(type.rawValue)
                                .font(.caption)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(runType == type ? ThemeColors.accent : ThemeColors.elevatedBackground)
                        .foregroundColor(runType == type ? ThemeColors.background : ThemeColors.textSecondary)
                        .cornerRadius(12)
                    }
                }
            }
        }
        .padding()
        .cardStyle()
    }
    
    // MARK: - Walk Section
    private var walkSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle(isOn: $didWalk) {
                HStack {
                    Image(systemName: "figure.walk")
                    Text("Did you walk?")
                }
                .foregroundColor(ThemeColors.textPrimary)
            }
            .tint(ThemeColors.accent)
            
            if didWalk {
                VStack(spacing: 12) {
                    // Input type selector
                    Picker("Walk Input Type", selection: $walkInputType) {
                        ForEach(WalkInputType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                    
                    // Input field
                    HStack {
                        TextField("0", text: walkInputType == .minutes ? $walkMinutesString : $walkDistanceString)
                            .keyboardType(.decimalPad)
                            .font(.system(size: 20, weight: .medium, design: .monospaced))
                            .foregroundColor(ThemeColors.textPrimary)
                        
                        Text(walkInputType == .minutes ? "minutes" : "miles")
                            .foregroundColor(ThemeColors.textSecondary)
                    }
                    .padding()
                    .background(ThemeColors.elevatedBackground)
                    .cornerRadius(8)
                }
            }
        }
        .padding()
        .cardStyle()
    }
    
    // MARK: - Notes Section
    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Notes")
                .font(.subheadline)
                .foregroundColor(ThemeColors.textSecondary)
            
            TextField("How did it feel?", text: $notes, axis: .vertical)
                .lineLimit(3...6)
                .foregroundColor(ThemeColors.textPrimary)
                .padding()
                .background(ThemeColors.elevatedBackground)
                .cornerRadius(8)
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
                Text("Delete Run")
            }
            .foregroundColor(ThemeColors.paceBehind)
            .frame(maxWidth: .infinity)
            .padding()
        }
    }
    
    // MARK: - Save Run
    private func saveRun() {
        let walkData = WalkData(
            didWalk: didWalk,
            minutesWalked: didWalk && walkInputType == .minutes ? Double(walkMinutesString) : nil,
            distanceWalked: didWalk && walkInputType == .distance ? Double(walkDistanceString) : nil
        )
        
        var run = Run(
            id: existingRun?.id ?? UUID(),
            date: date,
            distanceMiles: distance,
            totalTimeSeconds: totalTimeSeconds,
            runType: runType,
            walkData: walkData,
            notes: notes,
            isFromHealthKit: existingRun?.isFromHealthKit ?? false
        )
        
        // Check if this is a PR before saving
        let willBePR = !didWalk && checkIfPR(run)
        
        if isEditing {
            dataManager.updateRun(run)
        } else {
            dataManager.addRun(run)
        }
        
        onSave?()
        
        if willBePR && !isEditing {
            // Trigger haptic
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
            
            showingPRCelebration = true
        } else {
            dismiss()
        }
    }
    
    private func checkIfPR(_ run: Run) -> Bool {
        let existingRuns = dataManager.runs(ofType: run.runType)
        guard !existingRuns.isEmpty else { return true }
        
        let currentBestPace = existingRuns.min { $0.paceSecondsPerMile < $1.paceSecondsPerMile }?.paceSecondsPerMile ?? Int.max
        return run.paceSecondsPerMile < currentBestPace
    }
}

// MARK: - PR Celebration View
struct PRCelebrationView: View {
    let onDismiss: () -> Void
    
    @State private var showConfetti = false
    @State private var textScale: CGFloat = 0.5
    @State private var textOpacity: Double = 0
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()
            
            if showConfetti {
                ConfettiView()
            }
            
            VStack(spacing: 24) {
                Image(systemName: "star.fill")
                    .font(.system(size: 60))
                    .foregroundColor(ThemeColors.personalRecord)
                
                VStack(spacing: 8) {
                    Text("NEW PR!")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(ThemeColors.personalRecord)
                    
                    Text("You just set a personal record!")
                        .font(.headline)
                        .foregroundColor(ThemeColors.textSecondary)
                }
                
                Button {
                    onDismiss()
                } label: {
                    Text("Continue")
                        .font(.headline)
                        .foregroundColor(ThemeColors.background)
                        .padding(.horizontal, 40)
                        .padding(.vertical, 14)
                        .background(ThemeColors.personalRecord)
                        .cornerRadius(12)
                }
                .padding(.top, 20)
            }
            .scaleEffect(textScale)
            .opacity(textOpacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                textScale = 1.0
                textOpacity = 1.0
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                showConfetti = true
            }
        }
    }
}

// MARK: - Confetti View
struct ConfettiView: View {
    @State private var particles: [ConfettiParticle] = []
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(particles) { particle in
                    Circle()
                        .fill(particle.color)
                        .frame(width: particle.size, height: particle.size)
                        .position(particle.position)
                        .opacity(particle.opacity)
                }
            }
            .onAppear {
                createParticles(in: geometry.size)
                animateParticles(in: geometry.size)
            }
        }
        .allowsHitTesting(false)
    }
    
    private func createParticles(in size: CGSize) {
        let colors: [Color] = [
            ThemeColors.personalRecord,
            ThemeColors.accent,
            ThemeColors.paceAhead,
            ThemeColors.twilight,
            .white
        ]
        
        particles = (0..<50).map { _ in
            ConfettiParticle(
                id: UUID(),
                position: CGPoint(x: CGFloat.random(in: 0...size.width), y: -20),
                color: colors.randomElement()!,
                size: CGFloat.random(in: 6...12),
                opacity: 1.0
            )
        }
    }
    
    private func animateParticles(in size: CGSize) {
        for i in particles.indices {
            let delay = Double.random(in: 0...0.5)
            let duration = Double.random(in: 1.5...2.5)
            
            withAnimation(.easeOut(duration: duration).delay(delay)) {
                particles[i].position = CGPoint(
                    x: particles[i].position.x + CGFloat.random(in: -100...100),
                    y: size.height + 50
                )
                particles[i].opacity = 0
            }
        }
    }
}

struct ConfettiParticle: Identifiable {
    let id: UUID
    var position: CGPoint
    let color: Color
    let size: CGFloat
    var opacity: Double
}

#Preview {
    AddEditRunView(run: nil)
        .environmentObject(DataManager.shared)
}

