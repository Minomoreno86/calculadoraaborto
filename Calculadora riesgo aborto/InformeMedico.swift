//
//  InformeMedico.swift
//  Calculadora riesgo aborto
//
//  Created by Jorge Vasquez rodriguez on 01/08/2025.
//

import Foundation

// MARK: - Modelo de Informe Médico
struct InformeMedico: Codable, Identifiable, Equatable {
    let id: UUID
    let tipo: TipoInforme
    let fecha: Date
    let interpretacion: String
    let recomendaciones: [String]
    let datosEspecificos: [String: String] // Datos específicos según el tipo de informe
    
    init(tipo: TipoInforme, fecha: Date, interpretacion: String, recomendaciones: [String], datosEspecificos: [String: String] = [:]) {
        self.id = UUID()
        self.tipo = tipo
        self.fecha = fecha
        self.interpretacion = interpretacion
        self.recomendaciones = recomendaciones
        self.datosEspecificos = datosEspecificos
    }
}

// MARK: - Tipos de Informe
enum TipoInforme: String, Codable, CaseIterable {
    case betaHCG = "Beta hCG"
    case buenPronostico = "Buen Pronóstico"
    case evaluacionEmbarazada = "Evaluación Embarazada"
    case evaluacionNoEmbarazada = "Evaluación No Embarazada"
    
    var icono: String {
        switch self {
        case .betaHCG: return "heart.text.square.fill"
        case .buenPronostico: return "heart.fill" 
        case .evaluacionEmbarazada: return "person.crop.circle.fill.badge.plus"
        case .evaluacionNoEmbarazada: return "person.crop.circle.fill"
        }
    }
    
    var color: String {
        switch self {
        case .betaHCG: return "systemTeal"
        case .buenPronostico: return "systemGreen"
        case .evaluacionEmbarazada: return "systemPink"
        case .evaluacionNoEmbarazada: return "systemPurple"
        }
    }
}

// MARK: - Manager de Informes
class InformesManager: ObservableObject {
    static let shared = InformesManager()
    
    @Published var informes: [InformeMedico] = []
    private let userDefaultsKey = "informes_medicos_guardados"
    
    private init() {
        cargarInformes()
    }
    
    // MARK: - Métodos Públicos
    func agregarInforme(_ informe: InformeMedico) {
        informes.append(informe)
        guardarInformes()
    }
    
    func eliminarInforme(_ informe: InformeMedico) {
        informes.removeAll { $0.id == informe.id }
        guardarInformes()
    }
    
    func eliminarInforme(at indexSet: IndexSet) {
        informes.remove(atOffsets: indexSet)
        guardarInformes()
    }
    
    func cargarInformes() {
        guard let data = UserDefaults.standard.data(forKey: userDefaultsKey) else {
            informes = []
            return
        }
        
        do {
            informes = try JSONDecoder().decode([InformeMedico].self, from: data)
        } catch {
            print("❌ Error al cargar informes: \(error)")
            informes = []
        }
    }
    
    // MARK: - Métodos Privados
    private func guardarInformes() {
        do {
            let data = try JSONEncoder().encode(informes)
            UserDefaults.standard.set(data, forKey: userDefaultsKey)
        } catch {
            print("❌ Error al guardar informes: \(error)")
        }
    }
}

// MARK: - Extensiones de Utilidad
extension InformeMedico {
    var fechaFormateada: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "es_ES")
        return formatter.string(from: fecha)
    }
    
    var resumen: String {
        return interpretacion.prefix(100) + (interpretacion.count > 100 ? "..." : "")
    }
}