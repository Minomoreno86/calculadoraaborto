//
//  ContentView.swift
//  Calculadora riesgo aborto
//
//  Created by Jorge Vasquez rodriguez on 30/07/2025.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var authManager: AuthenticationManager
    @Query private var pacientes: [Paciente]
    @State private var mostrarEvaluacionNoEmbarazada = false
    @State private var mostrarEvaluacionEmbarazada = false
    @State private var mostrarCalculadoraBetaHCG = false
    @State private var mostrarBuenPronostico = false
    @State private var mostrarConfiguracion = false
    @State private var mostrarInformes = false
    
    // MARK: - Apple Design System States
    @State private var headerAppeared = false
    @State private var cardsAppeared = false
    @Namespace private var heroAnimation

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 0) {
                    // MARK: - Apple-Style Header Section
                    AppleStyleHeader(
                        headerAppeared: $headerAppeared,
                        onSettingsTap: { mostrarConfiguracion = true },
                        onReportsTap: { mostrarInformes = true }
                    )
                    .padding(.top, 8)
                    .padding(.horizontal, 20)
                    
                    // MARK: - Medical Evaluations Grid
                    LazyVGrid(columns: gridColumns, spacing: 28) {
                        MedicalEvaluationCard(
                            title: "Paciente No Embarazada",
                            subtitle: "",
                            icon: "figure.arms.open",
                            color: Color(.systemPink),
                            appeared: $cardsAppeared,
                            delay: 0.1,
                            action: { mostrarEvaluacionNoEmbarazada = true }
                        )
                        
                        MedicalEvaluationCard(
                            title: "Paciente Embarazada", 
                            subtitle: "",
                            icon: "figure.2.and.child.holdinghands",
                            color: Color(.systemPurple),
                            appeared: $cardsAppeared,
                            delay: 0.2,
                            action: { mostrarEvaluacionEmbarazada = true }
                        )
                        
                        MedicalEvaluationCard(
                            title: "Beta hCG",
                            subtitle: "",
                            icon: "waveform.path.ecg",
                            color: Color(.systemTeal),
                            appeared: $cardsAppeared,
                            delay: 0.3,
                            action: { mostrarCalculadoraBetaHCG = true }
                        )
                        
                        MedicalEvaluationCard(
                            title: "Datos de Buen Pronóstico",
                            subtitle: "",
                            icon: "heart.circle.fill",
                            color: Color(.systemGreen),
                            appeared: $cardsAppeared,
                            delay: 0.4,
                            action: { mostrarBuenPronostico = true }
                        )
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 32)
                    .padding(.bottom, 40)
                }
            }
            .navigationBarHidden(true)
            .background(
                // Fondo rosado hermoso restaurado
                ZStack {
                    // Fondo base rosado elegante
                    LinearGradient(
                        colors: [
                            Color.pink.opacity(0.12),
                            Color.pink.opacity(0.08),
                            Color.pink.opacity(0.15),
                            Color.pink.opacity(0.10),
                            Color.pink.opacity(0.08)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    
                    // Efectos de luz sutiles en la parte superior
                    RadialGradient(
                        colors: [Color.white.opacity(0.08), Color.clear],
                        center: .top,
                        startRadius: 50,
                        endRadius: 300
                    )
                    
                    // Overlay sutil para textura premium
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.12),
                            Color.clear,
                            Color.white.opacity(0.06),
                            Color.clear,
                            Color.white.opacity(0.10)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
                .ignoresSafeArea()
            )
            .onAppear {
                playEntranceAnimations()
            }
        }
        .sheet(isPresented: $mostrarEvaluacionNoEmbarazada) {
            EvaluacionNoEmbarazadaView()
        }
        .sheet(isPresented: $mostrarEvaluacionEmbarazada) {
            EvaluacionEmbarazadaView()
        }
        .sheet(isPresented: $mostrarCalculadoraBetaHCG) {
            BetaHCGCalculadoraView()
        }
        .sheet(isPresented: $mostrarBuenPronostico) {
            BuenPronosticoView()
        }
        .sheet(isPresented: $mostrarConfiguracion) {
            ConfiguracionView()
        }
        .sheet(isPresented: $mostrarInformes) {
            InformesView()
        }
    }
    
    // MARK: - Apple Design System Properties
    
    private var gridColumns: [GridItem] {
        [
            GridItem(.flexible(), spacing: 12),
            GridItem(.flexible(), spacing: 12)
        ]
    }
    
    // MARK: - Apple-Style Animations
    
    private func playEntranceAnimations() {
        withAnimation(.easeOut(duration: 0.6).delay(0.1)) {
            headerAppeared = true
        }
        
        withAnimation(.easeOut(duration: 0.8).delay(0.3)) {
            cardsAppeared = true
        }
    }
}

