//
//  Calculadora_riesgo_abortoApp.swift
//  Calculadora riesgo aborto
//
//  Created by Jorge Vasquez rodriguez on 30/07/2025.
//

import SwiftUI
import SwiftData
import GoogleSignIn
// import FacebookCore // TEMPORALMENTE DESHABILITADO

@main
struct Calculadora_riesgo_abortoApp: App {
    @StateObject private var localizationManager = LocalizationManager.shared
    
    init() {
        // Configurar Google Sign-In
        if let clientId = Bundle.main.object(forInfoDictionaryKey: "GIDClientID") as? String {
            GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientId)
            print("🔧 Google Sign-In configurado con Client ID: \(clientId)")
        } else {
            print("⚠️ No se encontró GIDClientID en Info.plist")
        }
    }
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Usuario.self,
            ConfiguracionUsuario.self,
            Paciente.self,
            EvaluacionRiesgo.self,
            EvaluacionNoEmbarazada.self,
            EvaluacionEmbarazada.self,
            EvaluacionBetaHCG.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            MainAppView()
                .environmentObject(localizationManager)
                .environment(\.localization, localizationManager)
                .onOpenURL(perform: { url in
                    // Manejar URLs de Google Sign-In
                    GIDSignIn.sharedInstance.handle(url)
                    
                    // Manejar URLs de Facebook - TEMPORALMENTE DESHABILITADO
                    // ApplicationDelegate.shared.application(
                    //     UIApplication.shared,
                    //     open: url,
                    //     sourceApplication: nil,
                    //     annotation: [UIApplication.OpenURLOptionsKey.annotation]
                    // )
                    
                    #if DEBUG
                    print("URL recibida: \(url)")
                    #endif
                })
                .onAppear {
                    // Inicializar Facebook SDK - TEMPORALMENTE DESHABILITADO
                    // ApplicationDelegate.shared.application(
                    //     UIApplication.shared,
                    //     didFinishLaunchingWithOptions: [:]
                    // )
                }
        }
        .modelContainer(sharedModelContainer)
    }
}
