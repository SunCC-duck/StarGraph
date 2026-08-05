import SwiftUI

struct ProfileView: View {
    @ObservedObject var dataManager = UserDataManager.shared
    @State private var showResetAlert = false
    @State private var showClearDataAlert = false
    @State private var showEditSheet = false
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
                            
                            // MARK: - V2.0: 个人信息
                            personalInfoSection(profile)
                            
                            actionButtons
                            
                            // MARK: - V2.0: 版本信息
                            versionInfo
                            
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
        .alert("清除所有数据", isPresented: $showClearDataAlert) {
            Button("取消", role: .cancel) {}
            Button("确认清除", role: .destructive) {
                UserDataManager.shared.resetAll()
            }
        } message: {
            Text("此操作将清除所有个人数据、报告和匹配记录，不可恢复。")
        }
        .sheet(isPresented: $showEditSheet) {
            if let profile = dataManager.userProfile {
                EditProfileSheet(
                    nickname: profile.nickname,
                    gender: profile.gender,
                    birthYear: profile.birthYear,
                    onSave: { newNickname, newGender, newBirthYear in
                        var updated = profile
                        updated.nickname = newNickname
                        updated.gender = newGender
                        updated.birthYear = newBirthYear
                        dataManager.saveProfile(updated)
                        showEditSheet = false
                    }
                )
            }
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
    
    // MARK: - V2.0: 个人信息
    private func personalInfoSection(_ profile: UserProfile) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("个人资料", systemImage: "person.text.rectangle.fill")
                .font(StarTheme.headlineFont(size: 16))
                .foregroundColor(StarTheme.roseGold)
            
            VStack(spacing: 10) {
                // 昵称
                HStack {
                    Text("昵称")
                        .font(StarTheme.captionFont())
                        .foregroundColor(StarTheme.textTertiary)
                        .frame(width: 70, alignment: .leading)
                    Text(profile.nickname.isEmpty ? "未设置" : profile.nickname)
                        .font(StarTheme.bodyFont())
                        .foregroundColor(profile.nickname.isEmpty ? StarTheme.textTertiary : StarTheme.textSecondary)
                    Spacer()
                }
                
                // 性别
                HStack {
                    Text("性别")
                        .font(StarTheme.captionFont())
                        .foregroundColor(StarTheme.textTertiary)
                        .frame(width: 70, alignment: .leading)
                    Text(genderDisplay(profile.gender))
                        .font(StarTheme.bodyFont())
                        .foregroundColor(profile.gender == nil ? StarTheme.textTertiary : StarTheme.textSecondary)
                    Spacer()
                }
                
                // 出生年份
                HStack {
                    Text("出生年份")
                        .font(StarTheme.captionFont())
                        .foregroundColor(StarTheme.textTertiary)
                        .frame(width: 70, alignment: .leading)
                    Text(birthYearDisplay(profile.birthYear))
                        .font(StarTheme.bodyFont())
                        .foregroundColor(profile.birthYear == nil ? StarTheme.textTertiary : StarTheme.textSecondary)
                    Spacer()
                }
                
                // 出生日期
                HStack {
                    Text("出生日期")
                        .font(StarTheme.captionFont())
                        .foregroundColor(StarTheme.textTertiary)
                        .frame(width: 70, alignment: .leading)
                    Text(birthDateDisplay(profile.birthDate))
                        .font(StarTheme.bodyFont())
                        .foregroundColor(profile.birthDate == nil ? StarTheme.textTertiary : StarTheme.textSecondary)
                    Spacer()
                }
            }
            
            // 编辑按钮
            Button {
                showEditSheet = true
            } label: {
                HStack {
                    Image(systemName: "pencil")
                        .font(.system(size: 13))
                    Text("编辑个人资料")
                        .font(StarTheme.bodyFont(size: 14))
                }
                .foregroundColor(StarTheme.gold)
                .frame(maxWidth: .infinity)
                .frame(height: 42)
                .background(StarTheme.gold.opacity(0.1))
                .cornerRadius(StarTheme.cornerRadiusSmall)
                .overlay(
                    RoundedRectangle(cornerRadius: StarTheme.cornerRadiusSmall)
                        .stroke(StarTheme.gold.opacity(0.2), lineWidth: 1)
                )
            }
        }
        .padding(24)
        .cardStyle()
    }
    
    private func genderDisplay(_ gender: String?) -> String {
        guard let gender = gender else { return "未设置" }
        switch gender {
        case "male": return "男"
        case "female": return "女"
        case "other": return "其他"
        default: return "未设置"
        }
    }
    
    private func birthYearDisplay(_ year: Int?) -> String {
        guard let year = year else { return "未设置" }
        let currentYear = Calendar.current.component(.year, from: Date())
        let age = currentYear - year
        return "\(year)年 (\(age)岁)"
    }
    
    private func birthDateDisplay(_ date: Date?) -> String {
        guard let date = date else { return "未设置" }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年MM月dd日"
        return formatter.string(from: date)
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
            
            Button {
                showClearDataAlert = true
            } label: {
                HStack {
                    Image(systemName: "trash")
                    Text("清除所有数据")
                }
                .font(StarTheme.bodyFont())
                .foregroundColor(StarTheme.errorRed.opacity(0.7))
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(
                    RoundedRectangle(cornerRadius: StarTheme.cornerRadiusSmall)
                        .fill(StarTheme.errorRed.opacity(0.08))
                        .overlay(
                            RoundedRectangle(cornerRadius: StarTheme.cornerRadiusSmall)
                                .stroke(StarTheme.errorRed.opacity(0.2), lineWidth: 1)
                        )
                )
            }
        }
    }
    
    // MARK: - V2.0: 版本信息
    private var versionInfo: some View {
        VStack(spacing: 8) {
            Text(appVersion)
                .font(StarTheme.captionFont(size: 11))
                .foregroundColor(StarTheme.textTertiary)
            
            Text("星格图谱 · 与星辰对话，与自我相遇")
                .font(StarTheme.captionFont(size: 11))
                .foregroundColor(StarTheme.textTertiary.opacity(0.6))
        }
        .padding(.top, 8)
    }
    
    private var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "0"
        return "V\(version) (\(build))"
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

