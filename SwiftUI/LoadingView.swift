import SwiftUI

/// An animated loading view with customizable styles
///
/// Usage:
/// ```swift
/// LoadingView(style: .pulse, message: "Loading data...")
/// ```
struct LoadingView: View {
    
    // MARK: - Properties
    
    let style: LoadingStyle
    let message: String?
    let size: CGFloat
    
    @State private var isAnimating = false
    
    // MARK: - Initialization
    
    init(
        style: LoadingStyle = .spinner,
        message: String? = nil,
        size: CGFloat = 60
    ) {
        self.style = style
        self.message = message
        self.size = size
    }
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: 20) {
            animationView
            
            if let message = message {
                Text(message)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding()
    }
    
    // MARK: - Animation Views
    
    @ViewBuilder
    private var animationView: some View {
        switch style {
        case .spinner:
            spinnerView
        case .pulse:
            pulseView
        case .dots:
            dotsView
        }
    }
    
    private var spinnerView: some View {
        ProgressView()
            .progressViewStyle(CircularProgressViewStyle(tint: .blue))
            .scaleEffect(size / 40)
    }
    
    private var pulseView: some View {
        Circle()
            .fill(Color.blue)
            .frame(width: size, height: size)
            .scaleEffect(isAnimating ? 1.2 : 0.8)
            .opacity(isAnimating ? 0.3 : 1.0)
            .animation(
                Animation
                    .easeInOut(duration: 1.0)
                    .repeatForever(autoreverses: true),
                value: isAnimating
            )
            .onAppear {
                isAnimating = true
            }
    }
    
    private var dotsView: some View {
        HStack(spacing: 8) {
            ForEach(0..<3) { index in
                Circle()
                    .fill(Color.blue)
                    .frame(width: size / 5, height: size / 5)
                    .scaleEffect(isAnimating ? 1.0 : 0.5)
                    .animation(
                        Animation
                            .easeInOut(duration: 0.6)
                            .repeatForever()
                            .delay(Double(index) * 0.2),
                        value: isAnimating
                    )
            }
        }
        .onAppear {
            isAnimating = true
        }
    }
}

// MARK: - Loading Styles

extension LoadingView {
    enum LoadingStyle {
        case spinner
        case pulse
        case dots
    }
}

// MARK: - Fullscreen Modifier

extension View {
    /// Shows a fullscreen loading overlay
    func loadingOverlay(isLoading: Bool, message: String? = nil) -> some View {
        ZStack {
            self
            
            if isLoading {
                Color.black.opacity(0.4)
                    .edgesIgnoringSafeArea(.all)
                
                LoadingView(style: .spinner, message: message)
                    .padding(40)
                    .background(Color(.systemBackground))
                    .cornerRadius(20)
                    .shadow(radius: 10)
            }
        }
    }
}

// MARK: - Preview

struct LoadingView_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 40) {
            LoadingView(style: .spinner, message: "Loading...")
            
            LoadingView(style: .pulse, message: "Please wait")
            
            LoadingView(style: .dots, message: "Processing")
            
            // Example with overlay
            VStack {
                Text("Main Content")
                    .font(.title)
            }
            .frame(height: 200)
            .loadingOverlay(isLoading: true, message: "Saving data...")
        }
        .padding()
    }
}
