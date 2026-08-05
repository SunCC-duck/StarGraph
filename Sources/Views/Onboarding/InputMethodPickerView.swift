import SwiftUI

/// 选择 MBTI 输入方式的视图
struct InputMethodPickerView: View {
    @EnvironmentObject var viewModel: OnboardingViewModel
    @State private var appearAnimation: Bool = false
    @State private var selectedMethod: OnboardingViewModel.InputMethod? = nil
    
    var body: some View {
        VStack(spacing: 0) {
            // MARK: - 标题区域
            VStack(spacing: 12) {
                Text("了解你的性格密码")
                    .font(StarTheme.titleFont(size: 28))
                    .foregroundColor(StarTheme.textPrimary)
                    .opacity(appearAnimation ? 1 : 0)
                    .offset(y: appearAnimation ? 0 : 20)
                
                Text("选择一种方式，开启自我探索之旅")
                    .font(StarTheme.bodyFont())
                    .foregroundColor(StarTheme.textSecondary)
                    .opacity(appearAnimation ? 1 : 0)
                    .offset(y: appearAnimation ? 0 : 15)
            }
            .padding(.top, 60)
            .padding(.bottom, 48)
            
            // MARK: - 两张卡片
            HStack(spacing: 16) {
                // 直接选择卡片
                methodCard(
                    icon: "list.bullet.clipboard",
                    title: "直接选择",
                    subtitle: "我知道自己的\nMBTI类型",
                    method: .direct,
                    gradientColors: [StarTheme.primaryPurple, StarTheme.primaryBlue]
                )
                .opacity(appearAnimation ? 1 : 0)
                .offset(x: appearAnimation ? 0 : -30)
                .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.2), value: appearAnimation)
                
                // 答题测试卡片
                methodCard(
                    icon: "questionmark.circle",
                    title: "答题测试",
                    subtitle: "通过16道题的\n测评发现",
                    method: .quiz,
                    gradientColors: [StarTheme.gold, StarTheme.gold.opacity(0.7)]
                )
                .opacity(appearAnimation ? 1 : 0)
                .offset(x: appearAnimation ? 0 : 30)
                .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.35), value: appearAnimation)
            }
            .padding(.horizontal, 24)
            
            Spacer()
            
            // MARK: - 下一步按钮
            GlowButton(
                title: "下一步",
                icon: "arrow.right",
                isDisabled: selectedMethod == nil
            ) {
                if let method = selectedMethod {
                    viewModel.selectInputMethod(method)
                    viewModel.goToZodiac()
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
            .opacity(appearAnimation ? 1 : 0)
            .animation(.easeOut(duration: 0.4).delay(0.5), value: appearAnimation)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                appearAnimation = true
            }
        }
    }
    
    // MARK: - 方法卡片
    private func methodCard(
        icon: String,
        title: String,
        subtitle: String,
        method: OnboardingViewModel.InputMethod,
        gradientColors: [Color]
    ) -> some View {
        let isSelected = selectedMethod == method
        
        return Button(action: {
            withAnimation(StarTheme.springAnimation) {
                selectedMethod = method
            }
        }) {
            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: isSelected
                                    ? [gradientColors[0].opacity(0.3), gradientColors[1].opacity(0.1)]
                                    : [Color.white.opacity(0.08), Color.white.opacity(0.03)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 72, height: 72)
                        .overlay(
                            Circle()
                                .stroke(
                                    isSelected ? gradientColors[0] : StarTheme.cardBorder,
                                    lineWidth: isSelected ? 2 : 1
                                )
                        )
                        .shadow(
                            color: isSelected ? gradientColors[0].opacity(0.5) : .clear,
                            radius: isSelected ? 16 : 0
                        )
                    
                    Image(systemName: icon)
                        .font(.system(size: 30, weight: .medium))
                        .foregroundColor(
                            isSelected ? gradientColors[0] : StarTheme.textSecondary
                        )
                }
                
                VStack(spacing: 6) {
                    Text(title)
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(isSelected ? gradientColors[0] : StarTheme.textPrimary)
                    
                    Text(subtitle)
                        .font(.system(size: 12, weight: .regular, design: .rounded))
                        .foregroundColor(StarTheme.textTertiary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 28)
            .padding(.horizontal, 12)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        isSelected
                            ? LinearGradient(
                                colors: [gradientColors[0].opacity(0.12), gradientColors[1].opacity(0.04)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                              )
                            : LinearGradient(
                                colors: [Color.white.opacity(0.08), Color.white.opacity(0.03)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                              )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(
                        isSelected ? gradientColors[0].opacity(0.6) : StarTheme.cardBorder,
                        lineWidth: isSelected ? 1.5 : 1
                    )
            )
            .shadow(
                color: isSelected ? gradientColors[0].opacity(0.3) : .clear,
                radius: 20, x: 0, y: 8
            )
        }
        .buttonStyle(.plain)
        .scaleEffect(isSelected ? 1.03 : 1.0)
        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: isSelected)
    }
}

// MARK: - Preview
#if DEBUG
struct InputMethodPickerView_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            StarTheme.backgroundGradient.ignoresSafeArea()
            InputMethodPickerView()
                .environmentObject(OnboardingViewModel())
        }
    }
}
#endif
