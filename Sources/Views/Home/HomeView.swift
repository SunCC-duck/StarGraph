import SwiftUI

/// V2.0 首页仪表盘：每日运势 + 高级内容预览 + 快捷入口
struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @State private var appearAnimation: Bool = false
    @State private var showPremiumSheet = false
    @Binding var selectedTab: Int
    
    init(selectedTab: Binding<Int> = .constant(0)) {
        self._selectedTab = selectedTab
    }
    
    var body: some View {
        ZStack {
            StarTheme.backgroundGradient
                .ignoresSafeArea()
            
            // 装饰光晕
            Circle()
                .fill(StarTheme.primaryPurple.opacity(0.12))
                .frame(width: 300, height: 300)
                .blur(radius: 80)
                .position(x: UIScreen.main.bounds.width / 2, y: 60)
                .ignoresSafeArea()
            
            Circle()
                .fill(StarTheme.gold.opacity(0.05))
                .frame(width: 200, height: 200)
                .blur(radius: 60)
                .position(x: UIScreen.main.bounds.width - 40, y: 400)
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // MARK: - 头部问候
                    headerSection
                        .padding(.top, 60)
                    
                    // MARK: - 今日运势卡片 (免费)
                    if let horoscope = viewModel.dailyHoroscope {
                        dailyHoroscopeCard(horoscope)
                            .opacity(appearAnimation ? 1 : 0)
                            .offset(y: appearAnimation ? 0 : 30)
                            .animation(.easeOut(duration: 0.5).delay(0.15), value: appearAnimation)
                    }
                    
                    // MARK: - 高级内容预览 (Premium Preview)
                    premiumPreviewSection
                        .opacity(appearAnimation ? 1 : 0)
                        .offset(y: appearAnimation ? 0 : 30)
                        .animation(.easeOut(duration: 0.5).delay(0.25), value: appearAnimation)
                    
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
                    
                    // MARK: - 快捷入口
                    quickAccessRow
                        .opacity(appearAnimation ? 1 : 0)
                        .offset(y: appearAnimation ? 0 : 30)
                        .animation(.easeOut(duration: 0.5).delay(0.35), value: appearAnimation)
                    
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
        .sheet(isPresented: $showPremiumSheet) {
            PremiumPaywallView(isPresented: $showPremiumSheet)
        }
    }
    
    // MARK: - 头部
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 10) {
                    Text("你好，\(viewModel.userProfile?.nickname ?? "探索者")")
                        .font(StarTheme.titleFont(size: 28))
                        .foregroundColor(StarTheme.textPrimary)
                    
                    if let profile = viewModel.userProfile {
                        Text(profile.zodiacSign.symbol)
                            .font(.system(size: 24))
                    }
                }
                
                HStack(spacing: 10) {
                    if let profile = viewModel.userProfile {
                        if !profile.starLabel.isEmpty {
                            HStack(spacing: 4) {
                                Image(systemName: "sparkle")
                                    .font(.system(size: 10))
                                    .foregroundColor(StarTheme.gold)
                                Text(profile.starLabel)
                                    .font(StarTheme.captionFont(size: 12))
                                    .foregroundColor(StarTheme.gold)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(StarTheme.gold.opacity(0.12))
                            .cornerRadius(10)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(StarTheme.gold.opacity(0.2), lineWidth: 1)
                            )
                        }
                    }
                    
                    Text(viewModel.todayString)
                        .font(StarTheme.captionFont())
                        .foregroundColor(StarTheme.textTertiary)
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
            // 标题栏
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "sun.max.fill")
                        .foregroundColor(StarTheme.gold)
                        .font(.system(size: 18))
                    Text("今日运势")
                        .font(StarTheme.headlineFont())
                        .foregroundColor(StarTheme.gold)
                }
                
                Spacer()
                
                // 免费标签
                Text("免费")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(StarTheme.successGreen)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(StarTheme.successGreen.opacity(0.15))
                    .cornerRadius(4)
            }
            
            // 综合运势星级
            HStack {
                VStack(alignment: .leading, spacing: 4) {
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
    
    // MARK: - 高级内容预览
    private var premiumPreviewSection: some View {
        VStack(spacing: 16) {
            // Section header
            HStack {
                Image(systemName: "crown.fill")
                    .foregroundColor(StarTheme.gold)
                    .font(.system(size: 14))
                Text("高级解读")
                    .font(StarTheme.headlineFont(size: 16))
                    .foregroundColor(StarTheme.gold)
                Spacer()
            }
            
            // 周运势趋势
            weeklyTrendCard
            
            // 深度性格解析预览
            personalityPreviewCard
            
            // 解锁按钮
            Button {
                let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
                impactFeedback.impactOccurred()
                showPremiumSheet = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "lock.open.fill")
                        .font(.system(size: 14))
                    Text("解锁完整报告 ¥12/月")
                        .font(StarTheme.headlineFont(size: 15))
                }
                .foregroundColor(StarTheme.deepNavy)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(StarTheme.goldGradient)
                .cornerRadius(StarTheme.cornerRadiusSmall)
                .shadow(color: StarTheme.gold.opacity(0.3), radius: 10, x: 0, y: 4)
            }
        }
        .padding(24)
        .background(StarTheme.cardGradient)
        .overlay(
            RoundedRectangle(cornerRadius: StarTheme.cornerRadiusMedium)
                .stroke(StarTheme.gold.opacity(0.2), lineWidth: 1)
        )
        .cornerRadius(StarTheme.cornerRadiusMedium)
    }
    
    // MARK: - 周运势趋势
    private var weeklyTrendCard: some View {
        VStack(spacing: 12) {
            HStack {
                Text("周运势趋势")
                    .font(StarTheme.bodyFont())
                    .foregroundColor(StarTheme.textSecondary)
                Spacer()
                Image(systemName: "lock.fill")
                    .font(.system(size: 12))
                    .foregroundColor(StarTheme.gold.opacity(0.6))
            }
            
            // 仿图表柱状图占位
            HStack(alignment: .bottom, spacing: 12) {
                ForEach(Array(zip(["一","二","三","四","五","六","日"], [0.6, 0.75, 0.5, 0.9, 0.65, 0.85, 0.7])), id: \.0) { day, value in
                    VStack(spacing: 6) {
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    colors: [StarTheme.primaryPurple.opacity(0.5), StarTheme.primaryBlue.opacity(0.3)],
                                    startPoint: .bottom,
                                    endPoint: .top
                                )
                            )
                            .frame(width: 24, height: 60 * value)
                            .cornerRadius(6)
                        Text(day)
                            .font(.system(size: 10, design: .rounded))
                            .foregroundColor(StarTheme.textTertiary)
                    }
                }
            }
            .frame(height: 80)
            .padding(.vertical, 8)
            .blur(radius: 3)
            .overlay(
                Image(systemName: "lock.fill")
                    .font(.system(size: 24))
                    .foregroundColor(StarTheme.gold.opacity(0.5))
            )
        }
        .padding(16)
        .background(Color.white.opacity(0.04))
        .cornerRadius(12)
    }
    
    // MARK: - 深度性格解析预览
    private var personalityPreviewCard: some View {
        VStack(spacing: 12) {
            HStack {
                Text("深度性格解析")
                    .font(StarTheme.bodyFont())
                    .foregroundColor(StarTheme.textSecondary)
                Spacer()
                Image(systemName: "lock.fill")
                    .font(.system(size: 12))
                    .foregroundColor(StarTheme.gold.opacity(0.6))
            }
            
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    Circle()
                        .fill(StarTheme.primaryPurple.opacity(0.3))
                        .frame(width: 8, height: 8)
                    Rectangle()
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 8)
                        .cornerRadius(4)
                }
                HStack(spacing: 8) {
                    Circle()
                        .fill(StarTheme.primaryBlue.opacity(0.3))
                        .frame(width: 8, height: 8)
                    Rectangle()
                        .fill(Color.white.opacity(0.08))
                        .frame(width: 180, height: 8)
                        .cornerRadius(4)
                }
                HStack(spacing: 8) {
                    Circle()
                        .fill(StarTheme.gold.opacity(0.3))
                        .frame(width: 8, height: 8)
                    Rectangle()
                        .fill(Color.white.opacity(0.06))
                        .frame(width: 220, height: 8)
                        .cornerRadius(4)
                }
                HStack(spacing: 8) {
                    Circle()
                        .fill(StarTheme.roseGold.opacity(0.3))
                        .frame(width: 8, height: 8)
                    Rectangle()
                        .fill(Color.white.opacity(0.05))
                        .frame(width: 150, height: 8)
                        .cornerRadius(4)
                }
            }
            .padding(.leading, 4)
            .blur(radius: 4)
            .overlay(
                Image(systemName: "lock.fill")
                    .font(.system(size: 20))
                    .foregroundColor(StarTheme.gold.opacity(0.5))
            )
        }
        .padding(16)
        .background(Color.white.opacity(0.04))
        .cornerRadius(12)
    }
    
    // MARK: - 快捷入口
    private var quickAccessRow: some View {
        HStack(spacing: 12) {
            QuickAccessButton(
                icon: "doc.text.magnifyingglass",
                label: "性格报告",
                color: StarTheme.primaryPurple
            ) {
                selectedTab = 1
            }
            
            QuickAccessButton(
                icon: "heart.circle.fill",
                label: "匹配分析",
                color: StarTheme.roseGold
            ) {
                selectedTab = 2
            }
            
            QuickAccessButton(
                icon: "clock.arrow.circlepath",
                label: "历史记录",
                color: StarTheme.infoCyan
            ) {
                // 历史记录 - 暂时跳转到报告页
                selectedTab = 1
            }
        }
    }
}

// MARK: - 快捷入口按钮
struct QuickAccessButton: View {
    let icon: String
    let label: String
    let color: Color
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.12))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: icon)
                        .font(.system(size: 22))
                        .foregroundColor(color)
                }
                
                Text(label)
                    .font(StarTheme.captionFont(size: 12))
                    .foregroundColor(StarTheme.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(StarTheme.cardGradient)
            .overlay(
                RoundedRectangle(cornerRadius: StarTheme.cornerRadiusSmall)
                    .stroke(StarTheme.cardBorder, lineWidth: 1)
            )
            .cornerRadius(StarTheme.cornerRadiusSmall)
            .scaleEffect(isPressed ? 0.95 : 1.0)
        }
        .buttonStyle(.plain)
        .onLongPressGesture(minimumDuration: 0, maximumDistance: 50, pressing: { pressing in
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = pressing
            }
        }, perform: {})
    }
}
