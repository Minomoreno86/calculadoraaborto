import SwiftUI

enum MetodoCalculoGestacion: String, CaseIterable {
    case semanas = "Semanas de gestación"
    case fur = "Fecha de última regla"
}

struct BetaHCGCalculadoraView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var metodoCalculo: MetodoCalculoGestacion = .semanas
    @State private var semanasGestacion: Int = 0
    @State private var fechaUltimaRegla = Date()
    @State private var primerValor: Double = 0.0
    @State private var segundoValor: Double = 0.0
    @State private var primerFecha = Date()
    @State private var segundaFecha = Date()
    @State private var mostrarResultados = false
    
    // MARK: - Apple Design System States
    @State private var headerAppeared = false
    @State private var sectionsAppeared = false
    @Namespace private var animationNamespace
    
    // MARK: - Computed Properties
    private var semanasCalculadas: Int {
        switch metodoCalculo {
        case .semanas:
            return semanasGestacion
        case .fur:
            let calendar = Calendar.current
            let components = calendar.dateComponents([.day], from: fechaUltimaRegla, to: Date())
            let dias = components.day ?? 0
            return max(0, dias / 7) // Convertir días a semanas
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Fondo elegante con el mismo estilo de ContentView
                ZStack {
                    // Fondo base rosado elegante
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
                        AppleStyleBetaHCGHeader(
                            headerAppeared: $headerAppeared,
                            onCloseTap: { dismiss() }
                        )
                        .padding(.top, 8)
                        .padding(.horizontal, 20)
                        
                        // Contenido principal
                        ContenidoPrincipalBetaHCG
                    }
                }
            }
            .navigationBarHidden(true)
            .onAppear {
                playEntranceAnimations()
            }
            .sheet(isPresented: $mostrarResultados) {
                ResultadosBetaHCGView(
                    interpretacion: interpretarResultados(),
                    primerValor: primerValor,
                    segundoValor: segundoValor,
                    semanasGestacion: semanasGestacion
                )
            }
        }
    }
    
    @ViewBuilder
    private var ContenidoPrincipalBetaHCG: some View {
        VStack(spacing: 28) {
            // Información básica
            AppleStyleMedicalSection(
                title: "Información Básica",
                icon: "calendar.badge.clock",
                color: Color(.systemBlue),
                appeared: $sectionsAppeared,
                delay: 0.1
            ) {
                VStack(spacing: 20) {
                    // Selector de método
                    AppleStyleMethodSelector(
                        title: "Método de cálculo",
                        selection: $metodoCalculo,
                        icon: "questionmark.circle"
                    )
                    
                    // Campo condicional basado en la selección
                    if metodoCalculo == .semanas {
                        AppleStyleNumberField(
                            title: "Semanas de gestación",
                            value: $semanasGestacion,
                            placeholder: "Ingresa las semanas",
                            icon: "calendar.badge.clock"
                        )
                    } else {
                        AppleStyleDateField(
                            title: "Fecha de última regla (FUR)",
                            date: $fechaUltimaRegla,
                            icon: "calendar.circle",
                            color: Color(.systemBlue)
                        )
                        
                        // Mostrar las semanas calculadas
                        if semanasCalculadas > 0 {
                            AppleStyleCalculatedWeeks(
                                weeks: semanasCalculadas,
                                icon: "function"
                            )
                        }
                    }
                }
            }
            
            // Primera medición
            AppleStyleMedicalSection(
                title: "Primera Medición Beta hCG",
                icon: "drop.triangle",
                color: Color(.systemGreen),
                appeared: $sectionsAppeared,
                delay: 0.2
            ) {
                VStack(spacing: 20) {
                    AppleStyleDoubleField(
                        title: "Valor Beta hCG",
                        value: $primerValor,
                        placeholder: "mUI/mL",
                        icon: "drop.triangle"
                    )
                    
                    AppleStyleDateField(
                        title: "Fecha de muestra",
                        date: $primerFecha,
                        icon: "calendar",
                        color: Color(.systemGreen)
                    )
                }
            }
            
            // Segunda medición
            AppleStyleMedicalSection(
                title: "Segunda Medición Beta hCG",
                icon: "drop.triangle.fill",
                color: Color(.systemPurple),
                appeared: $sectionsAppeared,
                delay: 0.3
            ) {
                VStack(spacing: 20) {
                    AppleStyleDoubleField(
                        title: "Valor Beta hCG",
                        value: $segundoValor,
                        placeholder: "mUI/mL",
                        icon: "drop.triangle.fill"
                    )
                    
                    AppleStyleDateField(
                        title: "Fecha de muestra",
                        date: $segundaFecha,
                        icon: "calendar",
                        color: Color(.systemPurple)
                    )
                }
            }
            
            // Interpretación preliminar (solo si hay datos)
            if primerValor > 0 && segundoValor > 0 {
                let interpretacion = interpretarResultados()
                
                AppleStyleMedicalSection(
                    title: "Interpretación Preliminar",
                    icon: "waveform.path.ecg",
                    color: colorParaInterpretacion(interpretacion.categoria),
                    appeared: $sectionsAppeared,
                    delay: 0.4
                ) {
                    AppleStyleResultCard(
                        interpretation: interpretacion,
                        onViewDetails: {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                                mostrarResultados = true
                            }
                        }
                    )
                }
            }
            
            // Botón principal
            AppleStyleMainButton(
                title: "Ver Evaluación Completa",
                icon: "doc.text.magnifyingglass",
                isEnabled: primerValor > 0 && segundoValor > 0 && (metodoCalculo == .semanas ? semanasGestacion > 0 : true),
                appeared: $sectionsAppeared,
                delay: 0.5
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
    
    // MARK: - Apple-Style Animations
    
    private func playEntranceAnimations() {
        withAnimation(.easeOut(duration: 0.6).delay(0.1)) {
            headerAppeared = true
        }
        
        withAnimation(.easeOut(duration: 0.8).delay(0.3)) {
            sectionsAppeared = true
        }
    }
    
    private func interpretarResultados() -> InterpretacionBetaHCG {
        let diasEntreMediciones = segundaFecha.timeIntervalSince(primerFecha) / 86400
        let porcentajeCambio = ((segundoValor - primerValor) / primerValor) * 100
        
        var categoria: String
        var descripcion: String
        var recomendaciones: [String] = []
        
        if diasEntreMediciones >= 2 {
            let cambioEsperado = 66.0
            
            if porcentajeCambio >= cambioEsperado {
                categoria = "Progresión Normal"
                descripcion = "Los valores de Beta hCG muestran una progresión adecuada."
                recomendaciones = [
                    "Continuar controles regulares",
                    "Ultrasonografía a las 6-7 semanas"
                ]
            } else if porcentajeCambio >= 35 {
                categoria = "Progresión Lenta"
                descripcion = "Los valores muestran un aumento menor al esperado."
                recomendaciones = [
                    "Repetir Beta hCG en 48-72 horas",
                    "Ultrasonografía transvaginal"
                ]
            } else {
                categoria = "Progresión Inadecuada"
                descripcion = "Los valores sugieren posible pérdida gestacional."
                recomendaciones = [
                    "Evaluación ginecológica urgente",
                    "Ultrasonografía inmediata"
                ]
            }
        } else {
            categoria = "Mediciones muy cercanas"
            descripcion = "Se requiere mayor intervalo entre mediciones."
            recomendaciones = ["Repetir Beta hCG en 48-72 horas"]
        }
        
        return InterpretacionBetaHCG(
            categoria: categoria,
            descripcion: descripcion,
            porcentajeCambio: porcentajeCambio,
            diasEntreMediciones: diasEntreMediciones,
            recomendaciones: recomendaciones,
            primerValor: primerValor,
            segundoValor: segundoValor,
            primerFecha: primerFecha,
            segundaFecha: segundaFecha
        )
    }
    
    private func colorParaInterpretacion(_ categoria: String) -> Color {
        switch categoria {
        case "Progresión Normal": return .green
        case "Progresión Lenta": return .orange
        case "Progresión Inadecuada": return .red
        default: return .blue
        }
        }
    }

struct InterpretacionBetaHCG {
    let categoria: String
    let descripcion: String
    let porcentajeCambio: Double
    let diasEntreMediciones: Double
    let recomendaciones: [String]
    let primerValor: Double
    let segundoValor: Double
    let primerFecha: Date
    let segundaFecha: Date
}

struct ResultadosBetaHCGView: View {
    let interpretacion: InterpretacionBetaHCG
    let primerValor: Double
    let segundoValor: Double
    let semanasGestacion: Int
    @Environment(\.dismiss) private var dismiss
    
    // Estados para compartir y navegación
    @State private var mostrandoCompartir = false
    @State private var navegarABuenPronostico = false
    @State private var pdfData: Data?
    @State private var mostrandoAlerta = false
    @State private var mensajeAlerta = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Mismo fondo elegante
                ZStack {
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
                    
                    RadialGradient(
                        colors: [Color.white.opacity(0.08), Color.clear],
                        center: .top,
                        startRadius: 50,
                        endRadius: 300
                    )
                }
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 28) {
                        // Header con ícono grande
                        VStack(spacing: 20) {
                            ZStack {
                                Circle()
                                    .fill(
                                        RadialGradient(
                                            colors: [colorParaInterpretacion(interpretacion.categoria).opacity(0.2), Color.clear],
                                            center: .center,
                                            startRadius: 10,
                                            endRadius: 70
                                        )
                                    )
                                    .frame(width: 100, height: 100)
                                
                                Image(systemName: "waveform.path.ecg")
                                    .font(.system(size: 50, weight: .medium))
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [colorParaInterpretacion(interpretacion.categoria), colorParaInterpretacion(interpretacion.categoria).opacity(0.7)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .symbolRenderingMode(.hierarchical)
                            }
                            
                            Text(interpretacion.categoria)
                                .font(.system(size: 28, weight: .black))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [colorParaInterpretacion(interpretacion.categoria), colorParaInterpretacion(interpretacion.categoria).opacity(0.8)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .multilineTextAlignment(.center)
                        }
                        
                        // Detalles en tarjetas elegantes
                        AppleStyleInfoCard(title: "Detalles") {
                            VStack(spacing: 16) {
                                InfoRow(label: "Primera medición", value: "\(String(format: "%.1f", interpretacion.primerValor)) mUI/mL")
                                InfoRow(label: "Segunda medición", value: "\(String(format: "%.1f", interpretacion.segundoValor)) mUI/mL")
                                InfoRow(label: "Variación", value: "\(String(format: "%.1f", interpretacion.porcentajeCambio))%", color: interpretacion.porcentajeCambio >= 66 ? .green : .orange)
                                InfoRow(label: "Días transcurridos", value: "\(String(format: "%.0f", interpretacion.diasEntreMediciones)) días")
                            }
                        }
                        
                        AppleStyleInfoCard(title: "Interpretación") {
                        Text(interpretacion.descripcion)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.primary)
                                .lineSpacing(4)
                    }
                    
                        AppleStyleInfoCard(title: "Recomendaciones") {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(interpretacion.recomendaciones, id: \.self) { recomendacion in
                                    HStack(alignment: .top, spacing: 12) {
                                        Circle()
                                            .fill(colorParaInterpretacion(interpretacion.categoria))
                                            .frame(width: 6, height: 6)
                                            .padding(.top, 6)
                                        
                                Text(recomendacion)
                                            .font(.system(size: 16, weight: .medium))
                                            .foregroundColor(.primary)
                                            .lineSpacing(4)
                                        
                                Spacer()
                            }
                        }
                    }
                        }
                        
                        // Botones de acción
                        VStack(spacing: 16) {
                            // Primera fila de botones
                            HStack(spacing: 16) {
                                // Botón guardar
                                AppleStyleMainBetaHCGButton(
                                    title: "Guardar",
                                    icon: "folder.fill.badge.plus",
                                    backgroundColor: LinearGradient(
                                        colors: [.blue, .blue.opacity(0.8)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                ) {
                                    guardarResultado()
                                }
                                
                                // Botón compartir PDF
                                AppleStyleMainBetaHCGButton(
                                    title: "Compartir PDF",
                                    icon: "square.and.arrow.up",
                                    backgroundColor: LinearGradient(
                                        colors: [.purple, .purple.opacity(0.8)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                ) {
                                    generarYCompartirPDF()
                                }
                            }
                            
                            // Botón continuar a Buen Pronóstico (ancho completo)
                            AppleStyleMainBetaHCGButton(
                                title: "Ver Pronóstico Completo",
                                icon: "heart.fill",
                                backgroundColor: LinearGradient(
                                    colors: [.green, .green.opacity(0.8)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            ) {
                                navegarABuenPronostico = true
                            }
                        }
                    }
                    .padding(20)
                }
            }
            .navigationBarHidden(true)
            .overlay(alignment: .topTrailing) {
                Button(action: { dismiss() }) {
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
                .padding(.top, 50)
                .padding(.trailing, 20)
            }
            .sheet(isPresented: $mostrandoCompartir) {
                if let pdfData = pdfData {
                    CompartirResultadosView(
                        pdfData: pdfData,
                        nombreArchivo: "Evaluacion_Beta_hCG_\(formatoFechaArchivo(Date())).pdf",
                        tipoEvaluacion: "Beta hCG"
                    )
                }
            }
            .fullScreenCover(isPresented: $navegarABuenPronostico) {
                BuenPronosticoView()
            }
            .alert("Estado", isPresented: $mostrandoAlerta) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(mensajeAlerta)
            }
        }
    }
    
    // MARK: - Métodos de Compartir y Navegación
    
    private func generarYCompartirPDF() {
        mensajeAlerta = "Generando PDF..."
        mostrandoAlerta = true
        
        DispatchQueue.global(qos: .userInitiated).async {
            let pdfDataGenerado = PDFGenerator.generarPDFBetaHCG(
                interpretacion: interpretacion,
                usuario: obtenerUsuarioActual()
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
    
    private func guardarResultado() {
        // Formatear fechas como strings
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        formatter.locale = Locale(identifier: "es_ES")
        
        // Crear el informe con los datos actuales
        let informe = InformeMedico(
            tipo: .betaHCG,
            fecha: Date(),
            interpretacion: interpretacion.categoria,
            recomendaciones: [
                "Seguimiento médico recomendado según evolución de Beta hCG",
                "Repetir análisis de Beta hCG según indicación médica",
                "Evaluar progresión del embarazo",
                interpretacion.categoria
            ],
            datosEspecificos: [
                "primera_fecha": formatter.string(from: interpretacion.primerFecha),
                "segunda_fecha": formatter.string(from: interpretacion.segundaFecha),
                "primer_valor": String(primerValor),
                "segundo_valor": String(segundoValor),
                "categoria": interpretacion.categoria,
                "semanas_gestacion": String(semanasGestacion)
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
    
    private func obtenerUsuarioActual() -> Usuario? {
        // TODO: Obtener usuario actual del AuthenticationManager
        return Usuario(id: "default-id", nombre: "Usuario", email: "usuario@ejemplo.com", proveedorAuth: "local")
    }
    
    private func formatoFechaArchivo(_ fecha: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd_HH-mm"
        return formatter.string(from: fecha)
    }
    
    private func colorParaInterpretacion(_ categoria: String) -> Color {
        switch categoria {
        case "Progresión Normal": return .green
        case "Progresión Lenta": return .orange
        case "Progresión Inadecuada": return .red
        default: return .blue
        }
    }
}

// MARK: - Apple-Style Components for Beta hCG

struct AppleStyleBetaHCGHeader: View {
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
                        .contentShape(Circle())
                        .accessibilityLabel("Cerrar")
                }
                .buttonStyle(AppleButtonStyle())
                
                Spacer()
            }
            
            // Beta hCG Icon and Title
            VStack(spacing: 20) {
                // Ícono médico con efectos elegantes
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color(.systemTeal).opacity(0.2), Color.clear],
                                center: .center,
                                startRadius: 10,
                                endRadius: 70
                            )
                        )
                        .frame(width: 120, height: 120)
                    
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color(.systemTeal).opacity(0.1), Color(.systemTeal).opacity(0.05)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 80, height: 80)
                        .overlay(
                            Circle()
                                .stroke(Color(.systemTeal).opacity(0.3), lineWidth: 1)
                        )
                    
                    Image(systemName: "waveform.path.ecg")
                        .font(.system(size: 42, weight: .medium))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(.systemTeal), Color(.systemTeal).opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .symbolRenderingMode(.hierarchical)
                }
                .scaleEffect(headerAppeared ? 1.0 : 0.8)
                .opacity(headerAppeared ? 1.0 : 0.0)
                
                // Títulos modernos y elegantes
                VStack(spacing: 10) {
                    Text("Beta hCG")
                        .font(.system(size: 34, weight: .black, design: .default))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color.primary, Color.primary.opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .multilineTextAlignment(.center)
                        .tracking(-0.5)
                    
                    Text("Seguimiento de Progresión Hormonal")
                        .font(.system(size: 18, weight: .medium, design: .default))
                        .foregroundColor(.secondary)
                        .opacity(0.9)
                        .multilineTextAlignment(.center)
                        .tracking(0.3)
                }
                .opacity(headerAppeared ? 1.0 : 0.0)
                .offset(y: headerAppeared ? 0 : 20)
            }
        }
        .animation(.easeOut(duration: 0.6), value: headerAppeared)
    }
}

