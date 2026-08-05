import SwiftUI

/// 匹配分析视图
struct MatchView: View {
    @StateObject private var viewModel = MatchViewModel()
    @State private var appearAnimation: Bool = false
    @State private var showZodiacPicker: Bool = false
    
    var body: some View {
        ZStack {
            StarTheme.backgroundGradient
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // MARK: - 头部
                    headerSection
                        .padding(.top, 60)
                    
                    // MARK: - 选择器区域
                    if viewModel.matchResult == nil {
                        selectorSection
                            .opacity(appearAnimation ? 1 : 0)
                            .offset(y: appearAnimation ? 0 : 20)
                            .animation(.easeOut(duration: 0.5).delay(0.1), value: appearAnimation)
                    }
                    
                    // MARK: - 分析按钮
                    if viewModel.matchResult == nil {
                        analyzeButton
                            .opacity(appearAnimation ? 1 : 0)
                            .animation(.easeOut(duration: 0.5).delay(0.2), value: appearAnimation)
                    }
                    
                    // MARK: - 分析中动画
                    if viewModel.isAnalyzing {
                        analyzingView
                    }
                    
                    // MARK: - 匹配结果
                    if let result = viewModel.matchResult {
                        matchResultView(result)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    
                    // MARK: - 历史记录
                    if !viewModel.matchHistory.isEmpty && viewModel.matchResult != nil {
                        historySection
                            .opacity(appearAnimation ? 1 : 0)
                            .animation(.easeOut(duration: 0.5).delay(0.3), value: appearAnimation)
                    }
                    
                    Spacer().frame(height: 120)
                }
                .padding(.horizontal, 20)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                appearAnimation = true
            }
        }
        .sheet(isPresented: $showZodiacPicker) {
            zodiacPickerSheet
        }
    }
    
    // MARK: - 头部
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("星格匹配")
                        .font(StarTheme.titleFont(size: 32))
                        .foregroundColor(StarTheme.textPrimary)
                    
                    Text("看看你与TA的契合度")
                        .font(StarTheme.bodyFont())
                        .foregroundColor(StarTheme.textSecondary)
                }
                Spacer()
            }
        }
        .opacity(appearAnimation ? 1 : 0)
        .offset(y: appearAnimation ? 0 : -20)
        .animation(.easeOut(duration: 0.5), value: appearAnimation)
    }
    
    // MARK: - 选择器区域
    private var selectorSection: some View {
        VStack(spacing: 16) {
            // 我的信息
            SectionCard(title: "我的星格", icon: "person.fill") {
                if let profile = viewModel.userProfile {
                    HStack(spacing: 16) {
                        Text(profile.zodiacSign.symbol)
                            .font(.system(size: 28))
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(profile.zodiacSign.rawValue)
                                .font(StarTheme.headlineFont())
                                .foregroundColor(StarTheme.gold)
                            Text(profile.mbtiType.code)
                                .font(StarTheme.bodyFont())
                                .foregroundColor(StarTheme.textSecondary)
                        }
                        
                        Spacer()
                        
                        Text(profile.starLabel)
                            .font(StarTheme.captionFont())
                            .foregroundColor(StarTheme.textTertiary)
                    }
                } else {
                    Text("请先完成引导流程")
                        .font(StarTheme.bodyFont())
                        .foregroundColor(StarTheme.textTertiary)
                }
            }
            
            // 分割线
            HStack {
                Rectangle()
                    .fill(StarTheme.cardBorder)
                    .frame(height: 1)
                
                Image(systemName: "heart.fill")
                    .font(.system(size: 16))
                    .foregroundColor(StarTheme.roseGold)
                
                Rectangle()
                    .fill(StarTheme.cardBorder)
                    .frame(height: 1)
            }
            
            // TA的信息
            SectionCard(title: "TA的星格", icon: "person.2.fill") {
                VStack(spacing: 16) {
                    // 星座选择
                    zodiacSelector
                    
                    Divider()
                        .background(StarTheme.cardBorder)
                    
                    // MBTI 选择
                    mbtiSelector
                }
            }
        }
    }
    
    // MARK: - 星座选择器
    private var zodiacSelector: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("选择星座")
                .font(StarTheme.captionFont())
                .foregroundColor(StarTheme.textTertiary)
            
            Button(action: { showZodiacPicker = true }) {
                HStack {
                    Text("\(viewModel.selectedZodiac.symbol) \(viewModel.selectedZodiac.rawValue)")
                        .font(StarTheme.bodyFont())
                        .foregroundColor(StarTheme.textPrimary)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(StarTheme.textTertiary)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.white.opacity(0.06))
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(StarTheme.cardBorder, lineWidth: 1)
                )
            }
        }
    }
    
    // MARK: - MBTI 选择器
    private var mbtiSelector: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("选择MBTI类型")
                .font(StarTheme.captionFont())
                .foregroundColor(StarTheme.textTertiary)
            
            // 四个维度的选择
            HStack(spacing: 12) {
                MBTIDimToggle(
                    left: "E",
                    right: "I",
                    isLeft: viewModel.selectedEIDim == .e
                ) {
                    viewModel.toggleEI()
                }
                
                MBTIDimToggle(
                    left: "S",
                    right: "N",
                    isLeft: viewModel.selectedSNDim == .s
                ) {
                    viewModel.toggleSN()
                }
                
                MBTIDimToggle(
                    left: "T",
                    right: "F",
                    isLeft: viewModel.selectedTFDim == .t
                ) {
                    viewModel.toggleTF()
                }
                
                MBTIDimToggle(
                    left: "J",
                    right: "P",
                    isLeft: viewModel.selectedJPDim == .j
                ) {
                    viewModel.toggleJP()
                }
            }
            
            // 当前选中的MBTI预览
            HStack {
                Spacer()
                
                Text(viewModel.mbtiCode)
                    .font(.system(size: 18, weight: .bold, design: .monospaced))
                    .foregroundColor(StarTheme.primaryPurple)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(StarTheme.primaryPurple.opacity(0.1))
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(StarTheme.primaryPurple.opacity(0.2), lineWidth: 1)
                    )
            }
            .padding(.top, 4)
        }
    }
    
    // MARK: - 分析按钮
    private var analyzeButton: some View {
        GlowButton(
            title: "开始匹配分析 ✨",
            icon: "heart.fill",
            color: StarTheme.roseGold
        ) {
            viewModel.analyzeMatch()
        }
        .padding(.horizontal, 8)
    }
    
    // MARK: - 分析中
    private var analyzingView: some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.5)
                .tint(StarTheme.gold)
            
            Text("星光正在计算你们的契合度...")
                .font(StarTheme.bodyFont())
                .foregroundColor(StarTheme.textSecondary)
            
            HStack(spacing: 4) {
                ForEach(0..<3) { i in
                    Circle()
                        .fill(StarTheme.gold)
                        .frame(width: 6, height: 6)
                        .opacity(0.4)
                        .animation(
                            .easeInOut(duration: 0.6).repeatForever().delay(Double(i) * 0.15),
                            value: viewModel.isAnalyzing
                        )
                }
            }
        }
        .padding(40)
        .background(StarTheme.cardGradient)
        .cornerRadius(StarTheme.cornerRadiusMedium)
    }
    
    // MARK: - 匹配结果
    private func matchResultView(_ result: MatchResult) -> some View {
        VStack(spacing: 24) {
            // 总评分
            VStack(spacing: 12) {
                Text("契合度")
                    .font(StarTheme.captionFont())
                    .foregroundColor(StarTheme.textTertiary)
                
                ZStack {
                    Circle()
                        .stroke(StarTheme.cardBorder, lineWidth: 8)
                        .frame(width: 140, height: 140)
                    
                    Circle()
                        .trim(from: 0, to: CGFloat(result.overallScore) / 100)
                        .stroke(
                            LinearGradient(
                                colors: [StarTheme.roseGold, StarTheme.gold],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 8, lineCap: .round)
                        )
                        .frame(width: 140, height: 140)
                        .rotationEffect(.degrees(-90))
                        .animation(.easeInOut(duration: 1.5), value: result.overallScore)
                    
                    VStack(spacing: 0) {
                        Text("\(result.overallScore)")
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .foregroundColor(viewModel.scoreColor(result.overallScore))
                        
                        Text(viewModel.scoreLabel(result.overallScore))
                            .font(StarTheme.captionFont())
                            .foregroundColor(StarTheme.textSecondary)
                    }
                }
            }
            .padding(24)
            .frame(maxWidth: .infinity)
            .background(StarTheme.cardGradient)
            .overlay(
                RoundedRectangle(cornerRadius: StarTheme.cornerRadiusMedium)
                    .stroke(StarTheme.cardBorder, lineWidth: 1)
            )
            .cornerRadius(StarTheme.cornerRadiusMedium)
            .shadow(color: StarTheme.cardGlow, radius: 20, x: 0, y: 8)
            
            // 维度详情
            SectionCard(title: "维度分析", icon: "chart.bar.fill") {
                VStack(spacing: 16) {
                    DimensionBar(
                        label: "思维同步",
                        value: getThinkingLabel(result.thinkingSync),
                        score: result.thinkingSync,
                        color: StarTheme.primaryBlue
                    )
                    
                    DimensionBar(
                        label: "情感共鸣",
                        value: getEmotionLabel(result.emotionalResonance),
                        score: result.emotionalResonance,
                        color: StarTheme.roseGold
                    )
                    
                    DimensionBar(
                        label: "生活节奏",
                        value: getRhythmLabel(result.lifeRhythm),
                        score: result.lifeRhythm,
                        color: StarTheme.successGreen
                    )
                }
            }
            
            // 亮点
            SectionCard(title: "契合亮点", icon: "sparkles") {
                VStack(spacing: 10) {
                    ForEach(Array(result.highlights.enumerated()), id: \.offset) { index, highlight in
                        HStack(spacing: 10) {
                            Image(systemName: "star.fill")
                                .font(.system(size: 12))
                                .foregroundColor(StarTheme.gold)
                            
                            Text(highlight)
                                .font(StarTheme.bodyFont(size: 14))
                                .foregroundColor(StarTheme.textPrimary)
                            
                            Spacer()
                        }
                    }
                }
            }
            
            // 挑战
            SectionCard(title: "需要磨合", icon: "arrow.triangle.2.circlepath") {
                VStack(spacing: 10) {
                    ForEach(Array(result.challenges.enumerated()), id: \.offset) { index, challenge in
                        HStack(spacing: 10) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.system(size: 12))
                                .foregroundColor(StarTheme.warningOrange)
                            
                            Text(challenge)
                                .font(StarTheme.bodyFont(size: 14))
                                .foregroundColor(StarTheme.textPrimary)
                            
                            Spacer()
                        }
                    }
                }
            }
            
            // 关系建议
            SectionCard(title: "关系建议", icon: "heart.text.square.fill") {
                Text(result.relationshipAdvice)
                    .font(StarTheme.bodyFont(size: 14))
                    .foregroundColor(StarTheme.textSecondary)
                    .lineSpacing(6)
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            // 重新分析按钮
            Button(action: {
                withAnimation(StarTheme.smoothAnimation) {
                    viewModel.matchResult = nil
                }
            }) {
                HStack {
                    Image(systemName: "arrow.counterclockwise")
                    Text("重新分析")
                }
                .font(StarTheme.bodyFont())
                .foregroundColor(StarTheme.textSecondary)
                .padding(.vertical, 8)
            }
            .padding(.bottom, 8)
        }
    }
    
    // MARK: - 历史记录
    private var historySection: some View {
        SectionCard(title: "匹配历史", icon: "clock.arrow.circlepath") {
            VStack(spacing: 8) {
                ForEach(viewModel.matchHistory.prefix(5), id: \.id) { match in
                    HStack {
                        Text("\(match.targetZodiac.symbol) \(match.targetMBTI.code)")
                            .font(StarTheme.bodyFont())
                            .foregroundColor(StarTheme.textPrimary)
                        
                        Spacer()
                        
                        Text("\(match.overallScore)%")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(viewModel.scoreColor(match.overallScore))
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(Color.white.opacity(0.03))
                    .cornerRadius(8)
                }
                
                if viewModel.matchHistory.count > 5 {
                    Text("更多记录 (\(viewModel.matchHistory.count))")
                        .font(StarTheme.captionFont())
                        .foregroundColor(StarTheme.textTertiary)
                }
            }
        }
    }
    
    // MARK: - 星座选择器 Sheet
    private var zodiacPickerSheet: some View {
        ZStack {
            StarTheme.deepNavy
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                HStack {
                    Text("选择星座")
                        .font(StarTheme.headlineFont())
                        .foregroundColor(StarTheme.textPrimary)
                    Spacer()
                    Button("完成") {
                        showZodiacPicker = false
                    }
                    .font(StarTheme.bodyFont())
                    .foregroundColor(StarTheme.gold)
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                
                LazyVGrid(
                    columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())],
                    spacing: 12
                ) {
                    ForEach(ZodiacSign.allCases, id: \.self) { zodiac in
                        Button(action: {
                            viewModel.setZodiac(zodiac)
                            showZodiacPicker = false
                        }) {
                            VStack(spacing: 6) {
                                Text(zodiac.symbol)
                                    .font(.system(size: 32))
                                
                                Text(zodiac.rawValue)
                                    .font(.system(size: 13, weight: .medium, design: .rounded))
                                    .foregroundColor(
                                        viewModel.selectedZodiac == zodiac
                                            ? StarTheme.gold
                                            : StarTheme.textSecondary
                                    )
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(
                                        viewModel.selectedZodiac == zodiac
                                            ? StarTheme.gold.opacity(0.12)
                                            : Color.white.opacity(0.04)
                                    )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(
                                        viewModel.selectedZodiac == zodiac
                                            ? StarTheme.gold.opacity(0.4)
                                            : Color.white.opacity(0.06),
                                        lineWidth: viewModel.selectedZodiac == zodiac ? 2 : 1
                                    )
                            )
                        }
                    }
                }
                .padding(.horizontal, 24)
            }
        }
    }
    
    // MARK: - Helper
    private func getThinkingLabel(_ score: Int) -> String {
        score >= 80 ? "高度同频" : score >= 60 ? "基本相同" : "差异较大"
    }
    
    private func getEmotionLabel(_ score: Int) -> String {
        score >= 80 ? "深度共鸣" : score >= 60 ? "基本理解" : "需要磨合"
    }
    
    private func getRhythmLabel(_ score: Int) -> String {
        score >= 80 ? "节奏一致" : score >= 60 ? "基本协调" : "需要适应"
    }
}

// MARK: - MBTI 维度切换按钮
struct MBTIDimToggle: View {
    let left: String
    let right: String
    let isLeft: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(left)
                    .font(.system(size: 16, weight: isLeft ? .bold : .medium, design: .rounded))
                    .foregroundColor(isLeft ? StarTheme.gold : StarTheme.textTertiary)
                
                Rectangle()
                    .fill(StarTheme.cardBorder)
                    .frame(height: 1)
                
                Text(right)
                    .font(.system(size: 16, weight: !isLeft ? .bold : .medium, design: .rounded))
                    .foregroundColor(!isLeft ? StarTheme.gold : StarTheme.textTertiary)
            }
            .frame(width: 44, height: 60)
            .padding(.vertical, 8)
            .padding(.horizontal, 4)
            .background(Color.white.opacity(0.06))
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(
                        StarTheme.gold.opacity(0.2),
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
    }
}
