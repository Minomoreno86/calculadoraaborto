//
//  ShareManager.swift
//  Calculadora riesgo aborto
//
//  Created by Jorge Vasquez rodriguez on 31/07/2025.
//

import Foundation
import SwiftUI
import UIKit
import MessageUI

// MARK: - Share Manager para compartir PDFs
class ShareManager: NSObject {
    
    // Referencias fuertes para evitar deallocación prematura
    fileprivate static var emailDelegate: EmailDelegate?
    fileprivate static var documentPickerDelegate: DocumentPickerDelegate?
    
    // MARK: - Compartir PDF genérico
    static func compartirPDF(
        data: Data,
        nombreArchivo: String,
        desde viewController: UIViewController,
        completionHandler: ((Bool) -> Void)? = nil
    ) {
        // Crear archivo temporal
        let tempURL = crearArchivoTemporal(data: data, nombreArchivo: nombreArchivo)
        
        guard let fileURL = tempURL else {
            completionHandler?(false)
            return
        }
        
        let activityViewController = UIActivityViewController(
            activityItems: [fileURL],
            applicationActivities: nil
        )
        
        // Configurar para iPad
        if let popover = activityViewController.popoverPresentationController {
            popover.sourceView = viewController.view
            popover.sourceRect = CGRect(x: viewController.view.bounds.midX, y: viewController.view.bounds.midY, width: 0, height: 0)
            popover.permittedArrowDirections = []
        }
        
        // Completion handler
        activityViewController.completionWithItemsHandler = { activityType, completed, returnedItems, error in
            // Limpiar archivo temporal
            try? FileManager.default.removeItem(at: fileURL)
            completionHandler?(completed)
        }
        
        viewController.present(activityViewController, animated: true)
    }
    
    // MARK: - Compartir específicamente por WhatsApp
    static func compartirPorWhatsApp(
        data: Data,
        nombreArchivo: String,
        mensaje: String = "",
        desde viewController: UIViewController,
        completionHandler: ((Bool) -> Void)? = nil
    ) {
        // Verificar si WhatsApp está instalado
        guard let whatsappURL = URL(string: "whatsapp://app") else {
            mostrarAlertaWhatsAppNoInstalado(en: viewController)
            completionHandler?(false)
            return
        }
        
        if UIApplication.shared.canOpenURL(whatsappURL) {
            // WhatsApp está instalado, usar método de compartir documentos
            compartirDocumentoPorWhatsApp(
                data: data,
                nombreArchivo: nombreArchivo,
                mensaje: mensaje,
                desde: viewController,
                completionHandler: completionHandler
            )
        } else {
            mostrarAlertaWhatsAppNoInstalado(en: viewController)
            completionHandler?(false)
        }
    }
    
    // MARK: - Compartir por Email
    static func compartirPorEmail(
        data: Data,
        nombreArchivo: String,
        asunto: String,
        cuerpo: String,
        desde viewController: UIViewController,
        completionHandler: ((Bool) -> Void)? = nil
    ) {
        guard MFMailComposeViewController.canSendMail() else {
            mostrarAlertaEmailNoDisponible(en: viewController)
            completionHandler?(false)
            return
        }
        
        let mailComposer = MFMailComposeViewController()
        emailDelegate = EmailDelegate(completionHandler: completionHandler)
        mailComposer.mailComposeDelegate = emailDelegate
        mailComposer.setSubject(asunto)
        mailComposer.setMessageBody(cuerpo, isHTML: false)
        mailComposer.addAttachmentData(data, mimeType: "application/pdf", fileName: nombreArchivo)
        
        viewController.present(mailComposer, animated: true)
    }
    
    // MARK: - Guardar en Galería/Archivos
    static func guardarEnArchivos(
        data: Data,
        nombreArchivo: String,
        desde viewController: UIViewController,
        completionHandler: ((Bool) -> Void)? = nil
    ) {
        let tempURL = crearArchivoTemporal(data: data, nombreArchivo: nombreArchivo)
        
        guard let fileURL = tempURL else {
            completionHandler?(false)
            return
        }
        
        let documentPicker = UIDocumentPickerViewController(forExporting: [fileURL])
        documentPickerDelegate = DocumentPickerDelegate(
            tempURL: fileURL,
            completionHandler: completionHandler
        )
        documentPicker.delegate = documentPickerDelegate
        
        viewController.present(documentPicker, animated: true)
    }
    