struct AppleStyleMedicalSection<Content: View>: View {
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
                        .fill(
                            LinearGradient(
                                colors: [color.opacity(0.2), color.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [color, color.opacity(0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .symbolRenderingMode(.hierarchical)
                }
                
                Text(title)
                    .font(.system(size: 22, weight: .bold, design: .default))
                    .foregroundColor(.primary)
                    .tracking(-0.3)
                
                Spacer()
            }
            
            content
        }
        .padding(20)
        .background(
            ZStack {
                // Fondo principal glassmorphism
                Color(.systemBackground)
                    .opacity(0.8)
                
                // Overlay sutil
                LinearGradient(
                    colors: [Color.white.opacity(0.1), Color.clear],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.2), lineWidth: 1)
        )
        .shadow(color: color.opacity(0.1), radius: 15, x: 0, y: 8)
        .shadow(color: Color.black.opacity(0.03), radius: 6, x: 0, y: 3)
        .opacity(appeared ? 1.0 : 0.0)
        .offset(y: appeared ? 0 : 30)
        .animation(.easeOut(duration: 0.6).delay(delay), value: appeared)
    }
}

struct AppleStyleNumberField: View {
    let title: String
    @Binding var value: Int
    let placeholder: String
    let icon: String
    
    @FocusState private var isFocused: Bool
    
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
            
