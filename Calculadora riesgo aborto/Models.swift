//
//  Models.swift
//  Calculadora riesgo aborto
//
//  Created by Jorge Vasquez rodriguez on 30/07/2025.
//

import Foundation
import SwiftData

// MARK: - Modelo de Usuario
@Model
final class Usuario {
    var id: String
    var nombre: String
    var email: String
    var proveedorAuth: String // "apple", "google", "facebook", "instagram"
    var fechaRegistro: Date
    var ultimoAcceso: Date
    var configuraciones: ConfiguracionUsuario?
    
    init(id: String, nombre: String, email: String, proveedorAuth: String) {
        self.id = id
        self.nombre = nombre
        self.email = email
        self.proveedorAuth = proveedorAuth
        self.fechaRegistro = Date()
        self.ultimoAcceso = Date()
        self.configuraciones = ConfiguracionUsuario()
    }
}

// MARK: - Configuración de Usuario
@Model
final class ConfiguracionUsuario {
    var modoOscuro: Bool = false
    var idioma: String = "es" // "es", "en"
    var unidadesMedida: String = "metrico" // "metrico", "imperial"
    var intensidadFondo: String = "medio" // "suave", "medio", "intenso"
    var tamanoFuente: String = "normal" // "pequeño", "normal", "grande"
    var notificacionesActivas: Bool = true
    
    init() {}
}

// MARK: - Paciente
@Model
final class Paciente {
    var id: UUID
    var nombre: String
    var edad: Int
    var fechaCreacion: Date
    var evaluaciones: [EvaluacionRiesgo]
    
    init(nombre: String, edad: Int) {
        self.id = UUID()
        self.nombre = nombre
        self.edad = edad
        self.fechaCreacion = Date()
        self.evaluaciones = []
    }
}

// MARK: - Evaluación de Riesgo Base
@Model
final class EvaluacionRiesgo {
    var id: UUID
    var fecha: Date
    var tipoEvaluacion: TipoEvaluacion
    var paciente: Paciente?
    var notas: String
    
    init(tipoEvaluacion: TipoEvaluacion, paciente: Paciente? = nil, notas: String = "") {
        self.id = UUID()
        self.fecha = Date()
        self.tipoEvaluacion = tipoEvaluacion
        self.paciente = paciente
        self.notas = notas
    }
}

// MARK: - Tipos de Evaluación
enum TipoEvaluacion: String, CaseIterable, Codable {
    case noEmbarazada = "No Embarazada"
    case embarazada = "Embarazada"
    case betaHCG = "Beta hCG"
    case buenPronostico = "Buen Pronóstico"
}

// MARK: - Evaluación No Embarazada
@Model
final class EvaluacionNoEmbarazada {
    var id: UUID
    var evaluacionBase: EvaluacionRiesgo?
    
    // Factores de riesgo
    var edadMaterna: Int
    var imc: Double
    var tabaquismo: Bool
    var alcoholismo: Bool
    var drogasIlicitas: Bool
    var abortosPrevios: Int
    var embarazosEctopicos: Int
    var enfermedadesAutoinmunes: Bool
    var diabetesMellitus: Bool
    var hipertensionArterial: Bool
    var enfermedadTiroidea: Bool
    var trombofilias: Bool
    
    // Resultados
    var puntajeRiesgo: Double
    var categoriaRiesgo: CategoriaRiesgo
    
    init(edadMaterna: Int, imc: Double = 0.0) {
        self.id = UUID()
        self.edadMaterna = edadMaterna
        self.imc = imc
        self.tabaquismo = false
        self.alcoholismo = false
        self.drogasIlicitas = false
        self.abortosPrevios = 0
        self.embarazosEctopicos = 0
        self.enfermedadesAutoinmunes = false
        self.diabetesMellitus = false
        self.hipertensionArterial = false
        self.enfermedadTiroidea = false
        self.trombofilias = false
        self.puntajeRiesgo = 0.0
        self.categoriaRiesgo = .bajo
    }
}

// MARK: - Evaluación Embarazada
@Model
final class EvaluacionEmbarazada {
    var id: UUID
    var evaluacionBase: EvaluacionRiesgo?
    
    // Datos del embarazo actual
    var semanasGestacion: Double
    var fechaUltimaMenstruacion: Date?
    var sangradoVaginal: Bool
    var dolorPelvico: Bool
    var calambresPelvicos: Bool
    
    // Exámenes
    var betaHCGInicial: Double
    var betaHCG48h: Double?
    var progesterona: Double
    
    // USG
    var usgRealizado: Bool
    var sacoGestacionalVisible: Bool
    var embrionVisible: Bool
    var actividadCardiaca: Bool
    var hematoma: Bool
    
    // Resultados
    var puntajeRiesgo: Double
    var categoriaRiesgo: CategoriaRiesgo
    
    init(semanasGestacion: Double, betaHCGInicial: Double, progesterona: Double) {
        self.id = UUID()
        self.semanasGestacion = semanasGestacion
        self.betaHCGInicial = betaHCGInicial
        self.progesterona = progesterona
        self.sangradoVaginal = false
        self.dolorPelvico = false
        self.calambresPelvicos = false
        self.usgRealizado = false
        self.sacoGestacionalVisible = false
        self.embrionVisible = false
        self.actividadCardiaca = false
        self.hematoma = false
        self.puntajeRiesgo = 0.0
        self.categoriaRiesgo = .bajo
    }
}

// MARK: - Evaluación Beta hCG
@Model
final class EvaluacionBetaHCG {
    var id: UUID
    var evaluacionBase: EvaluacionRiesgo?
    
    var betaHCGInicial: Double
    var fechaInicial: Date
    var betaHCG48h: Double
    var fecha48h: Date
    
    // Cálculos
    var tiempoDuplicacion: Double
    var porcentajeIncremento: Double
    var valorEsperado: Double
    var pronostico: PronosticoBetaHCG
    
    init(betaHCGInicial: Double, betaHCG48h: Double, fechaInicial: Date, fecha48h: Date) {
        self.id = UUID()
        self.betaHCGInicial = betaHCGInicial
        self.betaHCG48h = betaHCG48h
        self.fechaInicial = fechaInicial
        self.fecha48h = fecha48h
        self.tiempoDuplicacion = 0.0
        self.porcentajeIncremento = 0.0
        self.valorEsperado = 0.0
        self.pronostico = .incierto
    }
}

// MARK: - Enums de Clasificación
enum CategoriaRiesgo: String, CaseIterable, Codable {
    case bajo = "Bajo"
    case moderado = "Moderado"
    case alto = "Alto"
    case muyAlto = "Muy Alto"
}

enum PronosticoBetaHCG: String, CaseIterable, Codable {
    case favorable = "Favorable"
    case incierto = "Incierto"
    case desfavorable = "Desfavorable"
}
