import SwiftUI
import SwiftData
import UIKit

struct EvaluacionEmbarazadaView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    // Datos básicos
    @State private var edadMaterna: Int = 0
    @State private var peso: Double = 0.0
    @State private var talla: Double = 0.0
    @State private var fechaUltimaMenstruacion = Date()
    
    // Síntomas
    @State private var sangradoVaginal = false
    @State private var dolorPelvico = false
    @State private var calambresPelvicos = false
    
    // Exámenes de laboratorio
    @State private var realizarExamenesLaboratorio = false
    @State private var betaHCGInicial: Double = 0.0
    @State private var betaHCG48h: Double = 0.0
    @State private var progesterona: Double = 0.0
    
    // USG (Ecografía)
    @State private var usgRealizado = false
    @State private var sacoGestacionalVisible = false
    @State private var embrionVisible = false
    @State private var actividadCardiaca = false
    @State private var hematoma = false
    @State private var frecuenciaCardiaca: Double = 0.0
    @State private var longitudCraneoCaudal: Double = 0.0
    @State private var abortosPrevios: Int = 0
    
    @State private var mostrarResultados = false
    @State private var evaluacionCompleta: EvaluacionEmbarazada?
    
    var body: some View {
        NavigationStack {
            ContenidoPrincipalEmbarazada
        }
        .background(fondoEleganteEmbarazada)
        .sheet(isPresented: $mostrarResultados) {
            if let evaluacion = evaluacionCompleta {
                ResultadosEmbarazadaViewCompleta(evaluacion: evaluacion)
            }
        }
    }
    
    // MARK: - Vistas Privadas
    
    @ViewBuilder
    private var ContenidoPrincipalEmbarazada: some View {
        ScrollView {
            VStack(spacing: 24) {
                HeaderMedicoEmbarazada()
                    .padding(.top, 20)
                
                VStack(spacing: 20) {
                    SeccionInformacionBasicaEmbarazada
                    SeccionFechaUltimaMenstruacion
                    if edadGestacionalCalculada.semanas > 0 {
                        SeccionInformacionCalculada
                    }
                    SeccionSintomasEmbarazada
                    SeccionAntecedentesGinecoObstetricos
                    SeccionExamenesLaboratorio
                    SeccionEcografia
                    SeccionEvaluacionEmbarazada
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
        .navigationTitle("Evaluación de Embarazo")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancelar") {
                    dismiss()
                }
                .foregroundColor(.purple)
            }
        }
    }
    
    @ViewBuilder
    private var SeccionInformacionBasicaEmbarazada: some View {
        SeccionMedicaEleganteEmbarazada(
            titulo: "Información Básica",
            icono: "figure.and.child.holdinghands",
            color: Color(.systemPurple)
        ) {
            VStack(spacing: 16) {
                CampoMedicoEleganteEmbarazada(
                    titulo: "Edad materna",
                    valor: $edadMaterna,
                    placeholder: "Años",
                    icono: "calendar"
                )
                
                CampoMedicoEleganteDoubleEmbarazada(
                    titulo: "Peso",
                    valor: $peso,
                    placeholder: "kg",
                    icono: "scalemass"
                )
                
                CampoMedicoEleganteDoubleEmbarazada(
                    titulo: "Talla", 
                    valor: $talla,
                    placeholder: "cm",
                    icono: "ruler"
                )
            }
        }
    }
    
    @ViewBuilder
    private var SeccionFechaUltimaMenstruacion: some View {
        SeccionMedicaEleganteEmbarazada(
            titulo: "Fecha de Última Menstruación",
            icono: "calendar.badge.clock",
            color: Color(.systemPink)
        ) {
            DatePicker("FUM", selection: $fechaUltimaMenstruacion, displayedComponents: .date)
                .datePickerStyle(.compact)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemBackground))
                        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
                )
        }
    }
    
    @ViewBuilder
    private var SeccionSintomasEmbarazada: some View {
        SeccionMedicaEleganteEmbarazada(
            titulo: "Síntomas Actuales",
            icono: "heart.text.square",
            color: Color(.systemOrange)
        ) {
            VStack(spacing: 12) {
                ToggleRiesgoEleganteEmbarazada(titulo: "Sangrado vaginal", isOn: $sangradoVaginal, icono: "drop.fill")
                ToggleRiesgoEleganteEmbarazada(titulo: "Dolor pélvico", isOn: $dolorPelvico, icono: "figure.walk.motion")
                ToggleRiesgoEleganteEmbarazada(titulo: "Calambres pélvicos", isOn: $calambresPelvicos, icono: "waveform.path.ecg")
            }
        }
    }
    
    @ViewBuilder
    private var SeccionAntecedentesGinecoObstetricos: some View {
        SeccionMedicaEleganteEmbarazada(
            titulo: "Antecedentes Gineco-Obstétricos",
            icono: "doc.text",
            color: Color(.systemRed)
        ) {
            VStack(spacing: 16) {
                CampoMedicoEleganteEmbarazada(
                    titulo: "Abortos previos",
                    valor: $abortosPrevios,
                    placeholder: "Número",
                    icono: "exclamationmark.triangle"
                )
            }
        }
    }
    
    @ViewBuilder
    private var SeccionExamenesLaboratorio: some View {
        SeccionMedicaEleganteEmbarazada(
            titulo: "Exámenes de Laboratorio",
            icono: "testtube.2",
            color: Color(.systemBlue)
        ) {
            VStack(spacing: 16) {
                ToggleRiesgoEleganteEmbarazada(
                    titulo: "¿Se realizaron exámenes de laboratorio?",
                    isOn: $realizarExamenesLaboratorio,
                    icono: "testtube.2"
                )
                
                if realizarExamenesLaboratorio {
                    VStack(spacing: 16) {
                        CampoMedicoEleganteDoubleEmbarazada(
                            titulo: "Beta hCG inicial",
                            valor: $betaHCGInicial,
                            placeholder: "mUI/mL",
                            icono: "drop.triangle"
                        )
                        
                        CampoMedicoEleganteDoubleEmbarazada(
                            titulo: "Beta hCG (48h)",
                            valor: $betaHCG48h,
                            placeholder: "mUI/mL",
                            icono: "drop.triangle.fill"
                        )
                        
                        CampoMedicoEleganteDoubleEmbarazada(
                            titulo: "Progesterona",
                            valor: $progesterona,
                            placeholder: "ng/mL",
                            icono: "circle.hexagongrid.fill"
                        )
                    }
                    .transition(.opacity.combined(with: .scale))
                }
            }
        }
    }
    
    @ViewBuilder
    private var SeccionEcografia: some View {
        SeccionMedicaEleganteEmbarazada(
            titulo: "Ecografía (USG)",
            icono: "waveform.path.ecg.rectangle",
            color: Color(.systemIndigo)
        ) {
            VStack(spacing: 16) {
                ToggleRiesgoEleganteEmbarazada(titulo: "USG realizado", isOn: $usgRealizado, icono: "checkmark.circle")
                
                if usgRealizado {
                    VStack(spacing: 12) {
                        ToggleRiesgoEleganteEmbarazada(titulo: "Saco gestacional visible", isOn: $sacoGestacionalVisible, icono: "circle.dotted")
                        ToggleRiesgoEleganteEmbarazada(titulo: "Embrión visible", isOn: $embrionVisible, icono: "person.crop.circle")
                        ToggleRiesgoEleganteEmbarazada(titulo: "Actividad cardíaca", isOn: $actividadCardiaca, icono: "heart.fill")
                        ToggleRiesgoEleganteEmbarazada(titulo: "Hematoma presente", isOn: $hematoma, icono: "exclamationmark.triangle.fill")
                        
                        if actividadCardiaca {
                            CampoMedicoEleganteDoubleEmbarazada(
                                titulo: "Frecuencia cardíaca",
                                valor: $frecuenciaCardiaca,
                                placeholder: "lpm",
                                icono: "waveform.path.ecg"
                            )
                        }
                        
                        if embrionVisible {
                            CampoMedicoEleganteDoubleEmbarazada(
                                titulo: "Longitud cráneo-caudal",
                                valor: $longitudCraneoCaudal,
                                placeholder: "mm",
                                icono: "ruler"
                            )
                        }
                    }
                    .padding(.leading, 20)
                }
            }
        }
    }
    
        @ViewBuilder 
    private var SeccionInformacionCalculada: some View {
        SeccionMedicaEleganteEmbarazada(
            titulo: "Información Calculada",
            icono: "brain.head.profile",
            color: Color(.systemTeal)
        ) {
            let imc = calcularIMC()
            let edadGest = edadGestacionalCalculada
            
            VStack(spacing: 16) {
                // Edad Gestacional (calculada automáticamente)
                    HStack {
                    Image(systemName: "calendar.badge.plus")
                        .foregroundColor(Color(.systemPurple))
                        .font(.title2)
                        .frame(width: 20)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Edad Gestacional")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)
                        
                        Text("\(edadGest.semanas) semanas + \(edadGest.dias) días")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(Color(.systemPurple))
                    }
                    
                        Spacer()
                    
                    Text(faseEmbarazo(edadGest.semanas))
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color(.systemPurple).opacity(0.1))
                        .foregroundColor(Color(.systemPurple))
                        .cornerRadius(8)
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemBackground))
                        .shadow(color: Color(.systemPurple).opacity(0.1), radius: 5, x: 0, y: 2)
                )
                
                // IMC (solo si se han ingresado peso y talla)
                if peso > 0 && talla > 0 {
                        HStack {
                        Image(systemName: "heart.text.square")
                            .foregroundColor(colorParaIMC(imc))
                                .font(.title2)
                            .frame(width: 20)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Índice de Masa Corporal")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.primary)
                            
                            Text(String(format: "%.1f kg/m²", imc))
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(colorParaIMC(imc))
                        }
                        
                        Spacer()
                        
                        Text(categoriaIMC(imc))
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(colorParaIMC(imc).opacity(0.1))
                            .foregroundColor(colorParaIMC(imc))
                            .cornerRadius(8)
                    }
                    .padding(16)
            .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemBackground))
                            .shadow(color: colorParaIMC(imc).opacity(0.1), radius: 5, x: 0, y: 2)
                    )
                }
            }
        }
    }
    
    @ViewBuilder
    private var SeccionEvaluacionEmbarazada: some View {
        VStack(spacing: 16) {
            BotonPrincipalEleganteEmbarazada(
                titulo: "Calcular Riesgo de Embarazo",
                subtitulo: "Evaluación completa de factores de riesgo",
                icono: "stethoscope",
                color: Color(.systemPurple),
                isEnabled: camposRequeridosCompletos,
                action: { realizarEvaluacion() }
            )
            
            Text("Evaluación médica basada en parámetros clínicos actualizados")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
    }
    
    @ViewBuilder
    private var fondoEleganteEmbarazada: some View {
                LinearGradient(
                    colors: [
                Color(.systemPurple).opacity(0.1),
                Color(.systemPink).opacity(0.05),
                Color(.systemPurple).opacity(0.15),
                Color(.systemPink).opacity(0.08),
                Color(.systemPurple).opacity(0.12)  
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
        .ignoresSafeArea()
    }
    
    // MARK: - Propiedades computadas
    private var edadGestacionalCalculada: (semanas: Int, dias: Int) {
        let calendario = Calendar.current
        let componentes = calendario.dateComponents([.day], from: fechaUltimaMenstruacion, to: Date())
        let totalDias = max(0, componentes.day ?? 0)
        let semanas = totalDias / 7
        let dias = totalDias % 7
        return (semanas: semanas, dias: dias)
    }
    
    private var camposRequeridosCompletos: Bool {
        return edadMaterna > 0 && edadGestacionalCalculada.semanas > 0
    }
    
    // MARK: - Funciones auxiliares
    private func calcularIMC() -> Double {
        guard peso > 0 && talla > 0 else { return 0.0 }
        let tallaMetros = talla / 100
        return peso / (tallaMetros * tallaMetros)
    }
    
    private func calcularSemanasGestacion() -> Double {
        return Double(edadGestacionalCalculada.semanas) + (Double(edadGestacionalCalculada.dias) / 7.0)
    }
    
    private func categoriaIMC(_ imc: Double) -> String {
        switch imc {
        case 0..<18.5: return "Bajo peso"
        case 18.5..<25: return "Normal"
        case 25..<30: return "Sobrepeso"
        default: return "Obesidad"
        }
    }
    
    private func colorParaIMC(_ imc: Double) -> Color {
        switch imc {
        case 18.5..<25: return .green
        case 25..<30: return .orange
        default: return .red
        }
    }
    
    private func faseEmbarazo(_ semanas: Int) -> String {
        switch semanas {
        case 0..<12: return "1er Trimestre"
        case 12..<28: return "2do Trimestre"
        case 28...: return "3er Trimestre"
        default: return "No definido"
        }
    }
    
    private func realizarEvaluacion() {
        // Crear evaluación con todos los datos
        let evaluacion = EvaluacionEmbarazada(
            semanasGestacion: calcularSemanasGestacion(),
            betaHCGInicial: betaHCGInicial,
            progesterona: progesterona
        )
        
        // Actualizar todos los campos
        evaluacion.fechaUltimaMenstruacion = fechaUltimaMenstruacion
        evaluacion.sangradoVaginal = sangradoVaginal
        evaluacion.dolorPelvico = dolorPelvico
        evaluacion.calambresPelvicos = calambresPelvicos
        evaluacion.betaHCG48h = betaHCG48h > 0 ? betaHCG48h : nil
        evaluacion.usgRealizado = usgRealizado
        evaluacion.sacoGestacionalVisible = sacoGestacionalVisible
        evaluacion.embrionVisible = embrionVisible
        evaluacion.actividadCardiaca = actividadCardiaca
        evaluacion.hematoma = hematoma
        
        // Calcular riesgo usando el algoritmo
        let resultado = AlgoritmoRiesgoEpidemiologico.calcularRiesgoEmbarazada(
            edad: edadMaterna,
            sangradoVaginal: sangradoVaginal,
            dolorPelvico: dolorPelvico,
            calambresPelvicos: calambresPelvicos,
            progesterona: realizarExamenesLaboratorio ? progesterona : 0.0,
            betaHCGInicial: realizarExamenesLaboratorio ? betaHCGInicial : 0.0,
            betaHCG48h: realizarExamenesLaboratorio && betaHCG48h > 0 ? betaHCG48h : 1.0,
            semanasGestacion: Int(calcularSemanasGestacion()),
            frecuenciaCardiaca: frecuenciaCardiaca > 0 ? frecuenciaCardiaca : 150.0,
            longitudCraneoCaudal: longitudCraneoCaudal > 0 ? longitudCraneoCaudal : 0.0,
            hematoma: hematoma,
            abortosPrevios: abortosPrevios
        )
        
        // Actualizar evaluación con resultados
        evaluacion.puntajeRiesgo = resultado.riesgoAbsoluto
        evaluacion.categoriaRiesgo = CategoriaRiesgo(rawValue: resultado.categoria) ?? .bajo
        
        // Guardar en SwiftData
        modelContext.insert(evaluacion)
        
        // Asignar al estado para mostrar resultados
        evaluacionCompleta = evaluacion
        mostrarResultados = true
    }
}

// MARK: - Componentes Específicos para Embarazadas

struct HeaderMedicoEmbarazada: View {
    var body: some View {
        VStack(spacing: 16) {
            // Ícono principal con gradiente
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(.systemPurple).opacity(0.3), Color(.systemPurple).opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 80, height: 80)

                Image(systemName: "figure.and.child.holdinghands")
                    .font(.system(size: 36, weight: .medium))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.white, Color.white.opacity(0.9)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }

            Text("Evaluación de Embarazo")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(Color(.systemPurple))
                .shadow(color: Color(.systemPurple).opacity(0.3), radius: 10, x: 0, y: 5)

            Text("Evalúa factores de riesgo durante el embarazo")
                .font(.headline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding(.bottom, 20)
    }
}

struct SeccionMedicaEleganteEmbarazada<Content: View>: View {
    let titulo: String
    let icono: String
    let color: Color
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header de la sección
            HStack {
                Image(systemName: icono)
                    .foregroundColor(color)
                    .font(.title2)
                    .frame(width: 24)
                
                Text(titulo)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.primary)
                
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            
            // Contenido
            content
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: color.opacity(0.1), radius: 8, x: 0, y: 4)
        )
    }
}

