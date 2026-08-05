import SwiftUI

// MARK: - 核心组件（原始设计系统）

/// 深空渐变背景
struct GradientBackground: View {
    var body: some View {
        ZStack {
            StarTheme.backgroundGradient
                .ignoresSafeArea()
            
            GeometryReader { geo in
                ForEach(0..<30) { i in
                    Circle()
                        .fill(Color.white)
                        .frame(width: CGFloat.random(in: 1...2.5))
                        .opacity(Double.random(in: 0.15...0.5))
                        .position(
                            x: CGFloat.random(in: 0...geo.size.width),
                            y: CGFloat.random(in: 0...geo.size.height)
                        )
                }
            }
            .ignoresSafeArea()
            
            Circle()
                .fill(StarTheme.primaryPurple.opacity(0.1))
                .frame(width: 300, height: 300)
                .blur(radius: 80)
                .offset(x: 100, y: -200)
            
            Circle()
                .fill(StarTheme.primaryBlue.opacity(0.08))
                .frame(width: 250, height: 250)
                .blur(radius: 70)
                .offset(x: -80, y: 350)
        }
    }
}

/// 星星按钮
struct StarButton: View {
    let title: String
    let action: () -> Void
    var isPrimary: Bool = true
    var icon: String? = nil
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .medium))
                }
                Text(title)
                    .font(StarTheme.headlineFont(size: 16))
            }
            .foregroundColor(isPrimary ? .black : .white)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(
                Group {
                    if isPrimary {
                        StarTheme.goldGradient
                    } else {
                        Color.white.opacity(0.1)
                    }
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: StarTheme.cornerRadiusMedium))
            .overlay(
                RoundedRectangle(cornerRadius: StarTheme.cornerRadiusMedium)
                    .stroke(isPrimary ? Color.clear : StarTheme.cardBorder, lineWidth: 1)
            )
            .scaleEffect(isPressed ? 0.96 : 1.0)
        }
        .buttonStyle(.plain)
        .onLongPressGesture(minimumDuration: 0, maximumDistance: 50, pressing: { pressing in
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = pressing
            }
        }, perform: {})
    }
}

/// 评分星星
struct StarRating: View {
    let rating: Int
    let maxRating: Int
    let size: CGFloat
    
    init(rating: Int, size: CGFloat = 16) {
        self.rating = rating
        self.maxRating = 5
        self.size = size
    }
    
    var body: some View {
        HStack(spacing: 3) {
            ForEach(1...maxRating, id: \.self) { i in
                Image(systemName: i <= rating ? "star.fill" : "star")
                    .font(.system(size: size))
                    .foregroundColor(i <= rating ? StarTheme.gold : StarTheme.textTertiary)
            }
        }
    }
}

/// 带呼吸光晕的卡片
struct GlowCard<Content: View>: View {
    @State private var isGlowing = false
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        content
            .glowCardStyle()
            .shadow(color: StarTheme.cardGlow.opacity(isGlowing ? 0.4 : 0.2), radius: 20, x: 0, y: 5)
            .onAppear {
                withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                    isGlowing = true
                }
            }
    }
}

/// 渐变进度条
struct GradientProgressBar: View {
    let progress: Double
    var height: CGFloat = 6
    
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: height / 2)
                    .fill(Color.white.opacity(0.1))
                    .frame(height: height)
                
                RoundedRectangle(cornerRadius: height / 2)
                    .fill(
                        LinearGradient(
                            colors: [StarTheme.primaryPurple, StarTheme.primaryBlue],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: geo.size.width * progress, height: height)
                    .animation(.easeInOut(duration: 0.5), value: progress)
            }
        }
        .frame(height: height)
    }
}

/// 星座符号（旋转动画）
struct ZodiacSymbolView: View {
    let zodiac: ZodiacSign
    let size: CGFloat
    
    @State private var isAnimating = false
    
    var body: some View {
        Text(zodiac.symbol)
            .font(.system(size: size))
            .rotationEffect(.degrees(isAnimating ? 360 : 0))
            .onAppear {
                withAnimation(.linear(duration: 20).repeatForever(autoreverses: false)) {
                    isAnimating = true
                }
            }
    }
}