            TextField(placeholder, value: $value, format: .number)
                .focused($isFocused)
                .font(.system(size: 16, weight: .medium))
                .padding(16)
                .background(
                    ZStack {
                        Color(.systemGray6)
                        
                        if isFocused {
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(.systemBlue), lineWidth: 2)
                        }
                    }
                )
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .animation(.easeInOut(duration: 0.2), value: isFocused)
        }
    }
}

struct AppleStyleDoubleField: View {
    let title: String
    @Binding var value: Double
    let placeholder: String
    let icon: String
    
    @FocusState private var isFocused: Bool
    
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
            
            TextField(placeholder, value: $value, format: .number)
                .focused($isFocused)
                .font(.system(size: 16, weight: .medium))
                .padding(16)
                .background(
                    ZStack {
                        Color(.systemGray6)
                        
                        if isFocused {
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(.systemBlue), lineWidth: 2)
                        }
                    }
                )
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .animation(.easeInOut(duration: 0.2), value: isFocused)
        }
    }
}

struct AppleStyleDateField: View {
    let title: String
    @Binding var date: Date
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(color)
                
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
            }
            
            DatePicker("", selection: $date, displayedComponents: .date)
                .datePickerStyle(.compact)
                .padding(12)
        .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}

struct AppleStyleResultCard: View {
    let interpretation: InterpretacionBetaHCG
    let onViewDetails: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            // Resultado principal
            VStack(spacing: 8) {
                Text(interpretation.categoria)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [colorForResult(interpretation.categoria), colorForResult(interpretation.categoria).opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .multilineTextAlignment(.center)
                
                Text("Cambio: \(interpretation.porcentajeCambio, specifier: "%.1f")%")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.secondary)
            }
            
