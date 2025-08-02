//
//  LocalizationManager.swift
//  Calculadora riesgo aborto
//
//  Created by Jorge Vasquez rodriguez on 01/08/2025.
//

import SwiftUI
import Foundation

class LocalizationManager: ObservableObject {
    @Published var currentLanguage: String = UserDefaults.standard.string(forKey: "idiomaSeleccionado") ?? "es" {
        didSet {
            UserDefaults.standard.set(currentLanguage, forKey: "idiomaSeleccionado")
        }
    }
    
    static let shared = LocalizationManager()
    
    private init() {}
    
    func localizedString(for key: String) -> String {
        return strings[currentLanguage]?[key] ?? strings["es"]?[key] ?? key
    }
    
    // MARK: - Strings Dictionary
    private let strings: [String: [String: String]] = [
        "es": [
            // MARK: - General
            "app_title": "Calculadora Riesgo Aborto",
            "welcome": "Bienvenido",
            "continue": "Continuar",
            "cancel": "Cancelar",
            "close": "Cerrar",
            "save": "Guardar",
            "delete": "Eliminar",
            "edit": "Editar",
            "done": "Hecho",
            "loading": "Cargando...",
            "error": "Error",
            "success": "Éxito",
            "back": "Atrás",
            "next": "Siguiente",
            "previous": "Anterior",
            "confirm": "Confirmar",
            "search": "Buscar",
            "settings": "Configuración",
            "help": "Ayuda",
            "about": "Acerca de",
            "version": "Versión",
            "contact": "Contacto",
            
            // MARK: - Main Menu
            "main_menu_title": "Herramientas Médicas",
            "main_menu_subtitle": "Selecciona la evaluación que deseas realizar",
            "beta_hcg_title": "Beta hCG",
            "beta_hcg_subtitle": "Análisis de niveles hormonales",
            "good_prognosis_title": "Buen Pronóstico",
            "good_prognosis_subtitle": "Evaluación de viabilidad",
            "pregnant_evaluation_title": "Embarazada",
            "pregnant_evaluation_subtitle": "Evaluación completa",
            "non_pregnant_evaluation_title": "No Embarazada",
            "non_pregnant_evaluation_subtitle": "Análisis de riesgo",
            
            // MARK: - Configuration
            "configuration_title": "Configuración",
            "configuration_subtitle": "Personaliza tu experiencia médica",
            "user_profile": "Perfil de Usuario",
            "appearance_language": "Apariencia e Idioma",
            "medical_configuration": "Configuración Médica",
            "sounds_feedback": "Sonidos y Feedback",
            "social_sharing": "Compartir en Redes Sociales",
            "information": "Información",
            "logout": "Cerrar Sesión",
            
            // MARK: - Appearance & Language
            "dark_mode": "Modo Oscuro",
            "dark_mode_subtitle": "Selecciona el tema de la aplicación",
            "automatic": "Automático",
            "light_mode": "Claro",
            "dark_mode_only": "Oscuro",
            "language": "Idioma",
            "language_subtitle": "Selecciona el idioma de la aplicación",
            "spanish": "Español",
            "english": "English",
            
            // MARK: - Medical Configuration
            "medical_units": "Unidades Médicas",
            "medical_units_subtitle": "Sistema de medidas preferido",
            "automatic_calculation": "Cálculo Automático",
            "automatic_calculation_subtitle": "Cálculos automáticos al cambiar valores",
            
            // MARK: - Sounds & Feedback
            "feedback_sounds": "Sonidos de Feedback",
            "feedback_sounds_subtitle": "Confirmación auditiva de acciones",
            
            // MARK: - Social Sharing
            "whatsapp": "WhatsApp",
            "facebook": "Facebook",
            "instagram": "Instagram",
            "tiktok": "TikTok",
            
            // MARK: - Information
            "app_version": "1.0.0",
            "technical_support": "Soporte Técnico",
            "technical_support_subtitle": "Contacta para ayuda técnica",
            
            // MARK: - Legal
            "legal_section": "Legal",
            "privacy_policy": "Política de Privacidad",
            "privacy_policy_subtitle": "Cómo protegemos tus datos",
            "terms_of_service": "Términos de Servicio",
            "terms_of_service_subtitle": "Condiciones de uso de la app",
            "medical_disclaimer": "Aviso Médico",
            "medical_disclaimer_subtitle": "Limitaciones y responsabilidades",
            
            // MARK: - Beta hCG
            "beta_hcg_calculator": "Calculadora Beta hCG",
            "basic_information": "Información Básica",
            "measurement_method": "Método de Cálculo",
            "weeks_gestation": "Semanas de gestación",
            "weeks_gestation_placeholder": "Ingresa las semanas",
            "last_period_date": "Fecha de Última Regla (FUR)",
            "beta_values": "Valores Beta hCG",
            "first_value": "Primer valor",
            "first_value_placeholder": "Primer valor hCG",
            "first_date": "Primera fecha",
            "second_value": "Segundo valor",
            "second_value_placeholder": "Segundo valor hCG",
            "second_date": "Segunda fecha",
            "calculate_interpretation": "Calcular Interpretación",
            "share_pdf": "Compartir PDF",
            "go_to_good_prognosis": "Ir a Buen Pronóstico",
            
            // MARK: - Good Prognosis
            "good_prognosis_calculator": "Calculadora Buen Pronóstico",
            "maternal_age": "Edad materna",
            "maternal_age_placeholder": "Ingresa la edad",
            "maternal_age_unit": "años",
            "first_pregnancy": "Primer embarazo",
            "first_pregnancy_subtitle": "¿Es el primer embarazo?",
            "previous_abortions": "Abortos previos",
            "previous_abortions_placeholder": "Número de abortos",
            "previous_abortions_unit": "abortos",
            "laboratory_tests": "Exámenes de Laboratorio",
            "beta_hcg_level": "Nivel Beta hCG",
            "beta_hcg_placeholder": "Valor Beta hCG",
            "beta_hcg_unit": "mUI/mL",
            "progesterone": "Progesterona",
            "progesterone_placeholder": "Valor progesterona",
            "progesterone_unit": "ng/mL",
            "ultrasound": "Ecografía",
            "ultrasound_performed": "Ecografía realizada",
            "ultrasound_performed_subtitle": "¿Se realizó ecografía?",
            "gestational_sac": "Saco gestacional",
            "gestational_sac_subtitle": "¿Saco gestacional visible?",
            "embryo_visible": "Embrión visible",
            "embryo_visible_subtitle": "¿Embrión claramente visible?",
            "cardiac_activity": "Actividad cardíaca",
            "cardiac_activity_subtitle": "¿Actividad cardíaca presente?",
            "heart_rate": "Frecuencia cardíaca",
            "heart_rate_placeholder": "Latidos por minuto",
            "heart_rate_unit": "lpm",
            "calculate_prognosis": "Calcular Pronóstico",
            
            // MARK: - Authentication
            "sign_in": "Iniciar Sesión",
            "sign_out": "Cerrar Sesión",
            "sign_out_confirmation": "¿Estás seguro que deseas cerrar sesión?",
            "authenticated_with": "Autenticado con",
            
            // MARK: - Alerts & Messages
            "logout_alert_title": "Cerrar Sesión",
            "logout_alert_message": "¿Estás seguro que deseas cerrar sesión?",
            "logout_confirm": "Cerrar Sesión",
            "logout_cancel": "Cancelar",
            
            // MARK: - Units
            "years": "años",
            "weeks": "semanas",
            "days": "días",
            "hours": "horas",
            "minutes": "minutos",
            "ml": "mL",
            "ng": "ng",
            "mui": "mUI",
            "bpm": "lpm"
        ],
        
        "en": [
            // MARK: - General
            "app_title": "Abortion Risk Calculator",
            "welcome": "Welcome",
            "continue": "Continue",
            "cancel": "Cancel",
            "close": "Close",
            "save": "Save",
            "delete": "Delete",
            "edit": "Edit",
            "done": "Done",
            "loading": "Loading...",
            "error": "Error",
            "success": "Success",
            "back": "Back",
            "next": "Next",
            "previous": "Previous",
            "confirm": "Confirm",
            "search": "Search",
            "settings": "Settings",
            "help": "Help",
            "about": "About",
            "version": "Version",
            "contact": "Contact",
            
            // MARK: - Main Menu
            "main_menu_title": "Medical Tools",
            "main_menu_subtitle": "Select the evaluation you want to perform",
            "beta_hcg_title": "Beta hCG",
            "beta_hcg_subtitle": "Hormonal level analysis",
            "good_prognosis_title": "Good Prognosis",
            "good_prognosis_subtitle": "Viability assessment",
            "pregnant_evaluation_title": "Pregnant",
            "pregnant_evaluation_subtitle": "Complete evaluation",
            "non_pregnant_evaluation_title": "Non-Pregnant",
            "non_pregnant_evaluation_subtitle": "Risk analysis",
            
            // MARK: - Configuration
            "configuration_title": "Settings",
            "configuration_subtitle": "Customize your medical experience",
            "user_profile": "User Profile",
            "appearance_language": "Appearance & Language",
            "medical_configuration": "Medical Configuration",
            "sounds_feedback": "Sounds & Feedback",
            "social_sharing": "Social Media Sharing",
            "information": "Information",
            "logout": "Sign Out",
            
            // MARK: - Appearance & Language
            "dark_mode": "Dark Mode",
            "dark_mode_subtitle": "Select app theme",
            "automatic": "Automatic",
            "light_mode": "Light",
            "dark_mode_only": "Dark",
            "language": "Language",
            "language_subtitle": "Select application language",
            "spanish": "Español",
            "english": "English",
            
            // MARK: - Medical Configuration
            "medical_units": "Medical Units",
            "medical_units_subtitle": "Preferred measurement system",
            "automatic_calculation": "Automatic Calculation",
            "automatic_calculation_subtitle": "Automatic calculations when values change",
            
            // MARK: - Sounds & Feedback
            "feedback_sounds": "Feedback Sounds",
            "feedback_sounds_subtitle": "Audio confirmation of actions",
            
            // MARK: - Social Sharing
            "whatsapp": "WhatsApp",
            "facebook": "Facebook",
            "instagram": "Instagram",
            "tiktok": "TikTok",
            
            // MARK: - Information
            "app_version": "1.0.0",
            "technical_support": "Technical Support",
            "technical_support_subtitle": "Contact for technical help",
            
            // MARK: - Legal
            "legal_section": "Legal",
            "privacy_policy": "Privacy Policy",
            "privacy_policy_subtitle": "How we protect your data",
            "terms_of_service": "Terms of Service",
            "terms_of_service_subtitle": "App usage conditions",
            "medical_disclaimer": "Medical Disclaimer",
            "medical_disclaimer_subtitle": "Limitations and responsibilities",
            
            // MARK: - Beta hCG
            "beta_hcg_calculator": "Beta hCG Calculator",
            "basic_information": "Basic Information",
            "measurement_method": "Calculation Method",
            "weeks_gestation": "Weeks of gestation",
            "weeks_gestation_placeholder": "Enter weeks",
            "last_period_date": "Last Menstrual Period (LMP)",
            "beta_values": "Beta hCG Values",
            "first_value": "First value",
            "first_value_placeholder": "First hCG value",
            "first_date": "First date",
            "second_value": "Second value",
            "second_value_placeholder": "Second hCG value",
            "second_date": "Second date",
            "calculate_interpretation": "Calculate Interpretation",
            "share_pdf": "Share PDF",
            "go_to_good_prognosis": "Go to Good Prognosis",
            
            // MARK: - Good Prognosis
            "good_prognosis_calculator": "Good Prognosis Calculator",
            "maternal_age": "Maternal age",
            "maternal_age_placeholder": "Enter age",
            "maternal_age_unit": "years",
            "first_pregnancy": "First pregnancy",
            "first_pregnancy_subtitle": "Is this the first pregnancy?",
            "previous_abortions": "Previous abortions",
            "previous_abortions_placeholder": "Number of abortions",
            "previous_abortions_unit": "abortions",
            "laboratory_tests": "Laboratory Tests",
            "beta_hcg_level": "Beta hCG Level",
            "beta_hcg_placeholder": "Beta hCG value",
            "beta_hcg_unit": "mIU/mL",
            "progesterone": "Progesterone",
            "progesterone_placeholder": "Progesterone value",
            "progesterone_unit": "ng/mL",
            "ultrasound": "Ultrasound",
            "ultrasound_performed": "Ultrasound performed",
            "ultrasound_performed_subtitle": "Was ultrasound performed?",
            "gestational_sac": "Gestational sac",
            "gestational_sac_subtitle": "Is gestational sac visible?",
            "embryo_visible": "Embryo visible",
            "embryo_visible_subtitle": "Is embryo clearly visible?",
            "cardiac_activity": "Cardiac activity",
            "cardiac_activity_subtitle": "Is cardiac activity present?",
            "heart_rate": "Heart rate",
            "heart_rate_placeholder": "Beats per minute",
            "heart_rate_unit": "bpm",
            "calculate_prognosis": "Calculate Prognosis",
            
            // MARK: - Authentication
            "sign_in": "Sign In",
            "sign_out": "Sign Out",
            "sign_out_confirmation": "Are you sure you want to sign out?",
            "authenticated_with": "Authenticated with",
            
            // MARK: - Alerts & Messages
            "logout_alert_title": "Sign Out",
            "logout_alert_message": "Are you sure you want to sign out?",
            "logout_confirm": "Sign Out",
            "logout_cancel": "Cancel",
            
            // MARK: - Units
            "years": "years",
            "weeks": "weeks",
            "days": "days",
            "hours": "hours",
            "minutes": "minutes",
            "ml": "mL",
            "ng": "ng",
            "mui": "mIU",
            "bpm": "bpm"
        ]
    ]
}

// MARK: - SwiftUI Environment Extension
struct LocalizationEnvironmentKey: EnvironmentKey {
    static let defaultValue = LocalizationManager.shared
}

extension EnvironmentValues {
    var localization: LocalizationManager {
        get { self[LocalizationEnvironmentKey.self] }
        set { self[LocalizationEnvironmentKey.self] = newValue }
    }
}

// MARK: - String Extension
extension String {
    var localized: String {
        return LocalizationManager.shared.localizedString(for: self)
    }
}

extension View {
    func localizedText(_ key: String) -> some View {
        Text(key.localized)
    }
}