/// 分段式分数指示器
struct ScoreIndicator: View {
    let label: String
    let score: Int
    let maxScore: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label)
                    .font(StarTheme.captionFont())
                    .foregroundColor(StarTheme.textSecondary)
                Spacer()
                Text("\(score)/\(maxScore)")
                    .font(StarTheme.headlineFont(size: 14))
                    .foregroundColor(StarTheme.gold)
            }
            
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 8)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LinearGradient(
                                colors: score >= 70 ? [StarTheme.successGreen, StarTheme.gold] : [StarTheme.warningOrange, StarTheme.roseGold],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geo.size.width * CGFloat(score) / CGFloat(maxScore), height: 8)
                        .animation(.easeInOut(duration: 1.0), value: score)
                }
            }
            .frame(height: 8)
        }
    }
}

// MARK: - Task agent 生成的额外组件（保留兼容）

/// 星级评分视图
struct RatingStarsView: View {
    let rating: Int
    let maxRating: Int
    var filledColor: Color = StarTheme.gold
    var emptyColor: Color = StarTheme.textTertiary
    var size: CGFloat = 16
    
    var body: some View {
        HStack(spacing: 4) {
            ForEach(1...maxRating, id: \.self) { index in
                Image(systemName: index <= rating ? "star.fill" : "star")
                    .font(.system(size: size))
                    .foregroundColor(index <= rating ? filledColor : emptyColor)
            }
        }
    }
}

/// 部分卡片容器
struct SectionCard<Content: View>: View {
    let title: String
    var icon: String?
    var titleColor: Color = StarTheme.gold
    @ViewBuilder let content: () -> Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let icon = icon {
                HStack(spacing: 8) {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(titleColor)
                    Text(title)
                        .font(StarTheme.headlineFont())
                        .foregroundColor(titleColor)
                }
            } else {
                Text(title)
                    .font(StarTheme.headlineFont())
                    .foregroundColor(titleColor)
            }
            
            content()
        }
        .padding(20)
        .background(StarTheme.cardGradient)
        .overlay(
            RoundedRectangle(cornerRadius: StarTheme.cornerRadiusMedium)
                .stroke(StarTheme.cardBorder, lineWidth: 1)
        )
        .cornerRadius(StarTheme.cornerRadiusMedium)
    }
}

/// 标签
struct TagView: View {
    let text: String
    var color: Color = StarTheme.gold
    
    var body: some View {
        Text(text)
            .font(StarTheme.captionFont())
            .foregroundColor(color)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(color.opacity(0.15))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(color.opacity(0.3), lineWidth: 1)
            )
            .cornerRadius(8)
    }
}

/// 流光标签组
struct TagFlowView: View {
    let tags: [String]
    var color: Color = StarTheme.gold
    
    var body: some View {
    FlowLayout(spacing: 8) {
            ForEach(tags, id: \.self) { tag in
                TagView(text: tag, color: color)
            }
        }
    }
}

/// 简单的流式布局
struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = arrangeSubviews(proposal.width ?? 0, subviews: subviews)
        return CGSize(width: proposal.width ?? result.width, height: result.height)
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows = arrangeSubviews(bounds.width, subviews: subviews).rows
        var y = bounds.minY
        for row in rows {
            var x = bounds.minX
            for (item, size) in row {
                item.place(at: CGPoint(x: x, y: y), proposal: .init(size))
                x += size.width + spacing
            }
            y += (row.map { $0.1.height }.max() ?? 0) + spacing
        }
    }
    
    private func arrangeSubviews(_ maxWidth: CGFloat, subviews: Subviews) -> (rows: [[(LayoutSubview, CGSize)]], width: CGFloat, height: CGFloat) {
        var rows: [[(LayoutSubview, CGSize)]] = []
        var currentRow: [(LayoutSubview, CGSize)] = []
        var currentRowWidth: CGFloat = 0
        var totalHeight: CGFloat = 0
        var maxRowWidth: CGFloat = 0
        
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if !currentRow.isEmpty && currentRowWidth + size.width + spacing > maxWidth {
                rows.append(currentRow)
                totalHeight += (currentRow.map { $0.1.height }.max() ?? 0) + spacing
                maxRowWidth = max(maxRowWidth, currentRowWidth)
                currentRow = []
                currentRowWidth = 0
            }
            currentRow.append((subview, size))
            currentRowWidth += size.width + (currentRow.count > 1 ? spacing : 0)
        }
        
        if !currentRow.isEmpty {
            rows.append(currentRow)
            totalHeight += (currentRow.map { $0.1.height }.max() ?? 0)
            maxRowWidth = max(maxRowWidth, currentRowWidth)
        }
        
        return (rows, maxRowWidth, totalHeight)
    }
}

