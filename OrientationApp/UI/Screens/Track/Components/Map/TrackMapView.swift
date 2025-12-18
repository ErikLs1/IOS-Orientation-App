//
//  TrackMapView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import SwiftUI
import MapKit

struct TrackMapView: View {
    @Binding var overlayVisible: Bool
    @Binding var position: MapCameraPosition
    
    let topOffset: CGFloat
    let trailingPadding: CGFloat
    
    var body: some View {
        ZStack {
            Map(position: $position){
                UserAnnotation() // shows user on the map
            }
            .mapControls {
                MapCompass()
                MapUserLocationButton()
                MapPitchToggle()
            }
            .mapControlVisibility(.visible)
            .mapStyle(.hybrid(elevation: .realistic))
            .ignoresSafeArea(edges: [.bottom])
            
            VStack {
                HStack {
                    Spacer()
                    Button {
                        withAnimation(TrackingOverlayAnimation.animation) {
                            overlayVisible.toggle()
                        }
                    } label: {
                        Image(systemName: overlayVisible ? "xmark" : "slider.horizontal.3")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.primary)
                            .frame(width: 44, height: 44)
                            .background(.ultraThinMaterial, in: Circle())
                            .shadow(radius: 10, y: 6)
                    }
                    .padding(.trailing, trailingPadding)
                }
                Spacer()
            }
            .padding(.top, topOffset)
        }
    }
}

#Preview {
    //    TrackMapView()
}
