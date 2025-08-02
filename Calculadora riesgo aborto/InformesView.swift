//
//  InformesView.swift
//  Calculadora riesgo aborto
//
//  Created by Jorge Vasquez rodriguez on 01/08/2025.
//

import SwiftUI

struct InformesView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var informesManager = InformesManager.shared
    
    @State private var headerAppeared = false
    @State private var listAppeared = false
    @State private var mostrandoCompartir = false
    @State private var pdfData: Data?
    @State private var informeSeleccionado: InformeMedico?
    
    private var fondoElegante: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color.blue.opacity(0.12),
                    Color.blue.opacity(0.08),
                    Color.blue.opacity(0.15),
                    Color.blue.opacity(0.10),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Elementos decorativos de fondo
            ForEach(0..<8, id: \.self) { _ in
                Circle()
                    .fill(Color.blue.opacity(0.05))
                    .frame(width: 100, height: 100)
                    .offset(
                        x: CGFloat.random(in: -150...150),
                        y: CGFloat.random(in: -200...200)
                    )
                    .blur(radius: 20)
            }
        }
    }
    
    private var contenidoPrincipal: some View {
        VStack(spacing: 0) {
            // Header
            InformesHeaderView(
                headerAppeared: $headerAppeared,
                onCloseTap: { dismiss() }
            )
            .padding(.horizontal, 20)
            .padding(.top, 20)
            
            // Lista de informes
            contenidoLista
        }
    }
    
    private var contenidoLista: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                if informesManager.informes.isEmpty {
                    estadoVacio
                } else {
                    listaInformes
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 100)
        }
    }
    
    private var estadoVacio: some View {
        VStack(spacing: 20) {
            Image(systemName: "folder.badge.questionmark")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("No hay informes guardados")
                .font(.title2)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
            
            Text("Los informes que guardes desde las calculadoras aparecerán aquí")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .padding(.top, 100)
        .opacity(listAppeared ? 1.0 : 0.0)
        .animation(.easeOut(duration: 0.6).delay(0.3), value: listAppeared)
    }
    
    private var listaInformes: some View {
        ForEach(informesManager.informes.reversed()) { informe in
            InformeCardView(informe: informe) {
                // Acción al tocar el informe
                informeSeleccionado = informe
                regenerarPDF(informe)
            }
            .opacity(listAppeared ? 1.0 : 0.0)
            .offset(y: listAppeared ? 0 : 50)
            .animation(.easeOut(duration: 0.6).delay(Double(informesManager.informes.count - informesManager.informes.firstIndex(of: informe)! - 1) * 0.1 + 0.3), value: listAppeared)
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                fondoElegante
                contenidoPrincipal
            }
            .navigationBarHidden(true)
            .onAppear {
                informesManager.cargarInformes()
                playEntranceAnimations()
            }
            .sheet(isPresented: $mostrandoCompartir) {
                if let pdfData = pdfData {
                    ActivityViewController(activityItems: [pdfData])
                }
            }
        }
    }
    
    private func playEntranceAnimations() {
        withAnimation(.easeOut(duration: 0.8)) {
            headerAppeared = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            withAnimation(.easeOut(duration: 0.8)) {
                listAppeared = true
            }
        }
    }
    
    private func regenerarPDF(_ informe: InformeMedico) {
        Task {
            var pdfDataGenerado: Data?
            
            switch informe.tipo {
            case .betaHCG:
                // Recrear interpretación para PDF
                let formatter = DateFormatter()
                formatter.dateStyle = .medium
                formatter.timeStyle = .none
                formatter.locale = Locale(identifier: "es_ES")
                
                let primerFecha = formatter.date(from: informe.datosEspecificos["primera_fecha"] ?? "") ?? Date()
                let segundaFecha = formatter.date(from: informe.datosEspecificos["segunda_fecha"] ?? "") ?? Date()
                
                let interpretacion = InterpretacionBetaHCG(
                    categoria: informe.interpretacion,
                    descripcion: informe.interpretacion,
                    porcentajeCambio: 0.0,
                    diasEntreMediciones: 2.0,
                    recomendaciones: informe.recomendaciones,
                    primerValor: Double(informe.datosEspecificos["primer_valor"] ?? "0") ?? 0.0,
                    segundoValor: Double(informe.datosEspecificos["segundo_valor"] ?? "0") ?? 0.0,
                    primerFecha: primerFecha,
                    segundaFecha: segundaFecha
                )
                pdfDataGenerado = PDFGenerator.generarPDFBetaHCG(
                    interpretacion: interpretacion,
                    usuario: nil
                )
                
            case .buenPronostico:
                pdfDataGenerado = PDFGenerator.generarPDFBuenPronostico(
                    categoria: informe.interpretacion,
                    recomendaciones: informe.recomendaciones,
                    descripcion: informe.datosEspecificos["descripcion"] ?? ""
                )
                
            case .evaluacionEmbarazada:
                // Generar PDF para evaluación de embarazada
                pdfDataGenerado = PDFGenerator.generarPDFEmbarazadaSimple(
                    interpretacion: informe.interpretacion,
                    recomendaciones: informe.recomendaciones,
                    puntajeRiesgo: Double(informe.datosEspecificos["puntaje_riesgo"] ?? "0") ?? 0.0,
                    categoria: informe.datosEspecificos["categoria"] ?? "",
                    semanasGestacion: Double(informe.datosEspecificos["semanas_gestacion"] ?? "0") ?? 0.0
                )
                
            case .evaluacionNoEmbarazada:
                // Generar PDF para evaluación de no embarazada
                pdfDataGenerado = PDFGenerator.generarPDFNoEmbarazadaSimple(
                    interpretacion: informe.interpretacion,
                    recomendaciones: informe.recomendaciones,
                    puntajeRiesgo: Double(informe.datosEspecificos["puntaje_riesgo"] ?? "0") ?? 0.0,
                    categoria: informe.datosEspecificos["categoria"] ?? "",
                    edadMaterna: Int(informe.datosEspecificos["edad_materna"] ?? "0") ?? 0
                )
            }
            
            await MainActor.run {
                if let pdfDataGenerado = pdfDataGenerado {
                    self.pdfData = pdfDataGenerado
                    self.mostrandoCompartir = true
                }
            }
        }
    }
}

