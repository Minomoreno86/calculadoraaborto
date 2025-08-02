import SwiftUI
import UIKit
import SwiftData

struct BuenPronosticoView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var metodoCalculo: MetodoCalculoGestacion = .semanas
    @State private var edadMaterna: Int = 0
    @State private var semanasGestacion: Int = 0
    @State private var fechaUltimaRegla = Date().addingTimeInterval(-60 * 60 * 24 * 70) // 10 semanas atrás por defecto
    @State private var primerEmbarazo: Bool = false
    @State private var abortosPrevios: Int = 0
    
    // Síntomas
    @State private var sangradoVaginal: Bool = false
    @State private var dolorPelvico: Bool = false
    @State private var nauseasVomitos: Bool = false
    
    // Exámenes
    @State private var betaHCG: Double = 0
    @State private var progesterona: Double = 0
    
    // Ecografía
    @State private var usgRealizado: Bool = false
    @State private var sacoGestacional: Bool = false
    @State private var embrionVisible: Bool = false
    @State private var actividadCardiaca: Bool = false
    @State private var frecuenciaCardiaca: Double = 0
    
    // Antecedentes
    @State private var enfermedadesCronicas: Bool = false
    @State private var medicamentos: Bool = false
    @State private var tabaquismo: Bool = false
    
    @State private var mostrarResultados = false
    
    // MARK: - Apple Design System States
    @State private var headerAppeared = false
    @State private var sectionsAppeared = false
    @Namespace private var animationNamespace
    
    // MARK: - Computed Properties
    private var semanasCalculadas: Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: fechaUltimaRegla, to: Date())
        let dias = components.day ?? 0
        return max(0, dias / 7)
    }
    
    private var semanasGestacionActual: Int {
        return metodoCalculo == .semanas ? semanasGestacion : semanasCalculadas
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Fondo elegante con el mismo estilo de otras vistas
                ZStack {
                    // Fondo base rosa elegante
                    LinearGradient(
                        colors: [
                            Color.pink.opacity(0.12),
                            Color.pink.opacity(0.08),
                            Color.pink.opacity(0.15),
                            Color.pink.opacity(0.10),
                            Color.pink.opacity(0.08)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    
                    // Efectos de luz sutiles en la parte superior
                    RadialGradient(
                        colors: [Color.white.opacity(0.08), Color.clear],
                        center: .top,
                        startRadius: 50,
                        endRadius: 300
                    )
                    
                    // Overlay sutil para textura premium
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.12),
                            Color.clear,
                            Color.white.opacity(0.06),
                            Color.clear,
                            Color.white.opacity(0.10)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
                .ignoresSafeArea()
                
                ScrollView {
                    LazyVStack(spacing: 0) {
                        // Header moderno
                        AppleStyleBuenPronosticoHeader(
                            headerAppeared: $headerAppeared,
                            onCloseTap: { dismiss() }
                        )
                        .padding(.top, 8)
                        .padding(.horizontal, 20)
                        
                        // Contenido principal
                        ContenidoPrincipalBuenPronostico
                    }
                }
            }
            .navigationBarHidden(true)
            .onAppear {
                playEntranceAnimations()
            }
            .sheet(isPresented: $mostrarResultados) {
                let categoria = calcularPronostico()
                ResultadosPronosticoView(
                    categoria: categoria,
                    recomendaciones: obtenerRecomendaciones(categoria: categoria)
                )
            }
        }
    }
    
    @ViewBuilder
    private var ContenidoPrincipalBuenPronostico: some View {
        VStack(spacing: 28) {
            // Información Básica
            AppleStyleMedicalSectionBP(
                title: "Información Básica",
                icon: "person.crop.circle",
                color: Color(.systemBlue),
                appeared: $sectionsAppeared,
                delay: 0.1
            ) {
                VStack(spacing: 16) {
                    AppleStyleNumberFieldBP(
                        title: "Edad materna",
                        value: $edadMaterna,
                        placeholder: "Ingresa la edad",
                        icon: "person.fill",
                        unit: "años"
                    )
                    
                    // Selector de método de cálculo
                    AppleStyleMethodSelectorBP(
                        title: "Método de cálculo",
                        selection: $metodoCalculo,
                        icon: "calendar.badge.clock"
                    )
                    
                    // Campos condicionales según el método
                    if metodoCalculo == .semanas {
                        AppleStyleNumberFieldBP(
                            title: "Semanas de gestación",
                            value: $semanasGestacion,
                            placeholder: "Ingresa las semanas",
                            icon: "calendar.badge.clock",
                            unit: "semanas"
                        )
                    } else {
                        AppleStyleDateFieldBP(
                            title: "Fecha de última regla",
                            date: $fechaUltimaRegla,
                            icon: "calendar"
                        )
                        
                        AppleStyleCalculatedWeeksBP(
                            semanas: semanasCalculadas,
                            icono: "function"
                        )
                    }
                }
            }
            
            // Historia Obstétrica
            AppleStyleMedicalSectionBP(
                title: "Historia Obstétrica",
                icon: "doc.text.fill",
                color: Color(.systemPurple),
                appeared: $sectionsAppeared,
                delay: 0.2
            ) {
                VStack(spacing: 16) {
                    AppleStyleToggleBP(
                        title: "Primer embarazo",
                        isOn: $primerEmbarazo,
                        icon: "heart.circle"
                    )
                    
                    if !primerEmbarazo {
                        AppleStyleNumberFieldBP(
                            title: "Abortos previos",
                            value: $abortosPrevios,
                            placeholder: "Número",
                            icon: "exclamationmark.triangle",
                            unit: ""
                        )
                    }
                }
            }
            
            // Síntomas Actuales
            AppleStyleMedicalSectionBP(
                title: "Síntomas Actuales",
                icon: "stethoscope",
                color: Color(.systemOrange),
                appeared: $sectionsAppeared,
                delay: 0.3
            ) {
                VStack(spacing: 16) {
                    AppleStyleToggleBP(
                        title: "Sangrado vaginal",
                        isOn: $sangradoVaginal,
                        icon: "drop.fill"
                    )
                    
                    AppleStyleToggleBP(
                        title: "Dolor pélvico",
                        isOn: $dolorPelvico,
                        icon: "exclamationmark.circle"
                    )
                    
                    AppleStyleToggleBP(
                        title: "Náuseas y vómitos",
                        isOn: $nauseasVomitos,
                        icon: "face.dashed"
                    )
                }
            }
            
            // Exámenes de Laboratorio
            AppleStyleMedicalSectionBP(
                title: "Exámenes de Laboratorio",
                icon: "testtube.2",
                color: Color(.systemGreen),
                appeared: $sectionsAppeared,
                delay: 0.4
            ) {
                VStack(spacing: 16) {
                    AppleStyleDoubleFieldBP(
                        title: "Beta hCG",
                        value: $betaHCG,
                        placeholder: "Valor",
                        icon: "chart.line.uptrend.xyaxis",
                        unit: "mUI/mL"
                    )
                    
                    AppleStyleDoubleFieldBP(
                        title: "Progesterona",
                        value: $progesterona,
                        placeholder: "Valor",
                        icon: "waveform.path.ecg",
                        unit: "ng/mL"
                    )
                }
            }
            
            // Ecografía
            AppleStyleMedicalSectionBP(
                title: "Ecografía",
                icon: "camera.viewfinder",
                color: Color(.systemTeal),
                appeared: $sectionsAppeared,
                delay: 0.5
            ) {
                VStack(spacing: 16) {
                    AppleStyleToggleBP(
                        title: "USG realizado",
                        isOn: $usgRealizado,
                        icon: "camera.fill"
                    )
                    
                    if usgRealizado {
                        AppleStyleToggleBP(
                            title: "Saco gestacional visible",
                            isOn: $sacoGestacional,
                            icon: "circle.dotted"
                        )
                        
                        AppleStyleToggleBP(
                            title: "Embrión visible",
                            isOn: $embrionVisible,
                            icon: "figure.child.circle"
                        )
                        
                        AppleStyleToggleBP(
                            title: "Actividad cardíaca",
                            isOn: $actividadCardiaca,
                            icon: "heart.fill"
                        )
                        
                        if actividadCardiaca {
                            AppleStyleDoubleFieldBP(
                                title: "Frecuencia cardíaca",
                                value: $frecuenciaCardiaca,
                                placeholder: "Valor",
                                icon: "waveform.path.ecg.rectangle",
                                unit: "lpm"
                            )
                        }
                    }
                }
            }
            
            // Antecedentes
            AppleStyleMedicalSectionBP(
                title: "Antecedentes",
                icon: "doc.plaintext",
                color: Color(.systemRed),
                appeared: $sectionsAppeared,
                delay: 0.6
            ) {
                VStack(spacing: 16) {
                    AppleStyleToggleBP(
                        title: "Enfermedades crónicas",
                        isOn: $enfermedadesCronicas,
                        icon: "cross.fill"
                    )
                    
                    AppleStyleToggleBP(
                        title: "Medicamentos teratogénicos",
                        isOn: $medicamentos,
                        icon: "pills.fill"
                    )
                    
                    AppleStyleToggleBP(
                        title: "Tabaquismo",
                        isOn: $tabaquismo,
                        icon: "smoke.fill"
                    )
                }
            }
            
            // Evaluación Preliminar
            if edadMaterna > 0 && semanasGestacion > 0 {
                let categoria = calcularPronostico()
                AppleStyleResultPreview(
                    categoria: categoria,
                    color: colorParaPronostico(categoria),
                    appeared: $sectionsAppeared,
                    delay: 0.7
                )
            }
            
            // Botón principal
            AppleStyleMainButtonBP(
                title: "Ver Evaluación Completa",
                icon: "doc.text.magnifyingglass",
                isEnabled: edadMaterna > 0 && semanasGestacion > 0,
                appeared: $sectionsAppeared,
                delay: 0.8
            ) {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                    mostrarResultados = true
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 32)
        .padding(.bottom, 40)
    }
    
    // MARK: - Animaciones
    
    private func playEntranceAnimations() {
        withAnimation(.easeOut(duration: 0.6).delay(0.1)) {
            headerAppeared = true
        }
        
        withAnimation(.easeOut(duration: 0.8).delay(0.3)) {
            sectionsAppeared = true
        }
    }
    
    private func calcularPronostico() -> String {
        var puntaje = 50
        
        // Edad materna (Factor importante)
        if edadMaterna >= 20 && edadMaterna <= 35 {
            puntaje += 20
        } else if edadMaterna > 35 && edadMaterna <= 40 {
            puntaje -= 10
        } else if edadMaterna > 40 {
            puntaje -= 20
        } else if edadMaterna < 20 {
            puntaje -= 5
        }
        
        // Edad gestacional
        if semanasGestacionActual >= 8 && semanasGestacionActual <= 12 {
            puntaje += 15
        } else if semanasGestacionActual >= 6 && semanasGestacionActual < 8 {
            puntaje += 10
        } else if semanasGestacionActual < 6 {
            puntaje -= 10
        }
        
        // Historia obstétrica
        if primerEmbarazo {
            puntaje += 5
        } else if abortosPrevios >= 3 {
            puntaje -= 20
        } else if abortosPrevios >= 1 {
            puntaje -= 10
        }
        
        // Síntomas (factores negativos)
        if sangradoVaginal {
            puntaje -= 25
        }
        if dolorPelvico {
            puntaje -= 15
        }
        if nauseasVomitos {
            puntaje += 10 // Las náuseas son signo positivo en embarazo temprano
        }
        
        // Exámenes de laboratorio
        if betaHCG > 0 {
            if semanasGestacionActual >= 4 && semanasGestacionActual <= 12 {
                let betaEsperado = calcularBetaEsperado(semanas: semanasGestacionActual)
                if betaHCG >= betaEsperado * 0.8 {
                    puntaje += 15
                } else if betaHCG >= betaEsperado * 0.5 {
                    puntaje += 5
                } else {
                    puntaje -= 15
                }
            }
        }
        
        if progesterona > 0 {
            if progesterona >= 25 {
                puntaje += 15
            } else if progesterona >= 15 {
                puntaje += 5
            } else {
                puntaje -= 10
            }
        }
        
        // Ecografía
        if usgRealizado {
            if sacoGestacional && semanasGestacionActual >= 5 {
                puntaje += 10
            } else if !sacoGestacional && semanasGestacionActual >= 6 {
                puntaje -= 20
            }
            
            if embrionVisible && semanasGestacionActual >= 6 {
                puntaje += 15
            } else if !embrionVisible && semanasGestacionActual >= 7 {
                puntaje -= 15
            }
            
            if actividadCardiaca && semanasGestacionActual >= 6 {
                puntaje += 20
                
                if frecuenciaCardiaca >= 120 && frecuenciaCardiaca <= 180 {
                    puntaje += 10
                } else if frecuenciaCardiaca > 0 {
                    puntaje += 5
                }
            } else if !actividadCardiaca && semanasGestacionActual >= 7 {
                puntaje -= 25
            }
        }
        
        // Antecedentes
        if enfermedadesCronicas {
            puntaje -= 15
        }
        if medicamentos {
            puntaje -= 20
        }
        if tabaquismo {
            puntaje -= 15
        }
        
        // Clasificación final
        switch puntaje {
        case 85...120: return "Excelente"
        case 70..<85: return "Muy Bueno"
        case 55..<70: return "Bueno"
        case 40..<55: return "Regular"
        case 25..<40: return "Preocupante"
        default: return "Alto Riesgo"
        }
    }
    
    private func calcularBetaEsperado(semanas: Int) -> Double {
        // Valores aproximados de Beta hCG por semana de gestación
        switch semanas {
        case 4: return 400
        case 5: return 1000
        case 6: return 3000
        case 7: return 8000
        case 8: return 20000
        case 9: return 45000
        case 10: return 80000
        case 11: return 120000
        case 12: return 150000
        default: return 1000
        }
    }
    
    // MARK: - Sistema de Recomendaciones Médicas
    private func obtenerRecomendaciones(categoria: String) -> [String] {
        var recomendaciones: [String] = []
        
        // Recomendaciones generales básicas
        recomendaciones.append("Seguimiento médico periódico según protocolo obstétrico")
        recomendaciones.append("Mantenimiento de ácido fólico (400-800 mcg/día)")
        
        switch categoria {
        case "Excelente":
            recomendaciones.append("Continuar con controles prenatales rutinarios")
            recomendaciones.append("Mantener estilo de vida saludable")
            recomendaciones.append("Próximo control en 4 semanas si es asintomática")
            recomendaciones.append("Iniciar suplementación con hierro si indicado")
            
        case "Muy Bueno":
            recomendaciones.append("Controles prenatales cada 3-4 semanas")
            recomendaciones.append("Monitoreo de síntomas de alerta")
            recomendaciones.append("Ecografía de control según indicación médica")
            recomendaciones.append("Evaluación nutricional y peso materno")
            
        case "Bueno":
            recomendaciones.append("Controles más frecuentes cada 2-3 semanas")
            recomendaciones.append("Monitoreo cercano de síntomas (sangrado, dolor)")
            recomendaciones.append("Ecografía de seguimiento en 1-2 semanas")
            recomendaciones.append("Evaluación de laboratorios (Beta hCG, progesterona)")
            
        case "Regular":
            recomendaciones.append("Control médico en 1-2 semanas")
            recomendaciones.append("Seguimiento estrecho de síntomas de alerta")
            recomendaciones.append("Ecografía transvaginal de control próxima")
            recomendaciones.append("Considerar suplementación con progesterona si indicado")
            recomendaciones.append("Evaluación de factores de riesgo modificables")
            
        case "Preocupante":
            recomendaciones.append("Control médico en 3-7 días")
            recomendaciones.append("Monitoreo seriado de Beta hCG cada 48-72 horas")
            recomendaciones.append("Ecografía transvaginal urgente si no se ha realizado")
            recomendaciones.append("Evaluación de viabilidad embrionaria")
            recomendaciones.append("Considerar interconsulta con especialista en medicina materno-fetal")
            recomendaciones.append("Educación sobre síntomas de alarma")
            
        case "Alto Riesgo":
            recomendaciones.append("Evaluación médica URGENTE (< 24-48 horas)")
            recomendaciones.append("Seguimiento seriado de Beta hCG cada 48 horas")
            recomendaciones.append("Ecografía transvaginal urgente")
            recomendaciones.append("Evaluación de embarazo ectópico si procede")
            recomendaciones.append("Interconsulta inmediata con gineco-obstetra")
            recomendaciones.append("Hospitalización si sangrado activo moderado-severo")
            recomendaciones.append("Preparación para posible intervención quirúrgica")
            
        default:
            recomendaciones.append("Evaluación médica inmediata")
        }
        
        // Recomendaciones específicas según síntomas presentes
        if sangradoVaginal {
            recomendaciones.append("Reposo relativo mientras persista el sangrado")
            recomendaciones.append("Evitar actividad física intensa y relaciones sexuales")
        }
        
        if dolorPelvico {
            recomendaciones.append("Evaluación del dolor: intensidad, localización, irradiación")
            recomendaciones.append("Descartar complicaciones como embarazo ectópico")
        }
        
        if !nauseasVomitos && semanasGestacionActual >= 6 {
            recomendaciones.append("Evaluación adicional por ausencia de síntomas típicos")
        }
        
        if abortosPrevios >= 2 {
            recomendaciones.append("Considerar estudio de aborto recurrente")
            recomendaciones.append("Evaluación genética y trombofílica si procede")
        }
        
        if tabaquismo {
            recomendaciones.append("Cesación tabáquica inmediata - referir a programa especializado")
        }
        
        if enfermedadesCronicas {
            recomendaciones.append("Optimización del manejo de comorbilidades")
            recomendaciones.append("Coordinar atención multidisciplinaria")
        }
        
        return recomendaciones
    }
    
    private func colorParaPronostico(_ categoria: String) -> Color {
        switch categoria {
        case "Excelente": return .green
        case "Muy Bueno": return Color(.systemGreen)
        case "Bueno": return .blue
        case "Regular": return .orange
        case "Preocupante": return Color(.systemOrange)
        case "Alto Riesgo": return .red
        default: return .red
        }
    }
}

