//
//  ConfiguracionView.swift
//  Calculadora riesgo aborto
//
//  Created by Jorge Vasquez rodriguez on 31/07/2025.
//

import SwiftUI
import UIKit

struct ConfiguracionView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var authManager: AuthenticationManager
    @EnvironmentObject var localizationManager: LocalizationManager
    @AppStorage("modoOscuroPreferencia") private var modoOscuroPreferencia = "automatico" // "automatico", "claro", "oscuro"
    @AppStorage("mostrarUnidadesMedicas") private var mostrarUnidadesMedicasToggle = true
    @AppStorage("sonidosFeedback") private var sonidosFeedback = true
    @AppStorage("calcularAutomaticamente") private var calcularAutomaticamente = false
    @State private var mostrarAlertaCerrarSesion = false
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.openURL) private var openURL
    
    // MARK: - Apple Design System States
    @State private var headerAppeared = false
    @State private var sectionsAppeared = false
    @Namespace private var animationNamespace
    
    // Estados para pantallas legales
    @State private var mostrarPoliticaPrivacidad = false
    @State private var mostrarTerminosServicio = false
    @State private var mostrarAvisoMedico = false
    
    private var idiomas: [String: String] {
        ["es": "spanish".localized, "en": "english".localized]
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Elegant background gradient
                LinearGradient(
                    colors: [
                        Color(.systemPink).opacity(0.08),
                        Color(.systemPurple).opacity(0.06),
                        Color(.systemIndigo).opacity(0.08),
                        Color(.systemBlue).opacity(0.05),
                        Color(.systemPink).opacity(0.07)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header with animation
                        AppleStyleConfigHeader(
                            headerAppeared: $headerAppeared,
                            usuario: authManager.usuarioActual
                        ) {
                            dismiss()
                        }
                        
                        VStack(spacing: 20) {
                            // Perfil de Usuario
                            AppleStyleMedicalSectionConfig(
                                title: "user_profile".localized,
                                icon: "person.crop.circle.fill",
                                color: Color(.systemPink),
                                appeared: $sectionsAppeared,
                                delay: 0.1
                            ) {
                                AppleStyleUserProfileCard(usuario: authManager.usuarioActual)
                                .onAppear {
                                    print("🔍 [ConfigView] Usuario actual: \(String(describing: authManager.usuarioActual))")
                                    print("🔍 [ConfigView] Está autenticado: \(authManager.estaAutenticado)")
                                }
                            }
                            
                            // Apariencia e Idioma
                            AppleStyleMedicalSectionConfig(
                                title: "appearance_language".localized,
                                icon: "paintpalette.fill",
                                color: Color(.systemIndigo),
                                appeared: $sectionsAppeared,
                                delay: 0.2
                            ) {
                                VStack(spacing: 16) {
                                    AppleStylePickerConfig(
                                        title: "dark_mode".localized,
                                        subtitle: "dark_mode_subtitle".localized,
                                        icon: "moon.fill",
                                        iconColor: Color(.systemIndigo),
                                        selection: $modoOscuroPreferencia,
                                        options: [
                                            "automatico": "automatic".localized,
                                            "claro": "light_mode".localized,
                                            "oscuro": "dark_mode_only".localized
                                        ]
                                    )
                                    
                                    AppleStylePickerConfig(
                                        title: "language".localized,
                                        subtitle: "language_subtitle".localized,
                                        icon: "globe",
                                        iconColor: Color(.systemGreen),
                                        selection: Binding(
                                            get: { localizationManager.currentLanguage },
                                            set: { localizationManager.currentLanguage = $0 }
                                        ),
                                        options: idiomas
                                    )
                                }
                            }
                            
                            // Configuración Médica
                            AppleStyleMedicalSectionConfig(
                                title: "medical_configuration".localized,
                                icon: "stethoscope",
                                color: Color(.systemGreen),
                                appeared: $sectionsAppeared,
                                delay: 0.3
                            ) {
                                VStack(spacing: 16) {
                                    AppleStyleToggleConfig(
                                        title: "medical_units".localized,
                                        subtitle: "medical_units_subtitle".localized,
                                        icon: "ruler.fill",
                                        iconColor: Color(.systemOrange),
                                        isOn: $mostrarUnidadesMedicasToggle
                                    )
                                    
                                    AppleStyleToggleConfig(
                                        title: "automatic_calculation".localized,
                                        subtitle: "automatic_calculation_subtitle".localized,
                                        icon: "function",
                                        iconColor: Color(.systemTeal),
                                        isOn: $calcularAutomaticamente
                                    )
                                }
                            }
                            
                            // Sonidos y Feedback
                            AppleStyleMedicalSectionConfig(
                                title: "sounds_feedback".localized,
                                icon: "speaker.wave.2.fill",
                                color: Color(.systemOrange),
                                appeared: $sectionsAppeared,
                                delay: 0.4
                            ) {
                                AppleStyleToggleConfig(
                                    title: "feedback_sounds".localized,
                                    subtitle: "feedback_sounds_subtitle".localized,
                                    icon: "speaker.wave.2.fill",
                                    iconColor: Color(.systemOrange),
                                    isOn: $sonidosFeedback
                                )
                            }
                            
                            // Compartir en Redes Sociales
                            AppleStyleMedicalSectionConfig(
                                title: "social_sharing".localized,
                                icon: "heart.fill",
                                color: Color(.systemPink),
                                appeared: $sectionsAppeared,
                                delay: 0.5
                            ) {
                                VStack(spacing: 12) {
                                    HStack(spacing: 12) {
                                        AppleStyleSocialButtonConfig(
                                            title: "whatsapp".localized,
                                            platform: .whatsapp
                                        ) {
                                            compartirEnWhatsApp()
                                        }
                                        
                                        AppleStyleSocialButtonConfig(
                                            title: "facebook".localized,
                                            platform: .facebook
                                        ) {
                                            compartirEnFacebook()
                                        }
                                    }
                                    
                                    HStack(spacing: 12) {
                                        AppleStyleSocialButtonConfig(
                                            title: "instagram".localized,
                                            platform: .instagram
                                        ) {
                                            compartirEnInstagram()
                                        }
                                        
                                        AppleStyleSocialButtonConfig(
                                            title: "tiktok".localized,
                                            platform: .tiktok
                                        ) {
                                            compartirEnTikTok()
                                        }
                                    }
                                }
                            }
                            
                            // Información
                            AppleStyleMedicalSectionConfig(
                                title: "information".localized,
                                icon: "info.circle.fill",
                                color: Color(.systemGray),
                                appeared: $sectionsAppeared,
                                delay: 0.6
                            ) {
                                VStack(spacing: 12) {
                                    AppleStyleInfoRowConfig(
                                        title: "version".localized,
                                        value: "app_version".localized,
                                        icon: "info.circle.fill"
                                    )
                                    
                                    Divider()
                                        .padding(.vertical, 4)
                                    
                                    AppleStyleActionButtonConfig(
                                        title: "technical_support".localized,
                                        subtitle: "technical_support_subtitle".localized,
                                        icon: "questionmark.circle.fill",
                                        iconColor: Color(.systemTeal)
                                    ) {
                                        abrirSoporteTecnico()
                                    }
                                    
                                    Divider()
                                        .padding(.vertical, 4)
                                    
                                    AppleStyleActionButtonConfig(
                                        title: "TikTok Dr. Jorge",
                                        subtitle: "@fertilidadrjorgevasquez",
                                        icon: "play.rectangle.fill",
                                        iconColor: Color(.black)
                                    ) {
                                        abrirTikTokDrJorge()
                                    }
                                    
                                    AppleStyleActionButtonConfig(
                                        title: "Todas mis Redes Sociales",
                                        subtitle: "Linktree - Dr. Jorge Vásquez",
                                        icon: "link.circle.fill",
                                        iconColor: Color(.systemGreen)
                                    ) {
                                        abrirLinktreeDrJorge()
                                    }
                                }
                            }
                            
                            // MARK: - Sección Legal
                            AppleStyleMedicalSection(
                                title: "legal_section".localized,
                                icon: "doc.text.fill",
                                color: Color(.systemIndigo),
                                appeared: $headerAppeared,
                                delay: 0.8
                            ) {
                                VStack(spacing: 12) {
                                    AppleStyleActionButtonConfig(
                                        title: "privacy_policy".localized,
                                        subtitle: "privacy_policy_subtitle".localized,
                                        icon: "hand.raised.fill",
                                        iconColor: Color(.systemIndigo)
                                    ) {
                                        abrirPoliticaPrivacidad()
                                    }
                                    
                                    Divider()
                                        .padding(.vertical, 4)
                                    
                                    AppleStyleActionButtonConfig(
                                        title: "terms_of_service".localized,
                                        subtitle: "terms_of_service_subtitle".localized,
                                        icon: "doc.plaintext.fill",
                                        iconColor: Color(.systemIndigo)
                                    ) {
                                        abrirTerminosServicio()
                                    }
                                    
                                    Divider()
                                        .padding(.vertical, 4)
                                    
                                    AppleStyleActionButtonConfig(
                                        title: "medical_disclaimer".localized,
                                        subtitle: "medical_disclaimer_subtitle".localized,
                                        icon: "exclamationmark.triangle.fill",
                                        iconColor: Color(.systemOrange)
                                    ) {
                                        abrirDisclaimerMedico()
                                    }
                                }
                            }
                            
                            // Botón de Cerrar Sesión (sin sección)
                            AppleStyleActionButtonConfig(
                                title: "logout".localized,
                                subtitle: "sign_out_confirmation".localized,
                                icon: "rectangle.portrait.and.arrow.right.fill",
                                iconColor: Color(.systemRed),
                                isDestructive: true
                            ) {
                                mostrarAlertaCerrarSesion = true
                            }
                            .padding(.horizontal)
                            .padding(.top, 20)
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 40)
                    }
                }
                    }
        .navigationBarHidden(true)
        .preferredColorScheme(
            modoOscuroPreferencia == "automatico" ? nil :
            modoOscuroPreferencia == "oscuro" ? .dark : .light
        )
        .onAppear {
            playEntranceAnimations()
            }
        }
        .alert("logout_alert_title".localized, isPresented: $mostrarAlertaCerrarSesion) {
            Button("logout_cancel".localized, role: .cancel) { }
            Button("logout_confirm".localized, role: .destructive) {
                authManager.cerrarSesion()
                dismiss()
            }
        } message: {
            Text("logout_alert_message".localized)
        }
        .sheet(isPresented: $mostrarPoliticaPrivacidad) {
            PoliticaPrivacidadView()
        }
        .sheet(isPresented: $mostrarTerminosServicio) {
            TerminosServicioView()
        }
        .sheet(isPresented: $mostrarAvisoMedico) {
            AvisoMedicoView()
        }
    }
    
    // MARK: - Funciones
    private func playEntranceAnimations() {
        withAnimation(.spring(response: 0.8, dampingFraction: 0.8)) {
            headerAppeared = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                sectionsAppeared = true
            }
        }
    }
    
    private func compartirEnWhatsApp() {
        let mensaje = "🩺 ¡Descubre la Calculadora de Riesgo de Aborto!\n\nUna herramienta médica profesional desarrollada por el Dr. Jorge Vásquez.\n\n✨ Características:\n• Análisis Beta hCG\n• Pronóstico de viabilidad\n• Evaluación completa de riesgos\n• Interfaz profesional\n\n¡Perfecta para profesionales de la salud!"
        
        // Usar UIActivityViewController para compartir
        compartirConActividad(mensaje: mensaje, plataforma: "WhatsApp")
    }
    
    private func compartirEnFacebook() {
        let mensaje = "🩺 Calculadora de Riesgo de Aborto - Herramienta médica profesional desarrollada por el Dr. Jorge Vásquez. ¡Perfecta para profesionales de la salud! ✨"
        compartirConActividad(mensaje: mensaje, plataforma: "Facebook")
    }
    
    private func compartirEnInstagram() {
        let mensaje = "🩺 Calculadora de Riesgo de Aborto\n\nHerramienta médica profesional del Dr. Jorge Vásquez\n\n✨ Perfecta para profesionales de la salud!"
        compartirConActividad(mensaje: mensaje, plataforma: "Instagram")
    }
    
    private func compartirEnTikTok() {
        let mensaje = "🩺 Calculadora médica profesional del Dr. Jorge Vásquez ✨\n\n#MedicinaDigital #SaludProfesional #TecnologiaMedica"
        compartirConActividad(mensaje: mensaje, plataforma: "TikTok")
    }
    
    // Función universal para compartir con UIActivityViewController
    private func compartirConActividad(mensaje: String, plataforma: String) {
        DispatchQueue.main.async {
            guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                  let window = windowScene.windows.first else {
                print("❌ No se pudo encontrar la ventana")
                return
            }
            
            // Buscar el rootViewController más profundo
            var rootViewController = window.rootViewController
            while let presentedViewController = rootViewController?.presentedViewController {
                rootViewController = presentedViewController
            }
            
            guard let presenter = rootViewController else {
                print("❌ No se pudo encontrar el rootViewController")
                return
            }
            
            let activityViewController = UIActivityViewController(
                activityItems: [mensaje],
                applicationActivities: nil
            )
            
            // Configurar para iPad
            if let popover = activityViewController.popoverPresentationController {
                popover.sourceView = window
                popover.sourceRect = CGRect(x: window.bounds.midX, y: window.bounds.midY, width: 0, height: 0)
                popover.permittedArrowDirections = []
            }
            
            // Personalizar título
            activityViewController.setValue("Compartir en \(plataforma)", forKey: "subject")
            
            print("✅ Presentando ActivityViewController para \(plataforma)")
            presenter.present(activityViewController, animated: true) {
                print("✅ ActivityViewController presentado exitosamente")
            }
        }
    }
    
    private func abrirSoporteTecnico() {
        let email = "minomoreno86@gmail.com"
        let subject = "Soporte Técnico - Calculadora Riesgo Aborto"
        
        // Primero intentar abrir Mail
        if let mailURL = URL(string: "mailto:\(email)?subject=\(subject.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")") {
            print("🔧 Intentando abrir Mail con: \(mailURL)")
            openURL(mailURL) { accepted in
                if !accepted {
                    print("❌ No se pudo abrir Mail, intentando método alternativo")
                    // Fallback: copiar email al portapapeles y mostrar alerta
                    UIPasteboard.general.string = email
                    // Aquí podrías mostrar una alerta al usuario
                }
            }
        }
    }
    
    private func abrirTikTokDrJorge() {
        if let url = URL(string: "https://www.tiktok.com/@fertilidadrjorgevasquez") {
            openURL(url)
        }
    }
    
    private func abrirLinktreeDrJorge() {
        if let url = URL(string: "https://linktr.ee/drjorgevazquez") {
            openURL(url)
        }
    }
    
    // MARK: - Funciones Legales
    private func abrirPoliticaPrivacidad() {
        mostrarPoliticaPrivacidad = true
    }
    
    private func abrirTerminosServicio() {
        mostrarTerminosServicio = true
    }
    
    private func abrirDisclaimerMedico() {
        mostrarAvisoMedico = true
    }
}