// MARK: - 编辑个人资料 Sheet
struct EditProfileSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    @State private var nickname: String
    @State private var selectedGender: String
    @State private var birthYearText: String
    
    let onSave: (String, String?, Int?) -> Void
    
    let genderOptions = ["未设置", "男", "女", "其他"]
    let genderValues = ["" as String?, "male" as String?, "female" as String?, "other" as String?]
    
    init(nickname: String, gender: String?, birthYear: Int?, onSave: @escaping (String, String?, Int?) -> Void) {
        _nickname = State(initialValue: nickname)
        _selectedGender = State(initialValue: gender ?? "")
        _birthYearText = State(initialValue: birthYear.map { "\($0)" } ?? "")
        self.onSave = onSave
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                StarTheme.backgroundGradient
                    .ignoresSafeArea()
                
                VStack(spacing: 24) {
                    VStack(spacing: 16) {
                        // 昵称
                        VStack(alignment: .leading, spacing: 8) {
                            Text("昵称")
                                .font(StarTheme.captionFont())
                                .foregroundColor(StarTheme.textTertiary)
                            TextField("请输入昵称", text: $nickname)
                                .font(StarTheme.bodyFont())
                                .foregroundColor(StarTheme.textPrimary)
                                .padding(12)
                                .background(StarTheme.cardBackground)
                                .cornerRadius(10)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(StarTheme.cardBorder, lineWidth: 1)
                                )
                        }
                        
                        // 性别
                        VStack(alignment: .leading, spacing: 8) {
                            Text("性别")
                                .font(StarTheme.captionFont())
                                .foregroundColor(StarTheme.textTertiary)
                            
                            HStack(spacing: 10) {
                                ForEach(Array(zip(genderOptions, genderValues)), id: \.0) { label, value in
                                    Button {
                                        selectedGender = value ?? ""
                                    } label: {
                                        Text(label)
                                            .font(StarTheme.bodyFont(size: 14))
                                            .foregroundColor(selectedGender == (value ?? "") ? StarTheme.deepNavy : StarTheme.textSecondary)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 10)
                                            .background(
                                                selectedGender == (value ?? "")
                                                    ? StarTheme.gold
                                                    : StarTheme.cardBackground
                                            )
                                            .cornerRadius(10)
                                    }
                                }
                            }
                        }
                        
                        // 出生年份
                        VStack(alignment: .leading, spacing: 8) {
                            Text("出生年份")
                                .font(StarTheme.captionFont())
                                .foregroundColor(StarTheme.textTertiary)
                            TextField("例如: 1995", text: $birthYearText)
                                .font(StarTheme.bodyFont())
                                .foregroundColor(StarTheme.textPrimary)
                                .keyboardType(.numberPad)
                                .padding(12)
                                .background(StarTheme.cardBackground)
                                .cornerRadius(10)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(StarTheme.cardBorder, lineWidth: 1)
                                )
                        }
                    }
                    .padding(24)
                    .cardStyle()
                    
                    // 保存按钮
                    StarButton(title: "保存", action: {
                        let genderValue: String? = selectedGender.isEmpty ? nil : selectedGender
                        let birthYearValue = Int(birthYearText)
                        onSave(nickname, genderValue, birthYearValue)
                    }, icon: "checkmark")
                    
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
            }
            .navigationTitle("编辑个人资料")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                    .foregroundColor(StarTheme.textSecondary)
                }
            }
        }
    }
}