/// 发光渐变按钮
struct GlowButton: View {
    let title: String
    var icon: String?
    var color: Color = StarTheme.gold
    var isDisabled: Bool = false
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .semibold))
                }
                Text(title)
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
            }
            .foregroundColor(StarTheme.deepNavy)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                LinearGradient(
                    colors: isDisabled ? [color.opacity(0.3), color.opacity(0.2)] : [color, color.opacity(0.8)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(StarTheme.cornerRadiusSmall)
            .shadow(color: color.opacity(isDisabled ? 0 : 0.4), radius: 12, x: 0, y: 6)
        }
        .disabled(isDisabled)
    }
}

/// 发光进度条
struct GlowProgressBar: View {
    let progress: Double
    var color: Color = StarTheme.gold
    var height: CGFloat = 4
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(Color.white.opacity(0.1))
                    .frame(height: height)
                    .cornerRadius(height / 2)
                
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [color, color.opacity(0.6)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: max(0, min(geometry.size.width * progress, geometry.size.width)), height: height)
                    .cornerRadius(height / 2)
                    .shadow(color: color.opacity(0.5), radius: 6, x: 0, y: 0)
            }
        }
        .frame(height: height)
    }
}

/// 维度条形图
struct DimensionBar: View {
    let label: String
    let value: String
    let score: Int
    var color: Color = StarTheme.gold
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label)
                    .font(StarTheme.captionFont())
                    .foregroundColor(StarTheme.textSecondary)
                Spacer()
                Text(value)
                    .font(StarTheme.captionFont())
                    .foregroundColor(StarTheme.textPrimary)
                Text("\(score)")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(color)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 8)
                    
                    RoundedRectangle(cornerRadius: 3)
                        .fill(
                            LinearGradient(
                                colors: [color, color.opacity(0.5)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * CGFloat(score) / 100, height: 8)
                }
            }
            .frame(height: 8)
        }
    }
}

/// 维度卡片（运势用）
struct DimensionCard: View {
    let icon: String
    let label: String
    let rating: Int
    var color: Color = StarTheme.gold
    
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(color)
            Text(label)
                .font(StarTheme.captionFont(size: 10))
                .foregroundColor(StarTheme.textSecondary)
            HStack(spacing: 2) {
                ForEach(1...5, id: \.self) { i in
                    Image(systemName: i <= rating ? "star.fill" : "star")
                        .font(.system(size: 8))
                        .foregroundColor(i <= rating ? color : StarTheme.textTertiary)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(color.opacity(0.08))
        .cornerRadius(8)
    }
}

/// 渐进显示文本
struct TypingTextView: View {
    let text: String
    var delay: Double = 0.03
    
    @State private var displayedText: String = ""
    
    init(text: String, delay: Double = 0.03) {
        self.text = text
        self.delay = delay
    }
    
    var body: some View {
        Text(displayedText)
            .onAppear {
                displayedText = ""
                var index = 0
                Timer.scheduledTimer(withTimeInterval: delay, repeats: true) { timer in
                    if index < text.count {
                        let charIndex = text.index(text.startIndex, offsetBy: index)
                        displayedText += String(text[charIndex])
                        index += 1
                    } else {
                        timer.invalidate()
                    }
                }
            }
    }
}

/// 回弹动画修饰器
struct BounceModifier: ViewModifier {
    let isActive: Bool
    let scale: CGFloat
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(isActive ? scale : 1.0)
            .animation(.spring(response: 0.4, dampingFraction: 0.6), value: isActive)
    }
}

extension View {
    func bounceEffect(isActive: Bool, scale: CGFloat = 1.05) -> some View {
        modifier(BounceModifier(isActive: isActive, scale: scale))
    }
}
