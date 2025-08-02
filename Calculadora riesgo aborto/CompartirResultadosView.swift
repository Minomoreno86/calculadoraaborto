//
//  CompartirResultadosView.swift
//  Calculadora riesgo aborto
//
//  Created by Jorge Vasquez rodriguez on 31/07/2025.
//

import SwiftUI
import UIKit
import MessageUI

struct CompartirResultadosView: View {
    let pdfData: Data
    let nombreArchivo: String
    let tipoEvaluacion: String
    
    @Environment(\.dismiss) private var dismiss
    @State private var mostrandoCompartir = false
    @State private var mensajeEstado: String?
    @State private var mostrandoAlerta = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 30) {
                    // Header
                    VStack(spacing: 15) {
                        Image(systemName: "doc.text.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color(.systemPink), Color(.systemPink).opacity(0.7)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        
                        Text("Reporte Generado")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color(.systemPink), Color(.systemPink).opacity(0.8)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                        
                        Text(tipoEvaluacion)
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(.secondary)
                        
                        Text(nombreArchivo)
                            .font(.system(size: 14, weight: .regular, design: .rounded))
                            .foregroundColor(.secondary)
                            .padding(.horizontal)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 20)
                    
                    // Opciones de compartir
                    VStack(spacing: 20) {
                        Text("¿Cómo deseas compartir el reporte?")
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 20) {
                            
                            // WhatsApp
                            BotonCompartir(
                                icono: "message.fill",
                                titulo: "WhatsApp",
                                color: .green,
                                accion: {
                                    compartirPorWhatsApp()
                                }
                            )
                            
                            // Email
                            BotonCompartir(
                                icono: "envelope.fill",
                                titulo: "Email",
                                color: .blue,
                                accion: {
                                    compartirPorEmail()
                                }
                            )
                            
                            // Guardar en Archivos
                            BotonCompartir(
                                icono: "folder.fill",
                                titulo: "Guardar",
                                color: .orange,
                                accion: {
                                    guardarEnArchivos()
                                }
                            )
                            
                            // Compartir general
                            BotonCompartir(
                                icono: "square.and.arrow.up.fill",
                                titulo: "Más opciones",
                                color: .purple,
                                accion: {
                                    compartirGeneral()
                                }
                            )
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    // Mensaje de estado
                    if let mensaje = mensajeEstado {
                        Text(mensaje)
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(.secondary)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color(.systemGray6))
                            )
                            .padding(.horizontal)
                    }
                    
                    Spacer(minLength: 50)
                }
            }
            .background(
                // Fondo rosado pálido
                LinearGradient(
                    colors: [
                        Color.pink.opacity(0.08),
                        Color.pink.opacity(0.05),
                        Color.pink.opacity(0.12),
                        Color.pink.opacity(0.08),
                        Color.pink.opacity(0.06)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
            )
            .navigationTitle("Compartir Reporte")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cerrar") {
                        dismiss()
                    }
                }
            }
        }
        .alert("Estado", isPresented: $mostrandoAlerta) {
            Button("OK") { }
        } message: {
            Text(mensajeEstado ?? "")
        }
    }
    
    // MARK: - Funciones de Compartir
    
    private func compartirPorWhatsApp() {
        guard let viewController = obtenerViewController() else { return }
        
        mensajeEstado = "Compartiendo por WhatsApp..."
        
        let mensaje = "Reporte médico generado por la Calculadora de Riesgo de Aborto"
        
        ShareManager.compartirPorWhatsApp(
            data: pdfData,
            nombreArchivo: nombreArchivo,
            mensaje: mensaje,
            desde: viewController
        ) { exito in
            DispatchQueue.main.async {
                if exito {
                    mensajeEstado = "✅ Compartido exitosamente por WhatsApp"
                } else {
                    mensajeEstado = "❌ No se pudo compartir por WhatsApp"
                }
                mostrandoAlerta = true
            }
        }
    }
    
    private func compartirPorEmail() {
        guard let viewController = obtenerViewController() else { return }
        
        mensajeEstado = "Preparando email..."
        
        let asunto = "Reporte Médico - \(tipoEvaluacion)"
        let cuerpo = """
        Estimado/a colega,
        
        Adjunto encontrará el reporte médico generado por la Calculadora de Riesgo de Aborto.
        
        Este reporte contiene una evaluación individualizada de riesgo basada en evidencia científica actualizada.
        
        Saludos cordiales,
        Dr. Jorge Vásquez
        """
        
        ShareManager.compartirPorEmail(
            data: pdfData,
            nombreArchivo: nombreArchivo,
            asunto: asunto,
            cuerpo: cuerpo,
            desde: viewController
        ) { exito in
            DispatchQueue.main.async {
                if exito {
                    mensajeEstado = "✅ Email enviado exitosamente"
                } else {
                    mensajeEstado = "❌ No se pudo enviar el email"
                }
                mostrandoAlerta = true
            }
        }
    }
    
    private func guardarEnArchivos() {
        guard let viewController = obtenerViewController() else { return }
        
        mensajeEstado = "Guardando en archivos..."
        
        ShareManager.guardarEnArchivos(
            data: pdfData,
            nombreArchivo: nombreArchivo,
            desde: viewController
        ) { exito in
            DispatchQueue.main.async {
                if exito {
                    mensajeEstado = "✅ Archivo guardado exitosamente"
                } else {
                    mensajeEstado = "❌ No se pudo guardar el archivo"
                }
                mostrandoAlerta = true
            }
        }
    }
    
    private func compartirGeneral() {
        guard let viewController = obtenerViewController() else { return }
        
        mensajeEstado = "Abriendo opciones de compartir..."
        
        ShareManager.compartirPDF(
            data: pdfData,
            nombreArchivo: nombreArchivo,
            desde: viewController
        ) { exito in
            DispatchQueue.main.async {
                if exito {
                    mensajeEstado = "✅ Compartido exitosamente"
                } else {
                    mensajeEstado = "❌ Compartir cancelado"
                }
                mostrandoAlerta = true
            }
        }
    }
    
    private func obtenerViewController() -> UIViewController? {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else {
            return nil
        }
        return window.rootViewController
    }
}

// MARK: - Botón de Compartir
struct BotonCompartir: View {
    let icono: String
    let titulo: String
    let color: Color
    let accion: () -> Void
    
    var body: some View {
        Button(action: accion) {
            VStack(spacing: 12) {
                Image(systemName: icono)
                    .font(.system(size: 30))
                    .foregroundColor(.white)
                    .frame(width: 60, height: 60)
                    .background(
                        LinearGradient(
                            colors: [color, color.opacity(0.8)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .clipShape(Circle())
                    .shadow(color: color.opacity(0.3), radius: 8, x: 0, y: 4)
                
                Text(titulo)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(
                RoundedRectangle(cornerRadius: 15)
                    .fill(Color(.systemBackground))
                    .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    CompartirResultadosView(
        pdfData: Data(),
        nombreArchivo: "Reporte_Medico_Test.pdf",
        tipoEvaluacion: "Evaluación de Riesgo Individual"
    )
}