// MARK: - Apple-Style Header Component

struct AppleStyleHeader: View {
    @Binding var headerAppeared: Bool
    let onSettingsTap: () -> Void
    let onReportsTap: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            // Header with reports and settings buttons
            HStack {
                Spacer()
                
                HStack(spacing: 12) {
                    // Botón de informes
                    Button(action: onReportsTap) {
                        Image(systemName: "folder.fill.badge.person.crop")
                            .font(.title2)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color(.systemBlue), Color(.systemBlue).opacity(0.7)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .padding(12)
                            .background(
                                Circle()
                                    .fill(Color(.systemBlue).opacity(0.1))
                                    .overlay(
                                        Circle()
                                            .stroke(Color(.systemBlue).opacity(0.3), lineWidth: 1)
                                    )
                            )
                            .contentShape(Circle())
                            .accessibilityLabel("Informes Guardados")
                    }
                    .buttonStyle(AppleButtonStyle())
                    
                    // Botón de configuración
                    Button(action: onSettingsTap) {
                        Image(systemName: "gearshape.fill")
                            .font(.title2)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color(.systemPink), Color(.systemPink).opacity(0.7)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .padding(12)
                            .background(
                                Circle()
                                    .fill(Color(.systemPink).opacity(0.1))
                                    .overlay(
                                        Circle()
                                            .stroke(Color(.systemPink).opacity(0.3), lineWidth: 1)
                                    )
                            )
                            .contentShape(Circle())
                            .accessibilityLabel("Configuración")
                    }
                    .buttonStyle(AppleButtonStyle())
                }
            }
            
            // App Icon and Title - Hermoso como antes
            VStack(spacing: 20) {
                // Ícono médico con efectos elegantes restaurados
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color(.systemPink).opacity(0.2), Color.clear],
                                center: .center,
                                startRadius: 10,
                                endRadius: 70
                            )
                        )
                        .frame(width: 120, height: 120)
                    
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color(.systemPink).opacity(0.1), Color(.systemPink).opacity(0.05)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 80, height: 80)
                        .overlay(
                            Circle()
                                .stroke(Color(.systemPink).opacity(0.3), lineWidth: 1)
                        )
                    
                    Image(systemName: "stethoscope.circle.fill")
                        .font(.system(size: 42, weight: .medium))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(.systemPink), Color(.systemPink).opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .symbolRenderingMode(.hierarchical)
                }
                .scaleEffect(headerAppeared ? 1.0 : 0.8)
                .opacity(headerAppeared ? 1.0 : 0.0)
                
                // Títulos modernos y elegantes
                VStack(spacing: 10) {
                    Text("Calculadora de Riesgo")
                        .font(.system(size: 34, weight: .black, design: .default))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color.primary, Color.primary.opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .multilineTextAlignment(.center)
                        .tracking(-0.5)
                    
                    Text("Evaluación Médica Especializada")
                        .font(.system(size: 18, weight: .medium, design: .default))
                        .foregroundColor(.secondary)
                        .opacity(0.9)
                        .multilineTextAlignment(.center)
                        .tracking(0.3)
                }
                .opacity(headerAppeared ? 1.0 : 0.0)
                .offset(y: headerAppeared ? 0 : 20)
            }
        }
        .animation(.easeOut(duration: 0.6), value: headerAppeared)
    }
}

// MARK: - Medical Evaluation Card Component