struct ResultadosPronosticoView: View {
    let categoria: String
    let recomendaciones: [String]
    @Environment(\.dismiss) private var dismiss
    
    @State private var headerAppeared = false
    @State private var sectionsAppeared = false
    
    // Estados para compartir y guardar
    @State private var mostrandoCompartir = false
    @State private var pdfData: Data?
    @State private var mostrandoAlerta = false
    @State private var mensajeAlerta = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Fondo elegante
                ZStack {
                    LinearGradient(
                        colors: [
                            Color.pink.opacity(0.12),
                            Color.pink.opacity(0.08),
                            Color.pink.opacity(0.15),
                            Color.pink.opacity(0.10),
                            Color.pink.opacity(0.06)
                        ], 
                        startPoint: .topLeading, 
                        endPoint: .bottomTrailing
                    )
                    .ignoresSafeArea()
                    
                    // Efectos de luz
                    ForEach(0..<3, id: \.self) { i in
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [
                                        Color.pink.opacity(0.3),
                                        Color.clear
                                    ],
                                    center: .center,
                                    startRadius: 50,
                                    endRadius: 150
                                )
                            )
                            .frame(width: 100, height: 100)
                            .offset(
                                x: CGFloat.random(in: -150...150),
                                y: CGFloat.random(in: -200...200)
                            )
                            .blur(radius: 20)
                    }
                }
                
                ScrollView {
                    VStack(spacing: 28) {
                        // Header con resultado principal
                        VStack(spacing: 24) {
                            Image(systemName: iconoParaCategoria(categoria))
                                .font(.system(size: 80, weight: .light))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [colorParaPronostico(categoria), colorParaPronostico(categoria).opacity(0.7)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .scaleEffect(headerAppeared ? 1.0 : 0.5)
                                .opacity(headerAppeared ? 1.0 : 0.0)
                                .animation(.spring(response: 0.8, dampingFraction: 0.6).delay(0.1), value: headerAppeared)
                            
                            VStack(spacing: 8) {
                                Text("Pronóstico:")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(.secondary)
                                
                                Text(categoria)
                                    .font(.system(size: 34, weight: .bold, design: .rounded))
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [colorParaPronostico(categoria), colorParaPronostico(categoria).opacity(0.8)],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                
                                Text(descripcionParaCategoria(categoria))
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                            .scaleEffect(headerAppeared ? 1.0 : 0.8)
                            .opacity(headerAppeared ? 1.0 : 0.0)
                            .animation(.spring(response: 0.8, dampingFraction: 0.6).delay(0.3), value: headerAppeared)
                        }
                        .padding(.horizontal)
                        .padding(.top, 20)
                        
                        // Sección de recomendaciones médicas
                        AppleStyleMedicalSectionBP(
                            title: "Recomendaciones Médicas",
                            icon: "stethoscope",
                            color: colorParaPronostico(categoria),
                            appeared: $sectionsAppeared,
                            delay: 0.5
                        ) {
                            VStack(alignment: .leading, spacing: 16) {
                                ForEach(Array(recomendaciones.enumerated()), id: \.offset) { index, recomendacion in
                                    HStack(alignment: .top, spacing: 12) {
                                        Circle()
                                            .fill(colorParaPronostico(categoria))
                                            .frame(width: 8, height: 8)
                                            .padding(.top, 6)
                                        
                                        Text(recomendacion)
                                            .font(.system(size: 16, weight: .medium))
                                            .foregroundColor(.primary)
                                            .fixedSize(horizontal: false, vertical: true)
                                        
                                        Spacer()
                                    }
                                    .opacity(sectionsAppeared ? 1.0 : 0.0)
                                    .offset(x: sectionsAppeared ? 0 : 50)
                                    .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.7 + Double(index) * 0.1), value: sectionsAppeared)
                                }
                            }
                        }
                        
                        // Botones de acción
                        VStack(spacing: 16) {
                            // Primera fila de botones
                            HStack(spacing: 16) {
                                // Botón guardar
                                AppleStyleMainBuenPronosticoButton(
                                    title: "Guardar",
                                    icon: "folder.fill.badge.plus",
                                    backgroundColor: LinearGradient(
                                        colors: [.blue, .blue.opacity(0.8)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                ) {
                                    guardarResultadoPronostico()
                                }
                                
                                // Botón compartir PDF
                                AppleStyleMainBuenPronosticoButton(
                                    title: "Compartir PDF",
                                    icon: "square.and.arrow.up",
                                    backgroundColor: LinearGradient(
                                        colors: [.purple, .purple.opacity(0.8)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                ) {
                                    generarYCompartirPDFPronostico()
                                }
                            }
                        }
                        .padding(.horizontal)
                        
                        Spacer(minLength: 100)
                    }
                    .padding(.horizontal)
                }
            }
            .navigationBarHidden(true)
            .overlay(alignment: .topTrailing) {
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(.systemGray), Color(UIColor.systemGray2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .background(
                            Circle()
                                .fill(Color(UIColor.systemGray6))
                                .frame(width: 32, height: 32)
                        )
                }
                .padding(.top, 50)
                .padding(.trailing, 20)
            }
            .onAppear {
                playEntranceAnimations()
            }
            .sheet(isPresented: $mostrandoCompartir, content: {
                if let pdfData = pdfData {
                    ActivityViewController(activityItems: [pdfData])
                }
            })
            .alert("Información", isPresented: $mostrandoAlerta) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(mensajeAlerta)
            }
        }
    }
    
    private func playEntranceAnimations() {
        withAnimation(.easeOut(duration: 0.8)) {
            headerAppeared = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation(.easeOut(duration: 0.8)) {
                sectionsAppeared = true
            }
        }
    }
    
    private func descripcionParaCategoria(_ categoria: String) -> String {
        switch categoria {
        case "Excelente": return "Embarazo con pronóstico muy favorable"
        case "Muy Bueno": return "Embarazo con pronóstico favorable"
        case "Bueno": return "Embarazo con pronóstico bueno, seguimiento rutinario"
        case "Regular": return "Embarazo que requiere seguimiento más cercano"
        case "Preocupante": return "Embarazo que requiere evaluación y seguimiento estricto"
        case "Alto Riesgo": return "Embarazo de alto riesgo, requiere atención médica urgente"
        default: return "Evaluación completada"
        }
    }
    
    private func colorParaPronostico(_ categoria: String) -> Color {
        switch categoria {
        case "Excelente": return .green
        case "Muy Bueno": return Color(.systemGreen)
        case "Bueno": return .blue
        case "Regular": return .orange
        case "Preocupante": return Color(.systemOrange)
        case "Alto Riesgo": return .red
        default: return .red
        }
    }
    
    private func iconoParaCategoria(_ categoria: String) -> String {
        switch categoria {
        case "Excelente": return "star.fill"
        case "Muy Bueno": return "checkmark.seal.fill"
        case "Bueno": return "checkmark.circle.fill"
        case "Regular": return "exclamationmark.triangle.fill"
        case "Preocupante": return "exclamationmark.triangle.fill"
        case "Alto Riesgo": return "xmark.circle.fill"
        default: return "xmark.circle.fill"
        }
    }
    
    // MARK: - Métodos de Guardar y Compartir
    
    private func guardarResultadoPronostico() {
        // Crear el informe con los datos actuales
        let informe = InformeMedico(
            tipo: .buenPronostico,
            fecha: Date(),
            interpretacion: categoria,
            recomendaciones: recomendaciones,
            datosEspecificos: [
                "categoria": categoria,
                "descripcion": descripcionParaCategoria(categoria),
                "color": colorParaPronostico(categoria).description,
                "icono": iconoParaCategoria(categoria)
            ]
        )
        
        // Guardar usando InformesManager
        InformesManager.shared.agregarInforme(informe)
        
        // Mostrar confirmación
        mensajeAlerta = "✅ Resultado guardado exitosamente"
        mostrandoAlerta = true
        
        // Ocultar alerta después de 2 segundos
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            mostrandoAlerta = false
        }
    }
    
    private func generarYCompartirPDFPronostico() {
        mensajeAlerta = "Generando PDF..."
        mostrandoAlerta = true
        
        DispatchQueue.global(qos: .userInitiated).async {
            let pdfDataGenerado = PDFGenerator.generarPDFBuenPronostico(
                categoria: categoria,
                recomendaciones: recomendaciones,
                descripcion: descripcionParaCategoria(categoria)
            )
            
            DispatchQueue.main.async {
                if let pdfDataGenerado = pdfDataGenerado {
                    self.pdfData = pdfDataGenerado
                    self.mostrandoCompartir = true
                    mostrandoAlerta = false
                } else {
                    mensajeAlerta = "Error al generar el PDF"
                    mostrandoAlerta = true
                }
            }
        }
    }
}

