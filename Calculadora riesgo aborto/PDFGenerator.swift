//
//  PDFGenerator.swift
//  Calculadora riesgo aborto
//
//  Created by Jorge Vasquez rodriguez on 31/07/2025.
//

import Foundation
import SwiftUI
import UIKit
import PDFKit

// MARK: - PDF Generator para Resultados Médicos
class PDFGenerator {
    
    // MARK: - Generar PDF de Evaluación No Embarazada
    static func generarPDFNoEmbarazada(
        evaluacion: EvaluacionNoEmbarazada,
        usuario: Usuario?,
        resultado: ResultadoRiesgo,
        recomendaciones: [String]
    ) -> Data? {
        
        let pdfMetaData = [
            kCGPDFContextCreator: "Calculadora Riesgo Aborto",
            kCGPDFContextAuthor: "Dr. Jorge Vásquez",
            kCGPDFContextTitle: "Evaluación de Riesgo Individual",
            kCGPDFContextSubject: "Reporte Médico"
        ]
        
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]
        
        let pageWidth = 8.5 * 72.0  // 8.5 inches * 72 points/inch
        let pageHeight = 11 * 72.0  // 11 inches * 72 points/inch
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        
        return renderer.pdfData { context in
            context.beginPage()
            
            var yPosition: CGFloat = 50
            let margin: CGFloat = 50
            let contentWidth = pageWidth - (margin * 2)
            
            // Header
            yPosition = dibujarHeader(en: context.cgContext, y: yPosition, ancho: contentWidth, margen: margin)
            yPosition += 30
            
            // Información del Usuario
            if let usuario = usuario {
                yPosition = dibujarSeccion(
                    titulo: "INFORMACIÓN DEL USUARIO",
                    contenido: [
                        "Nombre: \(usuario.nombre)",
                        "Email: \(usuario.email)",
                        "Fecha: \(formatoMedico(Date()))"
                    ],
                    en: context.cgContext,
                    y: yPosition,
                    ancho: contentWidth,
                    margen: margin
                )
                yPosition += 20
            }
            
            // Datos del Paciente en tabla profesional
            yPosition = dibujarTablaPaciente(
                evaluacion: evaluacion,
                en: context.cgContext,
                y: yPosition,
                ancho: contentWidth,
                margen: margin
            )
            yPosition += 25
            
            // Factores de Riesgo
            let factores = construirFactoresRiesgoNoEmbarazada(evaluacion)
            if !factores.isEmpty {
                yPosition = dibujarSeccion(
                    titulo: "FACTORES DE RIESGO IDENTIFICADOS",
                    contenido: factores,
                    en: context.cgContext,
                    y: yPosition,
                    ancho: contentWidth,
                    margen: margin
                )
                yPosition += 20
            }
            
            // Resultado
            yPosition = dibujarResultado(
                resultado: resultado,
                en: context.cgContext,
                y: yPosition,
                ancho: contentWidth,
                margen: margin
            )
            yPosition += 30
            
            // Recomendaciones
            if !recomendaciones.isEmpty {
                yPosition = dibujarSeccion(
                    titulo: "RECOMENDACIONES MÉDICAS",
                    contenido: recomendaciones,
                    en: context.cgContext,
                    y: yPosition,
                    ancho: contentWidth,
                    margen: margin
                )
            }
            
            // Footer
            dibujarFooter(en: context.cgContext, y: pageHeight - 80, ancho: contentWidth, margen: margin)
        }
    }
    
    // MARK: - Generar PDF de Evaluación Embarazada
    static func generarPDFEmbarazada(
        evaluacion: EvaluacionEmbarazada,
        usuario: Usuario?,
        resultado: ResultadoRiesgo,
        recomendaciones: [String]
    ) -> Data? {
        
        let pdfMetaData = [
            kCGPDFContextCreator: "Calculadora Riesgo Aborto",
            kCGPDFContextAuthor: "Dr. Jorge Vásquez",
            kCGPDFContextTitle: "Evaluación de Riesgo - Paciente Embarazada",
            kCGPDFContextSubject: "Reporte Médico"
        ]
        
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]
        
        let pageWidth = 8.5 * 72.0
        let pageHeight = 11 * 72.0
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        
        return renderer.pdfData { context in
            context.beginPage()
            
            var yPosition: CGFloat = 50
            let margin: CGFloat = 50
            let contentWidth = pageWidth - (margin * 2)
            
            // Header
            yPosition = dibujarHeader(en: context.cgContext, y: yPosition, ancho: contentWidth, margen: margin)
            yPosition += 30
            
            // Información del Usuario
            if let usuario = usuario {
                yPosition = dibujarSeccion(
                    titulo: "INFORMACIÓN DEL USUARIO",
                    contenido: [
                        "Nombre: \(usuario.nombre)",
                        "Email: \(usuario.email)",
                        "Fecha: \(formatoMedico(Date()))"
                    ],
                    en: context.cgContext,
                    y: yPosition,
                    ancho: contentWidth,
                    margen: margin
                )
                yPosition += 20
            }
            
            // Datos del Paciente
            var contenidoPaciente = [
                "Semanas de Gestación: \(String(format: "%.1f", evaluacion.semanasGestacion))",
                "Beta hCG Inicial: \(String(format: "%.1f", evaluacion.betaHCGInicial)) mIU/mL",
                "Progesterona: \(String(format: "%.1f", evaluacion.progesterona)) ng/mL"
            ]
            
            if let fechaUltimaMenstruacion = evaluacion.fechaUltimaMenstruacion {
                let edadGestacional = fechaUltimaMenstruacion.semanasGestacionalesDesde(Date())
                contenidoPaciente.append("Edad Gestacional por FUR: \(edadGestacional) semanas")
                contenidoPaciente.append("FUR: \(formatoMedico(fechaUltimaMenstruacion))")
            }
            
            yPosition = dibujarSeccion(
                titulo: "DATOS DEL PACIENTE",
                contenido: contenidoPaciente,
                en: context.cgContext,
                y: yPosition,
                ancho: contentWidth,
                margen: margin
            )
            yPosition += 20
            
            // Factores de Riesgo
            let factores = construirFactoresRiesgoEmbarazada(evaluacion)
            if !factores.isEmpty {
                yPosition = dibujarSeccion(
                    titulo: "FACTORES DE RIESGO IDENTIFICADOS",
                    contenido: factores,
                    en: context.cgContext,
                    y: yPosition,
                    ancho: contentWidth,
                    margen: margin
                )
                yPosition += 20
            }
            
            // Resultado
            yPosition = dibujarResultado(
                resultado: resultado,
                en: context.cgContext,
                y: yPosition,
                ancho: contentWidth,
                margen: margin
            )
            yPosition += 30
            
            // Recomendaciones
            if !recomendaciones.isEmpty {
                yPosition = dibujarSeccion(
                    titulo: "RECOMENDACIONES MÉDICAS",
                    contenido: recomendaciones,
                    en: context.cgContext,
                    y: yPosition,
                    ancho: contentWidth,
                    margen: margin
                )
            }
            
            // Footer
            dibujarFooter(en: context.cgContext, y: pageHeight - 80, ancho: contentWidth, margen: margin)
        }
    }
    
    // MARK: - Funciones de Dibujo
    
    private static func dibujarHeader(en context: CGContext, y: CGFloat, ancho: CGFloat, margen: CGFloat) -> CGFloat {
        var currentY = y
        
        // HEADER MÉDICO PROFESIONAL
        
        // Fondo del header con gradiente sutil
        let headerHeight: CGFloat = 120
        let headerRect = CGRect(x: margen, y: currentY, width: ancho, height: headerHeight)
        
        // Fondo con color médico profesional
        context.setFillColor(UIColor.systemBlue.withAlphaComponent(0.05).cgColor)
        context.fill(headerRect)
        
        // Borde superior profesional
        context.setStrokeColor(UIColor.systemBlue.cgColor)
        context.setLineWidth(3.0)
        context.move(to: CGPoint(x: margen, y: currentY))
        context.addLine(to: CGPoint(x: margen + ancho, y: currentY))
        context.strokePath()
        
        currentY += 15
        
        // INFORMACIÓN DEL DOCTOR (lado izquierdo)
        let doctorInfo = [
            "Dr. Jorge Vásquez Rodríguez",
            "Médico Especialista",
            "📧 dr.vasquez@clinica.com",
            "📱 (+57) 300-123-4567"
        ]
        
        var doctorY = currentY + 5
        for (index, info) in doctorInfo.enumerated() {
            let font = index == 0 ? UIFont.systemFont(ofSize: 14, weight: .bold) : UIFont.systemFont(ofSize: 11, weight: .medium)
            let color = index == 0 ? UIColor.systemBlue : UIColor.darkGray
            
            let attributes = [
                NSAttributedString.Key.font: font,
                NSAttributedString.Key.foregroundColor: color
            ]
            
            let infoSize = info.size(withAttributes: attributes)
            let infoRect = CGRect(x: margen + 10, y: doctorY, width: infoSize.width, height: infoSize.height)
            info.draw(in: infoRect, withAttributes: attributes)
            
            doctorY += infoSize.height + 3
        }
        
        // TÍTULO PRINCIPAL (lado derecho)
        let titulo = "REPORTE MÉDICO"
        let subtitulo = "Evaluación de Riesgo Individual"
        let fecha = "Fecha: \(formatoMedico(Date()))"
        
        // Título principal
        let tituloFont = UIFont.systemFont(ofSize: 20, weight: .bold)
        let tituloAttr = [
            NSAttributedString.Key.font: tituloFont,
            NSAttributedString.Key.foregroundColor: UIColor.systemBlue
        ]
        
        let tituloSize = titulo.size(withAttributes: tituloAttr)
        let tituloRect = CGRect(
            x: margen + ancho - tituloSize.width - 10,
            y: currentY + 5,
            width: tituloSize.width,
            height: tituloSize.height
        )
        titulo.draw(in: tituloRect, withAttributes: tituloAttr)
        
        // Subtítulo
        let subtituloFont = UIFont.systemFont(ofSize: 14, weight: .semibold)
        let subtituloAttr = [
            NSAttributedString.Key.font: subtituloFont,
            NSAttributedString.Key.foregroundColor: UIColor.systemPink
        ]
        
        let subtituloSize = subtitulo.size(withAttributes: subtituloAttr)
        let subtituloRect = CGRect(
            x: margen + ancho - subtituloSize.width - 10,
            y: currentY + tituloSize.height + 10,
            width: subtituloSize.width,
            height: subtituloSize.height
        )
        subtitulo.draw(in: subtituloRect, withAttributes: subtituloAttr)
        
        // Fecha
        let fechaFont = UIFont.systemFont(ofSize: 12, weight: .medium)
        let fechaAttr = [
            NSAttributedString.Key.font: fechaFont,
            NSAttributedString.Key.foregroundColor: UIColor.darkGray
        ]
        
        let fechaSize = fecha.size(withAttributes: fechaAttr)
        let fechaRect = CGRect(
            x: margen + ancho - fechaSize.width - 10,
            y: currentY + tituloSize.height + subtituloSize.height + 15,
            width: fechaSize.width,
            height: fechaSize.height
        )
        fecha.draw(in: fechaRect, withAttributes: fechaAttr)
        
        // Línea separadora inferior elegante
        currentY += headerHeight - 5
        context.setStrokeColor(UIColor.systemBlue.cgColor)
        context.setLineWidth(2.0)
        context.move(to: CGPoint(x: margen, y: currentY))
        context.addLine(to: CGPoint(x: margen + ancho, y: currentY))
        context.strokePath()
        
        return currentY + 15
    }
    
    private static func dibujarSeccion(
        titulo: String,
        contenido: [String],
        en context: CGContext,
        y: CGFloat,
        ancho: CGFloat,
        margen: CGFloat
    ) -> CGFloat {
        
        var currentY = y
        
        // Título de sección
        let tituloFont = UIFont.systemFont(ofSize: 14, weight: .bold)
        let tituloAttr = [
            NSAttributedString.Key.font: tituloFont,
            NSAttributedString.Key.foregroundColor: UIColor.black
        ]
        
        let tituloSize = titulo.size(withAttributes: tituloAttr)
        let tituloRect = CGRect(x: margen, y: currentY, width: ancho, height: tituloSize.height)
        titulo.draw(in: tituloRect, withAttributes: tituloAttr)
        currentY += tituloSize.height + 10
        
        // Contenido
        let contenidoFont = UIFont.systemFont(ofSize: 12, weight: .regular)
        let contenidoAttr = [
            NSAttributedString.Key.font: contenidoFont,
            NSAttributedString.Key.foregroundColor: UIColor.darkGray
        ]
        
        for item in contenido {
            let itemSize = item.size(withAttributes: contenidoAttr)
            let itemRect = CGRect(x: margen + 20, y: currentY, width: ancho - 20, height: itemSize.height)
            "• \(item)".draw(in: itemRect, withAttributes: contenidoAttr)
            currentY += itemSize.height + 5
        }
        
        return currentY
    }
    
    private static func dibujarResultado(
        resultado: ResultadoRiesgo,
        en context: CGContext,
        y: CGFloat,
        ancho: CGFloat,
        margen: CGFloat
    ) -> CGFloat {
        
        var currentY = y
        
        // TÍTULO DE RESULTADO
        let titulo = "RESULTADO DE LA EVALUACIÓN"
        let tituloFont = UIFont.systemFont(ofSize: 18, weight: .bold)
        let tituloAttr = [
            NSAttributedString.Key.font: tituloFont,
            NSAttributedString.Key.foregroundColor: UIColor.systemBlue
        ]
        
        let tituloSize = titulo.size(withAttributes: tituloAttr)
        let tituloRect = CGRect(x: margen, y: currentY, width: tituloSize.width, height: tituloSize.height)
        titulo.draw(in: tituloRect, withAttributes: tituloAttr)
        
        currentY += tituloSize.height + 20
        
        // CAJA DE RESULTADO PRINCIPAL
        let cajaHeight: CGFloat = 140
        let cajaRect = CGRect(x: margen, y: currentY, width: ancho, height: cajaHeight)
        
        // Fondo con color según riesgo
        let colorRiesgo = colorParaCategoriaString(resultado.categoria)
        context.setFillColor(colorRiesgo.withAlphaComponent(0.1).cgColor)
        context.fill(cajaRect)
        
        // Borde principal
        context.setStrokeColor(colorRiesgo.cgColor)
        context.setLineWidth(3.0)
        context.stroke(cajaRect)
        
        // Dividir en dos secciones: izquierda (gráfico) y derecha (texto)
        let graficoPortion = ancho * 0.4
        let textoPortion = ancho * 0.6
        
        // SECCIÓN IZQUIERDA: GRÁFICO CIRCULAR DE RIESGO
        let centroGrafico = CGPoint(x: margen + graficoPortion/2, y: currentY + cajaHeight/2)
        let radioExterno: CGFloat = 45
        let radioInterno: CGFloat = 30
        
        // Fondo del círculo
        context.setFillColor(UIColor.systemGray5.cgColor)
        context.addArc(center: centroGrafico, radius: radioExterno, startAngle: 0, endAngle: CGFloat.pi * 2, clockwise: false)
        context.fillPath()
        
        // Arco de progreso según porcentaje
        let porcentajeRadianes = (CGFloat(resultado.riesgoAbsoluto) / 100.0) * CGFloat.pi * 2
        context.setFillColor(colorRiesgo.cgColor)
        context.move(to: centroGrafico)
        context.addArc(center: centroGrafico, radius: radioExterno, startAngle: -CGFloat.pi/2, endAngle: -CGFloat.pi/2 + porcentajeRadianes, clockwise: false)
        context.fillPath()
        
        // Círculo interior (efecto donut)
        context.setFillColor(UIColor.white.cgColor)
        context.addArc(center: centroGrafico, radius: radioInterno, startAngle: 0, endAngle: CGFloat.pi * 2, clockwise: false)
        context.fillPath()
        
        // Texto del porcentaje en el centro
        let porcentajeTexto = String(format: "%.1f%%", resultado.riesgoAbsoluto)
        let porcentajeFont = UIFont.systemFont(ofSize: 16, weight: .bold)
        let porcentajeAttr = [
            NSAttributedString.Key.font: porcentajeFont,
            NSAttributedString.Key.foregroundColor: colorRiesgo
        ]
        
        let porcentajeSize = porcentajeTexto.size(withAttributes: porcentajeAttr)
        let porcentajeRect = CGRect(
            x: centroGrafico.x - porcentajeSize.width/2,
            y: centroGrafico.y - porcentajeSize.height/2,
            width: porcentajeSize.width,
            height: porcentajeSize.height
        )
        porcentajeTexto.draw(in: porcentajeRect, withAttributes: porcentajeAttr)
        
        // SECCIÓN DERECHA: INFORMACIÓN TEXTUAL
        let textoX = margen + graficoPortion + 20
        var textoY = currentY + 20
        
        // Categoría de riesgo
        let categoria = "RIESGO \(resultado.categoria.uppercased())"
        let categoriaFont = UIFont.systemFont(ofSize: 24, weight: .bold)
        let categoriaAttr = [
            NSAttributedString.Key.font: categoriaFont,
            NSAttributedString.Key.foregroundColor: colorRiesgo
        ]
        
        let categoriaSize = categoria.size(withAttributes: categoriaAttr)
        let categoriaRect = CGRect(x: textoX, y: textoY, width: categoriaSize.width, height: categoriaSize.height)
        categoria.draw(in: categoriaRect, withAttributes: categoriaAttr)
        
        textoY += categoriaSize.height + 15
        
        // Interpretación del riesgo
        let interpretacion = interpretacionRiesgo(resultado.categoria)
        let interpretacionFont = UIFont.systemFont(ofSize: 12, weight: .medium)
        
        // Dibujar interpretación con múltiples líneas
        let anchoTexto = textoPortion - 30
        let interpretacionRect = CGRect(x: textoX, y: textoY, width: anchoTexto, height: 60)
        
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineSpacing = 2
        paragraphStyle.alignment = .left
        
        let interpretacionAttrCompleto = [
            NSAttributedString.Key.font: interpretacionFont,
            NSAttributedString.Key.foregroundColor: UIColor.darkGray,
            NSAttributedString.Key.paragraphStyle: paragraphStyle
        ]
        
        interpretacion.draw(in: interpretacionRect, withAttributes: interpretacionAttrCompleto)
        
        // BARRA DE RIESGO VISUAL EN LA PARTE INFERIOR
        let barraY = currentY + cajaHeight - 25
        let barraHeight: CGFloat = 15
        let barraRect = CGRect(x: margen + 10, y: barraY, width: ancho - 20, height: barraHeight)
        
        // Fondo de la barra
        context.setFillColor(UIColor.systemGray5.cgColor)
        context.fill(barraRect)
        
        // Relleno según porcentaje
        let rellenoAncho = (ancho - 20) * CGFloat(resultado.riesgoAbsoluto / 100.0)
        let rellenoRect = CGRect(x: margen + 10, y: barraY, width: rellenoAncho, height: barraHeight)
        context.setFillColor(colorRiesgo.cgColor)
        context.fill(rellenoRect)
        
        // Borde de la barra
        context.setStrokeColor(UIColor.darkGray.cgColor)
        context.setLineWidth(1.0)
        context.stroke(barraRect)
        
        return currentY + cajaHeight + 15
    }
    
    // Función auxiliar para interpretación
    private static func interpretacionRiesgo(_ categoria: String) -> String {
        switch categoria.lowercased() {
        case "bajo":
            return "Riesgo mínimo. Mantener controles médicos rutinarios y seguir las recomendaciones generales de salud."
        case "moderado":
            return "Riesgo moderado. Se recomienda seguimiento médico más frecuente y atención a factores modificables."
        case "alto":
            return "Riesgo elevado. Requiere supervisión médica estrecha y manejo especializado de factores de riesgo."
        case "muy alto":
            return "Riesgo muy alto. Necesario manejo médico urgente y evaluación por especialista en medicina materno-fetal."
        default:
            return "Consulte con su médico para interpretación específica de los resultados."
        }
    }
    
    private static func dibujarFooter(en context: CGContext, y: CGFloat, ancho: CGFloat, margen: CGFloat) {
        let footer = "Este reporte fue generado automáticamente por la Calculadora de Riesgo de Aborto"
        let disclaimer = "Consulte siempre con un profesional médico para el diagnóstico y tratamiento"
        
        let footerFont = UIFont.systemFont(ofSize: 10, weight: .regular)
        let footerAttr = [
            NSAttributedString.Key.font: footerFont,
            NSAttributedString.Key.foregroundColor: UIColor.gray
        ]
        
        let footerSize = footer.size(withAttributes: footerAttr)
        let footerRect = CGRect(
            x: margen + (ancho - footerSize.width) / 2,
            y: y,
            width: footerSize.width,
            height: footerSize.height
        )
        footer.draw(in: footerRect, withAttributes: footerAttr)
        
        let disclaimerSize = disclaimer.size(withAttributes: footerAttr)
        let disclaimerRect = CGRect(
            x: margen + (ancho - disclaimerSize.width) / 2,
            y: y + footerSize.height + 5,
            width: disclaimerSize.width,
            height: disclaimerSize.height
        )
        disclaimer.draw(in: disclaimerRect, withAttributes: footerAttr)
    }
    
    // MARK: - Funciones Auxiliares
    
    private static func construirFactoresRiesgoNoEmbarazada(_ evaluacion: EvaluacionNoEmbarazada) -> [String] {
        var factores: [String] = []
        
        if evaluacion.tabaquismo { factores.append("Tabaquismo") }
        if evaluacion.alcoholismo { factores.append("Consumo de alcohol") }
        if evaluacion.drogasIlicitas { factores.append("Uso de drogas ilícitas") }
        if evaluacion.abortosPrevios > 0 { factores.append("Abortos previos: \(evaluacion.abortosPrevios)") }
        if evaluacion.embarazosEctopicos > 0 { factores.append("Embarazos ectópicos: \(evaluacion.embarazosEctopicos)") }
        if evaluacion.enfermedadesAutoinmunes { factores.append("Enfermedad autoinmune") }
        if evaluacion.diabetesMellitus { factores.append("Diabetes") }
        if evaluacion.hipertensionArterial { factores.append("Hipertensión") }
        if evaluacion.enfermedadTiroidea { factores.append("Enfermedad tiroidea") }
        if evaluacion.trombofilias { factores.append("Trombofilia") }
        
        return factores
    }
    
    private static func construirFactoresRiesgoEmbarazada(_ evaluacion: EvaluacionEmbarazada) -> [String] {
        var factores: [String] = []
        
        if evaluacion.sangradoVaginal { factores.append("Sangrado vaginal") }
        if evaluacion.dolorPelvico { factores.append("Dolor pélvico") }
        if evaluacion.calambresPelvicos { factores.append("Calambres pélvicos") }
        if evaluacion.progesterona < 10 { factores.append("Progesterona baja: \(String(format: "%.1f", evaluacion.progesterona)) ng/mL") }
        if evaluacion.hematoma { factores.append("Hematoma subcoriónico") }
        if !evaluacion.actividadCardiaca && evaluacion.embrionVisible { factores.append("Ausencia de actividad cardíaca") }
        
        return factores
    }
    
    private static func colorParaCategoria(_ categoria: CategoriaRiesgo) -> UIColor {
        switch categoria {
        case .bajo:
            return UIColor.systemGreen
        case .moderado:
            return UIColor.systemOrange
        case .alto:
            return UIColor.systemRed
        case .muyAlto:
            return UIColor.systemPurple
        }
    }
    
    private static func colorParaCategoriaString(_ categoria: String) -> UIColor {
        switch categoria {
        case "Bajo":
            return UIColor.systemGreen
        case "Moderado":
            return UIColor.systemOrange
        case "Alto":
            return UIColor.systemRed
        case "Muy Alto":
            return UIColor.systemPurple
        default:
            return UIColor.systemGray
        }
    }
    
    private static func formatoMedico(_ fecha: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy HH:mm"
        formatter.locale = Locale(identifier: "es_ES")
        return formatter.string(from: fecha)
    }
    
    // MARK: - Funciones de Tablas Profesionales
    
    private static func dibujarTablaPaciente(
        evaluacion: EvaluacionNoEmbarazada,
        en context: CGContext,
        y: CGFloat,
        ancho: CGFloat,
        margen: CGFloat
    ) -> CGFloat {
        
        var currentY = y
        
        // Título de la sección
        let titulo = "INFORMACIÓN DEL PACIENTE"
        let tituloFont = UIFont.systemFont(ofSize: 16, weight: .bold)
        let tituloAttr = [
            NSAttributedString.Key.font: tituloFont,
            NSAttributedString.Key.foregroundColor: UIColor.systemBlue
        ]
        
        let tituloSize = titulo.size(withAttributes: tituloAttr)
        let tituloRect = CGRect(x: margen, y: currentY, width: tituloSize.width, height: tituloSize.height)
        titulo.draw(in: tituloRect, withAttributes: tituloAttr)
        
        currentY += tituloSize.height + 10
        
        // Configuración de la tabla
        let filaHeight: CGFloat = 35
        let columnaAncho = ancho / 2
        
        // Datos de la tabla
        let datosPaciente = [
            ("Edad Materna", "\(evaluacion.edadMaterna) años"),
            ("IMC", String(format: "%.1f kg/m²", evaluacion.imc)),
            ("Categoría IMC", categoriaIMC(evaluacion.imc)),
            ("Evaluado por", "Dr. Jorge Vásquez")
        ]
        
        // Dibujar tabla con borde
        let tablaRect = CGRect(x: margen, y: currentY, width: ancho, height: CGFloat(datosPaciente.count) * filaHeight)
        
        // Fondo de la tabla
        context.setFillColor(UIColor.systemGray6.cgColor)
        context.fill(tablaRect)
        
        // Borde de la tabla
        context.setStrokeColor(UIColor.systemBlue.cgColor)
        context.setLineWidth(2.0)
        context.stroke(tablaRect)
        
        // Dibujar filas
        for (index, (campo, valor)) in datosPaciente.enumerated() {
            let filaY = currentY + CGFloat(index) * filaHeight
            
            // Línea horizontal entre filas
            if index > 0 {
                context.setStrokeColor(UIColor.systemGray4.cgColor)
                context.setLineWidth(1.0)
                context.move(to: CGPoint(x: margen, y: filaY))
                context.addLine(to: CGPoint(x: margen + ancho, y: filaY))
                context.strokePath()
            }
            
            // Línea vertical separadora
            context.setStrokeColor(UIColor.systemGray4.cgColor)
            context.setLineWidth(1.0)
            context.move(to: CGPoint(x: margen + columnaAncho, y: filaY))
            context.addLine(to: CGPoint(x: margen + columnaAncho, y: filaY + filaHeight))
            context.strokePath()
            
            // Texto del campo (columna izquierda)
            let campoFont = UIFont.systemFont(ofSize: 12, weight: .semibold)
            let campoAttr = [
                NSAttributedString.Key.font: campoFont,
                NSAttributedString.Key.foregroundColor: UIColor.systemBlue
            ]
            
            let campoSize = campo.size(withAttributes: campoAttr)
            let campoRect = CGRect(
                x: margen + 10,
                y: filaY + (filaHeight - campoSize.height) / 2,
                width: columnaAncho - 20,
                height: campoSize.height
            )
            campo.draw(in: campoRect, withAttributes: campoAttr)
            
            // Texto del valor (columna derecha)
            let valorFont = UIFont.systemFont(ofSize: 12, weight: .medium)
            let valorAttr = [
                NSAttributedString.Key.font: valorFont,
                NSAttributedString.Key.foregroundColor: UIColor.darkGray
            ]
            
            let valorSize = valor.size(withAttributes: valorAttr)
            let valorRect = CGRect(
                x: margen + columnaAncho + 10,
                y: filaY + (filaHeight - valorSize.height) / 2,
                width: columnaAncho - 20,
                height: valorSize.height
            )
            valor.draw(in: valorRect, withAttributes: valorAttr)
        }
        
        return currentY + CGFloat(datosPaciente.count) * filaHeight + 10
    }
    
    private static func categoriaIMC(_ imc: Double) -> String {
        switch imc {
        case ..<18.5:
            return "Infrapeso"
        case 18.5..<25.0:
            return "Normal"
        case 25.0..<30.0:
            return "Sobrepeso"
        case 30.0..<35.0:
            return "Obesidad I"
        case 35.0..<40.0:
            return "Obesidad II"
        default:
            return "Obesidad III"
        }
    }
    
    // MARK: - Generar PDF de Beta hCG
    static func generarPDFBetaHCG(
        interpretacion: InterpretacionBetaHCG,
        usuario: Usuario?
    ) -> Data? {
        
        let pdfMetaData = [
            kCGPDFContextCreator: "Calculadora Riesgo Aborto",
            kCGPDFContextAuthor: "Dr. Jorge Vásquez",
            kCGPDFContextTitle: "Evaluación Beta hCG",
            kCGPDFContextSubject: "Reporte Médico - Seguimiento Beta hCG"
        ]
        
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]
        
        let pageWidth = 8.5 * 72.0  // 8.5 inches * 72 points/inch
        let pageHeight = 11 * 72.0  // 11 inches * 72 points/inch
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        
        return renderer.pdfData { context in
            context.beginPage()
            
            var yPosition: CGFloat = 50
            let margin: CGFloat = 50
            let contentWidth = pageWidth - (margin * 2)
            
            // Header
            yPosition = dibujarHeaderBetaHCG(en: context.cgContext, y: yPosition, ancho: contentWidth, margen: margin)
            yPosition += 30
            
            // Información del Usuario
            if let usuario = usuario {
                yPosition = dibujarSeccion(
                    titulo: "INFORMACIÓN DEL USUARIO",
                    contenido: [
                        "Nombre: \(usuario.nombre)",
                        "Email: \(usuario.email)",
                        "Fecha: \(formatoMedico(Date()))"
                    ],
                    en: context.cgContext,
                    y: yPosition,
                    ancho: contentWidth,
                    margen: margin
                )
                yPosition += 20
            }
            
            // Datos de las mediciones Beta hCG
            yPosition = dibujarTablaBetaHCG(
                interpretacion: interpretacion,
                en: context.cgContext,
                y: yPosition,
                ancho: contentWidth,
                margen: margin
            )
            yPosition += 25
            
            // Resultado e Interpretación
            yPosition = dibujarResultadoBetaHCG(
                interpretacion: interpretacion,
                en: context.cgContext,
                y: yPosition,
                ancho: contentWidth,
                margen: margin
            )
            yPosition += 30
            
            // Recomendaciones
            if !interpretacion.recomendaciones.isEmpty {
                yPosition = dibujarSeccion(
                    titulo: "RECOMENDACIONES CLÍNICAS",
                    contenido: interpretacion.recomendaciones,
                    en: context.cgContext,
                    y: yPosition,
                    ancho: contentWidth,
                    margen: margin
                )
                yPosition += 20
            }
            
            // Footer médico
            dibujarFooter(
                en: context.cgContext,
                y: pageHeight - 100,
                ancho: contentWidth,
                margen: margin
            )
        }
    }
    
    // MARK: - Métodos auxiliares específicos para Beta hCG
    
    private static func dibujarHeaderBetaHCG(
        en context: CGContext,
        y: CGFloat,
        ancho: CGFloat,
        margen: CGFloat
    ) -> CGFloat {
        
        var currentY = y
        
        // Título principal
        let titulo = "EVALUACIÓN BETA hCG"
        let tituloFont = UIFont.systemFont(ofSize: 24, weight: .black)
        let tituloAttr = [
            NSAttributedString.Key.font: tituloFont,
            NSAttributedString.Key.foregroundColor: UIColor.systemPink
        ]
        
        let tituloSize = titulo.size(withAttributes: tituloAttr)
        let tituloRect = CGRect(
            x: margen + (ancho - tituloSize.width) / 2,
            y: currentY,
            width: tituloSize.width,
            height: tituloSize.height
        )
        titulo.draw(in: tituloRect, withAttributes: tituloAttr)
        
        currentY += tituloSize.height + 10
        
        // Subtítulo
        let subtitulo = "Seguimiento de Progresión Hormonal"
        let subtituloFont = UIFont.systemFont(ofSize: 16, weight: .medium)
        let subtituloAttr = [
            NSAttributedString.Key.font: subtituloFont,
            NSAttributedString.Key.foregroundColor: UIColor.systemGray
        ]
        
        let subtituloSize = subtitulo.size(withAttributes: subtituloAttr)
        let subtituloRect = CGRect(
            x: margen + (ancho - subtituloSize.width) / 2,
            y: currentY,
            width: subtituloSize.width,
            height: subtituloSize.height
        )
        subtitulo.draw(in: subtituloRect, withAttributes: subtituloAttr)
        
        currentY += subtituloSize.height + 15
        
        // Línea separadora
        context.setStrokeColor(UIColor.systemPink.cgColor)
        context.setLineWidth(2.0)
        context.move(to: CGPoint(x: margen, y: currentY))
        context.addLine(to: CGPoint(x: margen + ancho, y: currentY))
        context.strokePath()
        
        return currentY + 10
    }
    
    private static func dibujarTablaBetaHCG(
        interpretacion: InterpretacionBetaHCG,
        en context: CGContext,
        y: CGFloat,
        ancho: CGFloat,
        margen: CGFloat
    ) -> CGFloat {
        
        var currentY = y
        
        // Título de la sección
        let titulo = "MEDICIONES BETA hCG"
        let tituloFont = UIFont.systemFont(ofSize: 16, weight: .bold)
        let tituloAttr = [
            NSAttributedString.Key.font: tituloFont,
            NSAttributedString.Key.foregroundColor: UIColor.systemPink
        ]
        
        let tituloSize = titulo.size(withAttributes: tituloAttr)
        let tituloRect = CGRect(x: margen, y: currentY, width: tituloSize.width, height: tituloSize.height)
        titulo.draw(in: tituloRect, withAttributes: tituloAttr)
        
        currentY += tituloSize.height + 10
        
        // Configuración de la tabla
        let filaHeight: CGFloat = 35
        let columnaAncho = ancho / 2
        
        // Datos de la tabla
        let datosBetaHCG = [
            ("Primera Medición", "\(String(format: "%.1f", interpretacion.primerValor)) mUI/mL"),
            ("Fecha Primera", formatoMedico(interpretacion.primerFecha)),
            ("Segunda Medición", "\(String(format: "%.1f", interpretacion.segundoValor)) mUI/mL"),
            ("Fecha Segunda", formatoMedico(interpretacion.segundaFecha)),
            ("Días Transcurridos", "\(String(format: "%.0f", interpretacion.diasEntreMediciones)) días"),
            ("Variación (%)", "\(String(format: "%.1f", interpretacion.porcentajeCambio))%")
        ]
        
        // Dibujar tabla con borde
        let tablaRect = CGRect(x: margen, y: currentY, width: ancho, height: CGFloat(datosBetaHCG.count) * filaHeight)
        
        // Fondo de la tabla
        context.setFillColor(UIColor.systemGray6.cgColor)
        context.fill(tablaRect)
        
        // Borde de la tabla
        context.setStrokeColor(UIColor.systemPink.cgColor)
        context.setLineWidth(2.0)
        context.stroke(tablaRect)
        
        // Dibujar filas
        for (index, (campo, valor)) in datosBetaHCG.enumerated() {
            let filaY = currentY + CGFloat(index) * filaHeight
            
            // Línea horizontal entre filas
            if index > 0 {
                context.setStrokeColor(UIColor.systemGray4.cgColor)
                context.setLineWidth(1.0)
                context.move(to: CGPoint(x: margen, y: filaY))
                context.addLine(to: CGPoint(x: margen + ancho, y: filaY))
                context.strokePath()
            }
            
            // Línea vertical separadora
            context.setStrokeColor(UIColor.systemGray4.cgColor)
            context.setLineWidth(1.0)
            context.move(to: CGPoint(x: margen + columnaAncho, y: filaY))
            context.addLine(to: CGPoint(x: margen + columnaAncho, y: filaY + filaHeight))
            context.strokePath()
            
            // Texto del campo (columna izquierda)
            let campoFont = UIFont.systemFont(ofSize: 12, weight: .semibold)
            let campoAttr = [
                NSAttributedString.Key.font: campoFont,
                NSAttributedString.Key.foregroundColor: UIColor.systemPink
            ]
            
            let campoSize = campo.size(withAttributes: campoAttr)
            let campoRect = CGRect(
                x: margen + 10,
                y: filaY + (filaHeight - campoSize.height) / 2,
                width: columnaAncho - 20,
                height: campoSize.height
            )
            campo.draw(in: campoRect, withAttributes: campoAttr)
            
            // Texto del valor (columna derecha)
            let valorFont = UIFont.systemFont(ofSize: 12, weight: .medium)
            let valorColor = (campo == "Variación (%)") ? colorParaVariacionBetaHCG(interpretacion.porcentajeCambio) : UIColor.darkGray
            let valorAttr = [
                NSAttributedString.Key.font: valorFont,
                NSAttributedString.Key.foregroundColor: valorColor
            ]
            
            let valorSize = valor.size(withAttributes: valorAttr)
            let valorRect = CGRect(
                x: margen + columnaAncho + 10,
                y: filaY + (filaHeight - valorSize.height) / 2,
                width: columnaAncho - 20,
                height: valorSize.height
            )
            valor.draw(in: valorRect, withAttributes: valorAttr)
        }
        
        return currentY + CGFloat(datosBetaHCG.count) * filaHeight + 10
    }
    
    private static func dibujarResultadoBetaHCG(
        interpretacion: InterpretacionBetaHCG,
        en context: CGContext,
        y: CGFloat,
        ancho: CGFloat,
        margen: CGFloat
    ) -> CGFloat {
        
        var currentY = y
        
        // Título de la sección
        let titulo = "INTERPRETACIÓN CLÍNICA"
        let tituloFont = UIFont.systemFont(ofSize: 16, weight: .bold)
        let tituloAttr = [
            NSAttributedString.Key.font: tituloFont,
            NSAttributedString.Key.foregroundColor: UIColor.systemPink
        ]
        
        let tituloSize = titulo.size(withAttributes: tituloAttr)
        let tituloRect = CGRect(x: margen, y: currentY, width: tituloSize.width, height: tituloSize.height)
        titulo.draw(in: tituloRect, withAttributes: tituloAttr)
        
        currentY += tituloSize.height + 15
        
        // Resultado destacado
        let categoria = interpretacion.categoria
        let categoriaColor = colorParaCategoriaStringBetaHCG(categoria)
        
        let categoriaFont = UIFont.systemFont(ofSize: 20, weight: .black)
        let categoriaAttr = [
            NSAttributedString.Key.font: categoriaFont,
            NSAttributedString.Key.foregroundColor: categoriaColor
        ]
        
        let categoriaSize = categoria.size(withAttributes: categoriaAttr)
        let categoriaRect = CGRect(
            x: margen + (ancho - categoriaSize.width) / 2,
            y: currentY,
            width: categoriaSize.width,
            height: categoriaSize.height
        )
        categoria.draw(in: categoriaRect, withAttributes: categoriaAttr)
        
        currentY += categoriaSize.height + 20
        
        // Descripción
        let descripcion = interpretacion.descripcion
        let descripcionFont = UIFont.systemFont(ofSize: 14, weight: .medium)
        let descripcionAttr = [
            NSAttributedString.Key.font: descripcionFont,
            NSAttributedString.Key.foregroundColor: UIColor.darkGray
        ]
        
        let descripcionRect = CGRect(x: margen, y: currentY, width: ancho, height: 100)
        descripcion.draw(in: descripcionRect, withAttributes: descripcionAttr)
        
        // Calcular altura real del texto
        let descripcionSize = descripcion.boundingRect(
            with: CGSize(width: ancho, height: CGFloat.greatestFiniteMagnitude),
            options: .usesLineFragmentOrigin,
            attributes: descripcionAttr,
            context: nil
        )
        
        return currentY + descripcionSize.height + 20
    }
    
    private static func colorParaVariacionBetaHCG(_ porcentaje: Double) -> UIColor {
        if porcentaje >= 66 {
            return UIColor.systemGreen
        } else if porcentaje >= 53 {
            return UIColor.systemOrange
        } else {
            return UIColor.systemRed
        }
    }
    
    private static func colorParaCategoriaStringBetaHCG(_ categoria: String) -> UIColor {
        switch categoria {
        case "Progresión Normal":
            return UIColor.systemGreen
        case "Progresión Lenta":
            return UIColor.systemOrange
        case "Progresión Inadecuada":
            return UIColor.systemRed
        default:
            return UIColor.systemBlue
        }
    }
    
    // MARK: - Función auxiliar para dibujar texto
    private static func dibujarTexto(
        en context: CGContext,
        texto: String,
        x: CGFloat,
        y: CGFloat,
        ancho: CGFloat,
        tamaño: CGFloat,
        peso: UIFont.Weight,
        color: UIColor,
        alineacion: NSTextAlignment
    ) -> CGFloat {
        
        let font = UIFont.systemFont(ofSize: tamaño, weight: peso)
        let attributes: [NSAttributedString.Key: Any] = [
            NSAttributedString.Key.font: font,
            NSAttributedString.Key.foregroundColor: color
        ]
        
        let textSize = texto.size(withAttributes: attributes)
        
        var finalX = x
        switch alineacion {
        case .center:
            finalX = x + (ancho - textSize.width) / 2
        case .right:
            finalX = x + ancho - textSize.width
        default: // .left
            finalX = x
        }
        
        let textRect = CGRect(x: finalX, y: y, width: textSize.width, height: textSize.height)
        texto.draw(in: textRect, withAttributes: attributes)
        
        return y + textSize.height
    }
    
    // MARK: - Generar PDF de Buen Pronóstico
    static func generarPDFBuenPronostico(
        categoria: String,
        recomendaciones: [String],
        descripcion: String
    ) -> Data? {
        
        let pdfMetaData = [
            kCGPDFContextCreator: "Calculadora Riesgo Aborto",
            kCGPDFContextAuthor: "Dr. Jorge Vásquez",
            kCGPDFContextTitle: "Evaluación de Pronóstico",
            kCGPDFContextSubject: "Reporte Médico - Pronóstico"
        ]
        
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]
        
        let pageWidth = 8.5 * 72.0
        let pageHeight = 11 * 72.0
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        
        return renderer.pdfData { context in
            context.beginPage()
            
            var yPosition: CGFloat = 50
            let margin: CGFloat = 50
            let contentWidth = pageWidth - (margin * 2)
            
            // Header
            yPosition = dibujarHeader(en: context.cgContext, y: yPosition, ancho: contentWidth, margen: margin)
            yPosition += 30
            
            // Título del informe
            yPosition = dibujarTexto(
                en: context.cgContext,
                texto: "EVALUACIÓN DE PRONÓSTICO",
                x: margin,
                y: yPosition,
                ancho: contentWidth,
                tamaño: 20,
                peso: UIFont.Weight.bold,
                color: UIColor.black,
                alineacion: NSTextAlignment.center
            )
            yPosition += 40
            
            // Fecha
            let fechaFormato = DateFormatter()
            fechaFormato.dateStyle = .long
            fechaFormato.locale = Locale(identifier: "es_ES")
            let fechaTexto = "Fecha: \(fechaFormato.string(from: Date()))"
            
            yPosition = dibujarTexto(
                en: context.cgContext,
                texto: fechaTexto,
                x: margin,
                y: yPosition,
                ancho: contentWidth,
                tamaño: 12,
                peso: UIFont.Weight.regular,
                color: UIColor.darkGray,
                alineacion: NSTextAlignment.left
            )
            yPosition += 30
            
            // Resultado del pronóstico
            yPosition = dibujarSeccionPronostico(
                en: context.cgContext,
                categoria: categoria,
                descripcion: descripcion,
                x: margin,
                y: yPosition,
                ancho: contentWidth
            )
            yPosition += 40
            
            // Recomendaciones
            yPosition = dibujarRecomendacionesPronostico(
                en: context.cgContext,
                recomendaciones: recomendaciones,
                x: margin,
                y: yPosition,
                ancho: contentWidth
            )
            yPosition += 40
            
            // Footer
            dibujarFooter(en: context.cgContext, y: pageHeight - 100, ancho: contentWidth, margen: margin)
        }
    }
    
    private static func dibujarSeccionPronostico(
        en context: CGContext,
        categoria: String,
        descripcion: String,
        x: CGFloat,
        y: CGFloat,
        ancho: CGFloat
    ) -> CGFloat {
        
        var yPosition = y
        
        // Título de la sección
        yPosition = dibujarTexto(
            en: context,
            texto: "PRONÓSTICO:",
            x: x,
            y: yPosition,
            ancho: ancho,
            tamaño: 16,
            peso: UIFont.Weight.bold,
            color: UIColor.black,
            alineacion: NSTextAlignment.left
        )
        yPosition += 25
        
        // Categoría del pronóstico
        let colorCategoria = colorParaCategoriaPronostico(categoria)
        yPosition = dibujarTexto(
            en: context,
            texto: categoria,
            x: x,
            y: yPosition,
            ancho: ancho,
            tamaño: 18,
            peso: UIFont.Weight.bold,
            color: colorCategoria,
            alineacion: NSTextAlignment.left
        )
        yPosition += 25
        
        // Descripción
        yPosition = dibujarTexto(
            en: context,
            texto: descripcion,
            x: x,
            y: yPosition,
            ancho: ancho,
            tamaño: 14,
            peso: UIFont.Weight.regular,
            color: UIColor.darkGray,
            alineacion: NSTextAlignment.left
        )
        
        return yPosition + 20
    }
    
    private static func dibujarRecomendacionesPronostico(
        en context: CGContext,
        recomendaciones: [String],
        x: CGFloat,
        y: CGFloat,
        ancho: CGFloat
    ) -> CGFloat {
        
        var yPosition = y
        
        // Título
        yPosition = dibujarTexto(
            en: context,
            texto: "RECOMENDACIONES MÉDICAS:",
            x: x,
            y: yPosition,
            ancho: ancho,
            tamaño: 16,
            peso: UIFont.Weight.bold,
            color: UIColor.black,
            alineacion: NSTextAlignment.left
        )
        yPosition += 25
        
        // Lista de recomendaciones
        for (index, recomendacion) in recomendaciones.enumerated() {
            let numeracion = "\(index + 1). "
            let textoCompleto = numeracion + recomendacion
            
            yPosition = dibujarTexto(
                en: context,
                texto: textoCompleto,
                x: x,
                y: yPosition,
                ancho: ancho,
                tamaño: 12,
                peso: UIFont.Weight.regular,
                color: UIColor.black,
                alineacion: NSTextAlignment.left
            )
            yPosition += 20
        }
        
        return yPosition
    }
    
    private static func colorParaCategoriaPronostico(_ categoria: String) -> UIColor {
        switch categoria {
        case "Excelente": return UIColor.systemGreen
        case "Muy Bueno": return UIColor.systemGreen
        case "Bueno": return UIColor.systemBlue
        case "Regular": return UIColor.systemOrange
        case "Preocupante": return UIColor.systemOrange
        case "Alto Riesgo": return UIColor.systemRed
        default: return UIColor.systemBlue
        }
    }
    
    // MARK: - Funciones simplificadas para Informes guardados
    
    static func generarPDFEmbarazadaSimple(
        interpretacion: String,
        recomendaciones: [String],
        puntajeRiesgo: Double,
        categoria: String,
        semanasGestacion: Double
    ) -> Data? {
        let pdfMetaData = [
            kCGPDFContextCreator: "Calculadora Riesgo Aborto",
            kCGPDFContextAuthor: "Dr. Jorge Vásquez",
            kCGPDFContextTitle: "Evaluación de Riesgo - Paciente Embarazada",
            kCGPDFContextSubject: "Reporte Médico"
        ]
        
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]
        
        let pageWidth = 8.5 * 72.0
        let pageHeight = 11 * 72.0
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        
        return renderer.pdfData { context in
            context.beginPage()
            let cgContext = context.cgContext
            var yPosition: CGFloat = 50
            
            // Título
            yPosition = dibujarTexto(
                en: cgContext,
                texto: "EVALUACIÓN DE RIESGO - PACIENTE EMBARAZADA",
                x: 50,
                y: yPosition,
                ancho: pageWidth - 100,
                tamaño: 18,
                peso: .bold,
                color: UIColor.systemBlue,
                alineacion: .center
            )
            
            yPosition += 40
            
            // Fecha del informe
            let formatter = DateFormatter()
            formatter.dateStyle = .long
            formatter.timeStyle = .none
            formatter.locale = Locale(identifier: "es_ES")
            
            yPosition = dibujarTexto(
                en: cgContext,
                texto: "Fecha del informe: \(formatter.string(from: Date()))",
                x: 50,
                y: yPosition,
                ancho: pageWidth - 100,
                tamaño: 12,
                peso: .regular,
                color: UIColor.darkGray,
                alineacion: .right
            )
            
            yPosition += 40
            
            // Datos del embarazo
            yPosition = dibujarTexto(
                en: cgContext,
                texto: "DATOS DEL EMBARAZO:",
                x: 50,
                y: yPosition,
                ancho: pageWidth - 100,
                tamaño: 16,
                peso: .bold,
                color: UIColor.black,
                alineacion: .left
            )
            
            yPosition += 25
            
            yPosition = dibujarTexto(
                en: cgContext,
                texto: "Semanas de gestación: \(String(format: "%.1f", semanasGestacion)) semanas",
                x: 50,
                y: yPosition,
                ancho: pageWidth - 100,
                tamaño: 12,
                peso: .regular,
                color: UIColor.black,
                alineacion: .left
            )
            
            yPosition += 20
            
            yPosition = dibujarTexto(
                en: cgContext,
                texto: "Puntaje de riesgo: \(String(format: "%.1f", puntajeRiesgo))%",
                x: 50,
                y: yPosition,
                ancho: pageWidth - 100,
                tamaño: 12,
                peso: .regular,
                color: UIColor.black,
                alineacion: .left
            )
            
            yPosition += 20
            
            yPosition = dibujarTexto(
                en: cgContext,
                texto: "Categoría: \(categoria)",
                x: 50,
                y: yPosition,
                ancho: pageWidth - 100,
                tamaño: 12,
                peso: .regular,
                color: UIColor.black,
                alineacion: .left
            )
            
            yPosition += 40
            
            // Interpretación
            yPosition = dibujarTexto(
                en: cgContext,
                texto: "INTERPRETACIÓN:",
                x: 50,
                y: yPosition,
                ancho: pageWidth - 100,
                tamaño: 16,
                peso: .bold,
                color: UIColor.black,
                alineacion: .left
            )
            
            yPosition += 25
            
            yPosition = dibujarTexto(
                en: cgContext,
                texto: interpretacion,
                x: 50,
                y: yPosition,
                ancho: pageWidth - 100,
                tamaño: 12,
                peso: .regular,
                color: UIColor.black,
                alineacion: .left
            )
            
            yPosition += 40
            
            // Recomendaciones
            yPosition = dibujarRecomendacionesPronostico(
                en: cgContext,
                recomendaciones: recomendaciones,
                x: 50,
                y: yPosition,
                ancho: pageWidth - 100
            )
            
            // Footer
            dibujarFooter(en: cgContext, y: pageHeight - 100, ancho: pageWidth - 100, margen: 50)
        }
    }
    
    static func generarPDFNoEmbarazadaSimple(
        interpretacion: String,
        recomendaciones: [String],
        puntajeRiesgo: Double,
        categoria: String,
        edadMaterna: Int
    ) -> Data? {
        let pdfMetaData = [
            kCGPDFContextCreator: "Calculadora Riesgo Aborto",
            kCGPDFContextAuthor: "Dr. Jorge Vásquez",
            kCGPDFContextTitle: "Evaluación de Riesgo Individual",
            kCGPDFContextSubject: "Reporte Médico"
        ]
        
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]
        
        let pageWidth = 8.5 * 72.0
        let pageHeight = 11 * 72.0
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        
        return renderer.pdfData { context in
            context.beginPage()
            let cgContext = context.cgContext
            var yPosition: CGFloat = 50
            
            // Título
            yPosition = dibujarTexto(
                en: cgContext,
                texto: "EVALUACIÓN DE RIESGO INDIVIDUAL",
                x: 50,
                y: yPosition,
                ancho: pageWidth - 100,
                tamaño: 18,
                peso: .bold,
                color: UIColor.systemBlue,
                alineacion: .center
            )
            
            yPosition += 40
            
            // Fecha del informe
            let formatter = DateFormatter()
            formatter.dateStyle = .long
            formatter.timeStyle = .none
            formatter.locale = Locale(identifier: "es_ES")
            
            yPosition = dibujarTexto(
                en: cgContext,
                texto: "Fecha del informe: \(formatter.string(from: Date()))",
                x: 50,
                y: yPosition,
                ancho: pageWidth - 100,
                tamaño: 12,
                peso: .regular,
                color: UIColor.darkGray,
                alineacion: .right
            )
            
            yPosition += 40
            
            // Datos de la paciente
            yPosition = dibujarTexto(
                en: cgContext,
                texto: "DATOS DE LA PACIENTE:",
                x: 50,
                y: yPosition,
                ancho: pageWidth - 100,
                tamaño: 16,
                peso: .bold,
                color: UIColor.black,
                alineacion: .left
            )
            
            yPosition += 25
            
            yPosition = dibujarTexto(
                en: cgContext,
                texto: "Edad materna: \(edadMaterna) años",
                x: 50,
                y: yPosition,
                ancho: pageWidth - 100,
                tamaño: 12,
                peso: .regular,
                color: UIColor.black,
                alineacion: .left
            )
            
            yPosition += 20
            
            yPosition = dibujarTexto(
                en: cgContext,
                texto: "Puntaje de riesgo: \(String(format: "%.1f", puntajeRiesgo))%",
                x: 50,
                y: yPosition,
                ancho: pageWidth - 100,
                tamaño: 12,
                peso: .regular,
                color: UIColor.black,
                alineacion: .left
            )
            
            yPosition += 20
            
            yPosition = dibujarTexto(
                en: cgContext,
                texto: "Categoría: \(categoria)",
                x: 50,
                y: yPosition,
                ancho: pageWidth - 100,
                tamaño: 12,
                peso: .regular,
                color: UIColor.black,
                alineacion: .left
            )
            
            yPosition += 40
            
            // Interpretación
            yPosition = dibujarTexto(
                en: cgContext,
                texto: "INTERPRETACIÓN:",
                x: 50,
                y: yPosition,
                ancho: pageWidth - 100,
                tamaño: 16,
                peso: .bold,
                color: UIColor.black,
                alineacion: .left
            )
            
            yPosition += 25
            
            yPosition = dibujarTexto(
                en: cgContext,
                texto: interpretacion,
                x: 50,
                y: yPosition,
                ancho: pageWidth - 100,
                tamaño: 12,
                peso: .regular,
                color: UIColor.black,
                alineacion: .left
            )
            
            yPosition += 40
            
            // Recomendaciones
            yPosition = dibujarRecomendacionesPronostico(
                en: cgContext,
                recomendaciones: recomendaciones,
                x: 50,
                y: yPosition,
                ancho: pageWidth - 100
            )
            
            // Footer
            dibujarFooter(en: cgContext, y: pageHeight - 100, ancho: pageWidth - 100, margen: 50)
        }
    }
}