import SwiftUI

/// 性格报告详情视图 (V2.0: AI问答 + 分享)
struct ReportView: View {
    @StateObject private var dataManager = UserDataManager.shared
    @State private var appearAnimation: Bool = false
    @State private var selectedTab: ReportTab = .overview
    @State private var showAIQA = false
    @State private var remainingAIQuestions: Int = 3
    @State private var showShareOptions = false
    
    enum ReportTab: String, CaseIterable {
        case overview = "总览"
        case strengths = "优势"
        case blindspots = "盲区"
        case career = "事业"
        case social = "社交"
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                StarTheme.backgroundGradient
                    .ignoresSafeArea()
                
                // 装饰粒子
                ForEach(0..<5) { i in
                    Circle()
                        .fill(StarTheme.primaryPurple.opacity(0.06))
                        .frame(width: CGFloat(60 + i * 30), height: CGFloat(60 + i * 30))
                        .blur(radius: 20)
                        .offset(
                            x: CGFloat([-80, 100, -40, 90, -20][i]),
                            y: CGFloat([-200, -50, 150, 300, 180][i])
                        )
                }
                
                if let report = dataManager.personalityReport,
                   let profile = dataManager.userProfile {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 24) {
                            // MARK: - 头部
                            headerSection(report: report, profile: profile)
                                .padding(.top, 60)
                            
                            // MARK: - 标签页切换
                            tabSelector
                            
                            // MARK: - 内容
                            switch selectedTab {
                            case .overview:
                                overviewSection(report: report)
                            case .strengths:
                                strengthsSection(report: report)
                            case .blindspots:
                                blindspotsSection(report: report)
                            case .career:
                                careerSection(report: report)
                            case .social:
                                socialSection(report: report)
                            }
                            
                            Spacer().frame(height: 120)
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    // MARK: - 浮动AI按钮
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            Button {
                                let impact = UIImpactFeedbackGenerator(style: .medium)
                                impact.impactOccurred()
                                showAIQA = true
                            } label: {
                                HStack(spacing: 6) {
                                    Text("💬")
                                        .font(.system(size: 18))
                                    Text("问AI")
                                        .font(StarTheme.headlineFont(size: 14))
                                }
                                .foregroundColor(StarTheme.deepNavy)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                .background(StarTheme.goldGradient)
                                .cornerRadius(StarTheme.cornerRadiusSmall)
                                .shadow(color: StarTheme.gold.opacity(0.3), radius: 10, x: 0, y: 4)
                            }
                            .padding(.trailing, 20)
                            .padding(.bottom, 20)
                        }
                    }
                } else {
                    // 无数据状态
                    VStack(spacing: 16) {
                        Image(systemName: "doc.text.magnifyingglass")
                            .font(.system(size: 50))
                            .foregroundColor(StarTheme.textTertiary)
                        Text("尚未生成性格报告")
                            .font(StarTheme.headlineFont())
                            .foregroundColor(StarTheme.textSecondary)
                        Text("请先完成引导流程")
                            .font(StarTheme.bodyFont())
                            .foregroundColor(StarTheme.textTertiary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .navigationTitle("性格报告")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    if let profile = dataManager.userProfile,
                       let report = dataManager.personalityReport {
                        Button {
                            showShareOptions = true
                        } label: {
                            Image(systemName: "square.and.arrow.up")
                                .foregroundColor(StarTheme.gold)
                        }
                        .confirmationDialog("分享报告", isPresented: $showShareOptions) {
                            Button("分享性格名片") {
                                sharePersonalityCard(profile: profile, report: report)
                            }
                            Button("分享今日运势") {
                                shareHoroscopeCard(profile: profile)
                            }
                            Button("取消", role: .cancel) {}
                        }
                    }
                }
            }
            .onAppear {
                loadRemainingQuestions()
                withAnimation(.easeOut(duration: 0.6)) {
                    appearAnimation = true
                }
            }
            .sheet(isPresented: $showAIQA) {
                if let profile = dataManager.userProfile {
                    AIQASheetView(
                        zodiac: profile.zodiacSign,
                        mbti: profile.mbtiType,
                        remainingQuestions: $remainingAIQuestions
                    )
                }
            }
        }
    }
    
    // MARK: - 头部
    private func headerSection(report: PersonalityReport, profile: UserProfile) -> some View {
        VStack(spacing: 16) {
            // 星格标签
            Text(report.starLabel)
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .overlay(
                    LinearGradient(
                        colors: [StarTheme.gold, StarTheme.goldLight, StarTheme.gold],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .mask(Text(report.starLabel)
                        .font(.system(size: 36, weight: .bold, design: .rounded)))
                )
            
            Text(report.comboTag)
                .font(StarTheme.headlineFont())
                .foregroundColor(StarTheme.textSecondary)
            
            // 关键词
            TagFlowView(tags: report.keywords)
                .padding(.horizontal, 8)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(StarTheme.cardGradient)
        .overlay(
            RoundedRectangle(cornerRadius: StarTheme.cornerRadiusLarge)
                .stroke(StarTheme.cardBorder, lineWidth: 1)
        )
        .cornerRadius(StarTheme.cornerRadiusLarge)
        .shadow(color: StarTheme.cardGlow, radius: 20, x: 0, y: 8)
        .opacity(appearAnimation ? 1 : 0)
        .offset(y: appearAnimation ? 0 : 20)
        .animation(.easeOut(duration: 0.5), value: appearAnimation)
    }
    
    // MARK: - 标签选择器
    private var tabSelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(ReportTab.allCases, id: \.self) { tab in
                    Button(action: {
                        withAnimation(StarTheme.springAnimation) {
                            selectedTab = tab
                        }
                    }) {
                        Text(tab.rawValue)
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(selectedTab == tab ? StarTheme.deepNavy : StarTheme.textSecondary)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(
                                selectedTab == tab
                                    ? StarTheme.gold
                                    : Color.white.opacity(0.08)
                            )
                            .cornerRadius(10)
                    }
                }
            }
            .padding(.horizontal, 4)
        }
    }
    
    // MARK: - 总览
    private func overviewSection(report: PersonalityReport) -> some View {
        VStack(spacing: 20) {
            SectionCard(title: "元素分析", icon: "atom") {
                Text(report.elementAnalysis)
                    .font(StarTheme.bodyFont())
                    .foregroundColor(StarTheme.textSecondary)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            SectionCard(title: "核心总结", icon: "sparkles") {
                Text(report.overallSummary)
                    .font(StarTheme.bodyFont(size: 14))
                    .foregroundColor(StarTheme.textSecondary)
                    .lineSpacing(6)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .transition(.opacity.combined(with: .move(edge: .leading)))
    }
    
    // MARK: - 优势
    private func strengthsSection(report: PersonalityReport) -> some View {
        VStack(spacing: 16) {
            SectionCard(title: "你的核心优势", icon: "star.fill") {
                VStack(spacing: 12) {
                    ForEach(Array(report.strengths.enumerated()), id: \.offset) { index, strength in
                        HStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(StarTheme.successGreen.opacity(0.15))
                                    .frame(width: 32, height: 32)
                                
                                Text("\(index + 1)")
                                    .font(.system(size: 14, weight: .bold, design: .rounded))
                                    .foregroundColor(StarTheme.successGreen)
                            }
                            
                            Text(strength)
                                .font(StarTheme.bodyFont())
                                .foregroundColor(StarTheme.textPrimary)
                            
                            Spacer()
                        }
                        .padding(12)
                        .background(Color.white.opacity(0.04))
                        .cornerRadius(10)
                    }
                }
            }
        }
        .transition(.opacity.combined(with: .move(edge: .leading)))
    }
    
    // MARK: - 盲区
    private func blindspotsSection(report: PersonalityReport) -> some View {
        VStack(spacing: 16) {
            SectionCard(title: "成长盲区", icon: "eye.slash") {
                VStack(spacing: 12) {
                    ForEach(Array(report.blindSpots.enumerated()), id: \.offset) { index, spot in
                        HStack(spacing: 12) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.system(size: 14))
                                .foregroundColor(StarTheme.warningOrange)
                                .frame(width: 32, height: 32)
                                .background(StarTheme.warningOrange.opacity(0.15))
                                .cornerRadius(16)
                            
                            Text(spot)
                                .font(StarTheme.bodyFont())
                                .foregroundColor(StarTheme.textPrimary)
                            
                            Spacer()
                        }
                        .padding(12)
                        .background(Color.white.opacity(0.04))
                        .cornerRadius(10)
                    }
                }
            }
            
            Text("认识盲区不是为了否定自己，而是为了更好地成长。每个盲区都是潜力的另一面。")
                .font(StarTheme.captionFont())
                .foregroundColor(StarTheme.textTertiary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
        }
        .transition(.opacity.combined(with: .move(edge: .leading)))
    }
    
    // MARK: - 事业
    private func careerSection(report: PersonalityReport) -> some View {
        VStack(spacing: 16) {
            SectionCard(title: "适合的职业方向", icon: "briefcase.fill") {
                VStack(spacing: 12) {
                    ForEach(report.careerDirections, id: \.self) { career in
                        HStack(spacing: 12) {
                            Image(systemName: "chevron.right.circle.fill")
                                .font(.system(size: 16))
                                .foregroundColor(StarTheme.gold)
                            
                            Text(career)
                                .font(StarTheme.bodyFont())
                                .foregroundColor(StarTheme.textPrimary)
                            
                            Spacer()
                        }
                        .padding(12)
                        .background(StarTheme.gold.opacity(0.05))
                        .cornerRadius(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(StarTheme.gold.opacity(0.1), lineWidth: 1)
                        )
                    }
                }
            }
        }
        .transition(.opacity.combined(with: .move(edge: .leading)))
    }
    
    // MARK: - 社交
    private func socialSection(report: PersonalityReport) -> some View {
        VStack(spacing: 16) {
            SectionCard(title: "社交风格", icon: "person.2.fill") {
                Text(report.socialStyle)
                    .font(StarTheme.bodyFont())
                    .foregroundColor(StarTheme.textSecondary)
                    .lineSpacing(6)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .transition(.opacity.combined(with: .move(edge: .leading)))
    }
    
    // MARK: - V2.0: 分享 & AI问题追踪
    
    private func loadRemainingQuestions() {
        let defaults = UserDefaults.standard
        let todayKey = "ai_questions_date"
        let countKey = "ai_questions_count"
        let today = Calendar.current.startOfDay(for: Date())
        
        if let savedDate = defaults.object(forKey: todayKey) as? Date,
           Calendar.current.isDate(savedDate, inSameDayAs: today) {
            let used = defaults.integer(forKey: countKey)
            remainingAIQuestions = max(0, 3 - used)
        } else {
            defaults.set(today, forKey: todayKey)
            defaults.set(0, forKey: countKey)
            remainingAIQuestions = 3
        }
    }
    
    private func sharePersonalityCard(profile: UserProfile, report: PersonalityReport) {
        let image = ShareService.generatePersonalityCard(profile: profile, report: report)
        presentShareSheet(image: image)
    }
    
    private func shareHoroscopeCard(profile: UserProfile) {
        let horoscope = dataManager.dailyHoroscope ?? HoroscopeEngine.generateDailyHoroscope(
            zodiac: profile.zodiacSign,
            mbti: profile.mbtiType
        )
        let image = ShareService.generateHoroscopeCard(horoscope: horoscope, profile: profile)
        presentShareSheet(image: image)
    }
    
    private func presentShareSheet(image: UIImage) {
        let activityVC = UIActivityViewController(activityItems: [image], applicationActivities: nil)
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first,
           let rootVC = window.rootViewController {
            var topVC = rootVC
            while let presented = topVC.presentedViewController {
                topVC = presented
            }
            topVC.present(activityVC, animated: true)
        }
    }
}
