import SwiftUI

/// 收集用户额外信息的视图（性别、出生年份）
struct ProfileInfoView: View {
    @EnvironmentObject var viewModel: OnboardingViewModel
    @State private var appearAnimation: Bool = false
    @State private var selectedGender: String? = nil
    @State private var selectedYear: Int = 1995
    
    private let genderOptions = ["男", "女", "暂不透露"]
    private let yearRange: [Int] = Array(1950...2010)
    
    var body: some View {
        VStack(spacing: 0) {
            // MARK: - 标题区域
            VStack(spacing: 12) {
                Text("完善个人信息")
                    .font(StarTheme.titleFont(size: 28))
                    .foregroundColor(StarTheme.textPrimary)
                    .opacity(appearAnimation ? 1 : 0)
                    .offset(y: appearAnimation ? 0 : 20)
                
                Text("这些信息将让你的报告更加个性化")
                    .font(StarTheme.bodyFont())
                    .foregroundColor(StarTheme.textSecondary)
                    .opacity(appearAnimation ? 1 : 0)
                    .offset(y: appearAnimation ? 0 : 15)
            }
            .padding(.top, 40)
            .padding(.bottom, 32)
            
            // MARK: - 表单区域
            VStack(spacing: 28) {
                // 性别选择
                genderSection
                    .opacity(appearAnimation ? 1 : 0)
                    .offset(y: appearAnimation ? 0 : 20)
                    .animation(.easeOut(duration: 0.4).delay(0.2), value: appearAnimation)
                
                // 出生年份
                birthYearSection
                    .opacity(appearAnimation ? 1 : 0)
                    .offset(y: appearAnimation ? 0 : 20)
                    .animation(.easeOut(duration: 0.4).delay(0.35), value: appearAnimation)
                
                // 跳过提示
                Text("可跳过，随时可在设置中修改")
                    .font(StarTheme.captionFont())
                    .foregroundColor(StarTheme.textTertiary)
                    .opacity(appearAnimation ? 1 : 0)
                    .animation(.easeOut(duration: 0.4).delay(0.5), value: appearAnimation)
            }
            .padding(.horizontal, 24)
            
            Spacer()
            
            // MARK: - 继续按钮
            StarButton(
                title: "继续",
                action: {
                    viewModel.userGender = selectedGender
                    viewModel.userBirthYear = selectedYear
                    viewModel.completeProfileInfo()
                },
                icon: "arrow.right"
            )
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
            .opacity(appearAnimation ? 1 : 0)
            .animation(.easeOut(duration: 0.4).delay(0.6), value: appearAnimation)
        }
        .onAppear {
            selectedGender = viewModel.userGender
            if let year = viewModel.userBirthYear {
                selectedYear = year
            }
            withAnimation(.easeOut(duration: 0.6)) {
                appearAnimation = true
            }
        }
    }
    
    // MARK: - 性别选择
    private var genderSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 6) {
                Image(systemName: "person.fill")
                    .font(.system(size: 14))
                    .foregroundColor(StarTheme.gold)
                Text("性别")
                    .font(StarTheme.headlineFont(size: 16))
                    .foregroundColor(StarTheme.textPrimary)
            }
            
            HStack(spacing: 10) {
                ForEach(genderOptions, id: \.self) { option in
                    Button(action: {
                        withAnimation(StarTheme.springAnimation) {
                            selectedGender = option
                        }
                    }) {
                        Text(option)
                            .font(StarTheme.bodyFont())
                            .foregroundColor(
                                selectedGender == option
                                    ? StarTheme.deepNavy
                                    : StarTheme.textSecondary
                            )
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(
                                        selectedGender == option
                                            ? StarTheme.gold
                                            : Color.white.opacity(0.06)
                                    )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(
                                        selectedGender == option
                                            ? StarTheme.gold
                                            : StarTheme.cardBorder,
                                        lineWidth: 1
                                    )
                            )
                    }
                    .buttonStyle(.plain)
                }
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
    
    // MARK: - 出生年份选择
    private var birthYearSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 6) {
                Image(systemName: "calendar")
                    .font(.system(size: 14))
                    .foregroundColor(StarTheme.gold)
                Text("出生年份")
                    .font(StarTheme.headlineFont(size: 16))
                    .foregroundColor(StarTheme.textPrimary)
            }
            
            ZStack {
                RoundedRectangle(cornerRadius: StarTheme.cornerRadiusMedium)
                    .fill(Color.white.opacity(0.04))
                    .overlay(
                        RoundedRectangle(cornerRadius: StarTheme.cornerRadiusMedium)
                            .stroke(StarTheme.cardBorder, lineWidth: 1)
                    )
                
                HStack {
                    Spacer()
                    
                    Picker("出生年份", selection: $selectedYear) {
                        ForEach(yearRange, id: \.self) { year in
                            Text("\(String(year))年")
                                .font(StarTheme.bodyFont(size: 18))
                                .foregroundColor(StarTheme.textPrimary)
                                .tag(year)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(height: 140)
                    .clipped()
                    
                    Spacer()
                }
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
}

// MARK: - Preview
#if DEBUG
struct ProfileInfoView_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            StarTheme.backgroundGradient.ignoresSafeArea()
            ProfileInfoView()
                .environmentObject(OnboardingViewModel())
        }
    }
}
#endif
