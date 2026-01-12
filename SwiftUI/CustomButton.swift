import SwiftUI

/// A customizable button component with multiple styles and loading states
/// 
/// Usage:
/// ```swift
/// CustomButton(title: "Submit", style: .primary) {
///     // Handle button tap
/// }
/// ```
struct CustomButton: View {
    
    // MARK: - Properties
    
    let title: String
    let style: ButtonStyle
    let isLoading: Bool
    let isEnabled: Bool
    let action: () -> Void
    
    // MARK: - Initialization
    
    init(
        title: String,
        style: ButtonStyle = .primary,
        isLoading: Bool = false,
        isEnabled: Bool = true,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.style = style
        self.isLoading = isLoading
        self.isEnabled = isEnabled
        self.action = action
    }
    
    // MARK: - Body
    
    var body: some View {
        Button(action: {
            if !isLoading && isEnabled {
                action()
            }
        }) {
            HStack(spacing: 8) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: style.textColor))
                        .scaleEffect(0.8)
                }
                
                Text(title)
                    .font(.headline)
                    .foregroundColor(style.textColor)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(isEnabled ? style.backgroundColor : style.disabledColor)
            .cornerRadius(12)
            .shadow(
                color: style.shadowColor.opacity(isEnabled ? 0.3 : 0),
                radius: 8,
                x: 0,
                y: 4
            )
        }
        .disabled(!isEnabled || isLoading)
        .animation(.easeInOut(duration: 0.2), value: isEnabled)
        .animation(.easeInOut(duration: 0.2), value: isLoading)
    }
}

// MARK: - Button Styles

extension CustomButton {
    enum ButtonStyle {
        case primary
        case secondary
        case destructive
        case ghost
        
        var backgroundColor: Color {
            switch self {
            case .primary:
                return Color.blue
            case .secondary:
                return Color.gray.opacity(0.2)
            case .destructive:
                return Color.red
            case .ghost:
                return Color.clear
            }
        }
        
        var textColor: Color {
            switch self {
            case .primary, .destructive:
                return .white
            case .secondary, .ghost:
                return .primary
            }
        }
        
        var disabledColor: Color {
            return Color.gray.opacity(0.3)
        }
        
        var shadowColor: Color {
            switch self {
            case .primary:
                return Color.blue
            case .secondary:
                return Color.gray
            case .destructive:
                return Color.red
            case .ghost:
                return Color.clear
            }
        }
    }
}

// MARK: - Preview

struct CustomButton_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 20) {
            CustomButton(title: "Primary Button", style: .primary) {
                print("Primary tapped")
            }
            
            CustomButton(title: "Secondary Button", style: .secondary) {
                print("Secondary tapped")
            }
            
            CustomButton(title: "Destructive Button", style: .destructive) {
                print("Destructive tapped")
            }
            
            CustomButton(title: "Loading...", style: .primary, isLoading: true) {
                print("Loading tapped")
            }
            
            CustomButton(title: "Disabled Button", style: .primary, isEnabled: false) {
                print("Disabled tapped")
            }
            
            CustomButton(title: "Ghost Button", style: .ghost) {
                print("Ghost tapped")
            }
        }
        .padding()
    }
}
