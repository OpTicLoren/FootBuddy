//
//  LaunchScreen.swift
//  Foot Buddy
//
//  "There's nothing to negotiate"
//

import SwiftUI

struct LaunchScreen: View {
    @State private var opacity: Double = 0
    @State private var textOpacity: Double = 0
    @State private var sunOffset: CGFloat = 50
    @State private var starsOpacity: Double = 1
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Base gradient - night to dawn
                LinearGradient(
                    colors: [
                        Color(red: 0.04, green: 0.05, blue: 0.10), // Deep night
                        Color(red: 0.08, green: 0.08, blue: 0.15),
                        Color(red: 0.12, green: 0.10, blue: 0.20), // Pre-dawn purple
                        Color(red: 0.20, green: 0.15, blue: 0.25), // Twilight
                        Color(red: 0.35, green: 0.22, blue: 0.28), // Dawn pink
                        Color(red: 0.55, green: 0.35, blue: 0.30), // Horizon
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                // Stars layer
                StarsView()
                    .opacity(starsOpacity)
                
                // Horizon glow
                VStack {
                    Spacer()
                    
                    // Sun glow effect
                    Ellipse()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color(red: 0.95, green: 0.70, blue: 0.40).opacity(0.6),
                                    Color(red: 0.85, green: 0.50, blue: 0.35).opacity(0.3),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: geometry.size.width * 0.5
                            )
                        )
                        .frame(width: geometry.size.width * 1.2, height: 200)
                        .offset(y: sunOffset + 100)
                    
                    // Horizon line
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.15, green: 0.12, blue: 0.18),
                                    Color(red: 0.10, green: 0.08, blue: 0.12)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(height: geometry.size.height * 0.15)
                }
                .ignoresSafeArea()
                
                // Content
                VStack(spacing: 0) {
                    Spacer()
                    
                    // Main quote
                    VStack(spacing: 16) {
                        Text("There's nothing")
                            .font(.system(size: 32, weight: .light, design: .serif))
                            .tracking(2)
                        
                        Text("to negotiate")
                            .font(.system(size: 32, weight: .light, design: .serif))
                            .tracking(2)
                    }
                    .foregroundColor(ThemeColors.textPrimary)
                    .opacity(textOpacity)
                    .multilineTextAlignment(.center)
                    
                    Spacer()
                    Spacer()
                    
                    // App name at bottom
                    VStack(spacing: 8) {
                        Image(systemName: "figure.run")
                            .font(.system(size: 28))
                            .foregroundColor(ThemeColors.accent.opacity(0.8))
                        
                        Text("FOOT BUDDY")
                            .font(.system(size: 14, weight: .medium, design: .default))
                            .tracking(4)
                            .foregroundColor(ThemeColors.textSecondary.opacity(0.7))
                    }
                    .opacity(textOpacity * 0.8)
                    .padding(.bottom, 60)
                }
                .padding(.horizontal, 40)
            }
            .opacity(opacity)
        }
        .onAppear {
            withAnimation(.easeIn(duration: 1.0)) {
                opacity = 1
            }
            
            withAnimation(.easeOut(duration: 2.0).delay(0.5)) {
                textOpacity = 1
            }
            
            withAnimation(.easeInOut(duration: 3.0).delay(0.3)) {
                sunOffset = 0
                starsOpacity = 0.6
            }
        }
    }
}

// MARK: - Stars Background
struct StarsView: View {
    var body: some View {
        GeometryReader { geometry in
            Canvas { context, size in
                // Generate deterministic stars based on position
                let starPositions: [(x: CGFloat, y: CGFloat, size: CGFloat, opacity: Double)] = [
                    (0.1, 0.08, 1.5, 0.9),
                    (0.25, 0.12, 1.0, 0.7),
                    (0.4, 0.05, 2.0, 1.0),
                    (0.55, 0.15, 1.2, 0.8),
                    (0.7, 0.08, 1.8, 0.9),
                    (0.85, 0.18, 1.0, 0.6),
                    (0.15, 0.22, 1.5, 0.8),
                    (0.35, 0.28, 1.0, 0.5),
                    (0.5, 0.20, 1.3, 0.7),
                    (0.65, 0.25, 2.0, 0.9),
                    (0.8, 0.30, 1.0, 0.6),
                    (0.92, 0.10, 1.5, 0.8),
                    (0.08, 0.35, 1.2, 0.7),
                    (0.22, 0.40, 1.8, 0.8),
                    (0.45, 0.38, 1.0, 0.5),
                    (0.6, 0.42, 1.5, 0.7),
                    (0.75, 0.35, 1.0, 0.6),
                    (0.88, 0.45, 1.3, 0.7),
                    (0.12, 0.48, 1.0, 0.5),
                    (0.3, 0.52, 1.5, 0.6),
                    (0.5, 0.45, 1.0, 0.4),
                    (0.68, 0.50, 1.2, 0.5),
                    (0.82, 0.55, 1.0, 0.4),
                ]
                
                for star in starPositions {
                    let x = star.x * size.width
                    let y = star.y * size.height
                    let starSize = star.size
                    
                    let rect = CGRect(
                        x: x - starSize/2,
                        y: y - starSize/2,
                        width: starSize,
                        height: starSize
                    )
                    
                    context.fill(
                        Circle().path(in: rect),
                        with: .color(Color.white.opacity(star.opacity))
                    )
                }
            }
        }
    }
}

#Preview {
    LaunchScreen()
}