// MARK: - Configuration View Components

// MARK: - Apple Style Components for Configuration

struct AppleStyleConfigHeader: View {
    @Binding var headerAppeared: Bool
    let usuario: Usuario?
    let onClose: () -> Void
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                Text("Configuración")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                
                Text("Personaliza tu experiencia médica")
                    .font(.system(size: 17, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                    
                        Spacer()
            
            Button(action: onClose) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 30))
                    .foregroundColor(Color(UIColor.systemGray3))
                    .background(Color(UIColor.systemBackground))
                    .clipShape(Circle())
            }
            .buttonStyle(AppleButtonStyle())
        }
        .padding(.horizontal)
        .padding(.top, 20)
        .opacity(headerAppeared ? 1.0 : 0.0)
        .offset(y: headerAppeared ? 0 : -50)
        .animation(.spring(response: 0.8, dampingFraction: 0.8), value: headerAppeared)
    }
}

struct AppleStyleMedicalSectionConfig<Content: View>: View {
    let title: String
    let icon: String
    let color: Color
    @Binding var appeared: Bool
    let delay: Double
    let content: () -> Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(color)
                    .frame(width: 32, height: 32)
                    .background(color.opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                
                Text(title)
                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                    .foregroundColor(.primary)
                
                            Spacer()
            }
            
