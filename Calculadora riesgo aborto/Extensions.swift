//
//  Extensions.swift
//  Calculadora riesgo aborto
//
//  Created by Jorge Vasquez rodriguez on 30/07/2025.
//

import Foundation
import SwiftUI

// MARK: - Date Extensions
extension Date {
    /// Calcula la edad gestacional en días desde la fecha de última menstruación
    func diasGestacionalesDesde(_ fechaUltimaMenstruacion: Date) -> Int {
        let calendario = Calendar.current
        let componentes = calendario.dateComponents([.day], from: fechaUltimaMenstruacion, to: self)
        return max(componentes.day ?? 0, 0)
    }
    
    /// Calcula la edad gestacional en semanas completas
    func semanasGestacionalesDesde(_ fechaUltimaMenstruacion: Date) -> Int {
        return diasGestacionalesDesde(fechaUltimaMenstruacion) / 7
    }
    
    /// Calcula semanas + días de gestación
    func edadGestacionalCompleta(desde fechaUltimaMenstruacion: Date) -> (semanas: Int, dias: Int) {
        let totalDias = diasGestacionalesDesde(fechaUltimaMenstruacion)
        let semanas = totalDias / 7
        let dias = totalDias % 7
        return (semanas, dias)
    }
    
    /// Formato para fechas médicas
    var formatoMedico: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale(identifier: "es_ES")
        return formatter.string(from: self)
    }
}

// MARK: - Double Extensions
extension Double {
    /// Formato para valores de laboratorio (2 decimales)
    var formatoLaboratorio: String {
        return String(format: "%.2f", self)
    }
    
    /// Formato para porcentajes médicos
    var formatoPorcentaje: String {
        return String(format: "%.1f%%", self)
    }
    
    /// Formato para puntajes de riesgo
    var formatoPuntaje: String {
        return String(format: "%.1f", self)
    }
    
    /// Verifica si está en rango normal para beta hCG según semana gestacional
    func estaDentroRangoHCG(semana: Int) -> Bool {
        let rangos: [Int: (min: Double, max: Double)] = [
            4: (25, 750),
            5: (200, 7000),
            6: (1100, 31500),
            7: (2500, 82300),
            8: (4000, 151000),
            9: (11500, 289000),
            10: (18300, 137000),
            11: (20900, 135400),
            12: (13300, 254000)
        ]
        
        guard let rango = rangos[semana] else { return false }
        return self >= rango.min && self <= rango.max
    }
}

// MARK: - Int Extensions  
extension Int {
    /// Formato para edad médica
    var formatoEdad: String {
        return "\(self) años"
    }
    
    /// Categoriza la edad materna en grupos de riesgo
    var categoriaEdadMaterna: String {
        switch self {
        case 0..<18:
            return "Adolescente"
        case 18..<35:
            return "Reproductiva"
        case 35..<40:
            return "Avanzada"
        case 40...:
            return "Muy Avanzada"
        default:
            return "No válida"
        }
    }
    
    /// Calcula riesgo por edad materna
    var riesgoEdadMaterna: Double {
        switch self {
        case 0..<18:
            return 2.0  // Adolescente: riesgo aumentado
        case 18..<35:
            return 0.0  // Reproductiva: riesgo basal
        case 35..<40:
            return 2.0  // Avanzada: riesgo moderado
        case 40...:
            return 3.0  // Muy avanzada: riesgo alto
        default:
            return 0.0
        }
    }
}

// MARK: - String Extensions
extension String {
    /// Valida formato de número médico
    var esNumeroMedicoValido: Bool {
        return Double(self) != nil && !self.isEmpty
    }
    