// MARK: - Componentes Auxiliares

struct InformesHeaderView: View {
    @Binding var headerAppeared: Bool
    let onCloseTap: () -> Void
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                Text("Informes Guardados")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.blue, Color.blue.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                
                Text("Historial de evaluaciones")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.secondary)
            }
            .opacity(headerAppeared ? 1.0 : 0.0)
            .offset(x: headerAppeared ? 0 : -50)
            .animation(.spring(response: 0.8, dampingFraction: 0.7).delay(0.1), value: headerAppeared)
            
            Spacer()
            
            Button(action: onCloseTap) {
                Image(systemName: "xmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(.systemGray), Color(.systemGray2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .background(
                        Circle()
                            .fill(Color(.systemGray6))
                            .frame(width: 32, height: 32)
                    )
            }
            .opacity(headerAppeared ? 1.0 : 0.0)
            .scaleEffect(headerAppeared ? 1.0 : 0.8)
            .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.3), value: headerAppeared)
        }
    }
}

struct InformeCardView: View {
    let informe: InformeMedico
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 16) {
                // Header del informe
                HStack {
                    // Icono del tipo
                    Image(systemName: informe.tipo.icono)
                        .font(.title2)
                        .foregroundColor(colorParaTipo(informe.tipo))
                        .frame(width: 40, height: 40)
                        .background(
                            Circle()
                                .fill(colorParaTipo(informe.tipo).opacity(0.15))
                        )
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(informe.tipo.rawValue)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)
                        
                        Text(informe.fechaFormateada)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 16))
                        .foregroundColor(.blue)
                }
                
                // Interpretación
                Text(informe.resumen)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(3)
                
                // Número de recomendaciones
                if !informe.recomendaciones.isEmpty {
                    HStack {
                        Image(systemName: "list.bullet.clipboard")
                            .font(.system(size: 12))
                            .foregroundColor(.blue)
                        
                        Text("\(informe.recomendaciones.count) recomendaciones")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.blue)
                        
                        Spacer()
                    }
                }
            }
            .padding(20)
            .background(Color(.systemBackground))
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color(.systemGray5), lineWidth: 0.5)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func colorParaTipo(_ tipo: TipoInforme) -> Color {
        switch tipo {
        case .betaHCG: return .teal
        case .buenPronostico: return .green
        case .evaluacionEmbarazada: return .pink
        case .evaluacionNoEmbarazada: return .purple
        }
    }
}

#Preview {
    InformesView()
}