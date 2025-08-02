//
//  MainAppView.swift
//  Calculadora riesgo aborto
//
//  Created by Jorge Vasquez rodriguez on 31/07/2025.
//

import SwiftUI
import SwiftData

struct MainAppView: View {
    @StateObject private var authManager = AuthenticationManager()
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        Group {
            if authManager.estaAutenticado {
                // Usuario autenticado - mostrar app principal
                ContentView()
                    .environmentObject(authManager)
            } else {
                // Usuario no autenticado - mostrar login
                LoginView()
                    .environmentObject(authManager)
            }
        }
        .onAppear {
            authManager.configurarModelContext(modelContext)
        }
        .animation(.easeInOut(duration: 0.5), value: authManager.estaAutenticado)
    }
}

#Preview {
    MainAppView()
        .modelContainer(for: [Usuario.self, ConfiguracionUsuario.self, Paciente.self], inMemory: true)
        .environmentObject(AuthenticationManager())
}
