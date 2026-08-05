import SwiftUI

/// 引导流程完成页面
struct OnboardingCompleteView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    var onComplete: (UserProfile) -> Void
    
    @State private var phase: AnimationPhase = .initial
    @State private var nicknameInput: String = ""
    
    enum AnimationPhase: Int {
        case initial, zodiacAppear, mbtiAppear, labelAppear, final
    }
    
    private func isPhaseAtLeast(_ p: AnimationPhase) -> Bool {
        phase.rawValue >= p.rawValue
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                headerCelebration
                
                if let zodiac = viewModel.selectedZodiac,
                   let report = viewModel.generatedReport {
                    comboCard(zodiac: zodiac, report: report)
                    profileInfoCard
                    nicknameSection
                }
                
                startButton
                Spacer().frame(height: 40)
            }
            .padding(.horizontal, 24)
        }
        .background(GradientBackground())
        .onAppear { animatePhases() }
    }
    
    // MARK: - Header
    private var headerCelebration: some View {
        VStack(spacing: 16) {
            ZStack {
                ForEach(0..<3) { i in
                    Circle()
                        .stroke(StarTheme.gold.opacity(0.2), lineWidth: 1)
                        .frame(width: CGFloat(80 + i * 40), height: CGFloat(80 + i * 40))
                        .scaleEffect(isPhaseAtLeast(.zodiacAppear) ? 1 : 0.5)
                        .opacity(isPhaseAtLeast(.zodiacAppear) ? 1 : 0)
                        .animation(.spring(response: 0.6, dampingFraction: 0.6).delay(Double(i) * 0.15), value: phase)
                }
                
                Text(viewModel.selectedZodiac?.symbol ?? "🌟")
                    .font(.system(size: 50))
                    .scaleEffect(isPhaseAtLeast(.zodiacAppear) ? 1 : 0.3)
                    .opacity(isPhaseAtLeast(.zodiacAppear) ? 1 : 0)
                    .animation(.spring(response: 0.5, dampingFraction: 0.6), value: phase)
            }
            
            Text("你的星格图谱已生成")
                .font(StarTheme.titleFont(size: 28))
                .foregroundColor(StarTheme.textPrimary)
                .opacity(isPhaseAtLeast(.zodiacAppear) ? 1 : 0)
                .offset(y: isPhaseAtLeast(.zodiacAppear) ? 0 : 15)
                .animation(.easeOut(duration: 0.5).delay(0.3), value: phase)
        }
        .padding(.top, 50)
    }
    
    // MARK: - Combo Card
    private func comboCard(zodiac: ZodiacSign, report: PersonalityReport) -> some View {
        VStack(spacing: 20) {
            HStack(spacing: 16) {
                ZodiacMBTICell(symbol: zodiac.symbol, name: zodiac.rawValue, subtitle: report.starLabel, delay: 0.5)
                
                Image(systemName: "multiply")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(StarTheme.gold)
                    .opacity(isPhaseAtLeast(.mbtiAppear) ? 1 : 0)
                    .animation(.easeOut(duration: 0.4).delay(0.7), value: phase)
                
                if let mbti = viewModel.selectedMBTIType ?? viewModel.calculatedMBTI {
                    ZodiacMBTICell(
                        symbol: String(mbti.code.prefix(1)),
                        name: mbti.code,
                        subtitle: mbti.name,
                        color: StarTheme.primaryPurple,
                        delay: 0.7
                    )
                }
            }
            .padding(.top, 8)
            
            // Star label
            VStack(spacing: 8) {
                Text("你的「星格图谱」标签")
                    .font(StarTheme.captionFont())
                    .foregroundColor(StarTheme.textTertiary)
                
                Text(report.starLabel)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(StarTheme.gold)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(
                        LinearGradient(
                            colors: [StarTheme.gold.opacity(0.15), StarTheme.gold.opacity(0.05)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(StarTheme.gold.opacity(0.3), lineWidth: 1)
                    )
            }
            .opacity(isPhaseAtLeast(.labelAppear) ? 1 : 0)
            .offset(y: isPhaseAtLeast(.labelAppear) ? 0 : 20)
            .animation(.easeOut(duration: 0.5).delay(0.9), value: phase)
        }
        .padding(24)
        .background(StarTheme.cardGradient)
        .overlay(RoundedRectangle(cornerRadius: StarTheme.cornerRadiusMedium).stroke(StarTheme.cardBorder, lineWidth: 1))
        .cornerRadius(StarTheme.cornerRadiusMedium)
        .shadow(color: StarTheme.cardGlow, radius: 20, x: 0, y: 8)
        .opacity(isPhaseAtLeast(.mbtiAppear) ? 1 : 0)
        .offset(y: isPhaseAtLeast(.mbtiAppear) ? 0 : 30)
        .animation(.easeOut(duration: 0.6).delay(0.4), value: phase)
    }
    
    // MARK: - 个人信息展示卡片
    @ViewBuilder
    private var profileInfoCard: some View {
        let hasGender = viewModel.userGender != nil
        let hasYear = viewModel.userBirthYear != nil
        
        if hasGender || hasYear {
            VStack(spacing: 12) {
                HStack(spacing: 6) {
                    Image(systemName: "person.text.rectangle")
                        .font(.system(size: 12))
                        .foregroundColor(StarTheme.gold.opacity(0.7))
                    Text("个人信息")
                        .font(StarTheme.captionFont())
                        .foregroundColor(StarTheme.gold.opacity(0.7))
                    Spacer()
                }
                
                HStack(spacing: 16) {
                    if let gender = viewModel.userGender {
                        HStack(spacing: 6) {
                            Image(systemName: gender == "男" ? "figure.stand" : gender == "女" ? "figure.stand.dress" : "person")
                                .font(.system(size: 14))
                                .foregroundColor(StarTheme.textSecondary)
                            Text(gender)
                                .font(StarTheme.bodyFont())
                                .foregroundColor(StarTheme.textPrimary)
                        }
                    }
                    
                    if let year = viewModel.userBirthYear {
                        HStack(spacing: 6) {
                            Image(systemName: "calendar")
                                .font(.system(size: 14))
                                .foregroundColor(StarTheme.textSecondary)
                            Text("\(String(year))年")
                                .font(StarTheme.bodyFont())
                                .foregroundColor(StarTheme.textPrimary)
                        }
                    }
                    
                    Spacer()
                }
            }
            .padding(16)
            .background(StarTheme.cardGradient)
            .overlay(RoundedRectangle(cornerRadius: StarTheme.cornerRadiusMedium).stroke(StarTheme.cardBorder, lineWidth: 1))
            .cornerRadius(StarTheme.cornerRadiusMedium)
            .opacity(isPhaseAtLeast(.labelAppear) ? 1 : 0)
            .animation(.easeOut(duration: 0.5).delay(1.1), value: phase)
        }
    }
    
    // MARK: - Nickname
    private var nicknameSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("给自己取个昵称吧")
                .font(StarTheme.headlineFont())
                .foregroundColor(StarTheme.textPrimary)
            
            TextField("如：星海探索者", text: $nicknameInput)
                .font(StarTheme.bodyFont())
                .foregroundColor(StarTheme.textPrimary)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(Color.white.opacity(0.08))
                .cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(StarTheme.cardBorder, lineWidth: 1))
        }
        .padding(20)
        .background(StarTheme.cardGradient)
        .overlay(RoundedRectangle(cornerRadius: StarTheme.cornerRadiusMedium).stroke(StarTheme.cardBorder, lineWidth: 1))
        .cornerRadius(StarTheme.cornerRadiusMedium)
        .opacity(isPhaseAtLeast(.labelAppear) ? 1 : 0)
        .animation(.easeOut(duration: 0.5).delay(1.1), value: phase)
    }
    
    // MARK: - Start Button
    private var startButton: some View {
        StarButton(
            title: "开启星格之旅 ✨",
            action: {
                viewModel.nickname = nicknameInput.isEmpty ? "探索者" : nicknameInput
                viewModel.completeOnboarding()
                if let zodiac = viewModel.selectedZodiac,
                   let mbti = viewModel.selectedMBTIType ?? viewModel.calculatedMBTI,
                   let report = viewModel.generatedReport {
                    var profile = UserProfile(zodiacSign: zodiac, mbtiType: mbti, nickname: viewModel.nickname, starLabel: report.starLabel)
                    profile.starLabel = report.starLabel
                    withAnimation(.easeInOut(duration: 0.8)) {
                        onComplete(profile)
                    }
                }
            },
            icon: "sparkles"
        )
        .opacity(isPhaseAtLeast(.final) ? 1 : 0)
        .offset(y: isPhaseAtLeast(.final) ? 0 : 20)
        .animation(.easeOut(duration: 0.5).delay(1.3), value: phase)
        .padding(.horizontal, 8)
    }
    
    // MARK: - Animations
    private func animatePhases() {
        let intervals: [(AnimationPhase, Double)] = [
            (.zodiacAppear, 0.3),
            (.mbtiAppear, 0.6),
            (.labelAppear, 1.0),
            (.final, 1.4)
        ]
        for (p, delay) in intervals {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                withAnimation { phase = p }
            }
        }
    }
}

/// 星座/MBTI 组合单元格
struct ZodiacMBTICell: View {
    let symbol: String
    let name: String
    let subtitle: String
    var color: Color = StarTheme.gold
    var delay: Double = 0
    
    @State private var appeared: Bool = false
    
    var body: some View {
        VStack(spacing: 6) {
            Text(symbol)
                .font(.system(size: 32))
            Text(name)
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundColor(color)
            Text(subtitle)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundColor(StarTheme.textTertiary)
        }
        .frame(width: 110)
        .padding(.vertical, 16)
        .background(RoundedRectangle(cornerRadius: 14).fill(color.opacity(0.08)))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(color.opacity(0.2), lineWidth: 1))
        .scaleEffect(appeared ? 1 : 0.8)
        .opacity(appeared ? 1 : 0)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                    appeared = true
                }
            }
        }
    }
}