            // Detalles rápidos
            HStack(spacing: 20) {
                VStack(spacing: 4) {
                    Text("\(interpretation.diasEntreMediciones, specifier: "%.0f")")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.primary)
                    Text("días")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Rectangle()
                    .fill(Color(.systemGray4))
                    .frame(width: 1, height: 30)
                
                VStack(spacing: 4) {
                    Text("\(interpretation.segundoValor, specifier: "%.0f")")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.primary)
                    Text("mUI/mL")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .background(Color(.systemGray6).opacity(0.5))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .padding()
        .background(
            colorForResult(interpretation.categoria)
                .opacity(0.08)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(colorForResult(interpretation.categoria).opacity(0.2), lineWidth: 1)
        )
    }
    
    private func colorForResult(_ category: String) -> Color {
        switch category {
        case "Progresión Normal": return .green
        case "Progresión Lenta": return .orange
        case "Progresión Inadecuada": return .red
        default: return .blue
        }
    }
}

struct AppleStyleMainButton: View {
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
                    .font(.system(size: 18, weight: .bold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .padding(.horizontal, 24)
            .background(
                ZStack {
                    if isEnabled {
                LinearGradient(
                            colors: [
                                Color(.systemTeal),
                                Color(.systemTeal).opacity(0.8),
                                Color(.systemCyan).opacity(0.9)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    } else {
                        Color(.systemGray3)
                    }
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: isEnabled ? Color(.systemTeal).opacity(0.3) : Color.clear, radius: 15, x: 0, y: 8)
            .shadow(color: Color.black.opacity(0.1), radius: 6, x: 0, y: 3)
            .scaleEffect(isPressed ? 0.96 : 1.0)
            .opacity(appeared ? 1.0 : 0.0)
            .offset(y: appeared ? 0 : 20)
            .animation(.easeOut(duration: 0.4).delay(delay), value: appeared)
            .animation(.easeInOut(duration: 0.15), value: isPressed)
        }
        .disabled(!isEnabled)
        .buttonStyle(PlainButtonStyle())
        .pressEvents {
            withAnimation(.easeInOut(duration: 0.15)) {
                isPressed = true
            }
        } onRelease: {
            withAnimation(.easeInOut(duration: 0.15)) {
                isPressed = false
            }
        }
        .accessibilityLabel(title)
        .accessibilityHint(isEnabled ? "Toca para ver la evaluación completa" : "Completa los valores para continuar")
    }
}



struct AppleStyleInfoCard<Content: View>: View {
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.primary)
            
            content
        }
        .padding(20)
        .background(
            ZStack {
                Color(.systemBackground).opacity(0.8)
                LinearGradient(
                    colors: [Color.white.opacity(0.1), Color.clear],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.2), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.05), radius: 15, x: 0, y: 8)
        .shadow(color: Color.black.opacity(0.03), radius: 6, x: 0, y: 3)
    }
}

