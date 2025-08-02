//
//  AuthenticationManager.swift
//  Calculadora riesgo aborto
//
//  Created by Jorge Vasquez rodriguez on 31/07/2025.
//

import Foundation
import SwiftUI
import UIKit
import AuthenticationServices
import GoogleSignIn
import SwiftData
// import FacebookLogin // TEMPORALMENTE DESHABILITADO
// import FacebookCore  // TEMPORALMENTE DESHABILITADO


// MARK: - Authentication Manager
@MainActor
class AuthenticationManager: ObservableObject {
    @Published var usuarioActual: Usuario? = nil
    @Published var estaAutenticado: Bool = false
    @Published var estaValidandoLogin: Bool = false
    
    private var modelContext: ModelContext?
    private var appleSignInCoordinator: AppleSignInCoordinator?
    
    init() {
        verificarSesionExistente()
    }
    
    func configurarModelContext(_ context: ModelContext) {
        self.modelContext = context
    }
    
    // MARK: - Limpiar sesión (para debug)
    func limpiarSesion() {
        print("🧹 Limpiando sesión...")
        UserDefaults.standard.removeObject(forKey: "usuario_actual")
        self.usuarioActual = nil
        self.estaAutenticado = false
        self.estaValidandoLogin = false
    }

    
    // MARK: - Verificar sesión existente
    private func verificarSesionExistente() {
        print("🔍 Verificando sesión existente...")
        
        // Verificar si existen datos en UserDefaults
        guard let datosUsuario = UserDefaults.standard.data(forKey: "usuario_actual") else {
            print("❌ No hay datos de sesión en UserDefaults")
            self.estaAutenticado = false
            return
        }
        
        print("📦 Datos de sesión encontrados, intentando decodificar...")
        
        do {
            let usuario = try JSONDecoder().decode(UsuarioSimple.self, from: datosUsuario)
            print("✅ Sesión decodificada exitosamente:")
            print("   - ID: \(usuario.id)")
            print("   - Nombre: \(usuario.nombre)")
            print("   - Email: \(usuario.email)")
            print("   - Proveedor: \(usuario.proveedorAuth)")
            
            // Recrear el usuario desde los datos guardados
            self.usuarioActual = Usuario(
                id: usuario.id,
                nombre: usuario.nombre,
                email: usuario.email,
                proveedorAuth: usuario.proveedorAuth
            )
            self.estaAutenticado = true
            
            print("🎉 Sesión restaurada exitosamente para: \(usuario.nombre)")
            
        } catch {
            print("❌ Error decodificando sesión: \(error)")
            print("🧹 Limpiando datos corruptos...")
            UserDefaults.standard.removeObject(forKey: "usuario_actual")
            self.estaAutenticado = false
        }
    }
    
