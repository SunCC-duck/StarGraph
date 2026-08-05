import SwiftUI

/// 星座选择器视图
struct ZodiacPickerView: View {
    @EnvironmentObject var viewModel: OnboardingViewModel
    @State private var appearAnimation: Bool = false
    
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        VStack(spacing: 0) {
            // MARK: - 标题区域
            VStack(spacing: 12) {
                Text("选择你的星座")
                    .font(StarTheme.titleFont(size: 32))
                    .foregroundColor(StarTheme.textPrimary)
                    .opacity(appearAnimation ? 1 : 0)
                    .offset(y: appearAnimation ? 0 : 20)
                
                Text("星辰的轨迹，从认识自己开始")
                    .font(StarTheme.bodyFont())
                    .foregroundColor(StarTheme.textSecondary)
                    .opacity(appearAnimation ? 1 : 0)
                    .offset(y: appearAnimation ? 0 : 15)
            }
            .padding(.top, 40)
            .padding(.bottom, 32)
            
            // MARK: - 星座网格
            LazyVGrid(columns: columns, spacing: 14) {
                ForEach(Array(ZodiacSign.allCases.enumerated()), id: \.element) { index, zodiac in
                    ZodiacCell(
                        zodiac: zodiac,
                        isSelected: viewModel.selectedZodiac == zodiac,
                        index: index
                    ) {
                        withAnimation(StarTheme.springAnimation) {
                            viewModel.selectZodiac(zodiac)
                        }
                    }
                    .opacity(appearAnimation ? 1 : 0)
                    .offset(y: appearAnimation ? 0 : 30)
                    .animation(
                        .spring(response: 0.5, dampingFraction: 0.7).delay(Double(index) * 0.04),
                        value: appearAnimation
                    )
                }
            }
            .padding(.horizontal, 20)
            
            Spacer()
            
            // MARK: - 选中提示 & 继续按钮
            VStack(spacing: 16) {
                if let zodiac = viewModel.selectedZodiac {
                    HStack(spacing: 6) {
                        Text(zodiac.symbol)
                            .font(.system(size: 24))
                        Text(zodiac.rawValue)
                            .font(StarTheme.headlineFont())
                            .foregroundColor(StarTheme.gold)
                        Text("·")
                            .foregroundColor(StarTheme.textTertiary)
                        Text(zodiac.element.rawValue)
                            .font(StarTheme.bodyFont())
                            .foregroundColor(StarTheme.textSecondary)
                    }
                    .padding(.vertical, 8)
                    .padding(.horizontal, 16)
                    .background(StarTheme.cardBackground)
                    .cornerRadius(12)
                    .transition(.scale.combined(with: .opacity))
                }
                
                GlowButton(
                    title: "下一步：性格测试",
                    icon: "arrow.right",
                    isDisabled: viewModel.selectedZodiac == nil
                ) {
                    viewModel.goToMBTITest()
                }
                .padding(.horizontal, 24)
            }
            .padding(.bottom, 40)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                appearAnimation = true
            }
        }
    }
}

/// 星座单元格
struct ZodiacCell: View {
    let zodiac: ZodiacSign
    let isSelected: Bool
    let index: Int
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: isSelected
                                    ? [StarTheme.gold.opacity(0.3), StarTheme.gold.opacity(0.1)]
                                    : [Color.white.opacity(0.08), Color.white.opacity(0.03)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 64, height: 64)
                        .overlay(
                            Circle()
                                .stroke(
                                    isSelected ? StarTheme.gold : StarTheme.cardBorder,
                                    lineWidth: isSelected ? 2 : 1
                                )
                        )
                        .shadow(
                            color: isSelected ? StarTheme.gold.opacity(0.4) : .clear,
                            radius: isSelected ? 12 : 0
                        )
                    
                    Text(zodiac.symbol)
                        .font(.system(size: 28))
                        .shadow(color: isSelected ? StarTheme.gold.opacity(0.5) : .clear, radius: 8)
                }
                
                Text(zodiac.rawValue)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(isSelected ? StarTheme.gold : StarTheme.textSecondary)
            }
        }
        .scaleEffect(isSelected ? 1.08 : 1.0)
        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: isSelected)
    }
}