struct InfoRow: View {
    let label: String
    let value: String
    let color: Color?
    
    init(label: String, value: String, color: Color? = nil) {
        self.label = label
        self.value = value
        self.color = color
    }
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(color ?? .primary)
        }
    }
}

struct AppleStyleMethodSelector: View {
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
                        VStack(spacing: 8) {
                            Image(systemName: metodo == .semanas ? "calendar.badge.clock" : "calendar.circle")
                                .font(.system(size: 20, weight: .medium))
                                .foregroundColor(selection == metodo ? .white : Color(.systemBlue))
                            
                            Text(metodo.rawValue)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(selection == metodo ? .white : .primary)
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .padding(.horizontal, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(selection == metodo ? 
                                      LinearGradient(
                                        colors: [Color(.systemBlue), Color(.systemBlue).opacity(0.8)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                      ) : 
                                      LinearGradient(
                                        colors: [Color(.systemGray6), Color(.systemGray6)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                      )
                                )
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    if metodo != MetodoCalculoGestacion.allCases.last {
                        Spacer().frame(width: 12)
                    }
                }
            }
        }
    }
}

struct AppleStyleCalculatedWeeks: View {
    let weeks: Int
    let icon: String
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(.systemGreen).opacity(0.2), Color(.systemGreen).opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 32, height: 32)
                
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(.systemGreen))
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text("Semanas calculadas")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.secondary)
                
                Text("\(weeks) semanas")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.primary)
            }
            
            Spacer()
            
            Text("Automático")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Color(.systemGreen))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color(.systemGreen).opacity(0.1))
                )
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemGray6).opacity(0.5))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color(.systemGreen).opacity(0.3), lineWidth: 1)
        )
    }
}

struct AppleStyleMainBetaHCGButton: View {
    let title: String
    let icon: String
    let backgroundColor: LinearGradient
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
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .padding(.horizontal, 24)
            .background(backgroundColor)
            .cornerRadius(14)
            .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
            .scaleEffect(isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: isPressed)
        }
        .buttonStyle(PlainButtonStyle())
        .pressEvents {
            withAnimation(.easeInOut(duration: 0.15)) {
                isPressed = true
            }
        } onRelease: {
            withAnimation(.easeInOut(duration: 0.15)) {
                isPressed = false
            }
        }
    }
}

#Preview {
    BetaHCGCalculadoraView()
}