    // MARK: - Sign in with Apple Simulado (para el simulador)
    func iniciarSesionConAppleSimulado() {
        print("🍎 Iniciando Apple Sign-In simulado...")
        estaValidandoLogin = true
        
        // Simulación de login exitoso (como Google pero con datos de Apple)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            // Crear usuario simulado de Apple
            let nuevoUsuario = Usuario(
                id: "apple_\(UUID().uuidString)",
                nombre: "Usuario Apple (Demo)",
                email: "demo@privaterelay.appleid.com",
                proveedorAuth: "apple"
            )
            
            print("🍎 Usuario Apple simulado creado: \(nuevoUsuario.nombre)")
            
            // Guardar en SwiftData
            if let context = self?.modelContext {
                context.insert(nuevoUsuario)
                do {
                    try context.save()
                    print("✅ Usuario Apple guardado en SwiftData")
                } catch {
                    print("❌ Error guardando usuario Apple en SwiftData: \(error)")
                }
            }
            
            // Guardar sesión local
            let usuarioSimple = UsuarioSimple(
                id: nuevoUsuario.id,
                nombre: nuevoUsuario.nombre,
                email: nuevoUsuario.email,
                proveedorAuth: nuevoUsuario.proveedorAuth
            )
            
            do {
                let datos = try JSONEncoder().encode(usuarioSimple)
                UserDefaults.standard.set(datos, forKey: "usuario_actual")
                print("✅ Sesión Apple guardada en UserDefaults")
            } catch {
                print("❌ Error guardando sesión Apple: \(error)")
            }
            
            // Actualizar estado
            self?.usuarioActual = nuevoUsuario
            self?.estaAutenticado = true
            self?.estaValidandoLogin = false
            print("✅ Apple Sign-In simulado completado exitosamente")
        }
    }
    
    // MARK: - Procesar resultado de Apple Sign In
    func procesarAutenticacionApple(_ authorization: ASAuthorization) {
        print("🍎 Iniciando procesamiento de Apple Sign-In...")
        
        // Activar indicador de carga
        estaValidandoLogin = true
        
        defer {
            estaValidandoLogin = false
            appleSignInCoordinator = nil // Limpiar referencia
        }
        
        guard let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential else {
            print("❌ Error: No se pudo obtener credencial de Apple")
            return
        }
        
        let userID = appleIDCredential.user
        let givenName = appleIDCredential.fullName?.givenName ?? ""
        let familyName = appleIDCredential.fullName?.familyName ?? ""
        let nombre = "\(givenName) \(familyName)".trimmingCharacters(in: .whitespaces)
        let email = appleIDCredential.email
        
        print("🍎 Datos recibidos - ID: \(userID), Nombre: '\(nombre)', Email: \(email ?? "nil")")
        
        // Verificar si ya tenemos datos guardados para este usuario
        var usuarioFinal: Usuario
        
        if let datosUsuario = UserDefaults.standard.data(forKey: "usuario_actual"),
           let usuarioGuardado = try? JSONDecoder().decode(UsuarioSimple.self, from: datosUsuario),
           usuarioGuardado.id == userID && usuarioGuardado.proveedorAuth == "apple" {
            
            // Usuario existente - usar datos guardados
            print("🍎 Usuario Apple existente encontrado, usando datos guardados")
            usuarioFinal = Usuario(
                id: usuarioGuardado.id,
                nombre: usuarioGuardado.nombre,
                email: usuarioGuardado.email,
                proveedorAuth: usuarioGuardado.proveedorAuth
            )
            
        } else {
            // Nuevo usuario - usar datos de Apple (si están disponibles)
            let nombreFinal: String
            let emailFinal: String
            
            if !nombre.isEmpty {
                // Apple proporcionó el nombre completo (primera vez)
                nombreFinal = nombre
                emailFinal = email ?? "Privado (Apple ID)"
                print("🍎 Nuevo usuario Apple con datos completos: \(nombreFinal)")
            } else {
                // Apple no proporcionó nombre (login posterior) - usar datos por defecto
                // pero marcar para que el usuario pueda actualizar después
                nombreFinal = "Usuario Apple"
                emailFinal = email ?? "Privado (Apple ID)"
                print("🍎 Login Apple posterior sin datos de perfil - usando valores por defecto")
            }
            
            usuarioFinal = Usuario(
                id: userID,
                nombre: nombreFinal,
                email: emailFinal,
                proveedorAuth: "apple"
            )
        }
        
        // Guardar en SwiftData
        if let context = modelContext {
            context.insert(usuarioFinal)
            do {
                try context.save()
                print("✅ Usuario guardado en SwiftData")
            } catch {
                print("❌ Error guardando en SwiftData: \(error)")
            }
        }
        
        // Guardar sesión local
        let usuarioSimple = UsuarioSimple(
            id: usuarioFinal.id,
            nombre: usuarioFinal.nombre,
            email: usuarioFinal.email,
            proveedorAuth: usuarioFinal.proveedorAuth
        )
        
        do {
            let datos = try JSONEncoder().encode(usuarioSimple)
            UserDefaults.standard.set(datos, forKey: "usuario_actual")
            print("✅ Sesión guardada en UserDefaults")
        } catch {
            print("❌ Error guardando sesión: \(error)")
        }
        
        // Actualizar estado en el hilo principal
        DispatchQueue.main.async { [weak self] in
            self?.usuarioActual = usuarioFinal
            self?.estaAutenticado = true
            print("✅ Apple Sign-In completado exitosamente para: \(usuarioFinal.nombre)")
        }
    }
    
    // MARK: - Actualizar perfil de usuario
    func actualizarPerfilUsuario(nuevoNombre: String, nuevoEmail: String? = nil) {
        guard var usuario = usuarioActual else {
            print("❌ No hay usuario autenticado para actualizar")
            return
        }
        
        print("📝 Actualizando perfil de usuario...")
        print("   Nombre anterior: \(usuario.nombre)")
        print("   Nombre nuevo: \(nuevoNombre)")
        
        // Actualizar datos del usuario
        usuario.nombre = nuevoNombre
        if let email = nuevoEmail {
            usuario.email = email
            print("   Email nuevo: \(email)")
        }
        
        // Guardar en UserDefaults
        let usuarioSimple = UsuarioSimple(
            id: usuario.id,
            nombre: usuario.nombre,
            email: usuario.email,
            proveedorAuth: usuario.proveedorAuth
        )
        
        do {
            let datos = try JSONEncoder().encode(usuarioSimple)
            UserDefaults.standard.set(datos, forKey: "usuario_actual")
            print("✅ Perfil actualizado en UserDefaults")
        } catch {
            print("❌ Error actualizando perfil: \(error)")
        }
        
        // Actualizar estado actual
        self.usuarioActual = usuario
        print("✅ Perfil actualizado exitosamente")
    }
    
    // MARK: - Facebook Sign In (Real SDK) - TEMPORALMENTE DESHABILITADO
    /*
    func iniciarSesionConFacebook() {
        print("🔵 Iniciando sesión con Facebook SDK...")
        estaValidandoLogin = true
        
        let loginManager = LoginManager()
        
        // Configurar permisos que necesitamos
        let permissions = ["public_profile", "email"]
        
        loginManager.logIn(permissions: permissions, from: nil) { [weak self] result, error in
            DispatchQueue.main.async {
                self?.estaValidandoLogin = false
                
                if let error = error {
                    print("❌ Error en Facebook Login: \(error.localizedDescription)")
                    return
                }
                
                guard let result = result, !result.isCancelled else {
                    print("⚠️ Facebook Login cancelado por el usuario")
                    return
                }
                
                print("✅ Facebook Login exitoso, obteniendo datos del usuario...")
                
                // Obtener datos del usuario
                let request = GraphRequest(graphPath: "me", parameters: ["fields": "id,name,email"])
                request.start { _, result, error in
                    DispatchQueue.main.async {
                        if let error = error {
                            print("❌ Error obteniendo datos de Facebook: \(error.localizedDescription)")
                            return
                        }
                        
                        guard let userData = result as? [String: Any],
                              let userID = userData["id"] as? String,
                              let userName = userData["name"] as? String else {
                            print("❌ No se pudieron obtener datos del usuario de Facebook")
                            return
                        }
                        
                        let userEmail = userData["email"] as? String ?? "No proporcionado"
                        
                        print("🔵 Datos de Facebook obtenidos:")
                        print("   ID: \(userID)")
                        print("   Nombre: \(userName)")
                        print("   Email: \(userEmail)")
                        
                        // Crear usuario
                        let nuevoUsuario = Usuario(
                            id: userID,
                            nombre: userName,
                            email: userEmail,
                            proveedorAuth: "facebook"
                        )
                        
                        // Guardar en SwiftData
                        if let context = self?.modelContext {
                            context.insert(nuevoUsuario)
                            do {
                                try context.save()
                                print("✅ Usuario de Facebook guardado en SwiftData")
                            } catch {
                                print("❌ Error guardando en SwiftData: \(error)")
                            }
                        }
                        
                        // Guardar sesión local
                        let usuarioSimple = UsuarioSimple(
                            id: nuevoUsuario.id,
                            nombre: nuevoUsuario.nombre,
                            email: nuevoUsuario.email,
                            proveedorAuth: nuevoUsuario.proveedorAuth
                        )
                        
                        do {
                            let datos = try JSONEncoder().encode(usuarioSimple)
                            UserDefaults.standard.set(datos, forKey: "usuario_actual")
                            print("✅ Sesión de Facebook guardada en UserDefaults")
                        } catch {
                            print("❌ Error guardando sesión de Facebook: \(error)")
                        }
                        
                        // Actualizar estado
                        self?.usuarioActual = nuevoUsuario
                        self?.estaAutenticado = true
                        
                        print("✅ Sesión de Facebook completada exitosamente")
                    }
                }
            }
        }
    }
    */
    

    
    // MARK: - Cerrar sesión
    func cerrarSesion() {
        // Cerrar sesión según el proveedor
        if let proveedor = usuarioActual?.proveedorAuth {
            switch proveedor {
            case "google":
                GIDSignIn.sharedInstance.signOut()
                print("🔵 Sesión de Google cerrada exitosamente")
            // case "facebook": // TEMPORALMENTE DESHABILITADO
            //     LoginManager().logOut()
            //     print("🔵 Sesión de Facebook cerrada exitosamente")
            case "apple":
                print("🍎 Sesión de Apple (no requiere logout manual)")

            default:
                print("⚠️ Proveedor desconocido: \(proveedor)")
            }
        }
        
        // Limpiar datos locales
        UserDefaults.standard.removeObject(forKey: "usuario_actual")
        self.usuarioActual = nil
        self.estaAutenticado = false
        
        print("✅ Sesión cerrada completamente")
    }
    
    // MARK: - Google Sign In (Real SDK)
    func iniciarSesionConGoogle() {
        print("🔵 Iniciando sesión con Google SDK...")
        estaValidandoLogin = true
        
        // Verificar configuración de Google
        if GIDSignIn.sharedInstance.configuration == nil {
            print("❌ Error: Google Sign-In no está configurado")
            estaValidandoLogin = false
            return
        }
        
        print("✅ Configuración de Google encontrada")
        
        // Obtener el view controller actual para presentar Google Sign-In
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let presentingViewController = windowScene.windows.first?.rootViewController else {
            print("❌ Error: No se pudo obtener el view controller")
            estaValidandoLogin = false
            return
        }
        
        print("✅ View controller obtenido: \(presentingViewController)")
        
        // Iniciar sesión con Google SDK
        GIDSignIn.sharedInstance.signIn(withPresenting: presentingViewController) { [weak self] result, error in
            DispatchQueue.main.async {
                self?.estaValidandoLogin = false
                
                if let error = error {
                    print("❌ Error en Google Sign-In: \(error.localizedDescription)")
                    self?.manejarErrorAutenticacion(error)
                    return
                }
                
                guard let result = result,
                      let user = result.user.profile else {
                    print("❌ Error: No se pudo obtener información del usuario")
                    return
                }
                
                print("🔵 Google Sign-In exitoso para: \(user.email)")
                
                // Crear usuario con datos reales de Google
                let nuevoUsuario = Usuario(
                    id: "google_\(user.email.replacingOccurrences(of: "@", with: "_").replacingOccurrences(of: ".", with: "_"))",
                    nombre: user.name,
                    email: user.email,
                    proveedorAuth: "google"
                )
                
                // Guardar en SwiftData
                if let context = self?.modelContext {
                    context.insert(nuevoUsuario)
                    try? context.save()
                }
                
                // Guardar sesión local
                let usuarioSimple = UsuarioSimple(
                    id: nuevoUsuario.id,
                    nombre: nuevoUsuario.nombre,
                    email: nuevoUsuario.email,
                    proveedorAuth: nuevoUsuario.proveedorAuth
                )
                
                if let datos = try? JSONEncoder().encode(usuarioSimple) {
                    UserDefaults.standard.set(datos, forKey: "usuario_actual")
                }
                
                self?.usuarioActual = nuevoUsuario
                self?.estaAutenticado = true
                
                print("✅ Login con Google completado exitosamente para: \(user.name)")
            }
        }
    }
    
    // MARK: - Error de autenticación
    func manejarErrorAutenticacion(_ error: Error) {
        print("❌ Error de autenticación: \(error.localizedDescription)")
        
        // Si es un error de cancelación por el usuario, no hacer nada especial
        if let authError = error as? ASAuthorizationError {
            switch authError.code {
            case .canceled:
                print("👤 Usuario canceló el login de Apple")
            case .failed:
                print("💥 Falló la autenticación de Apple")
            case .invalidResponse:
                print("📱 Respuesta inválida de Apple")
            case .notHandled:
                print("🚫 Error no manejado de Apple")
            case .unknown:
                print("❓ Error desconocido de Apple")
            case .notInteractive:
                print("🔒 Error no interactivo de Apple")
            case .matchedExcludedCredential:
                print("⚠️ Credencial excluida de Apple")
            case .credentialImport:
                print("📥 Error de importación de credencial de Apple")
            case .credentialExport:
                print("📤 Error de exportación de credencial de Apple")
            @unknown default:
                print("🤷‍♂️ Error no reconocido de Apple")
            }
        }
        
        // Limpiar estado en el hilo principal
        DispatchQueue.main.async { [weak self] in
            self?.estaValidandoLogin = false
            self?.appleSignInCoordinator = nil
        }
    }
}

// MARK: - Modelo simple para UserDefaults
struct UsuarioSimple: Codable {
    let id: String
    let nombre: String
    let email: String
    let proveedorAuth: String
}

// MARK: - Coordinador para Apple Sign In
class AppleSignInCoordinator: NSObject, ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding {
    let manager: AuthenticationManager
    
    init(manager: AuthenticationManager) {
        self.manager = manager
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        manager.procesarAutenticacionApple(authorization)
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        manager.manejarErrorAutenticacion(error)
    }
    
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else {
            return UIWindow()
        }
        return window
    }
}
