import SwiftUI

/// 直接选择 MBTI 类型的网格视图
struct DirectMBTIPickerView: View {
    @EnvironmentObject var viewModel: OnboardingViewModel
    @State private var appearAnimation: Bool = false
    @State private var selectedCode: String? = nil
    
    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        VStack(spacing: 0) {
            // MARK: - 标题区域
            VStack(spacing: 10) {
                Text("选择你的MBTI类型")
                    .font(StarTheme.titleFont(size: 26))
                    .foregroundColor(StarTheme.textPrimary)
                    .opacity(appearAnimation ? 1 : 0)
                    .offset(y: appearAnimation ? 0 : 15)
                
                Text("16种性格，找到属于你的那一个")
                    .font(StarTheme.bodyFont())
                    .foregroundColor(StarTheme.textSecondary)
                    .opacity(appearAnimation ? 1 : 0)
                    .offset(y: appearAnimation ? 0 : 10)
            }
            .padding(.top, 40)
            .padding(.bottom, 24)
            
            // MARK: - 4x4 网格
            ScrollView {
                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(Array(MBTIType.allTypes.enumerated()), id: \.element.code) { index, type in
                        MBTITypeCell(
                            type: type,
                            isSelected: selectedCode == type.code,
                            index: index
                        ) {
                            withAnimation(StarTheme.springAnimation) {
                                selectedCode = type.code
                                viewModel.selectedMBTIType = type
                            }
                        }
                        .opacity(appearAnimation ? 1 : 0)
                        .offset(y: appearAnimation ? 0 : 20)
                        .animation(
                            .spring(response: 0.4, dampingFraction: 0.7).delay(Double(index) * 0.03),
                            value: appearAnimation
                        )
                    }
                }
                .padding(.horizontal, 16)
            }
            
            Spacer()
            
            // MARK: - 确认按钮
            VStack(spacing: 0) {
                if let type = viewModel.selectedMBTIType {
                    HStack(spacing: 6) {
                        Text(type.code)
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundColor(StarTheme.gold)
                        Text("·")
                            .foregroundColor(StarTheme.textTertiary)
                        Text(type.name)
                            .font(StarTheme.bodyFont())
                            .foregroundColor(StarTheme.textSecondary)
                    }
                    .padding(.vertical, 8)
                    .padding(.horizontal, 16)
                    .background(StarTheme.cardBackground)
                    .cornerRadius(12)
                    .transition(.scale.combined(with: .opacity))
                    .padding(.bottom, 12)
                }
                
                GlowButton(
                    title: "确认选择",
                    icon: "checkmark",
                    isDisabled: viewModel.selectedMBTIType == nil
                ) {
                    if let type = viewModel.selectedMBTIType {
                        viewModel.confirmDirectMBTI(type)
                    }
                }
                .padding(.horizontal, 24)
            }
            .padding(.bottom, 40)
            .opacity(appearAnimation ? 1 : 0)
            .animation(.easeOut(duration: 0.4).delay(0.3), value: appearAnimation)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                appearAnimation = true
            }
        }
    }
}

/// MBTI 类型单元格
struct MBTITypeCell: View {
    let type: MBTIType
    let isSelected: Bool
    let index: Int
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(type.code)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(isSelected ? StarTheme.gold : StarTheme.textPrimary)
                
                Text(type.name)
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundColor(isSelected ? StarTheme.gold.opacity(0.8) : StarTheme.textTertiary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .padding(.horizontal, 4)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(
                        LinearGradient(
                            colors: isSelected
                                ? [StarTheme.gold.opacity(0.2), StarTheme.gold.opacity(0.06)]
                                : [Color.white.opacity(0.07), Color.white.opacity(0.03)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(
                        isSelected ? StarTheme.gold.opacity(0.8) : StarTheme.cardBorder,
                        lineWidth: isSelected ? 2 : 1
                    )
            )
            .shadow(
                color: isSelected ? StarTheme.gold.opacity(0.4) : .clear,
                radius: isSelected ? 12 : 0
            )
        }
        .buttonStyle(.plain)
        .scaleEffect(isSelected ? 1.08 : 1.0)
        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: isSelected)
    }
}

// MARK: - Preview
#if DEBUG
struct DirectMBTIPickerView_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            StarTheme.backgroundGradient.ignoresSafeArea()
            DirectMBTIPickerView()
                .environmentObject(OnboardingViewModel())
        }
    }
}
#endif
