import SwiftUI

/// 高级订阅付费墙
struct PremiumPaywallView: View {
    @Binding var isPresented: Bool
    @State private var selectedPlan: PlanType = .monthly
    @State private var appearAnimation = false
    
    enum PlanType: CaseIterable {
        case monthly
        case yearly
        
        var price: String {
            switch self {
            case .monthly: return "¥12/月"
            case .yearly: return "¥68/年"
            }
        }
        
        var savings: String? {
            switch self {
            case .monthly: return nil
            case .yearly: return "节省¥76"
            }
        }
        
        var period: String {
            switch self {
            case .monthly: return "月度"
            case .yearly: return "年度"
            }
        }
    }
    
    var body: some View {
        ZStack {
            StarTheme.backgroundGradient
                .ignoresSafeArea()
            
            // 装饰光晕
            Circle()
                .fill(StarTheme.gold.opacity(0.08))
                .frame(width: 250, height: 250)
                .blur(radius: 60)
                .offset(y: -250)
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 28) {
                    // 关闭按钮
                    HStack {
                        Spacer()
                        Button {
                            isPresented = false
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 28))
                                .foregroundColor(StarTheme.textTertiary)
                        }
                    }
                    .padding(.top, 16)
                    
                    // Hero
                    heroSection
                        .opacity(appearAnimation ? 1 : 0)
                        .offset(y: appearAnimation ? 0 : 20)
                    
                    // 功能对比
                    featureComparison
                        .opacity(appearAnimation ? 1 : 0)
                        .offset(y: appearAnimation ? 0 : 20)
                    
                    // 定价方案选择
                    pricingSection
                        .opacity(appearAnimation ? 1 : 0)
                        .offset(y: appearAnimation ? 0 : 20)
                    
