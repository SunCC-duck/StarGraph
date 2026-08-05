import SwiftUI

/// 匹配分析视图 V2.0
struct MatchView: View {
    @StateObject private var viewModel = MatchViewModel()
    @State private var appearAnimation: Bool = false
    @State private var showZodiacPicker: Bool = false
    @State private var showAIQA: Bool = false
    @State private var remainingAIQuestions: Int = 3
    @State private var selectedTab: MatchTab = .mbti

    enum MatchTab: String, CaseIterable {
        case mbti = "MBTI视角"
        case zodiac = "星座视角"
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            StarTheme.backgroundGradient
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // MARK: - 头部
                    headerSection
                        .padding(.top, 60)

                    // MARK: - 选择器区域（无结果时）
                    if viewModel.matchResult == nil {
                        selectorSection
                            .opacity(appearAnimation ? 1 : 0)
                            .offset(y: appearAnimation ? 0 : 20)
                            .animation(.easeOut(duration: 0.5).delay(0.1), value: appearAnimation)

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
                        matchResultCard(result)
                            .transition(.move(edge: .bottom).combined(with: .opacity))

                        // 视角卡片
                        perspectiveCards(result)

                        // 亮点与挑战
                        highlightsChallengesSection(result)

                        // AI Q&A 区域
                        aiQASection

                        // 匹配历史
                        if !viewModel.matchHistory.isEmpty {
                            historySection
                        }
                    }

                    // MARK: - 空状态
                    if viewModel.matchResult == nil && !viewModel.isAnalyzing {
                        emptyState
                    }

                    Spacer().frame(height: 140)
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
        .sheet(isPresented: $showAIQA) {
            if let profile = viewModel.userProfile {
                AIQASheetView(
                    zodiac: profile.zodiacSign,
                    mbti: profile.mbtiType,
                    remainingQuestions: $remainingAIQuestions
                )
            }
        }
        .sheet(isPresented: $viewModel.showNewMatchSheet) {
            NewMatchSheet(viewModel: viewModel)
        }
    }

    // MARK: - 头部
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("匹配分析")
                    .font(StarTheme.titleFont(size: 32))
                    .foregroundColor(StarTheme.textPrimary)

