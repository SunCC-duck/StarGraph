import SwiftUI

/// 匹配分析 ViewModel
class MatchViewModel: ObservableObject {
    
    @Published var selectedZodiac: ZodiacSign = .aries
    @Published var selectedEIDim: EIDimension = .e
    @Published var selectedSNDim: SNDimension = .s
    @Published var selectedTFDim: TFDimension = .t
    @Published var selectedJPDim: JPDimension = .j
    @Published var matchResult: MatchResult?
    @Published var isAnalyzing: Bool = false
    @Published var matchHistory: [MatchResult] = []
    
    private let dataManager = UserDataManager.shared
    
    var userProfile: UserProfile? { dataManager.userProfile }
    
    init() {
        matchHistory = dataManager.matchHistory
    }
    
    var targetMBTIType: MBTIType {
        var mbti = MBTIType()
        mbti.ei = selectedEIDim
        mbti.sn = selectedSNDim
        mbti.tf = selectedTFDim
        mbti.jp = selectedJPDim
        return mbti
    }
    
    var mbtiCode: String {
        targetMBTIType.code
    }
    
    func analyzeMatch() {
        guard let profile = userProfile else { return }
        
        withAnimation(StarTheme.smoothAnimation) {
            isAnalyzing = true
            matchResult = nil
        }
        
        // 模拟分析延迟
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { [weak self] in
            guard let self = self else { return }
            
            let result = MatchEngine.calculateMatch(
                userZodiac: profile.zodiacSign,
                userMBTI: profile.mbtiType,
                targetZodiac: self.selectedZodiac,
                targetMBTI: self.targetMBTIType
            )
            
            withAnimation(StarTheme.springAnimation) {
                self.matchResult = result
                self.isAnalyzing = false
            }
            
            self.dataManager.saveMatch(result)
            self.matchHistory = self.dataManager.matchHistory
        }
    }
    
    func setZodiac(_ zodiac: ZodiacSign) {
        withAnimation(StarTheme.springAnimation) {
            selectedZodiac = zodiac
        }
    }
    
    func toggleEI() {
        withAnimation(StarTheme.smoothAnimation) {
            selectedEIDim = selectedEIDim == .e ? .i : .e
        }
    }
    
    func toggleSN() {
        withAnimation(StarTheme.smoothAnimation) {
            selectedSNDim = selectedSNDim == .s ? .n : .s
        }
    }
    
    func toggleTF() {
        withAnimation(StarTheme.smoothAnimation) {
            selectedTFDim = selectedTFDim == .t ? .f : .f
        }
    }
    
    func toggleJP() {
        withAnimation(StarTheme.smoothAnimation) {
            selectedJPDim = selectedJPDim == .j ? .p : .p
        }
    }
    
    func clearHistory() {
        withAnimation {
            matchHistory = []
        }
        dataManager.matchHistory = []
        dataManager.saveMatch(MatchResult(targetZodiac: .aries, targetMBTI: MBTIType(), overallScore: 0, thinkingSync: 0, emotionalResonance: 0, lifeRhythm: 0, relationshipAdvice: "", highlights: [], challenges: []))
        // Re-save empty to clear
        if let data = try? JSONEncoder().encode([MatchResult]()) {
            UserDefaults.standard.set(data, forKey: "match_history")
        }
    }
    
    // MARK: - Score Helpers
    func scoreColor(_ score: Int) -> Color {
        if score >= 80 { return StarTheme.successGreen }
        if score >= 65 { return StarTheme.gold }
        return StarTheme.roseGold
    }
    
    func scoreEmoji(_ score: Int) -> String {
        if score >= 85 { return "💫" }
        if score >= 75 { return "✨" }
        if score >= 65 { return "🌟" }
        if score >= 50 { return "🌙" }
        return "⭐"
    }
    
    func scoreLabel(_ score: Int) -> String {
        if score >= 85 { return "天作之合" }
        if score >= 75 { return "高度契合" }
        if score >= 65 { return "良好匹配" }
        if score >= 50 { return "需要磨合" }
        return "差异较大"
    }
}
