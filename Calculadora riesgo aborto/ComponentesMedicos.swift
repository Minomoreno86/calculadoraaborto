//
//  ComponentesMedicos.swift
//  Calculadora riesgo aborto
//
//  Created by Jorge Vasquez rodriguez on 30/07/2025.
//

import SwiftUI

// MARK: - Funciones auxiliares
private func colorParaCategoria(_ categoria: String) -> Color {
    switch categoria {
    case "Bajo", "Favorable":
        return .green
    case "Moderado", "Incierto":
        return categoria == "Moderado" ? .yellow : .blue
    case "Alto", "Desfavorable":
        return .orange
    case "Muy Alto", "No Viable":
        return .red
    default:
        return .gray
    }
}

private func emojiParaCategoria(_ categoria: String) -> String {
    switch categoria {
    case "Bajo":
        return "🟢 \(categoria)"
    case "Moderado":
        return "🟡 \(categoria)"
    case "Alto":
        return "🟠 \(categoria)"
    case "Muy Alto":
        return "🔴 \(categoria)"
    case "Favorable":
        return "✅ \(categoria)"
    case "Incierto":
        return "❓ \(categoria)"
    case "Desfavorable":
        return "⚠️ \(categoria)"
    case "No Viable":
        return "❌ \(categoria)"
    default:
        return categoria
    }
}

private func diasGestacionales(desde fechaUltimaMenstruacion: Date, hasta fecha: Date) -> Int {
    let calendario = Calendar.current
    let componentes = calendario.dateComponents([.day], from: fechaUltimaMenstruacion, to: fecha)
    return max(componentes.day ?? 0, 0)
}

private func formatoMedico(_ fecha: Date) -> String {
    let formatter = DateFormatter()
    formatter.dateStyle = .medium
    formatter.locale = Locale(identifier: "es_ES")
    return formatter.string(from: fecha)
}

// MARK: - Componentes médicos reutilizables

struct TarjetaRiesgoMedico: View {
    let categoria: String
    let puntaje: Double
    let icono: String
    
    var body: some View {
        VStack(spacing: 12) {
            // Icono
            Image(systemName: icono)
                .font(.system(size: 50))
                .foregroundColor(colorParaCategoria(categoria))
            
            // Categoría con emoji
            Text(emojiParaCategoria(categoria))
                .font(.title2)
                .fontWeight(.bold)
            
            // Puntaje
            Text("Puntaje: \(String(format: "%.1f", puntaje))%")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(colorParaCategoria(categoria).opacity(0.1))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(colorParaCategoria(categoria).opacity(0.3), lineWidth: 1)
        )
    }
}

struct CampoEdadGestacional: View {
    let fecha: Date
    let fechaUltimaMenstruacion: Date
    
    var body: some View {
        let totalDias = diasGestacionales(desde: fechaUltimaMenstruacion, hasta: fecha)
        let semanas = totalDias / 7
        let dias = totalDias % 7
        
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "calendar.badge.clock")
                    .foregroundColor(.blue)
                Text("Edad Gestacional Calculada")
                    .font(.headline)
                Spacer()
            }
            
            HStack {
                Text("📅 Desde FUR:")
                Spacer()
                Text(formatoMedico(fechaUltimaMenstruacion))
                    .fontWeight(.medium)
            }
            
            HStack {
                Text("⏱️ Edad gestacional:")
                Spacer()
                Text("\(semanas) semanas + \(dias) días")
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
            }
            
            HStack {
                Text("🗓️ Total días:")
                Spacer()
                Text("\(totalDias) días")
                    .fontWeight(.medium)
            }
        }
        .padding()
        .background(Color.blue.opacity(0.1))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.blue.opacity(0.3), lineWidth: 1)
        )
    }
}

struct CampoLaboratorio: View {
    let titulo: String
    let valor: Double
    let unidad: String
    let icono: String
    let esNormal: Bool
    
    var body: some View {
        HStack {
            Image(systemName: icono)
                .foregroundColor(esNormal ? .green : .orange)
                .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(titulo)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                HStack(spacing: 4) {
                    Text(String(format: "%.2f", valor))
                        .fontWeight(.semibold)
                    Text(unidad)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            // Indicador de normalidad
            Image(systemName: esNormal ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                .foregroundColor(esNormal ? .green : .orange)
        }
        .padding(.vertical, 4)
    }
}

struct ListaRecomendacionesMedicas: View {
    let recomendaciones: [String]
    let titulo: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "doc.text.fill")
                    .foregroundColor(.blue)
                Text(titulo)
                    .font(.headline)
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 8) {
                ForEach(Array(recomendaciones.enumerated()), id: \.offset) { index, recomendacion in
                    HStack(alignment: .top, spacing: 8) {
                        Text("\(index + 1).")
                            .fontWeight(.medium)
                            .foregroundColor(.blue)
                            .frame(width: 20, alignment: .leading)
                        
                        Text(recomendacion)
                            .font(.body)
                            .multilineTextAlignment(.leading)
                        
                        Spacer()
                    }
                }
            }
        }
        .padding()
        .background(Color.blue.opacity(0.1))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.blue.opacity(0.3), lineWidth: 1)
        )
    }
}

