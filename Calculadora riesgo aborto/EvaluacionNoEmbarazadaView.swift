//
//  EvaluacionNoEmbarazadaView.swift
//  Calculadora riesgo aborto
//
//  Created by Jorge Vasquez rodriguez on 30/07/2025.
//

import SwiftUI
import SwiftData

struct EvaluacionNoEmbarazadaView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var evaluacion = EvaluacionNoEmbarazada(edadMaterna: 25)
    @State private var peso: Double = 0.0
    @State private var estatura: Double = 0.0
    @State private var mostrarResultados = false
    @State private var factoresRiesgo: [String] = []
    @State private var recomendacionesMedicas: [String] = []
    @EnvironmentObject var authManager: AuthenticationManager
    
    var body: some View {
        NavigationStack {
            ContenidoPrincipalNoEmbarazada
        }
        .background(fondoElegante)
        .sheet(isPresented: $mostrarResultados) {
            ResultadosNoEmbarazadaView(
                evaluacion: evaluacion,
                factoresRiesgo: factoresRiesgo,
                recomendaciones: recomendacionesMedicas
            )
        }
        .onAppear {
                                calcularIMC()
                            }
                    }
                    
    // MARK: - Vistas Privadas
    
    @ViewBuilder
    private var ContenidoPrincipalNoEmbarazada: some View {
        ScrollView {
            VStack(spacing: 24) {
                HeaderMedicoNoEmbarazada()
                    .padding(.top, 20)
                
                VStack(spacing: 20) {
                    SeccionInformacionBasica
                    SeccionHabitosRiesgo  
                    SeccionHistoriaObstetrica
                    SeccionComorbilidades
                    SeccionEvaluacion
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
        .navigationTitle("Riesgo Individual")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancelar") {
                    dismiss()
                }
                .foregroundColor(.pink)
            }
        }
    }
    
    @ViewBuilder
    private var SeccionInformacionBasica: some View {
        SeccionMedicaElegante(
            titulo: "Información Básica",
            icono: "person.fill",
            color: Color(.systemPink)
        ) {
            VStack(spacing: 16) {
                CampoMedicoElegante(
                    titulo: "Edad materna",
                    valor: $evaluacion.edadMaterna,
                    placeholder: "Años",
                    icono: "calendar"
                )
                
                CampoMedicoEleganteDouble(
                    titulo: "Peso",
                    valor: $peso,
                    placeholder: "kg",
                    icono: "scalemass",
                    onChange: calcularIMC
                )
                
                CampoMedicoEleganteDouble(
                    titulo: "Estatura", 
                    valor: $estatura,
                    placeholder: "cm",
                    icono: "ruler",
                    onChange: calcularIMC
                )
                
                // IMC calculado
                if evaluacion.imc > 0 {
                    ResultadoIMC
                }
            }
        }
    }
    
    @ViewBuilder
    private var ResultadoIMC: some View {
        HStack {
            Image(systemName: "heart.text.square")
                .foregroundColor(colorIMC(para: evaluacion.imc))
                .font(.title2)
                .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Índice de Masa Corporal")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text(String(format: "%.1f kg/m²", evaluacion.imc))
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(colorIMC(para: evaluacion.imc))
            }
            
                            Spacer()
            
            Text(interpretacionIMC(evaluacion.imc))
                .font(.caption)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(colorIMC(para: evaluacion.imc).opacity(0.1))
                .foregroundColor(colorIMC(para: evaluacion.imc))
                .cornerRadius(8)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
                .shadow(color: colorIMC(para: evaluacion.imc).opacity(0.1), radius: 5, x: 0, y: 2)
        )
    }
    
    @ViewBuilder
    private var SeccionHabitosRiesgo: some View {
        SeccionMedicaElegante(
            titulo: "Hábitos de Riesgo",
            icono: "exclamationmark.triangle",
            color: Color(.systemOrange)
        ) {
            VStack(spacing: 12) {
                ToggleRiesgoElegante(titulo: "Tabaquismo", isOn: $evaluacion.tabaquismo, icono: "smoke")
                ToggleRiesgoElegante(titulo: "Alcoholismo", isOn: $evaluacion.alcoholismo, icono: "wineglass")
                ToggleRiesgoElegante(titulo: "Uso de drogas ilícitas", isOn: $evaluacion.drogasIlicitas, icono: "pills")
            }
        }
    }
    
    @ViewBuilder
    private var SeccionHistoriaObstetrica: some View {
        SeccionMedicaElegante(
            titulo: "Historia Obstétrica",
            icono: "heart.circle",
            color: Color(.systemPurple)
        ) {
            VStack(spacing: 16) {
                CampoMedicoElegante(
                    titulo: "Abortos previos",
                    valor: $evaluacion.abortosPrevios,
                    placeholder: "Número",
                    icono: "number"
                )
                
                CampoMedicoElegante(
                    titulo: "Embarazos ectópicos",
                    valor: $evaluacion.embarazosEctopicos,
                    placeholder: "Número",
                    icono: "number.circle"
                )
            }
        }
    }
    
    @ViewBuilder 
    private var SeccionComorbilidades: some View {
        SeccionMedicaElegante(
            titulo: "Comorbilidades",
            icono: "medical.thermometer",
            color: Color(.systemTeal)
        ) {
            VStack(spacing: 12) {
                ToggleRiesgoElegante(titulo: "Enfermedades autoinmunes", isOn: $evaluacion.enfermedadesAutoinmunes, icono: "shield")
                ToggleRiesgoElegante(titulo: "Diabetes mellitus", isOn: $evaluacion.diabetesMellitus, icono: "drop")
                ToggleRiesgoElegante(titulo: "Hipertensión arterial", isOn: $evaluacion.hipertensionArterial, icono: "heart.fill")
                ToggleRiesgoElegante(titulo: "Enfermedad tiroidea", isOn: $evaluacion.enfermedadTiroidea, icono: "waveform.path.ecg")
                ToggleRiesgoElegante(titulo: "Trombofilias", isOn: $evaluacion.trombofilias, icono: "drop.circle")
            }
        }
    }
    
    @ViewBuilder
    private var SeccionEvaluacion: some View {
        VStack(spacing: 16) {
            BotonPrincipalElegante(
                titulo: "Calcular Riesgo Individual",
                subtitulo: "Análisis epidemiológico científico 2024",
                icono: "stethoscope",
                color: Color(.systemPink),
                action: calcularRiesgo
            )
            
            Text("Basado en algoritmos científicos actualizados con criterios epidemiológicos específicos")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
    }
    
    @ViewBuilder
    private var fondoElegante: some View {
        LinearGradient(
            colors: [
                Color(.systemPink).opacity(0.1),
                Color(.systemPink).opacity(0.05),
                Color(.systemPink).opacity(0.15),
                Color(.systemPink).opacity(0.08),
                Color(.systemPink).opacity(0.12)  
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
    
    // MARK: - Funciones auxiliares
    private func calcularIMC() {
        guard estatura > 0 else { return }
        let estaturaEnMetros = estatura / 100.0
        evaluacion.imc = peso / (estaturaEnMetros * estaturaEnMetros)
    }
    
    private func colorIMC(para imc: Double) -> Color {
        switch imc {
        case ..<18.5:
            return .blue    // Infrapeso
        case 18.5..<25.0:
            return .green   // Peso normal
        case 25.0..<30.0:
            return .orange  // Sobrepeso
        default:
            return .red     // Obesidad
        }
    }
    
    private func interpretacionIMC(_ imc: Double) -> String {
        switch imc {
        case ..<18.5:
            return "Infrapeso"
        case 18.5..<25.0:
            return "Normal"
        case 25.0..<30.0:
            return "Sobrepeso"
        default:
            return "Obesidad"
        }
    }
    
    private func calcularRiesgo() {
        // 🧬 ALGORITMO EPIDEMIOLÓGICO CIENTÍFICO
        // Basado en evidencia médica 2024 con riesgo basal específico por edad
        
        let resultado = AlgoritmoRiesgoEpidemiologico.calcularRiesgoNoEmbarazada(
            edad: evaluacion.edadMaterna,
            imc: evaluacion.imc,
            tabaquismo: evaluacion.tabaquismo,
            alcoholismo: evaluacion.alcoholismo,
            drogasIlicitas: evaluacion.drogasIlicitas,
            abortosPrevios: evaluacion.abortosPrevios,
            embarazosEctopicos: evaluacion.embarazosEctopicos,
            enfermedadesAutoinmunes: evaluacion.enfermedadesAutoinmunes,
            diabetesMellitus: evaluacion.diabetesMellitus,
            hipertensionArterial: evaluacion.hipertensionArterial,
            enfermedadTiroidea: evaluacion.enfermedadTiroidea,
            trombofilias: evaluacion.trombofilias
        )
        
        evaluacion.puntajeRiesgo = resultado.riesgoAbsoluto
        evaluacion.categoriaRiesgo = CategoriaRiesgo(rawValue: resultado.categoria) ?? .bajo
        
        factoresRiesgo = resultado.factoresRiesgo
        recomendacionesMedicas = resultado.recomendaciones
        
        // Guardar en SwiftData
        let nuevoPaciente = Paciente(
            nombre: "Paciente \(evaluacion.edadMaterna) años",
            edad: evaluacion.edadMaterna
        )
        
        modelContext.insert(nuevoPaciente)
        
        do {
            try modelContext.save()
            print("✅ Paciente guardado en SwiftData")
        } catch {
            print("❌ Error guardando paciente: \(error)")
        }
        
        mostrarResultados = true
    }
}

// MARK: - Componentes Específicos

struct HeaderMedicoNoEmbarazada: View {
    var body: some View {
                    VStack(spacing: 16) {
            // Ícono principal con gradiente
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(.systemPink).opacity(0.3), Color(.systemPink).opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 80, height: 80)

                Image(systemName: "person.crop.circle.fill")
                    .font(.system(size: 36, weight: .medium))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.white, Color.white.opacity(0.9)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }

            Text("Evaluación de Riesgo Individual")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(Color(.systemPink))
                .shadow(color: Color(.systemPink).opacity(0.3), radius: 10, x: 0, y: 5)

            Text("Cálculo personalizado de riesgo de aborto basado en factores individuales")
                                .font(.headline)
                                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding(.bottom, 20)
    }
}

struct SeccionMedicaElegante<Content: View>: View {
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

struct CampoMedicoElegante: View {
    let titulo: String
    @Binding var valor: Int
    let placeholder: String
    let icono: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                Image(systemName: icono)
                    .foregroundColor(Color(.systemPink))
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

struct CampoMedicoEleganteDouble: View {
    let titulo: String
    @Binding var valor: Double
    let placeholder: String
    let icono: String
    var onChange: (() -> Void)? = nil
    
    var body: some View {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                Image(systemName: icono)
                    .foregroundColor(Color(.systemPink))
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
                .onChange(of: valor) { _, _ in
                    onChange?()
                }
        }
    }
}

struct ToggleRiesgoElegante: View {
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

struct BotonPrincipalElegante: View {
    let titulo: String
    let subtitulo: String
    let icono: String
    let color: Color
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icono)
                    .font(.title2)
                    .foregroundColor(.white)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(titulo)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(subtitulo)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))
                }
                
                Spacer()
                
                Image(systemName: "chevron.right.circle.fill")
                    .font(.title2)
                    .foregroundColor(.white.opacity(0.8))
            }
            .padding(20)
            .background(
                LinearGradient(
                    colors: [color, color.opacity(0.8)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(16)
            .shadow(color: color.opacity(0.3), radius: 12, x: 0, y: 6)
            .scaleEffect(isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: isPressed)
        }
        .onLongPressGesture(minimumDuration: 0, maximumDistance: .infinity, pressing: { pressing in
            isPressed = pressing
        }, perform: {})
    }
}

