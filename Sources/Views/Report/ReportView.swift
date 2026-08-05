import SwiftUI

/// 性格报告详情视图
struct ReportView: View {
    @StateObject private var dataManager = UserDataManager.shared
    @State private var appearAnimation: Bool = false
    @State private var selectedTab: ReportTab = .overview
    
    enum ReportTab: String, CaseIterable {
        case overview = "总览"
        case strengths = "优势"
        case blindspots = "盲区"
        case career = "事业"
        case social = "社交"
    }
    
    var body: some View {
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
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                appearAnimation = true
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
}