    // MARK: - Funciones Auxiliares
    
    private static func crearArchivoTemporal(data: Data, nombreArchivo: String) -> URL? {
        let tempDirectory = FileManager.default.temporaryDirectory
        let fileURL = tempDirectory.appendingPathComponent(nombreArchivo)
        
        do {
            try data.write(to: fileURL)
            return fileURL
        } catch {
            #if DEBUG
            print("Error creando archivo temporal: \(error)")
            #endif
            return nil
        }
    }
    
    private static func compartirDocumentoPorWhatsApp(
        data: Data,
        nombreArchivo: String,
        mensaje: String,
        desde viewController: UIViewController,
        completionHandler: ((Bool) -> Void)?
    ) {
        // Crear archivo temporal
        guard let fileURL = crearArchivoTemporal(data: data, nombreArchivo: nombreArchivo) else {
            completionHandler?(false)
            return
        }
        
        // Usar UIActivityViewController con filtro para WhatsApp
        let activityViewController = UIActivityViewController(
            activityItems: [fileURL, mensaje],
            applicationActivities: nil
        )
        
        // Intentar mostrar solo WhatsApp si es posible
        activityViewController.excludedActivityTypes = [
            .mail,
            .message,
            .postToFacebook,
            .postToTwitter,
            .postToWeibo,
            .print,
            .assignToContact,
            .saveToCameraRoll,
            .addToReadingList,
            .postToFlickr,
            .postToVimeo,
            .postToTencentWeibo
        ]
        
        // Configurar para iPad
        if let popover = activityViewController.popoverPresentationController {
            popover.sourceView = viewController.view
            popover.sourceRect = CGRect(x: viewController.view.bounds.midX, y: viewController.view.bounds.midY, width: 0, height: 0)
            popover.permittedArrowDirections = []
        }
        
        activityViewController.completionWithItemsHandler = { activityType, completed, returnedItems, error in
            // Limpiar archivo temporal
            try? FileManager.default.removeItem(at: fileURL)
            completionHandler?(completed)
        }
        
        viewController.present(activityViewController, animated: true)
    }
    
    private static func mostrarAlertaWhatsAppNoInstalado(en viewController: UIViewController) {
        let alert = UIAlertController(
            title: "WhatsApp no disponible",
            message: "WhatsApp no está instalado en este dispositivo. Puedes compartir el PDF usando otras aplicaciones.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        viewController.present(alert, animated: true)
    }
    
    private static func mostrarAlertaEmailNoDisponible(en viewController: UIViewController) {
        let alert = UIAlertController(
            title: "Email no disponible",
            message: "No hay cuentas de email configuradas en este dispositivo.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        viewController.present(alert, animated: true)
    }
}

// MARK: - Email Delegate
fileprivate class EmailDelegate: NSObject, MFMailComposeViewControllerDelegate {
    private let completionHandler: ((Bool) -> Void)?
    
    init(completionHandler: ((Bool) -> Void)?) {
        self.completionHandler = completionHandler
    }
    
    func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) {
        controller.dismiss(animated: true) {
            self.completionHandler?(result == .sent)
            // Limpiar referencia para evitar memory leaks
            ShareManager.emailDelegate = nil
        }
    }
}

// MARK: - Document Picker Delegate
fileprivate class DocumentPickerDelegate: NSObject, UIDocumentPickerDelegate {
    private let tempURL: URL
    private let completionHandler: ((Bool) -> Void)?
    
    init(tempURL: URL, completionHandler: ((Bool) -> Void)?) {
        self.tempURL = tempURL
        self.completionHandler = completionHandler
    }
    
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        // Limpiar archivo temporal
        try? FileManager.default.removeItem(at: tempURL)
        completionHandler?(true)
        // Limpiar referencia para evitar memory leaks
        ShareManager.documentPickerDelegate = nil
    }
    
    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        // Limpiar archivo temporal
        try? FileManager.default.removeItem(at: tempURL)
        completionHandler?(false)
        // Limpiar referencia para evitar memory leaks
        ShareManager.documentPickerDelegate = nil
    }
}