// MARK: - Apple Style Components for Buen Pronóstico

struct AppleStyleBuenPronosticoHeader: View {
    @Binding var headerAppeared: Bool
    let onCloseTap: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            // Header with close button
            HStack {
                Button(action: onCloseTap) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(.systemGray), Color(UIColor.systemGray2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .background(
                            Circle()
                                .fill(Color(UIColor.systemGray6))
                                .frame(width: 32, height: 32)
                        )
                        .contentShape(Circle())
                        .accessibilityLabel("Cerrar")
                }
                .buttonStyle(AppleButtonStyle())
                
                Spacer()
            }
            
            // Buen Pronóstico Icon and Title
            VStack(spacing: 20) {
                // Ícono médico con efectos elegantes
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.pink.opacity(0.3), Color.clear],
                                center: .center,
                                startRadius: 20,
                                endRadius: 80
                            )
                        )
                        .frame(width: 120, height: 120)
                        .scaleEffect(headerAppeared ? 1.0 : 0.5)
                        .opacity(headerAppeared ? 1.0 : 0.0)
                        .animation(.spring(response: 0.8, dampingFraction: 0.6).delay(0.2), value: headerAppeared)
                    
                    Image(systemName: "heart.circle.fill")
                        .font(.system(size: 60, weight: .medium))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color.pink, Color.pink.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .symbolRenderingMode(.hierarchical)
                        .scaleEffect(headerAppeared ? 1.0 : 0.3)
                        .animation(.spring(response: 0.9, dampingFraction: 0.7).delay(0.3), value: headerAppeared)
                }
                
                VStack(spacing: 8) {
                    Text("Evaluación de")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.secondary)
                        .opacity(headerAppeared ? 1.0 : 0.0)
                        .offset(y: headerAppeared ? 0 : 20)
                        .animation(.easeOut(duration: 0.6).delay(0.4), value: headerAppeared)
                    
                    Text("Buen Pronóstico")
                        .font(.system(size: 32, weight: .black))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color.pink, Color.pink.opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .opacity(headerAppeared ? 1.0 : 0.0)
                        .offset(y: headerAppeared ? 0 : 30)
                        .animation(.easeOut(duration: 0.7).delay(0.5), value: headerAppeared)
                    
                    Text("Análisis Integral de Factores")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.secondary)
                        .opacity(headerAppeared ? 1.0 : 0.0)
                        .offset(y: headerAppeared ? 0 : 25)
                        .animation(.easeOut(duration: 0.6).delay(0.6), value: headerAppeared)
                }
            }
        }
    }
}

