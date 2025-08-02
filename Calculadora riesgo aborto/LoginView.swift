//
//  LoginView.swift
//  Calculadora riesgo aborto
//
//  Created by Jorge Vasquez rodriguez on 31/07/2025.
//

import SwiftUI
import UIKit
import AuthenticationServices

struct LoginView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        ZStack {
            // Fondo rosado pálido con gradiente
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
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 40) {
                    Spacer(minLength: 60)
                    
                    // Header con logo y título
                    VStack(spacing: 20) {
                        // Icono principal con efecto glow
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color.pink.opacity(0.3),
                                            Color.pink.opacity(0.1)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 120, height: 120)
                                .blur(radius: 10)
                            
                            Image(systemName: "heart.text.square.fill")
                                .font(.system(size: 60, weight: .light))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [
                                            Color.pink.opacity(0.9),
                                            Color.pink.opacity(0.7)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                        
                        VStack(spacing: 8) {
                            Text("Calculadora de Riesgo")
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color.primary, Color.primary.opacity(0.8)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                            
                            Text("Evaluación Individualizada de Aborto")
                                .font(.system(size: 16, weight: .medium, design: .rounded))
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                    }
                    
                    // Descripción
                    VStack(spacing: 16) {
                        Text("Bienvenido")
                            .font(.system(size: 24, weight: .semibold, design: .rounded))
                            .foregroundColor(.primary)
                        
                        Text("Accede a la herramienta médica más avanzada para el cálculo de riesgo individualizado de aborto, basada en evidencia científica actualizada 2024.")
                            .font(.system(size: 16, weight: .regular, design: .rounded))
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .lineLimit(nil)
                            .padding(.horizontal, 20)
                    }
                    
                    // Botones de autenticación
                    VStack(spacing: 16) {
                        // Sign in with Apple (con fallback para simulador)
                        #if targetEnvironment(simulator)
                        // Simulación para el simulador
                        Button(action: {
                            print("🔥 BOTÓN APPLE PRESIONADO - Llamando a iniciarSesionConAppleSimulado()")
                            authManager.iniciarSesionConAppleSimulado()
                        }) {
                            HStack {
                                Image(systemName: "applelogo")
                                    .font(.title3)
                                    .foregroundColor(.white)
                                
                                Text("Continuar con Apple")
                                    .font(.system(size: 16, weight: .medium, design: .rounded))
                                    .foregroundColor(.white)
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.black)
                            .cornerRadius(25)
                            .shadow(color: Color.black.opacity(0.3), radius: 8, x: 0, y: 4)
                        }
                        .disabled(authManager.estaValidandoLogin)
                        .padding(.horizontal, 40)
                        #else
                        // Apple Sign-In real para dispositivos físicos
                        SignInWithAppleButton(
                            onRequest: { request in
                                request.requestedScopes = [.fullName, .email]
                            },
                            onCompletion: { result in
                                switch result {
                                case .success(let authorization):
                                    authManager.procesarAutenticacionApple(authorization)
                                case .failure(let error):
                                    authManager.manejarErrorAutenticacion(error)
                                }
                            }
                        )
                        .signInWithAppleButtonStyle(.black)
                        .frame(height: 50)
                        .cornerRadius(25)
                        .padding(.horizontal, 40)
                        #endif
                        
                        // Google Sign In
                        Button(action: {
                            print("🔥 BOTÓN GOOGLE PRESIONADO - Llamando a iniciarSesionConGoogle()")
                            authManager.iniciarSesionConGoogle()
                        }) {
                            HStack {
                                Image(systemName: "globe")
                                    .font(.title3)
                                    .foregroundColor(.white)
                                
                                Text("Continuar con Google")
                                    .font(.system(size: 16, weight: .medium, design: .rounded))
                                    .foregroundColor(.white)
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(
                                LinearGradient(
                                    colors: [Color.blue, Color.blue.opacity(0.8)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(25)
                            .shadow(color: Color.blue.opacity(0.3), radius: 8, x: 0, y: 4)
                        }
                        .disabled(authManager.estaValidandoLogin)
                        .padding(.horizontal, 40)
                        

                        

                    }
                    
                    // Footer
                    VStack(spacing: 8) {
                        Text("Al continuar, aceptas nuestros")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        HStack(spacing: 4) {
                            Text("Términos de Uso")
                                .font(.caption)
                                .foregroundColor(.pink)
                                .underline()
                            
                            Text("y")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            Text("Política de Privacidad")
                                .font(.caption)
                                .foregroundColor(.pink)
                                .underline()
                        }
                    }
                    .padding(.top, 20)
                    
                    Spacer(minLength: 40)
                }
            }
        }
        .onAppear {
            authManager.configurarModelContext(modelContext)
        }
        .overlay {
            if authManager.estaValidandoLogin {
                ZStack {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                    
                    VStack(spacing: 16) {
                        ProgressView()
                            .scaleEffect(1.2)
                            .tint(.pink)
                        
                        Text("Iniciando sesión...")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(.primary)
                    }
                    .padding(30)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.systemBackground))
                            .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                    )
                }
            }
        }
    }
    
    // MARK: - Botón "Próximamente"
    private func botonProximamente(titulo: String, icono: String, color: Color) -> some View {
        HStack {
            Image(systemName: icono)
                .font(.title2)
                .foregroundColor(color.opacity(0.6))
            
            Text(titulo)
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text("Próximamente")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.secondary.opacity(0.1))
                )
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemGray6))
                .opacity(0.5)
        )
        .disabled(true)
    }
}

#Preview {
    LoginView()
        .environmentObject(AuthenticationManager())
        .modelContainer(for: [Usuario.self, ConfiguracionUsuario.self, Paciente.self], inMemory: true)
}