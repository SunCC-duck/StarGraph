import SwiftUI

/// MBTI 性格测试视图
struct MBTITestView: View {
    @EnvironmentObject var viewModel: OnboardingViewModel
    @State private var selectedOption: Int?
    @State private var appearAnimation: Bool = false
    @State private var showCorrectionSheet: Bool = false
    
    var body: some View {
        ZStack {
            if viewModel.testCompleted {
                testResultContent
            } else {
                questionContent
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.4)) {
                appearAnimation = true
            }
        }
    }
    
    // MARK: - 答题内容
    private var questionContent: some View {
        VStack(spacing: 0) {
            // 顶部进度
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
            
            // 维度标签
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
            
            // 问题
            if let question = viewModel.currentQuestion {
                VStack(spacing: 32) {
                    Text(question.text)
                        .font(.system(size: 22, weight: .medium, design: .rounded))
                        .foregroundColor(StarTheme.textPrimary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .id(question.id)
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                        ))
                    
                    // 选项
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
            
            // 底部按钮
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
    }
    
    // MARK: - 测试结果展示
    private var testResultContent: some View {
        VStack(spacing: 0) {
            // 标题
            VStack(spacing: 12) {
                Image(systemName: "sparkles")
                    .font(.system(size: 36))
                    .foregroundColor(StarTheme.gold)
                    .padding(.top, 20)
                
                Text("你的测试结果")
                    .font(StarTheme.titleFont(size: 28))
                    .foregroundColor(StarTheme.textPrimary)
                
                Text("基于你的16道题回答")
                    .font(StarTheme.bodyFont())
                    .foregroundColor(StarTheme.textSecondary)
            }
            .padding(.top, 40)
            .padding(.bottom, 20)
            
            // 结果卡片
            if let mbti = viewModel.calculatedMBTI {
                VStack(spacing: 16) {
                    // MBTI 类型码
                    Text(mbti.code)
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundColor(StarTheme.gold)
                        .shadow(color: StarTheme.gold.opacity(0.4), radius: 12)
                    
                    // 类型名
                    Text(mbti.name)
                        .font(.system(size: 22, weight: .semibold, design: .rounded))
                        .foregroundColor(StarTheme.textPrimary)
                    
                    // 描述
                    Text(mbti.description)
                        .font(StarTheme.bodyFont())
                        .foregroundColor(StarTheme.textSecondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 16)
                    
                    // 维度得分
                    VStack(spacing: 12) {
                        DimensionBar(
                            label: "能量取向",
                            value: mbti.ei.rawValue,
                            score: normalizedDimensionScore(mbti.eiScore),
                            color: StarTheme.primaryBlue
                        )
                        DimensionBar(
                            label: "认知方式",
                            value: mbti.sn.rawValue,
                            score: normalizedDimensionScore(mbti.snScore),
                            color: StarTheme.primaryPurple
                        )
                        DimensionBar(
                            label: "决策方式",
                            value: mbti.tf.rawValue,
                            score: normalizedDimensionScore(mbti.tfScore),
                            color: StarTheme.successGreen
                        )
                        DimensionBar(
                            label: "生活方式",
                            value: mbti.jp.rawValue,
                            score: normalizedDimensionScore(mbti.jpScore),
                            color: StarTheme.warningOrange
                        )
                    }
                    .padding(.horizontal, 8)
                }
                .padding(24)
                .background(StarTheme.cardGradient)
                .overlay(
                    RoundedRectangle(cornerRadius: StarTheme.cornerRadiusMedium)
                        .stroke(StarTheme.cardBorder, lineWidth: 1)
                )
                .cornerRadius(StarTheme.cornerRadiusMedium)
                .shadow(color: StarTheme.cardGlow, radius: 20, x: 0, y: 8)
                .padding(.horizontal, 20)
            }
            
            Spacer()
            
            // 底部按钮组
            VStack(spacing: 14) {
                // 继续按钮
                StarButton(
                    title: "继续",
                    action: {
                        viewModel.goToProfileInfo()
                    },
                    icon: "arrow.right"
                )
                
                // 手动修正
                Button(action: {
                    showCorrectionSheet = true
                }) {
                    Text("结果不太准？点此调整")
                        .font(StarTheme.captionFont())
                        .foregroundColor(StarTheme.textTertiary)
                        .underline()
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
        .sheet(isPresented: $showCorrectionSheet) {
            correctionSheet
        }
    }
    
    // MARK: - 手动修正 Sheet
    private var correctionSheet: some View {
        NavigationView {
            ScrollView {
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 10) {
                    ForEach(MBTIType.allTypes, id: \.code) { type in
                        Button(action: {
                            viewModel.overrideMBTI(type)
                            showCorrectionSheet = false
                        }) {
                            VStack(spacing: 4) {
                                Text(type.code)
                                    .font(.system(size: 15, weight: .bold, design: .rounded))
                                    .foregroundColor(StarTheme.gold)
                                Text(type.name)
                                    .font(.system(size: 10, weight: .medium, design: .rounded))
                                    .foregroundColor(StarTheme.textSecondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.white.opacity(0.06))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(StarTheme.cardBorder, lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(16)
            }
            .background(StarTheme.deepNavy.ignoresSafeArea())
            .navigationTitle("选择你的真实类型")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("取消") {
                        showCorrectionSheet = false
                    }
                    .foregroundColor(StarTheme.gold)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
    
    // MARK: - Helpers
    private func normalizedDimensionScore(_ rawScore: Int) -> Int {
        let maxPossibleScore: Double = 8.0
        let normalized: Double = (Double(rawScore) / maxPossibleScore) * 50.0 + 50.0
        return min(100, max(0, Int(normalized)))
    }
    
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