struct AppleStyleMedicalSectionBP<Content: View>: View {
    let title: String
    let icon: String
    let color: Color
    @Binding var appeared: Bool
    let delay: Double
    let content: Content
    
    init(title: String, icon: String, color: Color, appeared: Binding<Bool>, delay: Double, @ViewBuilder content: () -> Content) {
        self.title = title
        self.icon = icon
        self.color = color
        self._appeared = appeared
        self.delay = delay
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Header de la sección
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.15))
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(color)
                }
                .scaleEffect(appeared ? 1.0 : 0.8)
                .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(delay), value: appeared)
                
                Text(title)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.primary)
                
                Spacer()
            }
            .opacity(appeared ? 1.0 : 0.0)
            .offset(x: appeared ? 0 : -30)
            .animation(.easeOut(duration: 0.6).delay(delay), value: appeared)
            
            // Contenido
            content
                .opacity(appeared ? 1.0 : 0.0)
                .offset(y: appeared ? 0 : 20)
                .animation(.easeOut(duration: 0.7).delay(delay + 0.1), value: appeared)
        }
        .padding(24)
        .background(
            ZStack {
                // Fondo glassmorphism
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(UIColor.systemBackground).opacity(0.85))
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.25),
                                        Color.white.opacity(0.05)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    )
                
                // Borde sutil
                RoundedRectangle(cornerRadius: 20)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.6),
                                Color.white.opacity(0.1)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
        )
        .shadow(color: color.opacity(0.08), radius: 20, x: 0, y: 8)
        .shadow(color: .black.opacity(0.03), radius: 1, x: 0, y: 1)
        .scaleEffect(appeared ? 1.0 : 0.95)
        .animation(.spring(response: 0.7, dampingFraction: 0.8).delay(delay), value: appeared)
    }
}

