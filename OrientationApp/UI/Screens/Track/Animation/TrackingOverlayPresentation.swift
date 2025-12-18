//
//  TrackingOverlayPresentation.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 17.12.2025.
//

import SwiftUI

enum TrackingOverlayAnimation {
    // tweak these freely without touching your views
    static let animation: Animation = .spring(response: 0.35, dampingFraction: 0.88)

    /// “Bubble / glass card” style entrance
    static var bubble: AnyTransition {
        .asymmetric(
            insertion: .scale(scale: 0.88, anchor: .bottom).combined(with: .opacity),
            removal:   .scale(scale: 0.94, anchor: .bottom).combined(with: .opacity)
        )
    }
}

private struct TrackingOverlayPresenter<Overlay: View>: ViewModifier {
    @Binding var isPresented: Bool
    let overlay: () -> Overlay

    func body(content: Content) -> some View {
        content
            .overlay {
                if isPresented {
                    Color.black.opacity(0.18)
                        .ignoresSafeArea()
                        .transition(.opacity)
                        .onTapGesture {
                            withAnimation(TrackingOverlayAnimation.animation) {
                                isPresented = false
                            }
                        }
                }
            }
            .overlay(alignment: .bottom) {
                if isPresented {
                    overlay()
                        .transition(TrackingOverlayAnimation.bubble)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 84)
                }
            }
            .animation(TrackingOverlayAnimation.animation, value: isPresented)
    }
}

extension View {
    func trackingOverlay<Overlay: View>(
        isPresented: Binding<Bool>,
        @ViewBuilder overlay: @escaping () -> Overlay
    ) -> some View {
        modifier(TrackingOverlayPresenter(isPresented: isPresented, overlay: overlay))
    }
}