struct CampoMedicoEleganteEmbarazada: View {
    let titulo: String
    @Binding var valor: Int
    let placeholder: String
    let icono: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icono)
                    .foregroundColor(Color(.systemPurple))
                    .font(.title3)
                    .frame(width: 20)

                Text(titulo)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)

                Spacer()
            }

            TextField(placeholder, value: $valor, format: .number)
                .font(.system(size: 16, weight: .medium))
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemBackground))
                        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
                )
                .keyboardType(.numberPad)
        }
    }
}

struct CampoMedicoEleganteDoubleEmbarazada: View {
    let titulo: String
    @Binding var valor: Double
    let placeholder: String
    let icono: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icono)
                    .foregroundColor(Color(.systemPurple))
                    .font(.title3)
                    .frame(width: 20)

                Text(titulo)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)

                Spacer()
            }

            TextField(placeholder, value: $valor, format: .number)
                .font(.system(size: 16, weight: .medium))
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemBackground))
                        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
                )
                .keyboardType(.decimalPad)
        }
    }
}

struct ToggleRiesgoEleganteEmbarazada: View {
    let titulo: String
    @Binding var isOn: Bool
    let icono: String
    
    var body: some View {
        HStack {
            Image(systemName: icono)
                .foregroundColor(isOn ? .orange : .gray)
                .font(.system(size: 16))
                .frame(width: 20)
            
            Text(titulo)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(.primary)
            
            Spacer()
            
            Toggle("", isOn: $isOn)
                .tint(Color(.systemOrange))
        }
        .padding(.vertical, 4)
    }
}