struct AppleStyleNumberFieldBP: View {
    let title: String
    @Binding var value: Int
    let placeholder: String
    let icon: String
    let unit: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(.systemBlue))
                    .frame(width: 20)
                
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
            }
            
            HStack {
                            TextField(placeholder, value: $value, format: .number)
                .font(.system(size: 18, weight: .medium))
                
                if !unit.isEmpty {
                    Text(unit)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(UIColor.systemGray6).opacity(0.5))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(UIColor.systemGray4).opacity(0.3), lineWidth: 1)
            )
        }
    }
}

struct AppleStyleDoubleFieldBP: View {
    let title: String
    @Binding var value: Double
    let placeholder: String
    let icon: String
    let unit: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(.systemGreen))
                    .frame(width: 20)
                
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
            }
            
            HStack {
                TextField(placeholder, value: $value, format: .number)
                    .font(.system(size: 18, weight: .medium))
                
                if !unit.isEmpty {
                    Text(unit)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(UIColor.systemGray6).opacity(0.5))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(UIColor.systemGray4).opacity(0.3), lineWidth: 1)
            )
        }
    }
}

struct AppleStyleToggleBP: View {
    let title: String
    @Binding var isOn: Bool
    let icon: String
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(isOn ? Color(.systemBlue).opacity(0.15) : Color(UIColor.systemGray6))
                    .frame(width: 36, height: 36)
                
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(isOn ? Color(.systemBlue) : Color(.systemGray))
            }
            .animation(.easeInOut(duration: 0.2), value: isOn)
            
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.primary)
            
            Spacer()
            
            Toggle("", isOn: $isOn)
                .labelsHidden()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(isOn ? Color(.systemBlue).opacity(0.05) : Color(UIColor.systemGray6).opacity(0.3))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isOn ? Color(.systemBlue).opacity(0.3) : Color(UIColor.systemGray4).opacity(0.2), lineWidth: 1)
        )
        .animation(.easeInOut(duration: 0.3), value: isOn)
    }
}