struct MedicalEvaluationCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    @Binding var appeared: Bool
    let delay: Double
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.3), Color.white.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: icon)
                        .font(.system(size: 24, weight: .medium))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color.white, Color.white.opacity(0.9)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .symbolRenderingMode(.hierarchical)
                }
                
                VStack(spacing: subtitle.isEmpty ? 0 : 4) {
                    Text(title)
                        .font(.system(size: subtitle.isEmpty ? 18 : 16, weight: .bold, design: .default))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .lineLimit(subtitle.isEmpty ? 3 : 2)
                        .minimumScaleFactor(0.8)
                    
                    if !subtitle.isEmpty {
                        Text(subtitle)
                            .font(.system(size: 15, weight: .semibold, design: .default))
                            .foregroundColor(.white.opacity(0.95))
                            .multilineTextAlignment(.center)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                }
                .padding(.horizontal, 8)
            }
            .frame(width: 150, height: 150)
            .background(
                // Gradientes coloridos hermosos restaurados
                LinearGradient(
                    colors: gradientColors(for: color),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .blur(radius: 0.5)
            )
            .clipShape(Circle())
            .overlay(
                Circle()
                    .stroke(Color.white.opacity(0.3), lineWidth: 2)
            )
            .shadow(color: color.opacity(0.2), radius: 15, x: 0, y: 8)
            .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 3)
            .scaleEffect(isPressed ? 0.96 : 1.0)
            .opacity(appeared ? 1.0 : 0.0)
            .offset(y: appeared ? 0 : 20)
            .animation(.easeOut(duration: 0.4).delay(delay), value: appeared)
            .animation(.easeInOut(duration: 0.15), value: isPressed)
        }
        .buttonStyle(PlainButtonStyle())
        .onTapGesture {
            // Subtle haptic feedback using sensory feedback
            #if os(iOS)
            let impactFeedback = UIImpactFeedbackGenerator(style: .light)
            impactFeedback.impactOccurred()
            #endif
            action()
        }
        .pressEvents {
            withAnimation(.easeInOut(duration: 0.15)) {
                isPressed = true
            }
        } onRelease: {
            withAnimation(.easeInOut(duration: 0.15)) {
                isPressed = false
            }
        }
        .accessibilityLabel("\(title), \(subtitle)")
        .accessibilityHint("Toca para abrir la evaluación")
    }
    
    // Función para crear gradientes hermosos específicos por color
    private func gradientColors(for systemColor: Color) -> [Color] {
        switch systemColor {
        case Color(.systemPink):
            return [
                Color(.systemPink).opacity(0.6),
                Color(.systemPink).opacity(0.4),
                Color(.systemPink).opacity(0.5)
            ]
        case Color(.systemPurple):
            return [
                Color(.systemPurple).opacity(0.5),
                Color(.systemPurple).opacity(0.3),
                Color(.systemBlue).opacity(0.4)
            ]
        case Color(.systemTeal):
            return [
                Color(.systemTeal).opacity(0.5),
                Color(.systemCyan).opacity(0.3),
                Color(.systemTeal).opacity(0.4)
            ]
        case Color(.systemGreen):
            return [
                Color(.systemMint).opacity(0.5),
                Color(.systemGreen).opacity(0.3),
                Color(.systemMint).opacity(0.4)
            ]
        default:
            return [
                systemColor.opacity(0.5),
                systemColor.opacity(0.3),
                systemColor.opacity(0.4)
            ]
        }
    }
}

// MARK: - Apple Button Style

struct AppleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1.0)
            .opacity(configuration.isPressed ? 0.7 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

// MARK: - Press Events View Modifier

extension View {
    func pressEvents(onPress: @escaping () -> Void, onRelease: @escaping () -> Void) -> some View {
        self.modifier(PressEventsModifier(onPress: onPress, onRelease: onRelease))
    }
}

struct PressEventsModifier: ViewModifier {
    let onPress: () -> Void
    let onRelease: () -> Void
    
    func body(content: Content) -> some View {
        content
            .simultaneousGesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in onPress() }
                    .onEnded { _ in onRelease() }
            )
    }
}

#Preview {
    ContentView()
        .environmentObject(AuthenticationManager())
        .modelContainer(for: [Usuario.self, ConfiguracionUsuario.self, Paciente.self], inMemory: true)
}