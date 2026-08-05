import SwiftUI
import Combine

/// 引导流程 ViewModel：管理星座选择 → MBTI测试 → 完成 三步流程
class OnboardingViewModel: ObservableObject {
    
    // MARK: - 流程步骤
    enum OnboardingStep: Int, CaseIterable {
        case zodiac
        case mbtiTest
        case complete
    }
    
    @Published var currentStep: OnboardingStep = .zodiac
    @Published var selectedZodiac: ZodiacSign?
    @Published var mbtiAnswers: [Int: Int] = [:]  // questionID -> selectedOption (0-4)
    @Published var currentQuestionIndex: Int = 0
    @Published var calculatedMBTI: MBTIType?
    @Published var generatedReport: PersonalityReport?
    @Published var nickname: String = ""
    
    var totalSteps: Int { OnboardingStep.allCases.count }
    var currentStepIndex: Int { currentStep.rawValue }
    
    var questions: [MBTIQuestion] { MBTIQuestionBank.questions }
    
    // MARK: - Progress
    var progress: Double {
        switch currentStep {
        case .zodiac: return selectedZodiac != nil ? 0.33 : 0.0
        case .mbtiTest:
            let answered = questions.filter { mbtiAnswers[$0.id] != nil }.count
            return 0.33 + (Double(answered) / Double(questions.count)) * 0.34
        case .complete: return 1.0
        }
    }
    
    // MARK: - Actions
    func selectZodiac(_ zodiac: ZodiacSign) {
        withAnimation(StarTheme.springAnimation) {
            selectedZodiac = zodiac
        }
    }
    
    func goToMBTITest() {
        guard selectedZodiac != nil else { return }
        withAnimation(StarTheme.smoothAnimation) {
            currentStep = .mbtiTest
            currentQuestionIndex = 0
        }
    }
    
    func answerCurrentQuestion(_ score: Int) {
        guard currentQuestionIndex < questions.count else { return }
        let question = questions[currentQuestionIndex]
        mbtiAnswers[question.id] = score
        
        if currentQuestionIndex < questions.count - 1 {
            withAnimation(StarTheme.smoothAnimation) {
                currentQuestionIndex += 1
            }
        } else {
            calculateMBTI()
        }
    }
    
    func goToPreviousQuestion() {
        guard currentQuestionIndex > 0 else { return }
        withAnimation(StarTheme.smoothAnimation) {
            currentQuestionIndex -= 1
        }
    }
    
    private func calculateMBTI() {
        var dimensionScores: [MBTIQuestion.MBTIDimension: Int] = [:]
        
        for question in questions {
            guard let answer = mbtiAnswers[question.id] else { continue }
            // 答案 0-2 偏向不同意，3-4 偏向同意
            let normalizedScore = answer - 2  // -2 到 +2
            let weightedScore: Int
            if question.isReversed {
                // Reversed: 同意偏向后者 (I/N/F/P)
                weightedScore = -normalizedScore
            } else {
                // Normal: 同意偏向前者 (E/S/T/J)
                weightedScore = normalizedScore
            }
            dimensionScores[question.dimension, default: 0] += weightedScore
        }
        
        let mbti = MBTIQuestionBank.calculateType(scores: dimensionScores)
        calculatedMBTI = mbti
        
        if let zodiac = selectedZodiac {
            generatedReport = PersonalityEngine.generateReport(zodiac: zodiac, mbti: mbti)
        }
        
        withAnimation(StarTheme.smoothAnimation) {
            currentStep = .complete
        }
    }
    
    func completeOnboarding() {
        guard let zodiac = selectedZodiac,
              let mbti = calculatedMBTI,
              let report = generatedReport else { return }
        
        let starLabel = report.starLabel
        
        var profile = UserProfile(
            zodiacSign: zodiac,
            mbtiType: mbti,
            nickname: nickname.isEmpty ? "\(zodiac.symbol) 探索者" : nickname,
            starLabel: starLabel
        )
        profile.starLabel = starLabel
        
        UserDataManager.shared.saveProfile(profile)
        UserDataManager.shared.saveReport(report)
        
        // 生成并缓存今日运势
        let horoscope = HoroscopeEngine.generateDailyHoroscope(zodiac: zodiac, mbti: mbti)
        UserDataManager.shared.saveHoroscope(horoscope)
    }
    
    func goBack() {
        switch currentStep {
        case .mbtiTest:
            withAnimation(StarTheme.smoothAnimation) {
                currentStep = .zodiac
            }
        case .complete:
            withAnimation(StarTheme.smoothAnimation) {
                currentStep = .mbtiTest
                currentQuestionIndex = questions.count - 1
            }
        default:
            break
        }
    }
    
    // MARK: - MBTI Test Helpers
    var currentQuestion: MBTIQuestion? {
        guard currentQuestionIndex < questions.count else { return nil }
        return questions[currentQuestionIndex]
    }
    
    var mbtiProgress: Double {
        Double(currentQuestionIndex + 1) / Double(questions.count)
    }
    
    var canGoNext: Bool {
        switch currentStep {
        case .zodiac: return selectedZodiac != nil
        case .mbtiTest: return mbtiAnswers[questions[currentQuestionIndex].id] != nil
        case .complete: return true
        }
    }
}
