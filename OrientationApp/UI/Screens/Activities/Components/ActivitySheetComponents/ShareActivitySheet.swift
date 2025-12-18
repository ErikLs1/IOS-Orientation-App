//
//  ShareActivitySheet.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import SwiftUI

struct ShareActivitySheet: UIViewControllerRepresentable {
    struct Model: Identifiable {
        let id: UUID = UUID()
        let url: URL
    }
    
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

extension View {
    func sharedActivitySheet(model: Binding<ShareActivitySheet.Model?>) -> some View {
        sheet(item: model) { payload in
            ShareActivitySheet(items: [payload.url])
        }
    }
}

#Preview {
//    ShareActivitySheet()
}