struct BarraProgresoRiesgo: View {
    let puntaje: Double
    let maximo: Double = 10.0
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Puntaje de Riesgo")
                    .font(.subheadline)
                    .fontWeight(.medium)
                Spacer()
                Text(String(format: "%.1f", puntaje))
                    .font(.subheadline)
                    .fontWeight(.bold)
            }
            
            // Barra de progreso personalizada
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Fondo
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .cornerRadius(8)
                    
                    // Progreso
                    Rectangle()
                        .fill(colorParaPuntaje(puntaje))
                        .cornerRadius(8)
                        .frame(width: geometry.size.width * min(puntaje / maximo, 1.0))
                        .animation(.easeInOut(duration: 0.8), value: puntaje)
                }
            }
            .frame(height: 12)
            
            // Etiquetas de rango
            HStack {
                Text("Bajo")
                    .font(.caption)
                    .foregroundColor(.green)
                Spacer()
                Text("Moderado")
                    .font(.caption)
                    .foregroundColor(.yellow)
                Spacer()
                Text("Alto")
                    .font(.caption)
                    .foregroundColor(.orange)
                Spacer()
                Text("Muy Alto")
                    .font(.caption)
                    .foregroundColor(.red)
            }
        }
    }
    
    private func colorParaPuntaje(_ puntaje: Double) -> Color {
        switch puntaje {
        case 0..<2:
            return .green
        case 2..<5:
            return .yellow
        case 5..<8:
            return .orange
        default:
            return .red
        }
    }
}

struct AlertaMedica: View {
    let mensaje: String
    let tipo: TipoAlerta
    
    enum TipoAlerta {
        case info, advertencia, urgente, exito
        
        var icono: String {
            switch self {
            case .info: return "info.circle.fill"
            case .advertencia: return "exclamationmark.triangle.fill"
            case .urgente: return "exclamationmark.octagon.fill"
            case .exito: return "checkmark.circle.fill"
            }
        }
        
        var color: Color {
            switch self {
            case .info: return .blue
            case .advertencia: return .orange
            case .urgente: return .red
            case .exito: return .green
            }
        }
    }
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: tipo.icono)
                .foregroundColor(tipo.color)
                .font(.title2)
            
            Text(mensaje)
                .font(.body)
                .multilineTextAlignment(.leading)
            
            Spacer()
        }
        .padding()
        .background(tipo.color.opacity(0.1))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(tipo.color.opacity(0.3), lineWidth: 1)
        )
    }
}

struct ResumenPaciente: View {
    let nombre: String
    let edad: Int
    let fecha: Date
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "person.circle.fill")
                    .foregroundColor(.blue)
                    .font(.title2)
                Text("Información del Paciente")
                    .font(.headline)
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Nombre:")
                        .fontWeight(.medium)
                    Text(nombre)
                }
                
                HStack {
                    Text("Edad:")
                        .fontWeight(.medium)
                    Text("\(edad) años")
                    Text("(Reproductiva)")
                        .foregroundColor(.secondary)
                        .font(.caption)
                }
                
                HStack {
                    Text("Fecha evaluación:")
                        .fontWeight(.medium)
                    Text(formatoMedico(fecha))
                }
            }
        }
        .padding()
        .background(Color.blue.opacity(0.1))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.blue.opacity(0.3), lineWidth: 1)
        )
    }
}

// MARK: - Preview
#Preview {
    ScrollView {
        VStack(spacing: 20) {
            TarjetaRiesgoMedico(
                categoria: "Alto",
                puntaje: 6.5,
                icono: "exclamationmark.octagon.fill"
            )
            
            CampoEdadGestacional(
                fecha: Date(),
                fechaUltimaMenstruacion: Date().addingTimeInterval(-50*24*60*60)
            )
            
            BarraProgresoRiesgo(puntaje: 6.5)
            
            AlertaMedica(
                mensaje: "Se recomienda evaluación urgente por especialista en medicina materno-fetal",
                tipo: .urgente
            )
            
            ResumenPaciente(
                nombre: "María González",
                edad: 32,
                fecha: Date()
            )
        }
        .padding()
    }
}