            content()
        }
        .padding(20)
.background(Color(UIColor.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 2)
        .opacity(appeared ? 1.0 : 0.0)
        .offset(y: appeared ? 0 : 30)
        .animation(.spring(response: 0.7, dampingFraction: 0.8).delay(delay), value: appeared)
    }
}

struct AppleStyleUserProfileCard: View {
    let usuario: Usuario?
    
    var body: some View {
        HStack(spacing: 16) {
            // Avatar
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        colors: [Color(.systemPink), Color(.systemPurple)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 56, height: 56)
                
                Image(systemName: "person.fill")
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(usuario?.nombre ?? "Cargando usuario...")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text(usuario?.email ?? "")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.secondary)
                
                if let usuario = usuario {
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.shield.fill")
                            .font(.system(size: 12))
                            .foregroundColor(Color(.systemGreen))
                        
                        Text("Autenticado con \(usuario.proveedorAuth.capitalized)")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Color(.systemGreen))
                    }
                } else {
                    HStack(spacing: 4) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 12))
                            .foregroundColor(Color(.systemOrange))
                        
                        Text("Cargando información de usuario...")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Color(.systemOrange))
                    }
                }
            }
            
                            Spacer()
        }
        .padding(16)
        .background(Color(UIColor.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct AppleStyleToggleConfig: View {
    let title: String
    let subtitle: String
    let icon: String
    let iconColor: Color
    @Binding var isOn: Bool
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(iconColor)
                .frame(width: 32, height: 32)
                .background(iconColor.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.primary)
                
                Text(subtitle)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundColor(.secondary)
            }
            
                            Spacer()
            
            Toggle("", isOn: $isOn)
                .tint(Color(.systemPink))
        }
        .padding(.vertical, 4)
    }
}