struct AppleStyleResultPreview: View {
    let categoria: String
    let color: Color
    @Binding var appeared: Bool
    let delay: Double
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 50, height: 50)
                
                Image(systemName: iconoParaCategoria(categoria))
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(color)
            }
            .scaleEffect(appeared ? 1.0 : 0.5)
            .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(delay), value: appeared)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Pronóstico Preliminar")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.secondary)
                
                Text(categoria)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(color)
            }
            
            Spacer()
            
            Text("Vista previa")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.secondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(UIColor.systemGray6))
                )
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(color.opacity(0.08))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(color.opacity(0.3), lineWidth: 1)
        )
        .opacity(appeared ? 1.0 : 0.0)
        .offset(y: appeared ? 0 : 20)
        .animation(.easeOut(duration: 0.6).delay(delay), value: appeared)
    }
    
    private func iconoParaCategoria(_ categoria: String) -> String {
        switch categoria {
        case "Excelente": return "star.fill"
        case "Muy Bueno": return "checkmark.seal.fill"
        case "Bueno": return "checkmark.circle.fill"
        case "Regular": return "exclamationmark.triangle.fill"
        case "Preocupante": return "exclamationmark.triangle.fill"
        case "Alto Riesgo": return "xmark.circle.fill"
        default: return "xmark.circle.fill"
        }
    }
}

