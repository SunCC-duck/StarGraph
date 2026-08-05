import SwiftUI

/// 引导流程容器
struct OnboardingView: View {
    let onComplete: () -> Void
    
    @StateObject private var viewModel = OnboardingViewModel()
    @State private var backgroundAnimation: Bool = false
    
    var body: some View {
        ZStack {
            // MARK: - 背景
            StarTheme.backgroundGradient
                .ignoresSafeArea()
            
            // 浮动光晕
            ForEach(0..<3) { i in
                Circle()
                    .fill(
                        [StarTheme.primaryPurple, StarTheme.primaryBlue, StarTheme.gold][i].opacity(0.08)
                    )
                    .frame(width: CGFloat(200 + i * 80), height: CGFloat(200 + i * 80))
                    .blur(radius: 60)
                    .offset(
                        x: backgroundAnimation ? CGFloat([-40, 50, -20][i]) : CGFloat([40, -30, 20][i]),
                        y: backgroundAnimation ? CGFloat([-60, 40, -30][i]) : CGFloat([60, -20, 30][i])
                    )
                    .animation(
                        .easeInOut(duration: Double(8 + i * 2)).repeatForever(autoreverses: true),
                        value: backgroundAnimation
                    )
            }
            
            VStack(spacing: 0) {
                // MARK: - 顶部步骤指示器
                if viewModel.currentStep != .complete {
                    stepIndicator
                        .padding(.horizontal, 24)
                        .padding(.top, 60)
                }
                
                // MARK: - 内容
                TabView(selection: $viewModel.currentStep) {
                    ZodiacPickerView()
                        .tag(OnboardingViewModel.OnboardingStep.zodiac)
                    
                    MBTITestView()
                        .tag(OnboardingViewModel.OnboardingStep.mbtiTest)
                    
                    OnboardingCompleteView(viewModel: viewModel) { _ in
                        onComplete()
                    }
                        .tag(OnboardingViewModel.OnboardingStep.complete)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.4), value: viewModel.currentStep)
            }
        }
        .environmentObject(viewModel)
        .onAppear {
            withAnimation {
                backgroundAnimation = true
            }
        }
    }
    
    // MARK: - 步骤指示器
    private var stepIndicator: some View {
        HStack(spacing: 0) {
            ForEach(Array(OnboardingViewModel.OnboardingStep.allCases.prefix(2).enumerated()), id: \.element) { index, step in
                HStack(spacing: 8) {
                    // 步骤圆点
                    ZStack {
                        Circle()
                            .fill(
                                viewModel.currentStepIndex >= index
                                    ? StarTheme.gold
                                    : Color.white.opacity(0.2)
                            )
                            .frame(width: 28, height: 28)
                        
                        if viewModel.currentStepIndex > index {
                            Image(systemName: "checkmark")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(StarTheme.deepNavy)
                        } else {
                            Text("\(index + 1)")
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                                .foregroundColor(
                                    viewModel.currentStepIndex >= index
                                        ? StarTheme.deepNavy
                                        : StarTheme.textTertiary
                                )
                        }
                    }
                    
                    Text(stepTitle(for: step))
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(
                            viewModel.currentStepIndex >= index
                                ? StarTheme.gold
                                : StarTheme.textTertiary
                        )
                }
                
                if index < 1 {
                    Rectangle()
                        .fill(
                            viewModel.currentStepIndex > index
                                ? StarTheme.gold
                                : Color.white.opacity(0.15)
                        )
                        .frame(height: 2)
                        .padding(.horizontal, 8)
                }
            }
            
            Spacer()
        }
        .padding(.bottom, 12)
    }
    
    private func stepTitle(for step: OnboardingViewModel.OnboardingStep) -> String {
        switch step {
        case .zodiac: return "选择星座"
        case .mbtiTest: return "性格测试"
        case .complete: return "完成"
        }
    }
}