struct AppleStylePickerConfig: View {
    let title: String
    let subtitle: String
    let icon: String
    let iconColor: Color
    @Binding var selection: String
    let options: [String: String]
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(iconColor)
                .frame(width: 32, height: 32)
                .background(iconColor.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.primary)
                
                Text(subtitle)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Picker(title, selection: $selection) {
                ForEach(options.keys.sorted(), id: \.self) { key in
                    Text(options[key]!).tag(key)
                }
            }
            .pickerStyle(.menu)
            .tint(Color(.systemPink))
        }
        .padding(.vertical, 4)
    }
}

struct AppleStyleActionButtonConfig: View {
    let title: String
    let subtitle: String
    let icon: String
    let iconColor: Color
    var isDestructive: Bool = false
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(iconColor)
                    .frame(width: 32, height: 32)
                    .background(iconColor.opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(isDestructive ? Color(.systemRed) : .primary)
                    
                    Text(subtitle)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.secondary)
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(AppleButtonStyle())
    }
}

struct AppleStyleInfoRowConfig: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color(.systemGray))
                .frame(width: 24, height: 24)
            
            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.primary)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 15, weight: .regular))
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 2)
    }
}

struct AppleStyleSocialButtonConfig: View {
    let title: String
    let platform: SocialPlatform
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    // Fondo con gradiente específico de cada plataforma
                LinearGradient(
                        colors: platform.gradientColors,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                    .frame(width: 44, height: 44)
                    .clipShape(RoundedRectangle(cornerRadius: platform.cornerRadius))
                    
                    // Icono personalizado o SF Symbol
                    if platform == .whatsapp {
                        // Icono de WhatsApp más auténtico
                        ZStack {
                            Circle()
                                .fill(Color.white.opacity(0.2))
                                .frame(width: 28, height: 28)
                            
                            Image(systemName: "message.fill")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)
                        }
                    } else if platform == .facebook {
                        // F de Facebook más característica
                        Text("f")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    } else if platform == .instagram {
                        // Cámara estilizada para Instagram
                        ZStack {
                            RoundedRectangle(cornerRadius: 6)
                                .stroke(Color.white, lineWidth: 2)
                                .frame(width: 20, height: 16)
                            
                            Circle()
                                .stroke(Color.white, lineWidth: 2)
                                .frame(width: 10, height: 10)
                            
                            Circle()
                                .fill(Color.white)
                                .frame(width: 2, height: 2)
                                .offset(x: 6, y: -6)
                        }
                    } else if platform == .tiktok {
                        // Nota musical característica de TikTok
                        ZStack {
                            Image(systemName: "music.note")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                                .offset(x: -2, y: 0)
                            
                            Image(systemName: "music.note")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white.opacity(0.8))
                                .offset(x: 2, y: -2)
                        }
                    } else {
                        // Fallback para otros casos
                        Image(systemName: platform.iconName)
                            .font(.system(size: platform.iconSize, weight: .semibold))
                            .foregroundColor(.white)
                    }
                }
                .shadow(color: platform.gradientColors[0].opacity(0.3), radius: 4, x: 0, y: 2)
                
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.primary)
            }
        }
        .buttonStyle(AppleButtonStyle())
        .frame(maxWidth: .infinity)
    }
}

