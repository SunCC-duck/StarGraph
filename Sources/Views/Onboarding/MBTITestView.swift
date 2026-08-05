import SwiftUI

/// MBTI 性格测试视图
struct MBTITestView: View {
    @EnvironmentObject var viewModel: OnboardingViewModel
    @State private var selectedOption: Int?
    @State private var appearAnimation: Bool = false
    
    var body: some View {
        VStack(spacing: 0) {
            // MARK: - 顶部进度
            VStack(spacing: 12) {
                HStack {
                    Text("MBTI 性格测试")
                        .font(StarTheme.titleFont(size: 26))
                        .foregroundColor(StarTheme.textPrimary)
                    
                    Spacer()
                    
                    Text("\(viewModel.currentQuestionIndex + 1)/\(viewModel.questions.count)")
                        .font(StarTheme.headlineFont())
                        .foregroundColor(StarTheme.gold)
                }
                
                GlowProgressBar(
                    progress: viewModel.mbtiProgress,
                    color: StarTheme.gold,
                    height: 6
                )
            }
            .padding(.horizontal, 24)
            .padding(.top, 20)
            
            // MARK: - 维度标签
            if let question = viewModel.currentQuestion {
                HStack(spacing: 8) {
                    dimensionIcon(for: question.dimension)
                        .font(.system(size: 14))
                        .foregroundColor(StarTheme.gold)
                    
                    Text(dimensionLabel(for: question.dimension))
                        .font(StarTheme.captionFont())
                        .foregroundColor(StarTheme.gold.opacity(0.7))
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(StarTheme.gold.opacity(0.1))
                .cornerRadius(8)
                .padding(.top, 16)
            }
            
            Spacer()
            
            // MARK: - 问题
            if let question = viewModel.currentQuestion {
                VStack(spacing: 32) {
                    Text(question.text)
                        .font(.system(size: 22, weight: .medium, design: .rounded))
                        .foregroundColor(StarTheme.textPrimary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .id(question.id) // 触发动画重置
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                        ))
                    
                    // MARK: - 选项
                    VStack(spacing: 10) {
                        ForEach(0..<5, id: \.self) { score in
                            OptionButton(
                                label: optionLabel(for: score),
                                score: score,
                                isSelected: viewModel.mbtiAnswers[question.id] == score
                            ) {
                                selectedOption = score
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                    viewModel.answerCurrentQuestion(score)
                                    selectedOption = nil
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                }
            }
            
            Spacer()
            
            // MARK: - 底部按钮
            HStack {
                if viewModel.currentQuestionIndex > 0 {
                    Button(action: viewModel.goToPreviousQuestion) {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                            Text("上一题")
                        }
                        .font(StarTheme.bodyFont())
                        .foregroundColor(StarTheme.textSecondary)
                    }
                }
                
                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.4)) {
                appearAnimation = true
            }
        }
    }
    
    // MARK: - Helpers
    private func dimensionIcon(for dimension: MBTIQuestion.MBTIDimension) -> Image {
        switch dimension {
        case .ei: return Image(systemName: "person.2.fill")
        case .sn: return Image(systemName: "eye.fill")
        case .tf: return Image(systemName: "brain.head.profile")
        case .jp: return Image(systemName: "calendar")
        }
    }
    
    private func dimensionLabel(for dimension: MBTIQuestion.MBTIDimension) -> String {
        switch dimension {
        case .ei: return "能量取向 E/I"
        case .sn: return "认知方式 S/N"
        case .tf: return "决策方式 T/F"
        case .jp: return "生活方式 J/P"
        }
    }
    
    private func optionLabel(for score: Int) -> String {
        switch score {
        case 0: return "非常不同意"
        case 1: return "不太同意"
        case 2: return "中立"
        case 3: return "比较同意"
        case 4: return "非常同意"
        default: return ""
        }
    }
}

/// 选项按钮
struct OptionButton: View {
    let label: String
    let score: Int
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Text(label)
                    .font(StarTheme.bodyFont())
                    .foregroundColor(isSelected ? StarTheme.deepNavy : StarTheme.textSecondary)
                
                Spacer()
                
                // 左侧不同意，右侧同意的视觉指示
                HStack(spacing: 4) {
                    ForEach(0..<5, id: \.self) { dot in
                        Circle()
                            .fill(
                                dot <= score
                                    ? (isSelected ? Color.white : StarTheme.gold.opacity(0.6))
                                    : Color.white.opacity(0.15)
                            )
                            .frame(width: 6, height: 6)
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        isSelected
                            ? StarTheme.gold
                            : Color.white.opacity(0.06)
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        isSelected ? StarTheme.gold : Color.white.opacity(0.08),
                        lineWidth: 1
                    )
            )
        }
        .scaleEffect(isSelected ? 1.02 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}