struct BotonPrincipalEleganteEmbarazada: View {
    let titulo: String
    let subtitulo: String
    let icono: String
    let color: Color
    let isEnabled: Bool
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icono)
                    .font(.title2)
                    .foregroundColor(isEnabled ? .white : .gray)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(titulo)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(isEnabled ? .white : .gray)
                    
                    Text(subtitulo)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(isEnabled ? .white.opacity(0.9) : .gray.opacity(0.7))
                }
                
                Spacer()
                
                Image(systemName: "chevron.right.circle.fill")
                    .font(.title2)
                    .foregroundColor(isEnabled ? .white.opacity(0.8) : .gray.opacity(0.5))
            }
            .padding(20)
            .background(
                LinearGradient(
                    colors: isEnabled ? [color, color.opacity(0.8)] : [Color.gray.opacity(0.3), Color.gray.opacity(0.2)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(16)
            .shadow(color: isEnabled ? color.opacity(0.3) : .clear, radius: 12, x: 0, y: 6)
            .scaleEffect(isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: isPressed)
        }
        .disabled(!isEnabled)
        .onLongPressGesture(minimumDuration: 0, maximumDistance: .infinity, pressing: { pressing in
            isPressed = pressing
        }, perform: {})
    }
}

struct ResultadosEmbarazadaViewCompleta: View {
    let evaluacion: EvaluacionEmbarazada
    @Environment(\.dismiss) private var dismiss
    @State private var mostrarCompartir = false
    @State private var mostrarAlerta = false
    @State private var mensajeAlerta = ""
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [colorRiesgo.opacity(0.3), colorRiesgo.opacity(0.1)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 80, height: 80)

