import SwiftUI

/// A modern card view with customizable styling
///
/// Usage:
/// ```swift
/// CardView(title: "Card Title", subtitle: "Description") {
///     // Content here
/// }
/// ```
struct CardView<Content: View>: View {
    
    // MARK: - Properties
    
    let title: String?
    let subtitle: String?
    let style: CardStyle
    let content: Content
    
    // MARK: - Initialization
    
    init(
        title: String? = nil,
        subtitle: String? = nil,
        style: CardStyle = .default,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.subtitle = subtitle
        self.style = style
        self.content = content()
    }
    
    // MARK: - Body
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            if title != nil || subtitle != nil {
                headerView
            }
            
            // Content
            content
        }
        .padding(style.padding)
        .background(style.backgroundColor)
        .cornerRadius(style.cornerRadius)
        .shadow(
            color: style.shadowColor,
            radius: style.shadowRadius,
            x: 0,
            y: style.shadowY
        )
    }
    
    // MARK: - Header View
    
    @ViewBuilder
    private var headerView: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let title = title {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.primary)
            }
            
            if let subtitle = subtitle {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
    }
}

// MARK: - Card Styles

extension CardView {
    enum CardStyle {
        case `default`
        case elevated
        case flat
        case bordered
        
        var backgroundColor: Color {
            switch self {
            case .default, .elevated, .bordered:
                return Color(.systemBackground)
            case .flat:
                return Color(.secondarySystemBackground)
            }
        }
        
        var padding: CGFloat {
            return 16
        }
        
        var cornerRadius: CGFloat {
            return 12
        }
        
        var shadowColor: Color {
            switch self {
            case .default:
                return Color.black.opacity(0.1)
            case .elevated:
                return Color.black.opacity(0.2)
            case .flat, .bordered:
                return Color.clear
            }
        }
        
        var shadowRadius: CGFloat {
            switch self {
            case .default:
                return 4
            case .elevated:
                return 8
            case .flat, .bordered:
                return 0
            }
        }
        
        var shadowY: CGFloat {
            switch self {
            case .default:
                return 2
            case .elevated:
                return 4
            case .flat, .bordered:
                return 0
            }
        }
    }
}

// MARK: - Convenience Initializers

extension CardView where Content == EmptyView {
    /// Simple card with just title and subtitle
    init(
        title: String,
        subtitle: String? = nil,
        style: CardStyle = .default
    ) {
        self.title = title
        self.subtitle = subtitle
        self.style = style
        self.content = EmptyView()
    }
}

// MARK: - Preview

struct CardView_Previews: PreviewProvider {
    static var previews: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Default style
                CardView(
                    title: "Default Card",
                    subtitle: "This is a default card style",
                    style: .default
                ) {
                    Text("Card content goes here")
                        .padding(.vertical, 8)
                }
                
                // Elevated style
                CardView(
                    title: "Elevated Card",
                    subtitle: "With stronger shadow",
                    style: .elevated
                ) {
                    VStack(spacing: 8) {
                        HStack {
                            Image(systemName: "star.fill")
                                .foregroundColor(.yellow)
                            Text("Featured Item")
                                .font(.caption)
                        }
                        Text("This card has an elevated appearance")
                            .font(.body)
                    }
                    .padding(.vertical, 8)
                }
                
                // Flat style
                CardView(
                    title: "Flat Card",
                    subtitle: "No shadow",
                    style: .flat
                ) {
                    HStack {
                        Image(systemName: "info.circle")
                            .foregroundColor(.blue)
                        Text("Flat design with no elevation")
                            .font(.body)
                    }
                    .padding(.vertical, 8)
                }
                
                // Bordered style
                CardView(
                    title: "Bordered Card",
                    style: .bordered
                ) {
                    Text("Minimal design")
                        .font(.body)
                        .padding(.vertical, 8)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )
                
                // Complex content example
                CardView(
                    title: "Product Card",
                    subtitle: "$99.99",
                    style: .elevated
                ) {
                    VStack(alignment: .leading, spacing: 12) {
                        Image(systemName: "cart.fill")
                            .font(.largeTitle)
                            .foregroundColor(.blue)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.vertical, 20)
                        
                        Text("Lorem ipsum dolor sit amet, consectetur adipiscing elit.")
                            .font(.body)
                            .foregroundColor(.secondary)
                        
                        HStack {
                            Image(systemName: "star.fill")
                                .foregroundColor(.yellow)
                            Text("4.5")
                                .font(.caption)
                            Text("(125 reviews)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        CustomButton(title: "Add to Cart", style: .primary) {
                            print("Add to cart tapped")
                        }
                    }
                }
            }
            .padding()
        }
    }
}
