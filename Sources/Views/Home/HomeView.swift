import SwiftUI

/// 首页：每日运势 & 快捷入口
struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @State private var appearAnimation: Bool = false
    @State private var isRefreshing: Bool = false
    
    var body: some View {
        ZStack {
            StarTheme.backgroundGradient
                .ignoresSafeArea()
            
            // 装饰光晕
            VStack {
                Circle()
                    .fill(StarTheme.primaryPurple.opacity(0.12))
                    .frame(width: 300, height: 300)
                    .blur(radius: 80)
                    .offset(y: -100)
                Spacer()
            }
            .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // MARK: - 头部问候
                    headerSection
                        .padding(.top, 60)
                    
                    // MARK: - 运势卡片
                    if let horoscope = viewModel.dailyHoroscope {
                        dailyHoroscopeCard(horoscope)
                            .opacity(appearAnimation ? 1 : 0)
                            .offset(y: appearAnimation ? 0 : 30)
                            .animation(.easeOut(duration: 0.5).delay(0.15), value: appearAnimation)
                    }
                    
                    // MARK: - 刷新消息
                    if !viewModel.refreshMessage.isEmpty {
                        Text(viewModel.refreshMessage)
                            .font(StarTheme.headlineFont())
                            .foregroundColor(StarTheme.gold)
                            .padding(.vertical, 8)
                            .padding(.horizontal, 20)
                            .background(StarTheme.gold.opacity(0.1))
                            .cornerRadius(10)
                            .transition(.scale.combined(with: .opacity))
                    }
                    
                    // MARK: - 星座基本信息卡片
                    if let profile = viewModel.userProfile {
                        zodiacInfoCard(profile)
                            .opacity(appearAnimation ? 1 : 0)
                            .offset(y: appearAnimation ? 0 : 30)
                            .animation(.easeOut(duration: 0.5).delay(0.25), value: appearAnimation)
                    }
                    
                    // MARK: - MBTI 快速信息
                    if let profile = viewModel.userProfile {
                        mbtiQuickCard(profile)
                            .opacity(appearAnimation ? 1 : 0)
                            .offset(y: appearAnimation ? 0 : 30)
                            .animation(.easeOut(duration: 0.5).delay(0.35), value: appearAnimation)
                    }
                    
                    Spacer().frame(height: 100)
                }
                .padding(.horizontal, 20)
            }
            
            // MARK: - 刷新按钮 (右下角浮动)
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Button(action: {
                        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
                        impactFeedback.impactOccurred()
                        viewModel.refreshHoroscope()
                    }) {
                        ZStack {
                            Circle()
                                .fill(StarTheme.gold.opacity(0.15))
                                .frame(width: 50, height: 50)
                                .overlay(
                                    Circle()
                                        .stroke(StarTheme.gold.opacity(0.3), lineWidth: 1)
                                )
                            
                            Image(systemName: "sparkles")
                                .font(.system(size: 20))
                                .foregroundColor(StarTheme.gold)
                                .rotationEffect(.degrees(viewModel.isLoading ? 360 : 0))
                                .animation(
                                    viewModel.isLoading
                                        ? .linear(duration: 1).repeatForever(autoreverses: false)
                                        : .default,
                                    value: viewModel.isLoading
                                )
                        }
                    }
                    .disabled(viewModel.isLoading)
                    .padding(.trailing, 20)
                    .padding(.bottom, 20)
                }
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                appearAnimation = true
            }
        }
    }
    
    // MARK: - 头部
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Text(viewModel.greetingText)
                        .font(StarTheme.titleFont(size: 32))
                        .foregroundColor(StarTheme.textPrimary)
                    
                    if let profile = viewModel.userProfile {
                        Text(profile.zodiacSign.symbol)
                            .font(.system(size: 28))
                    }
                }
                
                if let profile = viewModel.userProfile {
                    Text("\(profile.nickname) · \(viewModel.todayString)")
                        .font(StarTheme.bodyFont())
                        .foregroundColor(StarTheme.textSecondary)
                }
            }
            
            Spacer()
        }
        .opacity(appearAnimation ? 1 : 0)
        .offset(y: appearAnimation ? 0 : -20)
        .animation(.easeOut(duration: 0.5), value: appearAnimation)
    }
    
    // MARK: - 每日运势卡片
    private func dailyHoroscopeCard(_ horoscope: DailyHoroscope) -> some View {
        VStack(spacing: 20) {
            // 综合运势星级
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("今日运势")
                        .font(StarTheme.headlineFont())
                        .foregroundColor(StarTheme.gold)
                    
                    Text("综合指数")
                        .font(StarTheme.captionFont())
                        .foregroundColor(StarTheme.textTertiary)
                }
                
                Spacer()
                
                RatingStarsView(
                    rating: horoscope.overallRating,
                    maxRating: 5,
                    filledColor: StarTheme.gold,
                    emptyColor: StarTheme.textTertiary,
                    size: 22
                )
            }
            
            // 各维度运势
            HStack(spacing: 12) {
                DimensionCard(
                    icon: "heart.fill",
                    label: "爱情",
                    rating: horoscope.loveRating,
                    color: StarTheme.roseGold
                )
                
                DimensionCard(
                    icon: "briefcase.fill",
                    label: "事业",
                    rating: horoscope.careerRating,
                    color: StarTheme.primaryBlue
                )
                
                DimensionCard(
                    icon: "yensign.circle.fill",
                    label: "财运",
                    rating: horoscope.wealthRating,
                    color: StarTheme.successGreen
                )
                
                DimensionCard(
                    icon: "heart.text.square.fill",
                    label: "健康",
                    rating: horoscope.healthRating,
                    color: StarTheme.infoCyan
                )
            }
            
            Divider()
                .background(StarTheme.cardBorder)
            
            // 幸运元素
            HStack(spacing: 20) {
                VStack(spacing: 6) {
                    Text("幸运色")
                        .font(StarTheme.captionFont())
                        .foregroundColor(StarTheme.textTertiary)
                    
                    Circle()
                        .fill(StarTheme.gold.opacity(0.2))
                        .frame(width: 32, height: 32)
                        .overlay(
                            Text("🎨")
                                .font(.system(size: 14))
                        )
                    
                    Text(horoscope.luckyColor)
                        .font(StarTheme.captionFont())
                        .foregroundColor(StarTheme.gold)
                }
                
                VStack(spacing: 6) {
                    Text("幸运数字")
                        .font(StarTheme.captionFont())
                        .foregroundColor(StarTheme.textTertiary)
                    
                    Text("\(horoscope.luckyNumber)")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(StarTheme.gold)
                }
                
                VStack(spacing: 6) {
                    Text("宜")
                        .font(StarTheme.captionFont())
                        .foregroundColor(StarTheme.textTertiary)
                    
                    ForEach(horoscope.goodThings, id: \.self) { thing in
                        Text(thing)
                            .font(StarTheme.captionFont())
                            .foregroundColor(StarTheme.successGreen)
                    }
                }
                
                VStack(spacing: 6) {
                    Text("忌")
                        .font(StarTheme.captionFont())
                        .foregroundColor(StarTheme.textTertiary)
                    
                    ForEach(horoscope.avoidThings, id: \.self) { thing in
                        Text(thing)
                            .font(StarTheme.captionFont())
                            .foregroundColor(StarTheme.errorRed)
                    }
                }
            }
            
            // 每日箴言
            Text(horoscope.dailyMotto)
                .font(StarTheme.headlineFont(size: 16))
                .foregroundColor(StarTheme.gold)
                .multilineTextAlignment(.center)
                .padding(.vertical, 8)
                .padding(.horizontal, 16)
                .frame(maxWidth: .infinity)
                .background(StarTheme.gold.opacity(0.1))
                .cornerRadius(10)
            
            // 运势描述
            Text(horoscope.description)
                .font(StarTheme.bodyFont(size: 14))
                .foregroundColor(StarTheme.textSecondary)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(24)
        .background(StarTheme.cardGradient)
        .overlay(
            RoundedRectangle(cornerRadius: StarTheme.cornerRadiusMedium)
                .stroke(StarTheme.cardBorder, lineWidth: 1)
        )
        .cornerRadius(StarTheme.cornerRadiusMedium)
        .shadow(color: StarTheme.cardGlow, radius: 15, x: 0, y: 5)
    }
    
    // MARK: - 星座信息卡片
    private func zodiacInfoCard(_ profile: UserProfile) -> some View {
        VStack(spacing: 12) {
            HStack {
                Text("\(profile.zodiacSign.symbol) \(profile.zodiacSign.rawValue)")
                    .font(StarTheme.headlineFont())
                    .foregroundColor(StarTheme.textPrimary)
                
                Spacer()
                
                Text(profile.zodiacSign.element.rawValue)
                    .font(StarTheme.captionFont())
                    .foregroundColor(StarTheme.gold)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(StarTheme.gold.opacity(0.1))
                    .cornerRadius(6)
            }
            
            HStack(spacing: 6) {
                Image(systemName: "sparkle")
                    .font(.system(size: 10))
                    .foregroundColor(StarTheme.textTertiary)
                Text("守护星：\(profile.zodiacSign.rulingPlanet)")
                    .font(StarTheme.captionFont())
                    .foregroundColor(StarTheme.textSecondary)
                
                Spacer()
                
                Text(profile.zodiacSign.dateRange)
                    .font(StarTheme.captionFont())
                    .foregroundColor(StarTheme.textTertiary)
            }
            
            TagFlowView(tags: Array(profile.zodiacSign.traits.prefix(5)), color: StarTheme.gold.opacity(0.7))
        }
        .padding(20)
        .background(StarTheme.cardGradient)
        .overlay(
            RoundedRectangle(cornerRadius: StarTheme.cornerRadiusMedium)
                .stroke(StarTheme.cardBorder, lineWidth: 1)
        )
        .cornerRadius(StarTheme.cornerRadiusMedium)
    }
    
    // MARK: - MBTI 快速卡片
    private func mbtiQuickCard(_ profile: UserProfile) -> some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(profile.mbtiType.code)
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(StarTheme.textPrimary)
                    
                    Text(profile.mbtiType.name)
                        .font(StarTheme.captionFont())
                        .foregroundColor(StarTheme.primaryPurple)
                }
                
                Spacer()
                
                // 认知功能栈
                Text(profile.mbtiType.cognitiveStack)
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundColor(StarTheme.textTertiary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.white.opacity(0.06))
                    .cornerRadius(6)
            }
            
            // 四维度条
            VStack(spacing: 10) {
                mbtiDimensionRow(
                    left: "E 外向",
                    right: "I 内向",
                    value: profile.mbtiType.ei == .e ? "E" : "I",
                    isLeft: profile.mbtiType.ei == .e
                )
                mbtiDimensionRow(
                    left: "S 实感",
                    right: "N 直觉",
                    value: profile.mbtiType.sn == .s ? "S" : "N",
                    isLeft: profile.mbtiType.sn == .s
                )
                mbtiDimensionRow(
                    left: "T 思考",
                    right: "F 情感",
                    value: profile.mbtiType.tf == .t ? "T" : "F",
                    isLeft: profile.mbtiType.tf == .t
                )
                mbtiDimensionRow(
                    left: "J 判断",
                    right: "P 感知",
                    value: profile.mbtiType.jp == .j ? "J" : "P",
                    isLeft: profile.mbtiType.jp == .j
                )
            }
        }
        .padding(20)
        .background(StarTheme.cardGradient)
        .overlay(
            RoundedRectangle(cornerRadius: StarTheme.cornerRadiusMedium)
                .stroke(StarTheme.cardBorder, lineWidth: 1)
        )
        .cornerRadius(StarTheme.cornerRadiusMedium)
    }
    
    private func mbtiDimensionRow(left: String, right: String, value: String, isLeft: Bool) -> some View {
        HStack(spacing: 8) {
            Text(left)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundColor(isLeft ? StarTheme.textPrimary : StarTheme.textTertiary)
                .frame(width: 60, alignment: .trailing)
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 4)
                    
                    RoundedRectangle(cornerRadius: 3)
                        .fill(
                            LinearGradient(
                                colors: [StarTheme.gold, StarTheme.gold.opacity(0.5)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(
                            width: isLeft
                                ? geometry.size.width * 0.3
                                : geometry.size.width * 0.7,
                            height: 4
                        )
                        .offset(x: isLeft ? 0 : geometry.size.width * 0.3)
                }
            }
            .frame(height: 4)
            
            Text(right)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundColor(!isLeft ? StarTheme.textPrimary : StarTheme.textTertiary)
                .frame(width: 60, alignment: .leading)
        }
    }
}

// MARK: - 维度小卡片
struct DimensionCard: View {
    let icon: String
    let label: String
    let rating: Int
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(color)
            
            Text(label)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundColor(StarTheme.textSecondary)
            
            RatingStarsView(
                rating: rating,
                maxRating: 5,
                filledColor: color,
                emptyColor: StarTheme.textTertiary,
                size: 10
            )
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(color.opacity(0.08))
        .cornerRadius(12)
    }
}