                Text("探索你们的星格契合度")
                    .font(StarTheme.bodyFont())
                    .foregroundColor(StarTheme.textSecondary)
            }
            Spacer()
            Button(action: { viewModel.showNewMatchSheet = true }) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 28))
                    .foregroundColor(StarTheme.gold)
            }
        }
        .opacity(appearAnimation ? 1 : 0)
        .offset(y: appearAnimation ? 0 : -20)
        .animation(.easeOut(duration: 0.5), value: appearAnimation)
    }

    // MARK: - 选择器区域
    private var selectorSection: some View {
        VStack(spacing: 16) {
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

            HStack {
                Rectangle().fill(StarTheme.cardBorder).frame(height: 1)
                Image(systemName: "heart.fill").font(.system(size: 16)).foregroundColor(StarTheme.roseGold)
                Rectangle().fill(StarTheme.cardBorder).frame(height: 1)
            }

            SectionCard(title: "TA的星格", icon: "person.2.fill") {
                VStack(spacing: 16) {
                    zodiacSelector
                    Divider().background(StarTheme.cardBorder)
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
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(StarTheme.cardBorder, lineWidth: 1))
            }
        }
    }

    // MARK: - MBTI 选择器
    private var mbtiSelector: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("选择MBTI类型")
                .font(StarTheme.captionFont())
                .foregroundColor(StarTheme.textTertiary)

            HStack(spacing: 12) {
                MBTIDimToggle(left: "E", right: "I", isLeft: viewModel.selectedEIDim == .e) { viewModel.toggleEI() }
                MBTIDimToggle(left: "S", right: "N", isLeft: viewModel.selectedSNDim == .s) { viewModel.toggleSN() }
                MBTIDimToggle(left: "T", right: "F", isLeft: viewModel.selectedTFDim == .t) { viewModel.toggleTF() }
                MBTIDimToggle(left: "J", right: "P", isLeft: viewModel.selectedJPDim == .j) { viewModel.toggleJP() }
            }

            HStack {
                Spacer()
                Text(viewModel.mbtiCode)
                    .font(.system(size: 18, weight: .bold, design: .monospaced))
                    .foregroundColor(StarTheme.primaryPurple)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(StarTheme.primaryPurple.opacity(0.1))
                    .cornerRadius(8)
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(StarTheme.primaryPurple.opacity(0.2), lineWidth: 1))
            }
            .padding(.top, 4)
        }
    }

    // MARK: - 分析按钮
    private var analyzeButton: some View {
        GlowButton(title: "开始匹配分析 ✨", icon: "heart.fill", color: StarTheme.roseGold) {
            viewModel.analyzeMatch()
        }
        .padding(.horizontal, 8)
    }

    // MARK: - 分析中
    private var analyzingView: some View {
        VStack(spacing: 20) {
            ProgressView().scaleEffect(1.5).tint(StarTheme.gold)
            Text("星光正在计算你们的契合度...")
                .font(StarTheme.bodyFont())
                .foregroundColor(StarTheme.textSecondary)
            HStack(spacing: 4) {
                ForEach(0..<3) { i in
                    Circle()
                        .fill(StarTheme.gold)
                        .frame(width: 6, height: 6)
                        .opacity(0.4)
                        .animation(.easeInOut(duration: 0.6).repeatForever().delay(Double(i) * 0.15), value: viewModel.isAnalyzing)
                }
            }
        }
        .padding(40)
        .background(StarTheme.cardGradient)
        .cornerRadius(StarTheme.cornerRadiusMedium)
    }

    // MARK: - 匹配结果卡片
    private func matchResultCard(_ result: MatchResult) -> some View {
        VStack(spacing: 20) {
            // 目标信息
            HStack(spacing: 8) {
                Text(result.targetZodiac.symbol)
                    .font(.system(size: 22))
                Text(result.targetMBTI.code)
                    .font(.system(size: 16, weight: .bold, design: .monospaced))
                    .foregroundColor(StarTheme.primaryPurple)
                Spacer()
                Text(viewModel.scoreLabel(result.overallScore))
                    .font(StarTheme.captionFont())
                    .foregroundColor(viewModel.scoreColor(result.overallScore))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(viewModel.scoreColor(result.overallScore).opacity(0.12))
                    .cornerRadius(8)
            }

            // 圆形进度环 + 总评分
            VStack(spacing: 10) {
                ZStack {
                    Circle()
                        .stroke(StarTheme.cardBorder, lineWidth: 8)
                        .frame(width: 130, height: 130)

                    Circle()
                        .trim(from: 0, to: CGFloat(result.overallScore) / 100)
                        .stroke(
                            LinearGradient(
                                colors: [StarTheme.primaryPurple, StarTheme.primaryBlue, StarTheme.gold],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 8, lineCap: .round)
                        )
                        .frame(width: 130, height: 130)
                        .rotationEffect(.degrees(-90))
                        .animation(.easeInOut(duration: 1.5), value: result.overallScore)

                    VStack(spacing: 0) {
                        Text("\(result.overallScore)%")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(StarTheme.textPrimary)
                        Text(viewModel.scoreLabel(result.overallScore))
                            .font(StarTheme.captionFont())
                            .foregroundColor(StarTheme.textSecondary)
                    }
                }

                // 星座 + MBTI 子分数
                HStack(spacing: 24) {
                    VStack(spacing: 6) {
                        HStack(spacing: 6) {
                            Text("星座契合")
                                .font(StarTheme.captionFont(size: 11))
                                .foregroundColor(StarTheme.textTertiary)
                            Text("\(Int(result.constellationScore))%")
                                .font(.system(size: 14, weight: .bold, design: .rounded))
                                .foregroundColor(viewModel.scoreColor(fromDouble: result.constellationScore))
                        }
                        smallProgressBar(value: result.constellationScore / 100, color: StarTheme.roseGold)
                    }
                    VStack(spacing: 6) {
                        HStack(spacing: 6) {
                            Text("性格契合")
                                .font(StarTheme.captionFont(size: 11))
                                .foregroundColor(StarTheme.textTertiary)
                            Text("\(Int(result.mbtiScore))%")
                                .font(.system(size: 14, weight: .bold, design: .rounded))
                                .foregroundColor(viewModel.scoreColor(fromDouble: result.mbtiScore))
                        }
                        smallProgressBar(value: result.mbtiScore / 100, color: StarTheme.primaryBlue)
                    }
                }
            }

            // 分段选项卡
            VStack(spacing: 14) {
                HStack(spacing: 0) {
                    ForEach(MatchTab.allCases, id: \.self) { tab in
                        Button(action: { withAnimation(.easeInOut(duration: 0.2)) { selectedTab = tab } }) {
                            Text(tab.rawValue)
                                .font(.system(size: 14, weight: selectedTab == tab ? .semibold : .medium, design: .rounded))
                                .foregroundColor(selectedTab == tab ? StarTheme.gold : StarTheme.textTertiary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(
                                    selectedTab == tab
                                        ? StarTheme.gold.opacity(0.1)
                                        : Color.clear
                                )
                                .cornerRadius(8)
                        }
                    }
                }
                .padding(4)
                .background(Color.white.opacity(0.04))
                .cornerRadius(10)

                if selectedTab == .mbti {
                    VStack(spacing: 12) {
                        DimensionBar(
                            label: "思维同步",
                            value: thinkingLabel(result.thinkingSync),
                            score: result.thinkingSync,
                            color: StarTheme.primaryBlue
                        )
                        DimensionBar(
                            label: "情感共鸣",
                            value: emotionLabel(result.emotionalResonance),
                            score: result.emotionalResonance,
                            color: StarTheme.roseGold
                        )
                        DimensionBar(
                            label: "生活节奏",
                            value: rhythmLabel(result.lifeRhythm),
                            score: result.lifeRhythm,
                            color: StarTheme.successGreen
                        )
                    }
                } else {
                    if let profile = viewModel.userProfile {
                        Text(ConstellationCompatibility.description(profile.zodiacSign, result.targetZodiac))
                        .font(StarTheme.bodyFont(size: 13))
                        .foregroundColor(StarTheme.textSecondary)
                        .lineSpacing(5)
                        .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding(14)
            .background(Color.white.opacity(0.03))
            .cornerRadius(12)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .glowCardStyle()
    }

    // MARK: - 小进度条
    private func smallProgressBar(value: Double, color: Color) -> some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.white.opacity(0.1))
                    .frame(height: 4)

                RoundedRectangle(cornerRadius: 2)
                    .fill(
                        LinearGradient(colors: [color, color.opacity(0.6)], startPoint: .leading, endPoint: .trailing)
                    )
                    .frame(width: max(0, min(geo.size.width * value, geo.size.width)), height: 4)
                    .animation(.easeInOut(duration: 1.0), value: value)
            }
        }
        .frame(height: 4)
    }

    // MARK: - 视角卡片
    private func perspectiveCards(_ result: MatchResult) -> some View {
        VStack(spacing: 16) {
            if result.perspectives.count >= 3 {
                perspectiveCard(
                    icon: "🧠",
                    title: "我眼中的对方",
                    content: result.perspectives[0].content,
                    accentColor: Color(hex: "A855F7")
                )
                perspectiveCard(
                    icon: "💖",
                    title: "对方眼中的我",
                    content: result.perspectives[1].content,
                    accentColor: Color(hex: "EC4899")
                )
                perspectiveCard(
                    icon: "🌊",
                    title: "我们的关系动态",
                    content: result.perspectives[2].content,
                    accentColor: Color(hex: "3B82F6")
                )
            }
        }
    }

    private func perspectiveCard(icon: String, title: String, content: String, accentColor: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Text(icon)
                    .font(.system(size: 18))
                Text(title)
                    .font(StarTheme.headlineFont(size: 15))
                    .foregroundColor(accentColor)
            }
            Text(content)
                .font(StarTheme.bodyFont(size: 13))
                .foregroundColor(StarTheme.textSecondary)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glowCardStyle()
        .overlay(
            RoundedRectangle(cornerRadius: StarTheme.cornerRadiusMedium)
                .stroke(accentColor.opacity(0.15), lineWidth: 1)
        )
        .shadow(color: accentColor.opacity(0.1), radius: 10, x: 0, y: 4)
    }

    // MARK: - 亮点与挑战
    private func highlightsChallengesSection(_ result: MatchResult) -> some View {
        VStack(spacing: 16) {
            // 契合亮点
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(StarTheme.successGreen)
                    Text("契合亮点")
                        .font(StarTheme.headlineFont(size: 15))
                        .foregroundColor(StarTheme.successGreen)
                }
                ForEach(Array(result.highlights.enumerated()), id: \.offset) { _, highlight in
                    HStack(spacing: 8) {
                        Image(systemName: "sparkle")
                            .font(.system(size: 10))
                            .foregroundColor(StarTheme.successGreen.opacity(0.6))
                        Text(highlight)
                            .font(StarTheme.bodyFont(size: 13))
                            .foregroundColor(StarTheme.textPrimary)
                        Spacer()
                    }
                }
            }
            .padding(18)
            .glowCardStyle()
            .overlay(
                RoundedRectangle(cornerRadius: StarTheme.cornerRadiusMedium)
                    .stroke(StarTheme.successGreen.opacity(0.12), lineWidth: 1)
            )

            // 需要磨合
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(StarTheme.warningOrange)
                    Text("需要磨合")
                        .font(StarTheme.headlineFont(size: 15))
                        .foregroundColor(StarTheme.warningOrange)
                }
                ForEach(Array(result.challenges.enumerated()), id: \.offset) { _, challenge in
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.system(size: 10))
                            .foregroundColor(StarTheme.warningOrange.opacity(0.6))
                        Text(challenge)
                            .font(StarTheme.bodyFont(size: 13))
                            .foregroundColor(StarTheme.textPrimary)
                        Spacer()
                    }
                }
            }
            .padding(18)
            .glowCardStyle()
            .overlay(
                RoundedRectangle(cornerRadius: StarTheme.cornerRadiusMedium)
                    .stroke(StarTheme.warningOrange.opacity(0.12), lineWidth: 1)
            )

            // 关系建议
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 6) {
                    Image(systemName: "heart.text.square.fill")
                        .font(.system(size: 14))
                        .foregroundColor(StarTheme.gold)
                    Text("关系建议")
                        .font(StarTheme.headlineFont(size: 15))
                        .foregroundColor(StarTheme.gold)
                }
                Text(result.relationshipAdvice)
                    .font(StarTheme.bodyFont(size: 13))
                    .foregroundColor(StarTheme.textSecondary)
                    .lineSpacing(5)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(18)
            .glowCardStyle()
        }
    }

    // MARK: - AI Q&A 区域
    private var aiQASection: some View {
        VStack(spacing: 14) {
            // 快捷问题
            HStack(spacing: 8) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(matchQuickQuestions, id: \.self) { question in
                            Button(action: { showAIQA = true }) {
                                Text(question)
                                    .font(StarTheme.captionFont(size: 11))
                                    .foregroundColor(StarTheme.primaryBlue)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(StarTheme.primaryBlue.opacity(0.08))
                                    .cornerRadius(14)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14)
                                            .stroke(StarTheme.primaryBlue.opacity(0.15), lineWidth: 1)
                                    )
                            }
                        }
                    }
                }
            }

            // 浮动按钮样式
            Button(action: { showAIQA = true }) {
                HStack(spacing: 8) {
                    Text("💬")
                        .font(.system(size: 18))
                    Text("问AI匹配")
                        .font(StarTheme.headlineFont(size: 15))
                        .foregroundColor(StarTheme.textPrimary)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(StarTheme.textTertiary)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(
                        colors: [StarTheme.primaryPurple.opacity(0.2), StarTheme.primaryBlue.opacity(0.12)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(StarTheme.cornerRadiusSmall)
                .overlay(
                    RoundedRectangle(cornerRadius: StarTheme.cornerRadiusSmall)
                        .stroke(
                            LinearGradient(
                                colors: [StarTheme.primaryPurple.opacity(0.3), StarTheme.primaryBlue.opacity(0.2)],
                                startPoint: .leading,
                                endPoint: .trailing
                            ),
                            lineWidth: 1
                        )
                )
            }
        }
        .padding(18)
        .glowCardStyle()
    }

    // MARK: - 匹配历史
    private var historySection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("匹配历史")
                    .font(StarTheme.headlineFont(size: 16))
                    .foregroundColor(StarTheme.textSecondary)
                Spacer()
                Button("清空") {
                    viewModel.clearHistory()
                }
                .font(StarTheme.captionFont())
                .foregroundColor(StarTheme.textTertiary)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(viewModel.matchHistory) { match in
                        VStack(spacing: 8) {
                            Text(match.targetZodiac.symbol)
                                .font(.system(size: 24))
                            Text(match.targetMBTI.code)
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .foregroundColor(StarTheme.primaryPurple)
                            Text("\(match.overallScore)%")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundColor(viewModel.scoreColor(match.overallScore))
                        }
                        .frame(width: 90)
                        .padding(.vertical, 14)
                        .padding(.horizontal, 8)
                        .background(StarTheme.cardGradient)
                        .cornerRadius(StarTheme.cornerRadiusSmall)
                        .overlay(
                            RoundedRectangle(cornerRadius: StarTheme.cornerRadiusSmall)
                                .stroke(StarTheme.cardBorder, lineWidth: 1)
                        )
                        .onTapGesture {
                            withAnimation(StarTheme.springAnimation) {
                                viewModel.matchResult = match
                            }
                        }
                    }
                }
            }
        }
        .padding(18)
        .glowCardStyle()
    }

    // MARK: - 空状态
    private var emptyState: some View {
        VStack(spacing: 20) {
            Spacer().frame(height: 20)

            ZStack {
                Circle()
                    .fill(StarTheme.primaryPurple.opacity(0.08))
                    .frame(width: 100, height: 100)

                Image(systemName: "heart.text.square")
                    .font(.system(size: 40))
                    .foregroundColor(StarTheme.textTertiary)
            }

            Text("选择一个人，看看你们的星格配对吧")
                .font(StarTheme.bodyFont())
                .foregroundColor(StarTheme.textSecondary)
                .multilineTextAlignment(.center)

            Text("输入TA的星座和MBTI类型，AI将为你分析你们在各个维度的契合程度")
                .font(StarTheme.captionFont())
                .foregroundColor(StarTheme.textTertiary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }

    // MARK: - 星座选择器 Sheet
    private var zodiacPickerSheet: some View {
        ZStack {
            StarTheme.deepNavy.ignoresSafeArea()

            VStack(spacing: 20) {
                HStack {
                    Text("选择星座")
                        .font(StarTheme.headlineFont())
                        .foregroundColor(StarTheme.textPrimary)
                    Spacer()
                    Button("完成") { showZodiacPicker = false }
                        .font(StarTheme.bodyFont())
                        .foregroundColor(StarTheme.gold)
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(ZodiacSign.allCases, id: \.self) { zodiac in
                        Button(action: {
                            viewModel.setZodiac(zodiac)
                            showZodiacPicker = false
                        }) {
                            VStack(spacing: 6) {
                                Text(zodiac.symbol).font(.system(size: 32))
                                Text(zodiac.rawValue)
                                    .font(.system(size: 13, weight: .medium, design: .rounded))
                                    .foregroundColor(viewModel.selectedZodiac == zodiac ? StarTheme.gold : StarTheme.textSecondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(viewModel.selectedZodiac == zodiac ? StarTheme.gold.opacity(0.12) : Color.white.opacity(0.04))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(
                                        viewModel.selectedZodiac == zodiac ? StarTheme.gold.opacity(0.4) : Color.white.opacity(0.06),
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

    // MARK: - Helpers
    private var matchQuickQuestions: [String] {
        ["我们适合做恋人吗？", "如何改善匹配度？", "我们的差异在哪？"]
    }

    private func thinkingLabel(_ score: Int) -> String {
        score >= 80 ? "高度同频" : score >= 60 ? "基本相同" : "差异较大"
    }

    private func emotionLabel(_ score: Int) -> String {
        score >= 80 ? "深度共鸣" : score >= 60 ? "基本理解" : "需要磨合"
    }

    private func rhythmLabel(_ score: Int) -> String {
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
                Rectangle().fill(StarTheme.cardBorder).frame(height: 1)
                Text(right)
                    .font(.system(size: 16, weight: !isLeft ? .bold : .medium, design: .rounded))
                    .foregroundColor(!isLeft ? StarTheme.gold : StarTheme.textTertiary)
            }
            .frame(width: 44, height: 60)
            .padding(.vertical, 8)
            .padding(.horizontal, 4)
            .background(Color.white.opacity(0.06))
            .cornerRadius(10)
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(StarTheme.gold.opacity(0.2), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}
