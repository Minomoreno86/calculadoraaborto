//
//  PantallasLegalesView.swift
//  Calculadora riesgo aborto
//
//  Created by AI Assistant on 02/08/2025.
//

import SwiftUI

// MARK: - Política de Privacidad
struct PoliticaPrivacidadView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.localization) private var localizationManager
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Política de Privacidad")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        Text("DosVidas - Calculadora de Riesgo de Aborto")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        Text("Última actualización: \(Date().formatted(date: .abbreviated, time: .omitted))")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.bottom, 10)
                    
                    Divider()
                    
                    // Contenido
                    VStack(alignment: .leading, spacing: 16) {
                        seccionPrivacidad(
                            titulo: "1. Información que Recopilamos",
                            contenido: """
                            • Información de autenticación: Cuando inicias sesión con Apple, Google o Facebook, recopilamos tu nombre, dirección de correo electrónico e identificador único del proveedor.
                            • Datos médicos ingresados: Los valores de Beta hCG, semanas de gestación, fechas de última menstruación y otros parámetros clínicos que ingreses voluntariamente.
                            • Informes guardados: Los resultados de las calculadoras que decidas guardar en tu dispositivo.
                            • Configuraciones de la aplicación: Preferencias de idioma, modo oscuro y otras configuraciones personales.
                            """
                        )
                        
                        seccionPrivacidad(
                            titulo: "2. Cómo Utilizamos tu Información",
                            contenido: """
                            • Proporcionar funcionalidad de la aplicación: Realizar cálculos de riesgo obstétrico y mostrar resultados.
                            • Mantener tu sesión: Recordar tu inicio de sesión para una mejor experiencia de usuario.
                            • Generar informes: Crear documentos PDF con tus resultados cuando lo solicites.
                            • Mejorar la aplicación: Analizar el uso para optimizar la funcionalidad (datos anonimizados).
                            """
                        )
                        
                        seccionPrivacidad(
                            titulo: "3. Almacenamiento y Seguridad de Datos",
                            contenido: """
                            • Almacenamiento local: Todos los datos médicos se almacenan únicamente en tu dispositivo usando tecnologías seguras de Apple (SwiftData y UserDefaults).
                            • No compartimos datos: No vendemos, alquilamos ni compartimos tu información personal con terceros.
                            • Cifrado: Los datos se almacenan de forma cifrada en tu dispositivo.
                            • Acceso limitado: Solo tú tienes acceso a tus datos médicos.
                            """
                        )
                        
                        seccionPrivacidad(
                            titulo: "4. Proveedores de Autenticación",
                            contenido: """
                            • Apple Sign-In: Cumplimos con las políticas de privacidad de Apple. Apple puede proporcionar información limitada según sus términos.
                            • Google Sign-In: Utilizamos Google Sign-In bajo sus términos de servicio. Solo accedemos a información básica del perfil.
                            • Facebook Login: Usamos Facebook Login con permisos mínimos necesarios para la autenticación.
                            """
                        )
                        
                        seccionPrivacidad(
                            titulo: "5. Tus Derechos",
                            contenido: """
                            • Acceso: Puedes ver todos tus datos en cualquier momento dentro de la aplicación.
                            • Eliminación: Puedes eliminar informes guardados individualmente o cerrar sesión para limpiar todos los datos.
                            • Portabilidad: Puedes exportar tus informes como archivos PDF.
                            • Control: Tienes control total sobre qué información guardas y compartes.
                            """
                        )
                        
                        seccionPrivacidad(
                            titulo: "6. Contacto",
                            contenido: """
                            Si tienes preguntas sobre esta Política de Privacidad, puedes contactarnos:
                            
                            • Email: minomoreno86@gmail.com
                            • Desarrollador: Dr. Jorge Vásquez
                            • Responderemos a tu consulta en un plazo máximo de 48 horas.
                            """
                        )
                    }
                }
                .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") {
                        dismiss()
                    }
                    .fontWeight(.medium)
                }
            }
        }
    }
    
    @ViewBuilder
    private func seccionPrivacidad(titulo: String, contenido: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(titulo)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            Text(contenido)
                .font(.body)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Términos de Servicio
struct TerminosServicioView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.localization) private var localizationManager
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Términos de Servicio")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        Text("DosVidas - Calculadora de Riesgo de Aborto")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        Text("Última actualización: \(Date().formatted(date: .abbreviated, time: .omitted))")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.bottom, 10)
                    
                    Divider()
                    
                    // Contenido
                    VStack(alignment: .leading, spacing: 16) {
                        seccionTerminos(
                            titulo: "1. Aceptación de los Términos",
                            contenido: """
                            Al descargar, instalar o usar la aplicación DosVidas, aceptas estos Términos de Servicio. Si no estás de acuerdo con estos términos, no uses la aplicación.
                            
                            Estos términos constituyen un acuerdo legal entre tú y el desarrollador de la aplicación.
                            """
                        )
                        
                        seccionTerminos(
                            titulo: "2. Descripción del Servicio",
                            contenido: """
                            DosVidas es una herramienta de apoyo clínico que proporciona:
                            • Calculadoras de riesgo obstétrico basadas en parámetros clínicos
                            • Interpretación de valores de Beta hCG
                            • Evaluación de pronóstico en embarazos
                            • Generación de informes médicos en formato PDF
                            
                            La aplicación está diseñada para uso por profesionales de la salud capacitados.
                            """
                        )
                        
                        seccionTerminos(
                            titulo: "3. Uso Apropiado",
                            contenido: """
                            Te comprometes a:
                            • Usar la aplicación solo para fines médicos legítimos
                            • Ingresar datos precisos y verídicos
                            • No compartir tu cuenta con terceros no autorizados
                            • Cumplir con todas las leyes y regulaciones aplicables
                            • Mantener la confidencialidad de la información de pacientes
                            """
                        )
                        
                        seccionTerminos(
                            titulo: "4. Restricciones de Uso",
                            contenido: """
                            No puedes:
                            • Usar la aplicación para diagnósticos definitivos sin evaluación clínica completa
                            • Compartir o distribuir el contenido de la aplicación sin autorización
                            • Intentar modificar, hackear o realizar ingeniería inversa de la aplicación
                            • Usar la aplicación para fines ilegales o no éticos
                            """
                        )
                        
                        seccionTerminos(
                            titulo: "5. Propiedad Intelectual",
                            contenido: """
                            • Todos los derechos de la aplicación pertenecen al desarrollador
                            • Los algoritmos y fórmulas están protegidos por derechos de autor
                            • No se otorga licencia para uso comercial sin autorización expresa
                            • Las marcas registradas mencionadas pertenecen a sus respectivos propietarios
                            """
                        )
                        
                        seccionTerminos(
                            titulo: "6. Limitación de Responsabilidad",
                            contenido: """
                            • La aplicación proporciona información de apoyo, no reemplaza el juicio clínico
                            • El desarrollador no se hace responsable por decisiones médicas basadas en la aplicación
                            • El uso de la aplicación es bajo tu propio riesgo y responsabilidad
                            • No garantizamos la disponibilidad continua del servicio
                            """
                        )
                        
                        seccionTerminos(
                            titulo: "7. Modificaciones y Terminación",
                            contenido: """
                            • Podemos modificar estos términos en cualquier momento
                            • Las modificaciones se notificarán a través de la aplicación
                            • Podemos suspender o terminar tu acceso por violación de estos términos
                            • Puedes dejar de usar la aplicación en cualquier momento
                            """
                        )
                        
                        seccionTerminos(
                            titulo: "8. Contacto",
                            contenido: """
                            Para preguntas sobre estos Términos de Servicio:
                            
                            • Email: minomoreno86@gmail.com
                            • Desarrollador: Dr. Jorge Vásquez
                            • Tiempo de respuesta: Máximo 48 horas
                            """
                        )
                    }
                }
                .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") {
                        dismiss()
                    }
                    .fontWeight(.medium)
                }
            }
        }
    }
    
    @ViewBuilder
    private func seccionTerminos(titulo: String, contenido: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(titulo)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            Text(contenido)
                .font(.body)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Aviso Médico
struct AvisoMedicoView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.localization) private var localizationManager
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header con ícono de advertencia
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.title)
                                .foregroundColor(.orange)
                            
                            Text("Aviso Médico Importante")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                                .foregroundColor(.primary)
                        }
                        
                        Text("DosVidas - Calculadora de Riesgo de Aborto")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        Text("Lea cuidadosamente antes de usar la aplicación")
                            .font(.subheadline)
                            .foregroundColor(.orange)
                            .fontWeight(.medium)
                    }
                    .padding(.bottom, 10)
                    
                    Divider()
                    
                    // Advertencia principal
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "stethoscope")
                                .font(.title2)
                                .foregroundColor(.red)
                            
                            Text("ADVERTENCIA PRINCIPAL")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(.red)
                        }
                        
                        Text("""
                        Esta aplicación es una HERRAMIENTA DE APOYO CLÍNICO y NO constituye un diagnóstico médico definitivo. Los resultados deben ser interpretados por profesionales de la salud capacitados y siempre en el contexto clínico completo del paciente.
                        """)
                        .font(.body)
                        .foregroundColor(.primary)
                        .fontWeight(.medium)
                        .padding()
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(8)
                    }
                    .padding(.bottom, 8)
                    
                    // Contenido
                    VStack(alignment: .leading, spacing: 16) {
                        seccionMedica(
                            titulo: "1. Propósito de la Aplicación",
                            icono: "target",
                            contenido: """
                            • Proporcionar cálculos estandarizados de riesgo obstétrico
                            • Ayudar en la interpretación de valores de laboratorio
                            • Facilitar la documentación de evaluaciones clínicas
                            • Servir como herramienta educativa para profesionales de la salud
                            
                            NO está diseñada para reemplazar la evaluación clínica integral.
                            """
                        )
                        
                        seccionMedica(
                            titulo: "2. Limitaciones Importantes",
                            icono: "exclamationmark.circle",
                            contenido: """
                            • Los algoritmos se basan en poblaciones específicas y pueden no aplicar a todos los casos
                            • No considera factores individuales únicos de cada paciente
                            • Los resultados pueden variar según la precisión de los datos ingresados
                            • No incluye evaluación de factores de riesgo psicosociales o ambientales
                            • Requiere correlación con hallazgos clínicos y de imagen
                            """
                        )
                        
                        seccionMedica(
                            titulo: "3. Responsabilidad Profesional",
                            icono: "person.badge.shield.checkmark",
                            contenido: """
                            El profesional de la salud que utiliza esta aplicación es responsable de:
                            • Verificar la precisión de los datos ingresados
                            • Interpretar los resultados en el contexto clínico apropiado
                            • Tomar decisiones médicas basadas en su criterio profesional
                            • Obtener consentimiento informado cuando sea necesario
                            • Seguir las guías clínicas y protocolos institucionales vigentes
                            """
                        )
                        
                        seccionMedica(
                            titulo: "4. Casos que Requieren Evaluación Urgente",
                            icono: "cross.circle.fill",
                            contenido: """
                            Busque evaluación médica inmediata en presencia de:
                            • Sangrado vaginal abundante
                            • Dolor abdominal severo
                            • Signos de shock o inestabilidad hemodinámica
                            • Sospecha de embarazo ectópico
                            • Cualquier síntoma que sugiera complicaciones graves
                            
                            La aplicación NO debe usarse en situaciones de emergencia médica.
                            """
                        )
                        
                        seccionMedica(
                            titulo: "5. Confidencialidad y Privacidad",
                            icono: "lock.shield",
                            contenido: """
                            • Mantenga la confidencialidad de toda información de pacientes
                            • Use la aplicación solo en dispositivos seguros
                            • No comparta credenciales de acceso
                            • Cumpla con las regulaciones de privacidad médica aplicables (HIPAA, GDPR, etc.)
                            • Elimine datos sensibles cuando no sean necesarios
                            """
                        )
                        
                        seccionMedica(
                            titulo: "6. Actualizaciones y Validación",
                            icono: "arrow.triangle.2.circlepath",
                            contenido: """
                            • Mantenga la aplicación actualizada para acceder a las últimas mejoras
                            • Los algoritmos se basan en evidencia científica actual
                            • Reporte cualquier discrepancia o error encontrado
                            • Participe en programas de validación cuando estén disponibles
                            """
                        )
                        
                        seccionMedica(
                            titulo: "7. Soporte y Contacto",
                            icono: "questionmark.circle",
                            contenido: """
                            Para consultas técnicas o médicas sobre la aplicación:
                            
                            • Email: minomoreno86@gmail.com
                            • Desarrollador: Dr. Jorge Vásquez
                            • Tiempo de respuesta: 24-48 horas
                            
                            Para emergencias médicas, contacte servicios de emergencia locales.
                            """
                        )
                    }
                    
                    // Footer de aceptación
                    VStack(spacing: 12) {
                        Divider()
                        
                        Text("Al continuar usando esta aplicación, confirmas que:")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("✓ Eres un profesional de la salud capacitado")
                            Text("✓ Entiendes las limitaciones de la aplicación")
                            Text("✓ Usarás la aplicación como herramienta de apoyo únicamente")
                            Text("✓ Mantienes la responsabilidad de todas las decisiones clínicas")
                        }
                        .font(.body)
                        .foregroundColor(.secondary)
                    }
                    .padding(.top, 20)
                }
                .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") {
                        dismiss()
                    }
                    .fontWeight(.medium)
                }
            }
        }
    }
    
    @ViewBuilder
    private func seccionMedica(titulo: String, icono: String, contenido: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icono)
                    .font(.title3)
                    .foregroundColor(.blue)
                
                Text(titulo)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
            }
            
            Text(contenido)
                .font(.body)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Preview
#Preview("Política de Privacidad") {
    PoliticaPrivacidadView()
}

#Preview("Términos de Servicio") {
    TerminosServicioView()
}

#Preview("Aviso Médico") {
    AvisoMedicoView()
}