                            Image(systemName: "figure.and.child.holdinghands")
                                .font(.system(size: 36, weight: .medium))
                                .foregroundColor(.white)
                        }

                        Text("Resultado de Evaluación de Embarazo")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(colorRiesgo)
                            .multilineTextAlignment(.center)

                        VStack(spacing: 16) {
                            // Porcentaje como elemento principal
                            Text(String(format: "%.1f%%", evaluacion.puntajeRiesgo))
                                .font(.system(size: 72, weight: .bold))
                                .foregroundColor(colorRiesgo)
                                .shadow(color: colorRiesgo.opacity(0.3), radius: 15, x: 0, y: 8)
                                .scaleEffect(1.1)
                            
                            // Categoría como subtítulo
                            Text("Riesgo \(evaluacion.categoriaRiesgo.rawValue)")
                                .font(.title3)
                                .fontWeight(.medium)
                                .foregroundColor(colorRiesgo.opacity(0.8))
                                .padding(.horizontal, 20)
                                .padding(.vertical, 8)
                                .background(
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(colorRiesgo.opacity(0.1))
                                )
                        }
                    }
                    .padding()
                    
                    // Información básica
                    SeccionResultado(titulo: "Información del Embarazo", icono: "info.circle") {
                        VStack(spacing: 8) {
                            FilaInfo(titulo: "Edad gestacional", valor: "\(Int(evaluacion.semanasGestacion)) semanas")
                            if let fum = evaluacion.fechaUltimaMenstruacion {
                                FilaInfo(titulo: "FUM", valor: DateFormatter.mediumDate.string(from: fum))
                            }
                            FilaInfo(titulo: "Puntaje de riesgo", valor: String(format: "%.1f%%", evaluacion.puntajeRiesgo))
                        }
                    }
                    
                    // Síntomas
                    if evaluacion.sangradoVaginal || evaluacion.dolorPelvico || evaluacion.calambresPelvicos {
                        SeccionResultado(titulo: "Síntomas Presentes", icono: "exclamationmark.triangle") {
                            VStack(spacing: 8) {
                                if evaluacion.sangradoVaginal {
                                    FilaInfo(titulo: "Sangrado vaginal", valor: "Presente", color: .red)
                                }
                                if evaluacion.dolorPelvico {
                                    FilaInfo(titulo: "Dolor pélvico", valor: "Presente", color: .orange)
                                }
                                if evaluacion.calambresPelvicos {
                                    FilaInfo(titulo: "Calambres pélvicos", valor: "Presente", color: .orange)
                                }
                            }
                        }
                    }
                    
                    // Exámenes de laboratorio
                    if evaluacion.betaHCGInicial > 0 || evaluacion.progesterona > 0 {
                        SeccionResultado(titulo: "Exámenes de Laboratorio", icono: "testtube.2") {
                            VStack(spacing: 8) {
                                if evaluacion.betaHCGInicial > 0 {
                                    FilaInfo(titulo: "Beta hCG inicial", valor: "\(Int(evaluacion.betaHCGInicial)) mUI/mL")
                                }
                                if let betaHCG48h = evaluacion.betaHCG48h {
                                    FilaInfo(titulo: "Beta hCG (48h)", valor: "\(Int(betaHCG48h)) mUI/mL")
                                }
                                if evaluacion.progesterona > 0 {
                                    FilaInfo(titulo: "Progesterona", valor: String(format: "%.1f ng/mL", evaluacion.progesterona))
                                }
                            }
                        }
                    }
                    
                    // Ecografía
                    if evaluacion.usgRealizado {
                        SeccionResultado(titulo: "Ecografía (USG)", icono: "waveform.path.ecg.rectangle") {
                            VStack(spacing: 8) {
                                FilaInfo(titulo: "Saco gestacional", valor: evaluacion.sacoGestacionalVisible ? "Visible" : "No visible", color: evaluacion.sacoGestacionalVisible ? .green : .orange)
                                FilaInfo(titulo: "Embrión", valor: evaluacion.embrionVisible ? "Visible" : "No visible", color: evaluacion.embrionVisible ? .green : .orange)
                                FilaInfo(titulo: "Actividad cardíaca", valor: evaluacion.actividadCardiaca ? "Presente" : "Ausente", color: evaluacion.actividadCardiaca ? .green : .red)
                                if evaluacion.hematoma {
                                    FilaInfo(titulo: "Hematoma", valor: "Presente", color: .red)
                                }
                            }
                        }
                    }
                    
                    // Factores de riesgo identificados
                    if !factoresRiesgoIdentificados.isEmpty {
                        SeccionResultado(titulo: "Factores de Riesgo Identificados", icono: "exclamationmark.triangle.fill") {
                            VStack(alignment: .leading, spacing: 8) {
                                ForEach(factoresRiesgoIdentificados, id: \.self) { factor in
                                HStack(alignment: .top, spacing: 8) {
                                        Image(systemName: "exclamationmark.circle.fill")
                                            .foregroundColor(.red)
                                            .font(.caption)
                                            .padding(.top, 2)
                                    
                                    Text(factor)
                                        .font(.body)
                                        .multilineTextAlignment(.leading)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                }
                            }
                        }
                    }
                    
                    // Recomendaciones médicas
                    SeccionResultado(titulo: "Recomendaciones Médicas", icono: "stethoscope") {
                        VStack(alignment: .leading, spacing: 12) {
                            ForEach(recomendacionesPorRiesgo, id: \.self) { recomendacion in
                                HStack(alignment: .top, spacing: 8) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(colorRiesgo)
                                        .font(.caption)
                                        .padding(.top, 2)
                                    
                                    Text(recomendacion)
                                        .font(.body)
                                        .multilineTextAlignment(.leading)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                    }
                    
                    // Botones de acción
                    VStack(spacing: 16) {
                        HStack(spacing: 16) {
                            // Botón Guardar
                            AppleStyleMainButton(
                                title: "Guardar",
                                icon: "folder.fill.badge.plus",
                                isEnabled: true,
                                appeared: .constant(true),
                                delay: 0.0,
                                action: guardarResultado
                            )
                            
                            // Botón Compartir PDF
                            AppleStyleMainButton(
                                title: "Compartir PDF",
                                icon: "square.and.arrow.up",
                                isEnabled: true,
                                appeared: .constant(true),
                                delay: 0.1,
                                action: compartirResultados
                            )
                        }
                        
                        // Botón Volver
                        AppleStyleMainButton(
                            title: "Volver",
                            icon: "arrow.left",
                            isEnabled: true,
                            appeared: .constant(true),
                            delay: 0.2,
                            action: { dismiss() }
                        )
                    }
                    .padding()
                }
                .padding()
            }
            .navigationTitle("Resultados")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $mostrarCompartir) {
                if let pdfData = generarPDFEmbarazada() {
                    ActivityViewController(activityItems: [pdfData])
                } else {
                    Text("Error generando PDF")
                        .foregroundColor(.red)
                }
            }
            .alert("Informe", isPresented: $mostrarAlerta) {
                Button("OK") { }
            } message: {
                Text(mensajeAlerta)
            }
        }
    }
    
    private func guardarResultado() {
        let informe = InformeMedico(
            tipo: .evaluacionEmbarazada,
            fecha: Date(),
            interpretacion: "Riesgo \(evaluacion.categoriaRiesgo.rawValue) - \(String(format: "%.1f%%", evaluacion.puntajeRiesgo))",
            recomendaciones: recomendacionesPorRiesgo,
            datosEspecificos: [
                "puntaje_riesgo": String(format: "%.1f", evaluacion.puntajeRiesgo),
                "categoria": evaluacion.categoriaRiesgo.rawValue,
                "semanas_gestacion": String(format: "%.1f", evaluacion.semanasGestacion),
                "factores_riesgo": factoresRiesgoIdentificados.joined(separator: "|"),
                "descripcion": descripcionPorCategoria(evaluacion.categoriaRiesgo),
                "sangrado_vaginal": evaluacion.sangradoVaginal ? "Sí" : "No",
                "dolor_pelvico": evaluacion.dolorPelvico ? "Sí" : "No",
                "calambres_pelvicos": evaluacion.calambresPelvicos ? "Sí" : "No"
            ]
        )
        InformesManager.shared.agregarInforme(informe)
        mensajeAlerta = "Informe guardado exitosamente."
        mostrarAlerta = true
    }
    
    private func compartirResultados() {
        mostrarCompartir = true
    }
    
    private func generarPDFEmbarazada() -> Data? {
        // Crear resultado de riesgo
        let resultado = ResultadoRiesgo(
            riesgoAbsoluto: evaluacion.puntajeRiesgo,
            riesgoRelativo: evaluacion.puntajeRiesgo / 100.0, // Convertir a relativo
            categoria: evaluacion.categoriaRiesgo.rawValue,
            factoresRiesgo: factoresRiesgoIdentificados,
            recomendaciones: recomendacionesPorRiesgo
        )
        
        return PDFGenerator.generarPDFEmbarazada(
            evaluacion: evaluacion,
            usuario: nil, // Por ahora sin usuario específico
            resultado: resultado,
            recomendaciones: recomendacionesPorRiesgo
        )
    }
    
    private func descripcionPorCategoria(_ categoria: CategoriaRiesgo) -> String {
        switch categoria {
        case .bajo:
            return "Riesgo bajo de complicaciones. Seguimiento rutinario."
        case .moderado:
            return "Riesgo moderado. Requiere seguimiento más frecuente."
        case .alto:
            return "Riesgo alto. Requiere atención médica especializada."
        case .muyAlto:
            return "Riesgo muy alto. Requiere intervención médica inmediata."
        }
    }
    
    private var colorRiesgo: Color {
        switch evaluacion.categoriaRiesgo {
        case .bajo: return .green
        case .moderado: return .orange
        case .alto: return .red
        case .muyAlto: return .purple
        }
    }
    
    private var factoresRiesgoIdentificados: [String] {
        var factores: [String] = []
        
        if evaluacion.sangradoVaginal {
            factores.append("Sangrado vaginal activo")
        }
        if evaluacion.dolorPelvico {
            factores.append("Dolor pélvico presente")
        }
        if evaluacion.calambresPelvicos {
            factores.append("Calambres pélvicos")
        }
        if evaluacion.semanasGestacion < 6 {
            factores.append("Edad gestacional temprana (<6 semanas)")
        }
        if evaluacion.betaHCGInicial > 0 && evaluacion.betaHCGInicial < 1500 {
            factores.append("Beta hCG inicial bajo (<1500 mUI/mL)")
        }
        if let betaHCG48h = evaluacion.betaHCG48h, evaluacion.betaHCGInicial > 0 {
            let incremento = ((betaHCG48h - evaluacion.betaHCGInicial) / evaluacion.betaHCGInicial) * 100
            if incremento < 66 {
                factores.append("Incremento inadecuado de Beta hCG (<66% en 48h)")
            }
        }
        if evaluacion.progesterona > 0 && evaluacion.progesterona < 25 {
            factores.append("Progesterona baja (<25 ng/mL)")
        }
        if evaluacion.usgRealizado && !evaluacion.sacoGestacionalVisible && evaluacion.semanasGestacion >= 5 {
            factores.append("Saco gestacional no visible (≥5 semanas)")
        }
        if evaluacion.usgRealizado && !evaluacion.embrionVisible && evaluacion.semanasGestacion >= 6 {
            factores.append("Embrión no visible (≥6 semanas)")
        }
        if evaluacion.usgRealizado && !evaluacion.actividadCardiaca && evaluacion.semanasGestacion >= 7 {
            factores.append("Ausencia de actividad cardíaca (≥7 semanas)")
        }
        if evaluacion.hematoma {
            factores.append("Presencia de hematoma subcoriónico")
        }
        
        return factores
    }
    
    private var recomendacionesPorRiesgo: [String] {
        switch evaluacion.categoriaRiesgo {
        case .bajo:
            return [
                "Continuar con controles prenatales rutinarios",
                "Mantener reposo relativo si hay síntomas",
                "Seguimiento en 1-2 semanas",
                "Contactar al médico si aumentan los síntomas",
                "Mantener una dieta balanceada y hidratación adecuada"
            ]
        case .moderado:
            return [
                "Reposo absoluto en cama",
                "Control médico en 48-72 horas",
                "Repetir exámenes de laboratorio (Beta hCG, progesterona)",
                "Ecografía de seguimiento en una semana",
                "Evitar actividad física intensa",
                "Contactar inmediatamente si empeoran los síntomas"
            ]
        case .alto:
            return [
                "Evaluación médica inmediata",
                "Hospitalización para observación",
                "Reposo absoluto en cama",
                "Monitoreo continuo de signos vitales",
                "Exámenes de laboratorio cada 24-48 horas",
                "Ecografía seriada para seguimiento",
                "Preparación para posible intervención"
            ]
        case .muyAlto:
            return [
                "Atención médica de emergencia inmediata",
                "Hospitalización urgente",
                "Evaluación quirúrgica inmediata",
                "Monitoreo intensivo de signos vitales",
                "Preparación para cirugía de emergencia",
                "Soporte emocional y psicológico",
                "Informar a familiares sobre la situación"
            ]
        }
    }
}

struct SeccionResultado<Content: View>: View {
    let titulo: String
    let icono: String
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: icono)
                    .foregroundColor(.blue)
                    .font(.title2)
                    .frame(width: 24)
                
                Text(titulo)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.primary)
                
                Spacer()
            }
            
            content
                .padding(.horizontal, 20)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
        )
    }
}

struct FilaInfo: View {
    let titulo: String
    let valor: String
    let color: Color?
    
    init(titulo: String, valor: String, color: Color? = nil) {
        self.titulo = titulo
        self.valor = valor
        self.color = color
    }
    
    var body: some View {
        HStack {
            Text(titulo)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.primary)
            
            Spacer()
            
            Text(valor)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(color ?? .secondary)
        }
    }
}

// Extensión para formatear fechas
extension DateFormatter {
    static let mediumDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter
    }()
}

#Preview {
    EvaluacionEmbarazadaView()
}