import SwiftUI

struct ProfileView: View {
    @ObservedObject var dataManager = UserDataManager.shared
    @State private var showResetAlert = false
    @State private var showContent = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                GradientBackground()
                
                if let profile = dataManager.userProfile {
                    ScrollView {
                        VStack(spacing: 24) {
                            profileHeaderCard(profile)
                                .opacity(showContent ? 1 : 0)
                                .offset(y: showContent ? 0 : 20)
                            
                            zodiacDetailCard(profile)
                            mbtiDetailCard(profile)
                            dimensionCard(profile)
                            actionButtons
                            
                            Spacer(minLength: 40)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                    }
                } else {
                    emptyState
                }
            }
            .navigationTitle("我的档案")
            .navigationBarTitleDisplayMode(.inline)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.6).delay(0.1)) {
                showContent = true
            }
        }
        .alert("确认重置", isPresented: $showResetAlert) {
            Button("取消", role: .cancel) {}
            Button("确认重置", role: .destructive) {
                UserDataManager.shared.resetAll()
            }
        } message: {
            Text("重置后将清除所有数据并返回引导页，此操作不可撤销。")
        }
    }
    
    // MARK: - 头部卡片
    private func profileHeaderCard(_ profile: UserProfile) -> some View {
        VStack(spacing: 16) {
            Text(profile.zodiacSign.symbol)
                .font(.system(size: 60))
            
            Text(profile.comboTag)
                .font(StarTheme.headlineFont(size: 24))
                .foregroundColor(StarTheme.textPrimary)
            
            Text(profile.starLabel)
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .overlay(
                    LinearGradient(
                        colors: [StarTheme.gold, StarTheme.goldLight, StarTheme.gold],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .mask(
                        Text(profile.starLabel)
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                    )
                )
            
            if !profile.nickname.isEmpty {
                Text(profile.nickname)
                    .font(StarTheme.bodyFont())
                    .foregroundColor(StarTheme.textSecondary)
            }
        }
        .padding(28)
        .glowCardStyle()
    }
    
    // MARK: - 星座详情
    private func zodiacDetailCard(_ profile: UserProfile) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("星座档案", systemImage: "moon.stars.fill")
                .font(StarTheme.headlineFont(size: 16))
                .foregroundColor(StarTheme.gold)
            
            VStack(spacing: 10) {
                detailRow(label: "星座", value: "\(profile.zodiacSign.symbol) \(profile.zodiacSign.rawValue)")
                detailRow(label: "日期范围", value: profile.zodiacSign.dateRange)
                detailRow(label: "元素", value: "\(profile.zodiacSign.element.rawValue)星座")
                detailRow(label: "守护星", value: profile.zodiacSign.rulingPlanet)
                detailRow(label: "核心特质", value: profile.zodiacSign.traits.joined(separator: " · "))
            }
        }
        .padding(24)
        .cardStyle()
    }
    
    // MARK: - MBTI详情
    private func mbtiDetailCard(_ profile: UserProfile) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("MBTI档案", systemImage: "brain.head.profile")
                .font(StarTheme.headlineFont(size: 16))
                .foregroundColor(StarTheme.primaryPurple)
            
            VStack(spacing: 10) {
                HStack(spacing: 6) {
                    ForEach(Array(profile.mbtiType.code), id: \.self) { char in
                        Text(String(char))
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(StarTheme.gold)
                            .frame(width: 36, height: 36)
                            .background(
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(StarTheme.gold.opacity(0.15))
                            )
                    }
                }
                
                detailRow(label: "类型", value: "\(profile.mbtiType.name)")
                detailRow(label: "描述", value: profile.mbtiType.description)
                detailRow(label: "认知功能栈", value: profile.mbtiType.cognitiveStack)
            }
        }
        .padding(24)
        .cardStyle()
    }
    
    // MARK: - 维度分布
    private func dimensionCard(_ profile: UserProfile) -> some View {
        VStack(spacing: 16) {
            Label("维度分布", systemImage: "chart.bar.fill")
                .font(StarTheme.headlineFont(size: 16))
                .foregroundColor(StarTheme.infoCyan)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            dimensionBar(
                label: "E/I",
                leftLabel: "E", rightLabel: "I",
                leftScore: profile.mbtiType.eiScore < 0 ? abs(profile.mbtiType.eiScore) : 0,
                rightScore: profile.mbtiType.eiScore > 0 ? profile.mbtiType.eiScore : 0
            )
            
            dimensionBar(
                label: "S/N",
                leftLabel: "S", rightLabel: "N",
                leftScore: profile.mbtiType.snScore < 0 ? abs(profile.mbtiType.snScore) : 0,
                rightScore: profile.mbtiType.snScore > 0 ? profile.mbtiType.snScore : 0
            )
            
            dimensionBar(
                label: "T/F",
                leftLabel: "T", rightLabel: "F",
                leftScore: profile.mbtiType.tfScore < 0 ? abs(profile.mbtiType.tfScore) : 0,
                rightScore: profile.mbtiType.tfScore > 0 ? profile.mbtiType.tfScore : 0
            )
            
            dimensionBar(
                label: "J/P",
                leftLabel: "J", rightLabel: "P",
                leftScore: profile.mbtiType.jpScore < 0 ? abs(profile.mbtiType.jpScore) : 0,
                rightScore: profile.mbtiType.jpScore > 0 ? profile.mbtiType.jpScore : 0
            )
        }
        .padding(24)
        .cardStyle()
    }
    
    private func dimensionBar(label: String, leftLabel: String, rightLabel: String, leftScore: Int, rightScore: Int) -> some View {
        let total = leftScore + rightScore
        let leftRatio = total > 0 ? CGFloat(leftScore) / CGFloat(total) : 0.5
        
        return VStack(spacing: 6) {
            HStack {
                Text(leftLabel)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(StarTheme.textPrimary)
                Spacer()
                Text(label)
                    .font(StarTheme.captionFont())
                    .foregroundColor(StarTheme.textTertiary)
                Spacer()
                Text(rightLabel)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(StarTheme.textPrimary)
            }
            
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 6)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LinearGradient(
                                colors: [StarTheme.primaryPurple, StarTheme.gold],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geo.size.width * leftRatio, height: 6)
                }
            }
            .frame(height: 6)
        }
    }
    
    // MARK: - 操作按钮
    private var actionButtons: some View {
        VStack(spacing: 12) {
            Button {
                showResetAlert = true
            } label: {
                HStack {
                    Image(systemName: "arrow.counterclockwise")
                    Text("重新测试")
                }
                .font(StarTheme.bodyFont())
                .foregroundColor(StarTheme.textTertiary)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(
                    RoundedRectangle(cornerRadius: StarTheme.cornerRadiusSmall)
                        .fill(StarTheme.cardBackground)
                        .overlay(
                            RoundedRectangle(cornerRadius: StarTheme.cornerRadiusSmall)
                                .stroke(StarTheme.cardBorder, lineWidth: 1)
                        )
                )
            }
            
            Text("星格图谱 V1.0 · 与星辰对话，与自我相遇")
                .font(StarTheme.captionFont(size: 11))
                .foregroundColor(StarTheme.textTertiary)
        }
    }
    
    // MARK: - Helpers
    private func detailRow(label: String, value: String) -> some View {
        HStack(alignment: .top) {
            Text(label)
                .font(StarTheme.captionFont())
                .foregroundColor(StarTheme.textTertiary)
                .frame(width: 70, alignment: .leading)
            Text(value)
                .font(StarTheme.bodyFont())
                .foregroundColor(StarTheme.textSecondary)
        }
    }
    
    // MARK: - 空状态
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "person.fill.questionmark")
                .font(.system(size: 48))
                .foregroundColor(StarTheme.textTertiary)
            Text("请先完成引导设置")
                .font(StarTheme.bodyFont())
                .foregroundColor(StarTheme.textSecondary)
        }
    }
}