    /// Convierte a formato médico estándar
    var formatoMedicoEstandar: String {
        return self.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: ",", with: ".")
    }
    
    /// Categoría de riesgo con emoji
    var conEmoji: String {
        switch self {
        case "Bajo":
            return "🟢 \(self)"
        case "Moderado":
            return "🟡 \(self)"
        case "Alto":
            return "🟠 \(self)"
        case "Muy Alto":
            return "🔴 \(self)"
        case "Favorable":
            return "✅ \(self)"
        case "Incierto":
            return "❓ \(self)"
        case "Desfavorable":
            return "⚠️ \(self)"
        case "No Viable":
            return "❌ \(self)"
        default:
            return self
        }
    }
}

// MARK: - Color Extensions
extension Color {
    /// Colores médicos estándares
    static let riesgoBajo = Color.green
    static let riesgoModerado = Color.yellow
    static let riesgoAlto = Color.orange
    static let riesgoMuyAlto = Color.red
    
    static let pronosticoFavorable = Color.green
    static let pronosticoIncierto = Color.blue
    static let pronosticoDesfavorable = Color.orange
    static let pronosticoNoViable = Color.red
    
    /// Color basado en categoría de riesgo
    static func colorPorCategoria(_ categoria: String) -> Color {
        switch categoria {
        case "Bajo":
            return .green
        case "Moderado":
            return .yellow
        case "Alto":
            return .orange
        case "Muy Alto":
            return .red
        case "Favorable":
            return .green
        case "Incierto":
            return .blue
        case "Desfavorable":
            return .orange
        case "No Viable":
            return .red
        default:
            return .gray
        }
    }
}

// MARK: - View Extensions
extension View {
    /// Estilo médico estándar para campos de entrada (solo para TextField)
    func estiloEntradaMedica() -> some View {
        self
            .textFieldStyle(RoundedBorderTextFieldStyle())
    }
    
    /// Estilo para botones médicos
    func estiloBotonMedico(color: Color = .blue) -> some View {
        self
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .tint(color)
    }
    
    /// Estilo para tarjetas de resultados médicos
    func tarjetaMedica(color: Color = .gray) -> some View {
        self
            .padding()
            .background(color.opacity(0.1))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(color.opacity(0.3), lineWidth: 1)
            )
    }
    
    /// Indicador de riesgo médico
    func indicadorRiesgo(_ categoria: String) -> some View {
        self
            .foregroundColor(.white)
            .padding()
            .background(Color.colorPorCategoria(categoria))
            .cornerRadius(8)
    }
}

// MARK: - Array Extensions
extension Array where Element == String {
    /// Une recomendaciones médicas con formato
    var formatoRecomendacionesMedicas: String {
        return self.enumerated().map { index, recomendacion in
            "\(index + 1). \(recomendacion)"
        }.joined(separator: "\n")
    }
}

// MARK: - Calendar Extensions
extension Calendar {
    /// Calcula diferencia en días de forma segura
    func diasEntre(_ fecha1: Date, y fecha2: Date) -> Int {
        let componentes = self.dateComponents([.day], from: fecha1, to: fecha2)
        return abs(componentes.day ?? 0)
    }
    
    /// Calcula diferencia en semanas
    func semanasEntre(_ fecha1: Date, y fecha2: Date) -> Int {
        return diasEntre(fecha1, y: fecha2) / 7
    }
}

// MARK: - UserDefaults Extensions (para configuraciones médicas)
extension UserDefaults {
    /// Configuraciones médicas
    private enum Keys {
        static let unidadMedida = "unidad_medida_hcg"
        static let mostrarAlertas = "mostrar_alertas_medicas"
        static let ultimaActualizacion = "ultima_actualizacion_algoritmos"
    }
    
    var unidadMedidaHCG: String {
        get { string(forKey: Keys.unidadMedida) ?? "mUI/mL" }
        set { set(newValue, forKey: Keys.unidadMedida) }
    }
    
    var mostrarAlertasMedicas: Bool {
        get { bool(forKey: Keys.mostrarAlertas) }
        set { set(newValue, forKey: Keys.mostrarAlertas) }
    }
}