// MARK: - Vista de Resultados
struct ResultadosNoEmbarazadaView: View {
    let evaluacion: EvaluacionNoEmbarazada
    let factoresRiesgo: [String]
    let recomendaciones: [String]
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
                        Image(systemName: "stethoscope")
                            .font(.system(size: 60))
                            .foregroundColor(colorRiesgo)
                        
                        Text("Resultado del Análisis")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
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
                    
                    // Factores de riesgo
                    if !factoresRiesgo.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Factores de Riesgo Identificados")
                                    .font(.headline)
                                .foregroundColor(.primary)
                            
                            ForEach(factoresRiesgo, id: \.self) { factor in
                                HStack {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .foregroundColor(.orange)
                                    Text(factor)
                                        .font(.body)
                                }
                            }
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .shadow(radius: 2)
                    }
                    
                    // Recomendaciones
                    if !recomendaciones.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Recomendaciones Médicas")
                                    .font(.headline)
                                .foregroundColor(.primary)
                            
                            ForEach(recomendaciones, id: \.self) { recomendacion in
                                HStack {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                    Text(recomendacion)
                                        .font(.body)
                                }
                            }
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .shadow(radius: 2)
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
                if let pdfData = generarPDFNoEmbarazada() {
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
            tipo: .evaluacionNoEmbarazada,
            fecha: Date(),
            interpretacion: "Riesgo \(evaluacion.categoriaRiesgo.rawValue) - \(String(format: "%.1f%%", evaluacion.puntajeRiesgo))",
            recomendaciones: recomendaciones,
            datosEspecificos: [
                "puntaje_riesgo": String(format: "%.1f", evaluacion.puntajeRiesgo),
                "categoria": evaluacion.categoriaRiesgo.rawValue,
                "edad_materna": String(evaluacion.edadMaterna),
                "factores_riesgo": factoresRiesgo.joined(separator: "|"),
                "descripcion": descripcionPorCategoria(evaluacion.categoriaRiesgo)
            ]
        )
        InformesManager.shared.agregarInforme(informe)
        mensajeAlerta = "Informe guardado exitosamente."
        mostrarAlerta = true
    }
    
    private func compartirResultados() {
        mostrarCompartir = true
    }
    
    private func generarPDFNoEmbarazada() -> Data? {
        // Crear resultado de riesgo
        let resultado = ResultadoRiesgo(
            riesgoAbsoluto: evaluacion.puntajeRiesgo,
            riesgoRelativo: 1.0, // Valor por defecto
            categoria: evaluacion.categoriaRiesgo.rawValue,
            factoresRiesgo: factoresRiesgo,
            recomendaciones: recomendaciones
        )
        
        return PDFGenerator.generarPDFNoEmbarazada(
            evaluacion: evaluacion,
            usuario: nil, // Por ahora sin usuario específico
            resultado: resultado,
            recomendaciones: recomendaciones
        )
    }
    
    private func descripcionPorCategoria(_ categoria: CategoriaRiesgo) -> String {
        switch categoria {
        case .bajo:
            return "Riesgo bajo de aborto espontáneo. Continuar con cuidado prenatal rutinario."
        case .moderado:
            return "Riesgo moderado de aborto espontáneo. Se recomienda seguimiento cercano."
        case .alto:
            return "Riesgo alto de aborto espontáneo. Requiere atención médica especializada."
        case .muyAlto:
            return "Riesgo muy alto de aborto espontáneo. Requiere intervención médica inmediata."
        }
    }
    
    private var colorRiesgo: Color {
        switch evaluacion.categoriaRiesgo {
        case .bajo:
            return .green
        case .moderado:
            return .orange
        case .alto:
            return .red
        case .muyAlto:
            return .purple
        }
    }
}

#Preview {
    EvaluacionNoEmbarazadaView()
        .modelContainer(for: [Usuario.self, ConfiguracionUsuario.self, Paciente.self], inMemory: true)
        .environmentObject(AuthenticationManager())
}