enum SocialPlatform {
    case whatsapp, facebook, instagram, tiktok
    
    var iconName: String {
        switch self {
        case .whatsapp: return "phone.bubble.left.fill"
        case .facebook: return "f.circle.fill"
        case .instagram: return "camera.macro.circle.fill"
        case .tiktok: return "music.note.tv.fill"
        }
    }
    
    var iconSize: CGFloat {
        switch self {
        case .whatsapp: return 20
        case .facebook: return 24
        case .instagram: return 22
        case .tiktok: return 20
        }
    }
    
    var gradientColors: [Color] {
        switch self {
        case .whatsapp:
            return [Color(red: 0.15, green: 0.68, blue: 0.38), Color(red: 0.12, green: 0.55, blue: 0.30)]
        case .facebook:
            return [Color(red: 0.23, green: 0.35, blue: 0.60), Color(red: 0.18, green: 0.28, blue: 0.48)]
        case .instagram:
            return [Color(red: 0.83, green: 0.24, blue: 0.55), Color(red: 0.95, green: 0.39, blue: 0.19), Color(red: 0.99, green: 0.81, blue: 0.08)]
        case .tiktok:
            return [Color(red: 0.10, green: 0.10, blue: 0.10), Color(red: 0.25, green: 0.25, blue: 0.25)]
        }
    }
    
    var cornerRadius: CGFloat {
        switch self {
        case .whatsapp: return 12
        case .facebook: return 12
        case .instagram: return 12
        case .tiktok: return 12
        }
    }
}

#Preview {
    ConfiguracionView()
        .environmentObject(AuthenticationManager())
}