# DosVidas - Calculadora de Riesgo de Aborto

Una aplicación iOS profesional para calcular el riesgo de aborto espontáneo, diseñada específicamente para profesionales de la salud.

## 📱 Características

### 🧮 Calculadoras Médicas
- **Beta hCG Calculator**: Evaluación de valores de Beta hCG con interpretación automática
- **Buen Pronóstico**: Análisis de factores pronósticos en embarazo
- **Evaluación Embarazadas**: Algoritmo completo para pacientes embarazadas
- **Evaluación No Embarazadas**: Evaluación para pacientes no embarazadas

### 🎨 Diseño y UX
- **Apple Design System**: Interfaz elegante siguiendo las guías de Apple
- **Modo Oscuro**: Soporte completo para modo oscuro/claro
- **Animaciones Fluidas**: Transiciones suaves y profesionales
- **Responsive Design**: Optimizado para todos los tamaños de iPhone

### 📄 Gestión de Informes
- **Generación PDF**: Creación automática de informes médicos
- **Almacenamiento Local**: Guardado seguro de informes en el dispositivo
- **Compartir**: Funcionalidad nativa de compartir via email, WhatsApp, etc.
- **Historial**: Acceso completo a informes guardados

### 🔐 Autenticación
- **Apple Sign-In**: Integración nativa con Apple ID
- **Google Sign-In**: Autenticación con cuenta Google
- **Persistencia de Sesión**: Mantiene la sesión del usuario

### 🌍 Localización
- **Español/Inglés**: Soporte completo para ambos idiomas
- **Cambio Dinámico**: Cambio de idioma sin reiniciar la app

### ⚖️ Legal y Privacidad
- **Política de Privacidad**: Pantalla interna con política completa
- **Términos de Servicio**: Términos detallados dentro de la app
- **Aviso Médico**: Disclaimer médico importante

## 🛠️ Tecnologías

- **SwiftUI**: Framework principal de UI
- **Swift 5**: Lenguaje de programación
- **iOS 18.5+**: Versión mínima soportada
- **Core Graphics**: Generación de PDFs
- **UserDefaults**: Persistencia local
- **Combine**: Programación reactiva

### 📦 Dependencias (SPM)
- GoogleSignIn-iOS
- Facebook SDK (temporalmente deshabilitado)
- AppAuth-iOS
- GTMAppAuth

## 🏗️ Arquitectura

```
Calculadora riesgo aborto/
├── 📱 Views/
│   ├── ContentView.swift              # Pantalla principal
│   ├── BetaHCGCalculadoraView.swift   # Calculadora Beta hCG
│   ├── BuenPronosticoView.swift       # Evaluación pronóstico
│   ├── EvaluacionEmbarazadaView.swift # Evaluación embarazadas
│   ├── EvaluacionNoEmbarazadaView.swift # Evaluación no embarazadas
│   ├── InformesView.swift             # Gestión de informes
│   ├── ConfiguracionView.swift        # Configuración/Settings
│   ├── LoginView.swift                # Pantalla de login
│   └── PantallasLegalesView.swift     # Política, términos, disclaimer
├── 🧠 Models/
│   ├── Models.swift                   # Modelos de datos principales
│   ├── InformeMedico.swift           # Modelo de informes médicos
│   └── ComponentesMedicos.swift       # Componentes médicos reutilizables
├── 🔧 Managers/
│   ├── AuthenticationManager.swift    # Gestión de autenticación
│   ├── LocalizationManager.swift     # Gestión de idiomas
│   └── ShareManager.swift            # Gestión de compartir
├── 🎨 Components/
│   └── Extensions.swift              # Extensiones y componentes UI
├── 📄 Utils/
│   ├── PDFGenerator.swift            # Generación de PDFs
│   └── AlgoritmoRiesgoEpidemiologico.swift # Algoritmos médicos
└── 🎯 App/
    ├── Calculadora_riesgo_abortoApp.swift # App principal
    └── MainAppView.swift             # Vista principal con navegación
```

## 🚀 Instalación y Desarrollo

### Requisitos
- Xcode 16.0+
- iOS 18.5+
- macOS 14.0+
- Apple Developer Account

### Configuración
1. Clona el repositorio
2. Abre `Calculadora riesgo aborto.xcodeproj`
3. Configura tu Team ID en Project Settings
4. Configura Google Sign-In con tu `GoogleService-Info.plist`
5. Compila y ejecuta

### Configuración de Servicios

#### Google Sign-In
1. Crea un proyecto en [Google Cloud Console](https://console.cloud.google.com)
2. Configura OAuth 2.0
3. Descarga `GoogleService-Info.plist`
4. Añade el archivo al proyecto

#### Apple Sign-In
- Habilitado automáticamente con Apple Developer Account
- Configurado en `Calculadora_riesgo_aborto.entitlements`

## 📊 Funcionalidades Médicas

### Calculadora Beta hCG
- Evaluación de valores seriales de Beta hCG
- Cálculo de tiempo de duplicación
- Interpretación automática de resultados
- Soporte para FUR (Fecha Última Regla)

### Algoritmo de Riesgo
- Evaluación multifactorial de riesgo de aborto
- Consideración de factores epidemiológicos
- Recomendaciones personalizadas
- Seguimiento de casos

## 🔒 Privacidad y Seguridad

- **Almacenamiento Local**: Todos los datos se guardan localmente
- **Sin Servidores**: No se envían datos a servidores externos
- **Encriptación**: Datos protegidos por el sistema iOS
- **Cumplimiento HIPAA**: Diseñado para cumplir regulaciones médicas

## 📈 Estado del Proyecto

- ✅ **Versión 1.0**: Lista para App Store
- ✅ **UI/UX**: Diseño profesional completo
- ✅ **Funcionalidades**: Todas las calculadoras implementadas
- ✅ **Testing**: Probado en dispositivos físicos
- ✅ **Documentación**: Completa
- 🚀 **App Store**: En proceso de publicación

## 👨‍⚕️ Uso Médico

**IMPORTANTE**: Esta aplicación está diseñada como herramienta de apoyo para profesionales de la salud. No reemplaza el criterio médico profesional ni debe usarse como única base para decisiones clínicas.

## 📝 Licencia

Copyright © 2025 Dr. Jorge Vásquez. Todos los derechos reservados.

## 📞 Contacto

- **Email**: minomoreno86@gmail.com
- **Desarrollador**: Dr. Jorge Vásquez
- **Versión**: 1.0.0
- **Precio**: $4.99 USD

---

**DosVidas** - Porque cada vida cuenta 💙