struct AppleStyleMainButtonBP: View {
    let title: String
    let icon: String
    let isEnabled: Bool
    @Binding var appeared: Bool
    let delay: Double
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
            }
            .foregroundColor(isEnabled ? .white : .secondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .padding(.horizontal, 24)
            .background(
                LinearGradient(
                    colors: isEnabled ? [Color.pink, Color.pink.opacity(0.8)] : [Color(UIColor.systemGray4), Color(UIColor.systemGray5)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(16)
            .shadow(color: isEnabled ? Color.pink.opacity(0.3) : Color.clear, radius: 12, x: 0, y: 6)
            .scaleEffect(isPressed && isEnabled ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: isPressed)
        }
        .disabled(!isEnabled)
        .buttonStyle(PlainButtonStyle())
        .pressEvents {
            if isEnabled {
                withAnimation(.easeInOut(duration: 0.15)) {
                    isPressed = true
                }
            }
        } onRelease: {
            withAnimation(.easeInOut(duration: 0.15)) {
                isPressed = false
            }
        }
        .opacity(appeared ? 1.0 : 0.0)
        .offset(y: appeared ? 0 : 30)
        .animation(Animation.spring(response: 0.7, dampingFraction: 0.8).delay(delay), value: appeared)
        .accessibilityLabel(title)
        .accessibilityHint(isEnabled ? "Toca para ver la evaluación completa" : "Completa los datos requeridos para continuar")
    }
}

struct AppleStyleMethodSelectorBP: View {
    let title: String
    @Binding var selection: MetodoCalculoGestacion
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(Color(.systemBlue))
                
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
            }
            
            HStack(spacing: 0) {
                ForEach(MetodoCalculoGestacion.allCases, id: \.self) { metodo in
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            selection = metodo
                        }
                    }) {
                        Text(metodo.rawValue)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(selection == metodo ? .white : Color(.systemBlue))
                            .padding(.vertical, 12)
                            .padding(.horizontal, 16)
                            .frame(maxWidth: .infinity)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(selection == metodo ? Color(.systemBlue) : Color.clear)
                            )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color(.systemBlue), lineWidth: 1)
            )
        }
        .padding()
        .background(Color(UIColor.systemGray6).opacity(0.5))
        .cornerRadius(12)
    }
}

