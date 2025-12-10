//
//  TimerView.swift
//  Foot Buddy
//
//  Stopwatch timer with auto-log functionality
//

import SwiftUI
import Combine

struct TimerView: View {
    @EnvironmentObject var dataManager: DataManager
    @StateObject private var timerManager = TimerManager()
    @State private var showingDistanceEntry = false
    @State private var showingAddRun = false
    @State private var pendingRun: Run?
    
    var body: some View {
        NavigationStack {
            ZStack {
                ThemeColors.backgroundGradient
                    .ignoresSafeArea()
                
                VStack(spacing: 40) {
                    Spacer()
                    
                    // Goal pace reminder
                    if let race = dataManager.activeRace {
                        VStack(spacing: 4) {
                            Text("Target Pace")
                                .font(.caption)
                                .foregroundColor(ThemeColors.textSecondary)
                            
                            Text("\(race.goalPaceFormatted)/mi")
                                .font(.headline)
                                .foregroundColor(ThemeColors.accent)
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(ThemeColors.cardBackground.opacity(0.5))
                        .cornerRadius(20)
                    }
                    
                    // Timer display
                    timerDisplay
                    
                    Spacer()
                    
                    // Control buttons
                    controlButtons
                    
                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Timer")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingDistanceEntry) {
                DistanceEntrySheet(
                    timerSeconds: timerManager.elapsedSeconds,
                    onSave: { run in
                        pendingRun = run
                        showingDistanceEntry = false
                        showingAddRun = true
                    },
                    onDiscard: {
                        timerManager.reset()
                        showingDistanceEntry = false
                    }
                )
            }
            .sheet(isPresented: $showingAddRun) {
                if let run = pendingRun {
                    AddEditRunView(run: run, isFromTimer: true) {
                        timerManager.reset()
                        pendingRun = nil
                    }
                }
            }
        }
    }
    
    // MARK: - Timer Display
    private var timerDisplay: some View {
        VStack(spacing: 8) {
            Text(timerManager.formattedTime)
                .font(.system(size: 72, weight: .light, design: .monospaced))
                .foregroundColor(ThemeColors.textPrimary)
                .monospacedDigit()
            
            if timerManager.isRunning {
                HStack(spacing: 8) {
                    Circle()
                        .fill(ThemeColors.paceAhead)
                        .frame(width: 8, height: 8)
                    Text("Running")
                        .font(.subheadline)
                        .foregroundColor(ThemeColors.textSecondary)
                }
            }
        }
    }
    
    // MARK: - Control Buttons
    private var controlButtons: some View {
        HStack(spacing: 40) {
            // Reset/Lap button
            Button {
                if timerManager.isRunning {
                    // Could add lap functionality later
                } else if timerManager.elapsedSeconds > 0 {
                    timerManager.reset()
                }
            } label: {
                ZStack {
                    Circle()
                        .fill(ThemeColors.cardBackground)
                        .frame(width: 80, height: 80)
                    
                    Text(timerManager.elapsedSeconds > 0 && !timerManager.isRunning ? "Reset" : "Lap")
                        .font(.headline)
                        .foregroundColor(ThemeColors.textSecondary)
                }
            }
            .disabled(timerManager.elapsedSeconds == 0)
            .opacity(timerManager.elapsedSeconds == 0 ? 0.5 : 1)
            
            // Start/Stop button
            Button {
                if timerManager.isRunning {
                    timerManager.stop()
                    // Show distance entry after stopping
                    showingDistanceEntry = true
                } else {
                    timerManager.start()
                }
            } label: {
                ZStack {
                    Circle()
                        .fill(timerManager.isRunning ? ThemeColors.paceBehind : ThemeColors.paceAhead)
                        .frame(width: 100, height: 100)
                    
                    Text(timerManager.isRunning ? "Stop" : "Start")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                }
            }
        }
    }
}

// MARK: - Timer Manager
class TimerManager: ObservableObject {
    @Published var elapsedSeconds: Int = 0
    @Published var isRunning = false
    
    private var timer: Timer?
    private var startTime: Date?
    private var accumulatedTime: TimeInterval = 0
    
    var formattedTime: String {
        let hours = elapsedSeconds / 3600
        let minutes = (elapsedSeconds % 3600) / 60
        let seconds = elapsedSeconds % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
    
    func start() {
        isRunning = true
        startTime = Date()
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self, let startTime = self.startTime else { return }
            let currentTime = Date().timeIntervalSince(startTime) + self.accumulatedTime
            self.elapsedSeconds = Int(currentTime)
        }
    }
    
    func stop() {
        timer?.invalidate()
        timer = nil
        
        if let startTime = startTime {
            accumulatedTime += Date().timeIntervalSince(startTime)
        }
        
        isRunning = false
    }
    
    func reset() {
        timer?.invalidate()
        timer = nil
        elapsedSeconds = 0
        accumulatedTime = 0
        startTime = nil
        isRunning = false
    }
}

// MARK: - Distance Entry Sheet
struct DistanceEntrySheet: View {
    @Environment(\.dismiss) private var dismiss
    let timerSeconds: Int
    let onSave: (Run) -> Void
    let onDiscard: () -> Void
    
    @State private var distanceString: String = ""
    @State private var selectedRunType: RunType = .shortRun
    
    private var distance: Double {
        Double(distanceString) ?? 0
    }
    
    private var calculatedPace: String {
        guard distance > 0 else { return "--:--" }
        let paceSeconds = Int(Double(timerSeconds) / distance)
        let minutes = paceSeconds / 60
        let seconds = paceSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    private var formattedTime: String {
        let hours = timerSeconds / 3600
        let minutes = (timerSeconds % 3600) / 60
        let seconds = timerSeconds % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%d:%02d", minutes, seconds)
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                ThemeColors.background
                    .ignoresSafeArea()
                
                VStack(spacing: 32) {
                    // Time display
                    VStack(spacing: 8) {
                        Text("Your Time")
                            .font(.subheadline)
                            .foregroundColor(ThemeColors.textSecondary)
                        
                        Text(formattedTime)
                            .font(.system(size: 48, weight: .light, design: .monospaced))
                            .foregroundColor(ThemeColors.accent)
                    }
                    .padding(.top, 20)
                    
                    // Distance input
                    VStack(spacing: 16) {
                        Text("How far did you run?")
                            .font(.headline)
                            .foregroundColor(ThemeColors.textPrimary)
                        
                        HStack(spacing: 8) {
                            TextField("0.0", text: $distanceString)
                                .keyboardType(.decimalPad)
                                .font(.system(size: 36, weight: .medium, design: .monospaced))
                                .foregroundColor(ThemeColors.textPrimary)
                                .multilineTextAlignment(.center)
                                .frame(width: 120)
                            
                            Text("miles")
                                .font(.title2)
                                .foregroundColor(ThemeColors.textSecondary)
                        }
                        .padding()
                        .background(ThemeColors.cardBackground)
                        .cornerRadius(12)
                    }
                    
                    // Calculated pace preview
                    if distance > 0 {
                        VStack(spacing: 8) {
                            Text("Pace")
                                .font(.caption)
                                .foregroundColor(ThemeColors.textSecondary)
                            
                            Text("\(calculatedPace)/mi")
                                .font(.system(size: 28, weight: .bold, design: .monospaced))
                                .foregroundColor(ThemeColors.paceAhead)
                        }
                        .padding()
                        .cardStyle()
                    }
                    
                    // Run type selection
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Run Type")
                            .font(.subheadline)
                            .foregroundColor(ThemeColors.textSecondary)
                        
                        HStack(spacing: 12) {
                            ForEach(RunType.allCases) { type in
                                Button {
                                    selectedRunType = type
                                } label: {
                                    HStack(spacing: 6) {
                                        Image(systemName: type.icon)
                                        Text(type.rawValue)
                                    }
                                    .font(.subheadline)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(selectedRunType == type ? ThemeColors.accent : ThemeColors.cardBackground)
                                    .foregroundColor(selectedRunType == type ? ThemeColors.background : ThemeColors.textSecondary)
                                    .cornerRadius(8)
                                }
                            }
                        }
                    }
                    
                    Spacer()
                    
                    // Action buttons
                    VStack(spacing: 12) {
                        Button {
                            let run = Run(
                                date: Date(),
                                distanceMiles: distance,
                                totalTimeSeconds: timerSeconds,
                                runType: selectedRunType
                            )
                            onSave(run)
                        } label: {
                            Text("Continue")
                                .font(.headline)
                                .foregroundColor(ThemeColors.background)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(distance > 0 ? ThemeColors.accentGradient : LinearGradient(colors: [ThemeColors.textTertiary], startPoint: .leading, endPoint: .trailing))
                                .cornerRadius(12)
                        }
                        .disabled(distance <= 0)
                        
                        Button {
                            onDiscard()
                        } label: {
                            Text("Discard Run")
                                .font(.subheadline)
                                .foregroundColor(ThemeColors.paceBehind)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Log Run")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(ThemeColors.textSecondary)
                }
            }
        }
        .presentationDetents([.large])
    }
}

#Preview {
    TimerView()
        .environmentObject(DataManager.shared)
}

