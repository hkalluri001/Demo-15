import SwiftUI

/// Displays the weather condition icon image with spring bounce animation.
/// Shows a pulsing placeholder while loading, and a glow shadow beneath the icon.
struct WeatherIconView: View {

    /// The weather icon image loaded from the image cache, or nil if not yet loaded.
    let image: UIImage?

    @State private var isVisible = false

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 120, height: 120)
                    .shadow(color: .white.opacity(0.4), radius: 16)
                    .scaleEffect(isVisible ? 1.0 : 0.3)
                    .opacity(isVisible ? 1.0 : 0.0)
                    .onAppear {
                        withAnimation(.spring(response: 0.6, dampingFraction: 0.6)) {
                            isVisible = true
                        }
                    }
            } else {
                PulsingPlaceholder()
                    .frame(width: 80, height: 80)
                    .shadow(color: .white.opacity(0.3), radius: 12)
            }
        }
        .onChange(of: image) { newImage in
            if newImage != nil {
                isVisible = false
                withAnimation(.spring(response: 0.6, dampingFraction: 0.6)) {
                    isVisible = true
                }
            }
        }
    }
}

/// Pulsing cloud placeholder for weather icon loading state.
private struct PulsingPlaceholder: View {
    @State private var isPulsing = false

    var body: some View {
        Image(systemName: "cloud.sun.fill")
            .resizable()
            .aspectRatio(contentMode: .fit)
            .foregroundStyle(.white.opacity(isPulsing ? 1.0 : 0.3))
            .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: isPulsing)
            .onAppear { isPulsing = true }
    }
}