struct AppleStyleDateFieldBP: View {
    let title: String
    @Binding var date: Date
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(Color(.systemBlue))
                
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
            }
            
            DatePicker(
                "",
                selection: $date,
                in: ...Date(),
                displayedComponents: .date
            )
            .datePickerStyle(CompactDatePickerStyle())
            .accentColor(Color(.systemBlue))
        }
        .padding()
        .background(Color(UIColor.systemGray6).opacity(0.5))
        .cornerRadius(12)
    }
}

struct AppleStyleCalculatedWeeksBP: View {
    let semanas: Int
    let icono: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: icono)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(Color(.systemGreen))
                
                Text("Semanas calculadas")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
                
                Spacer()
                
                Text("Automático")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color(.systemGreen))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color(.systemGreen).opacity(0.1))
                    .cornerRadius(6)
            }
            
            HStack {
                Text("\(semanas)")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(Color(.systemGreen))
                
                Text("semanas")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.secondary)
                
                Spacer()
            }
        }
        .padding()
        .background(
            LinearGradient(
                colors: [Color(.systemGreen).opacity(0.05), Color(.systemGreen).opacity(0.02)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color(.systemGreen).opacity(0.3), lineWidth: 1)
        )
    }
}

struct AppleStyleMainBuenPronosticoButton: View {
    let title: String
    let icon: String
    let backgroundColor: LinearGradient
    let action: () -> Void
    
    @State private var isPressed = false
    @State private var appeared = false
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
            }
            .padding()
            .frame(height: 54)
            .background(
                ZStack {
                    backgroundColor
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
            )
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isPressed ? 0.96 : 1.0)
        .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 4)
        .opacity(appeared ? 1.0 : 0.0)
        .offset(y: appeared ? 0 : 20)
        .animation(.easeOut(duration: 0.4), value: appeared)
        .animation(.easeInOut(duration: 0.15), value: isPressed)
        .pressEvents {
            withAnimation(.easeInOut(duration: 0.15)) {
                isPressed = true
            }
        } onRelease: {
            withAnimation(.easeInOut(duration: 0.15)) {
                isPressed = false
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6).delay(0.2)) {
                appeared = true
            }
        }
    }
}

// MARK: - ActivityViewController para compartir PDFs
struct ActivityViewController: UIViewControllerRepresentable {
    let activityItems: [Any]
    let applicationActivities: [UIActivity]? = nil

    func makeUIViewController(context: UIViewControllerRepresentableContext<ActivityViewController>) -> UIActivityViewController {
        return UIActivityViewController(activityItems: activityItems, applicationActivities: applicationActivities)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: UIViewControllerRepresentableContext<ActivityViewController>) {
        // No updates needed
    }
}

#Preview {
    BuenPronosticoView()
}