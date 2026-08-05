import SwiftUI

/// 新建匹配 Sheet
struct NewMatchSheet: View {
    @ObservedObject var viewModel: MatchViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var tempZodiac: ZodiacSign
    @State private var tempEIDim: EIDimension
    @State private var tempSNDim: SNDimension
    @State private var tempTFDim: TFDimension
    @State private var tempJPDim: JPDimension

    init(viewModel: MatchViewModel) {
        self.viewModel = viewModel
        _tempZodiac = State(initialValue: viewModel.selectedZodiac)
        _tempEIDim = State(initialValue: viewModel.selectedEIDim)
        _tempSNDim = State(initialValue: viewModel.selectedSNDim)
        _tempTFDim = State(initialValue: viewModel.selectedTFDim)
        _tempJPDim = State(initialValue: viewModel.selectedJPDim)
    }

    private var tempMBTICode: String {
        "\(tempEIDim.rawValue)\(tempSNDim.rawValue)\(tempTFDim.rawValue)\(tempJPDim.rawValue)"
    }

    private var tempMBTIName: String {
        MBTIType.names[tempMBTICode] ?? tempMBTICode
    }

    var body: some View {
        ZStack {
            StarTheme.backgroundGradient
                .ignoresSafeArea()

            VStack(spacing: 20) {
                // 头部
                headerView

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // 我的信息
                        myInfoCard

                        // 星座选择
                        zodiacSection

                        // MBTI 选择
                        mbtiSection

                        // 计算按钮
                        calculateButton
                            .padding(.top, 8)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
        }
    }

    // MARK: - 头部
    private var headerView: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "xmark")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(StarTheme.textSecondary)
            }
            Spacer()
            Text("新建匹配")
                .font(StarTheme.headlineFont(size: 18))
                .foregroundColor(StarTheme.gold)
            Spacer()
            Color.clear.frame(width: 30)
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 4)
    }

    // MARK: - 我的信息
    private var myInfoCard: some View {
        HStack(spacing: 12) {
            if let profile = viewModel.userProfile {
                Text(profile.zodiacSign.symbol)
                    .font(.system(size: 24))
                VStack(alignment: .leading, spacing: 2) {
                    Text(profile.zodiacSign.rawValue)
                        .font(StarTheme.captionFont(size: 13))
                        .foregroundColor(StarTheme.gold)
                    Text(profile.mbtiType.code)
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .foregroundColor(StarTheme.textSecondary)
                }
                Spacer()
                Text("我的星格")
                    .font(StarTheme.captionFont(size: 11))
                    .foregroundColor(StarTheme.textTertiary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(StarTheme.cardBackground)
                    .cornerRadius(6)
            } else {
                Text("请先完成引导流程")
                    .font(StarTheme.bodyFont())
                    .foregroundColor(StarTheme.textTertiary)
            }
        }
        .padding(14)
        .background(StarTheme.cardGradient)
        .cornerRadius(StarTheme.cornerRadiusSmall)
        .overlay(
            RoundedRectangle(cornerRadius: StarTheme.cornerRadiusSmall)
                .stroke(StarTheme.cardBorder, lineWidth: 1)
        )
    }

    // MARK: - 星座选择
    private var zodiacSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("选择TA的星座")
                    .font(StarTheme.captionFont())
                    .foregroundColor(StarTheme.textTertiary)
                Spacer()
                Text("\(tempZodiac.symbol) \(tempZodiac.rawValue)")
                    .font(StarTheme.captionFont())
                    .foregroundColor(StarTheme.gold)
            }

            LazyVGrid(
                columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())],
                spacing: 8
            ) {
                ForEach(ZodiacSign.allCases, id: \.self) { zodiac in
                    Button(action: { withAnimation(.easeInOut(duration: 0.2)) { tempZodiac = zodiac } }) {
                        VStack(spacing: 3) {
                            Text(zodiac.symbol)
                                .font(.system(size: 22))
                            Text(zodiac.rawValue)
                                .font(.system(size: 9, weight: .medium, design: .rounded))
                                .foregroundColor(tempZodiac == zodiac ? StarTheme.gold : StarTheme.textTertiary)
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(tempZodiac == zodiac ? StarTheme.gold.opacity(0.1) : Color.white.opacity(0.04))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(
                                    tempZodiac == zodiac ? StarTheme.gold.opacity(0.3) : Color.white.opacity(0.06),
                                    lineWidth: tempZodiac == zodiac ? 1.5 : 1
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - MBTI 选择
    private var mbtiSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("选择TA的MBTI类型")
                    .font(StarTheme.captionFont())
                    .foregroundColor(StarTheme.textTertiary)
                Spacer()
                Text("\(tempMBTICode) \(tempMBTIName)")
                    .font(StarTheme.captionFont())
                    .foregroundColor(StarTheme.primaryPurple)
            }

            // 四个维度
            VStack(spacing: 10) {
                dimensionRow(
                    title: "能量来源",
                    left: ("E", "外向"),
                    right: ("I", "内向"),
                    isLeft: tempEIDim == .e,
                    onLeft: { tempEIDim = .e },
                    onRight: { tempEIDim = .i }
                )
                dimensionRow(
                    title: "认知方式",
                    left: ("S", "实感"),
                    right: ("N", "直觉"),
                    isLeft: tempSNDim == .s,
                    onLeft: { tempSNDim = .s },
                    onRight: { tempSNDim = .n }
                )
                dimensionRow(
                    title: "决策方式",
                    left: ("T", "思考"),
                    right: ("F", "情感"),
                    isLeft: tempTFDim == .t,
                    onLeft: { tempTFDim = .t },
                    onRight: { tempTFDim = .f }
                )
                dimensionRow(
                    title: "生活方式",
                    left: ("J", "判断"),
                    right: ("P", "感知"),
                    isLeft: tempJPDim == .j,
                    onLeft: { tempJPDim = .j },
                    onRight: { tempJPDim = .p }
                )
            }

            // 当前 MBTI 预览
            HStack {
                Spacer()
                Text(tempMBTICode)
                    .font(.system(size: 20, weight: .bold, design: .monospaced))
                    .foregroundColor(StarTheme.primaryPurple)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(StarTheme.primaryPurple.opacity(0.1))
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(StarTheme.primaryPurple.opacity(0.2), lineWidth: 1)
                    )
                Spacer()
            }
        }
    }

    private func dimensionRow(
        title: String,
        left: (String, String),
        right: (String, String),
        isLeft: Bool,
        onLeft: @escaping () -> Void,
        onRight: @escaping () -> Void
    ) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: 10, design: .rounded))
                .foregroundColor(StarTheme.textTertiary.opacity(0.6))
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 8) {
                Button(action: onLeft) {
                    VStack(spacing: 2) {
                        Text(left.0)
                            .font(.system(size: 14, weight: isLeft ? .bold : .medium, design: .rounded))
                            .foregroundColor(isLeft ? StarTheme.gold : StarTheme.textTertiary)
                        Text(left.1)
                            .font(.system(size: 9, design: .rounded))
                            .foregroundColor(StarTheme.textTertiary.opacity(0.5))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(isLeft ? StarTheme.gold.opacity(0.1) : Color.white.opacity(0.04))
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(
                                isLeft ? StarTheme.gold.opacity(0.3) : Color.white.opacity(0.06),
                                lineWidth: isLeft ? 1.5 : 1
                            )
                    )
                }
                .buttonStyle(.plain)

                Button(action: onRight) {
                    VStack(spacing: 2) {
                        Text(right.0)
                            .font(.system(size: 14, weight: !isLeft ? .bold : .medium, design: .rounded))
                            .foregroundColor(!isLeft ? StarTheme.gold : StarTheme.textTertiary)
                        Text(right.1)
                            .font(.system(size: 9, design: .rounded))
                            .foregroundColor(StarTheme.textTertiary.opacity(0.5))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(!isLeft ? StarTheme.gold.opacity(0.1) : Color.white.opacity(0.04))
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(
                                !isLeft ? StarTheme.gold.opacity(0.3) : Color.white.opacity(0.06),
                                lineWidth: !isLeft ? 1.5 : 1
                            )
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - 计算按钮
    private var calculateButton: some View {
        StarButton(title: "计算匹配度", action: {
            viewModel.selectedZodiac = tempZodiac
            viewModel.selectedEIDim = tempEIDim
            viewModel.selectedSNDim = tempSNDim
            viewModel.selectedTFDim = tempTFDim
            viewModel.selectedJPDim = tempJPDim
            dismiss()
            viewModel.analyzeMatch()
        }, isPrimary: true, icon: "heart.fill")
    }
}