                    // 主按钮
                    VStack(spacing: 14) {
                        Button {
                            // TODO: StoreKit purchase logic
                            isPresented = false
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "sparkles")
                                    .font(.system(size: 16))
                                Text("开始免费试用")
                                    .font(StarTheme.headlineFont(size: 17))
                            }
                            .foregroundColor(StarTheme.deepNavy)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(StarTheme.goldGradient)
                            .cornerRadius(StarTheme.cornerRadiusMedium)
                            .shadow(color: StarTheme.gold.opacity(0.4), radius: 15, x: 0, y: 6)
                        }
                        
                        Button {
                            isPresented = false
                        } label: {
                            Text("暂不需要")
                                .font(StarTheme.bodyFont())
                                .foregroundColor(StarTheme.textTertiary)
                        }
                        
                        Button {
                            // TODO: 恢复购买逻辑
                        } label: {
                            Text("恢复购买")
                                .font(StarTheme.captionFont())
                                .foregroundColor(StarTheme.textTertiary.opacity(0.6))
                                .underline()
                        }
                    }
                    
                    // 底部条款
                    Text("订阅自动续费，可随时取消。\n试用期内不收费。")
                        .font(.system(size: 11))
                        .foregroundColor(StarTheme.textTertiary.opacity(0.5))
                        .multilineTextAlignment(.center)
                    
                    Spacer().frame(height: 40)
                }
                .padding(.horizontal, 24)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6).delay(0.1)) {
                appearAnimation = true
            }
        }
    }
    
    // MARK: - Hero
    private var heroSection: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(StarTheme.gold.opacity(0.1))
                    .frame(width: 100, height: 100)
                
                Circle()
                    .fill(StarTheme.gold.opacity(0.15))
                    .frame(width: 80, height: 80)
                
                Image(systemName: "crown.fill")
                    .font(.system(size: 36))
                    .foregroundColor(StarTheme.gold)
                    .shadow(color: StarTheme.gold.opacity(0.3), radius: 10)
            }
            
            Text("解锁完整星格体验")
                .font(StarTheme.titleFont(size: 26))
                .foregroundColor(StarTheme.textPrimary)
                .multilineTextAlignment(.center)
            
            Text("获取深度性格解析、周运势趋势、AI 智能问答等高级功能")
                .font(StarTheme.bodyFont(size: 14))
                .foregroundColor(StarTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
        }
    }
    
    // MARK: - 功能对比
    private var featureComparison: some View {
        VStack(spacing: 0) {
            // 表头
            HStack {
                Text("功能")
                    .font(StarTheme.captionFont())
                    .foregroundColor(StarTheme.textTertiary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("免费")
                    .font(StarTheme.captionFont())
                    .foregroundColor(StarTheme.textTertiary)
                    .frame(width: 60)
                Text("高级")
                    .font(StarTheme.captionFont())
                    .foregroundColor(StarTheme.gold)
                    .frame(width: 60)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            
            Divider().background(StarTheme.cardBorder)
            
            ForEach(features, id: \.0) { feature in
                featureRow(name: feature.0, free: feature.1, premium: feature.2)
            }
        }
        .background(StarTheme.cardGradient)
        .cornerRadius(StarTheme.cornerRadiusMedium)
        .overlay(
            RoundedRectangle(cornerRadius: StarTheme.cornerRadiusMedium)
                .stroke(StarTheme.cardBorder, lineWidth: 1)
        )
    }
    
    private func featureRow(name: String, free: String, premium: String) -> some View {
        VStack(spacing: 0) {
            HStack {
                Text(name)
                    .font(StarTheme.bodyFont(size: 13))
                    .foregroundColor(StarTheme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                HStack(spacing: 4) {
                    Image(systemName: free == "✓" ? "checkmark" : "xmark")
                        .font(.system(size: 11))
                        .foregroundColor(free == "✓" ? StarTheme.successGreen : StarTheme.textTertiary.opacity(0.5))
                    Text(free == "✓" ? "✓" : "")
                        .font(.system(size: 11))
                        .foregroundColor(StarTheme.successGreen)
                }
                .frame(width: 60)
                
                HStack(spacing: 4) {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11))
                        .foregroundColor(StarTheme.gold)
                    Text(premium)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(StarTheme.gold)
                }
                .frame(width: 60)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            
            Divider().background(StarTheme.cardBorder)
        }
    }
    
    private var features: [(String, String, String)] {
        [
            ("每日运势", "✓", "✓"),
            ("性格报告", "基础版", "深度版"),
            ("周运势趋势", "—", "✓"),
            ("AI 智能问答", "3次/日", "无限次"),
            ("匹配分析", "3次", "无限次"),
            ("分享名片", "—", "✓"),
            ("历史记录", "—", "✓"),
            ("去广告", "—", "✓")
        ]
    }
    
    // MARK: - 定价
    private var pricingSection: some View {
        HStack(spacing: 12) {
            ForEach(PlanType.allCases, id: \.self) { plan in
                Button {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                        selectedPlan = plan
                    }
                } label: {
                    VStack(spacing: 8) {
                        Text(plan.period)
                            .font(StarTheme.captionFont())
                            .foregroundColor(selectedPlan == plan ? StarTheme.deepNavy : StarTheme.textTertiary)
                        
                        Text(plan.price)
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundColor(selectedPlan == plan ? StarTheme.deepNavy : StarTheme.textPrimary)
                        
                        if let savings = plan.savings {
                            Text(savings)
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(selectedPlan == plan ? StarTheme.deepNavy.opacity(0.8) : StarTheme.successGreen)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(
                                    selectedPlan == plan
                                        ? Color.black.opacity(0.1)
                                        : StarTheme.successGreen.opacity(0.15)
                                )
                                .cornerRadius(4)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        selectedPlan == plan
                            ? StarTheme.gold
                            : Color.white.opacity(0.06)
                    )
                    .cornerRadius(StarTheme.cornerRadiusMedium)
                    .overlay(
                        RoundedRectangle(cornerRadius: StarTheme.cornerRadiusMedium)
                            .stroke(
                                selectedPlan == plan
                                    ? StarTheme.gold
                                    : StarTheme.cardBorder,
                                lineWidth: 1
                            )
                    )
                }
            }
        }
    }
}
