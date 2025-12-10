//
//  ThemeColors.swift
//  Foot Buddy
//
//  "Shoe Dog at Dawn" - The quiet meditation of early morning runs
//

import SwiftUI

// MARK: - Theme Colors
struct ThemeColors {
    // MARK: - Base Colors (Pre-Dawn Sky)
    
    /// Deep night sky - primary background
    static let background = Color(red: 0.08, green: 0.09, blue: 0.14)
    
    /// Slightly lighter - card backgrounds
    static let cardBackground = Color(red: 0.12, green: 0.13, blue: 0.19)
    
    /// Elevated surfaces
    static let elevatedBackground = Color(red: 0.16, green: 0.17, blue: 0.24)
    
    // MARK: - Dawn Accent Colors
    
    /// Warm amber - like the first light on the horizon
    static let accent = Color(red: 0.95, green: 0.75, blue: 0.45)
    
    /// Soft gold - secondary accent
    static let accentSecondary = Color(red: 0.85, green: 0.65, blue: 0.35)
    
    /// Dawn purple - twilight sky
    static let twilight = Color(red: 0.55, green: 0.45, blue: 0.70)
    
    /// Deeper purple - for PR highlights
    static let personalRecord = Color(red: 0.70, green: 0.50, blue: 0.85)
    
    // MARK: - Text Colors
    
    /// Primary text - soft white like starlight
    static let textPrimary = Color(red: 0.95, green: 0.95, blue: 0.97)
    
    /// Secondary text - muted
    static let textSecondary = Color(red: 0.65, green: 0.65, blue: 0.72)
    
    /// Tertiary text - very subtle
    static let textTertiary = Color(red: 0.45, green: 0.45, blue: 0.52)
    
    // MARK: - Pace Indicator Colors
    
    /// Ahead of pace - energetic teal/green
    static let paceAhead = Color(red: 0.30, green: 0.80, blue: 0.65)
    
    /// Behind pace - warm coral (not harsh red)
    static let paceBehind = Color(red: 0.90, green: 0.50, blue: 0.45)
    
    // MARK: - Functional Colors
    
    /// Success state
    static let success = Color(red: 0.35, green: 0.75, blue: 0.55)
    
    /// Warning state
    static let warning = Color(red: 0.95, green: 0.70, blue: 0.35)
    
    /// Subtle border
    static let border = Color(red: 0.25, green: 0.26, blue: 0.32)
    
    // MARK: - Gradient Definitions
    
    /// Main background gradient - night sky with hint of dawn
    static let backgroundGradient = LinearGradient(
        colors: [
            Color(red: 0.06, green: 0.07, blue: 0.12),
            Color(red: 0.10, green: 0.11, blue: 0.18),
            Color(red: 0.12, green: 0.10, blue: 0.16)
        ],
        startPoint: .top,
        endPoint: .bottom
    )
    
    /// Dawn horizon gradient for launch screen
    static let dawnGradient = LinearGradient(
        colors: [
            Color(red: 0.08, green: 0.08, blue: 0.15), // Night sky
            Color(red: 0.15, green: 0.12, blue: 0.22), // Pre-dawn purple
            Color(red: 0.25, green: 0.18, blue: 0.28), // Twilight
            Color(red: 0.45, green: 0.30, blue: 0.35), // Dawn pink
            Color(red: 0.70, green: 0.45, blue: 0.35), // Horizon amber
        ],
        startPoint: .top,
        endPoint: .bottom
    )
    
    /// Subtle card gradient
    static let cardGradient = LinearGradient(
        colors: [
            cardBackground,
            cardBackground.opacity(0.8)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    /// Accent button gradient
    static let accentGradient = LinearGradient(
        colors: [accent, accentSecondary],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - Theme Modifiers
extension View {
    func cardStyle() -> some View {
        self
            .background(ThemeColors.cardBackground)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(ThemeColors.border, lineWidth: 0.5)
            )
    }
    
    func elevatedCardStyle() -> some View {
        self
            .background(ThemeColors.elevatedBackground)
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.3), radius: 8, x: 0, y: 4)
    }
}

// MARK: - Preview Helper
struct ThemePreview: View {
    var body: some View {
        ZStack {
            ThemeColors.backgroundGradient
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                Text("Foot Buddy")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(ThemeColors.textPrimary)
                
                Text("Shoe Dog at Dawn")
                    .font(.subheadline)
                    .foregroundColor(ThemeColors.textSecondary)
                
                HStack(spacing: 16) {
                    Circle()
                        .fill(ThemeColors.accent)
                        .frame(width: 40, height: 40)
                    Circle()
                        .fill(ThemeColors.twilight)
                        .frame(width: 40, height: 40)
                    Circle()
                        .fill(ThemeColors.personalRecord)
                        .frame(width: 40, height: 40)
                }
                
                HStack(spacing: 16) {
                    Text("▲ Faster")
                        .foregroundColor(ThemeColors.paceAhead)
                    Text("▼ Slower")
                        .foregroundColor(ThemeColors.paceBehind)
                }
                .font(.headline)
            }
            .padding()
        }
    }
}

#Preview {
    ThemePreview()
}

