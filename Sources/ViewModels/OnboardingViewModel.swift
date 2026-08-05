import SwiftUI
import Combine

/// 引导流程 ViewModel：管理输入方式 → 星座选择 → MBTI测试/直接选择 → 个人信息 → 完成
class OnboardingViewModel: ObservableObject {
    
    // MARK: - 输入方式
    enum InputMethod {
        case direct  // 直接选择
        case quiz    // 答题测试
    }
    
    // MARK: - 流程步骤
    enum OnboardingStep: Int, CaseIterable {
        case inputMethod = 0
        case zodiac = 1
        case mbtiTest = 2
        case directSelect = 3
        case profileInfo = 4
        case complete = 5
    }
    
    @Published var currentStep: OnboardingStep = .inputMethod
    @Published var inputMethod: InputMethod?
    @Published var selectedZodiac: ZodiacSign?
    @Published var mbtiAnswers: [Int: Int] = [:]  // questionID -> selectedOption (0-4)
    @Published var currentQuestionIndex: Int = 0
    @Published var calculatedMBTI: MBTIType?
    @Published var selectedMBTIType: MBTIType?
    @Published var generatedReport: PersonalityReport?
    @Published var nickname: String = ""
    @Published var userGender: String? = nil
    @Published var userBirthYear: Int? = nil
    @Published var testCompleted: Bool = false
    
    var totalSteps: Int { OnboardingStep.allCases.count }
    var currentStepIndex: Int { currentStep.rawValue }
    
    /// 步骤指示器中显示的3个步骤
    var indicatorSteps: [OnboardingStep] {
        [.inputMethod, .zodiac, currentStep == .directSelect ? .directSelect : .mbtiTest]
    }
    
    /// 用于判断指示器中步骤是否已完成
    var indicatorStepIndex: Int {
        if currentStep == .directSelect { return 2 }
        return min(currentStep.rawValue, 2)
    }
    
    var questions: [MBTIQuestion] { MBTIQuestionBank.questions }
    
    // MARK: - Progress
    var progress: Double {
        switch currentStep {
        case .inputMethod: return inputMethod != nil ? 0.1 : 0.0
        case .zodiac: return selectedZodiac != nil ? 0.2 : 0.1
        case .mbtiTest:
            let answered = questions.filter { mbtiAnswers[$0.id] != nil }.count
            return 0.2 + (Double(answered) / Double(questions.count)) * 0.4
        case .directSelect: return selectedMBTIType != nil ? 0.6 : 0.2
        case .profileInfo: return 0.8
        case .complete: return 1.0
        }
    }
    
    // MARK: - Actions
    
    /// 设置输入方式并进入下一步
    func selectInputMethod(_ method: InputMethod) {
        withAnimation(StarTheme.springAnimation) {
            inputMethod = method
        }
    }
    
    func goToZodiac() {
        guard inputMethod != nil else { return }
        withAnimation(StarTheme.smoothAnimation) {
            currentStep = .zodiac
        }
    }
    
    func selectZodiac(_ zodiac: ZodiacSign) {
        withAnimation(StarTheme.springAnimation) {
            selectedZodiac = zodiac
        }
    }
    
    /// 根据输入方式进入不同测试流程
    func goToTest() {
        guard selectedZodiac != nil else { return }
        withAnimation(StarTheme.smoothAnimation) {
            if inputMethod == .quiz {
                currentStep = .mbtiTest
                currentQuestionIndex = 0
            } else {
                currentStep = .directSelect
            }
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
            let normalizedScore = answer - 2  // -2 到 +2
            let weightedScore: Int
            if question.isReversed {
                weightedScore = -normalizedScore
            } else {
                weightedScore = normalizedScore
            }
            dimensionScores[question.dimension, default: 0] += weightedScore
        }
        
        let mbti = MBTIQuestionBank.calculateType(scores: dimensionScores)
        calculatedMBTI = mbti
        selectedMBTIType = mbti
        
        generateReportIfReady()
        
        withAnimation(StarTheme.smoothAnimation) {
            testCompleted = true
        }
    }
    
    /// 直接选择 MBTI 类型
    func confirmDirectMBTI(_ type: MBTIType) {
        selectedMBTIType = type
        calculatedMBTI = type
        
        generateReportIfReady()
        
        withAnimation(StarTheme.smoothAnimation) {
            currentStep = .profileInfo
        }
    }
    
    /// 手动修正 MBTI（从测试结果页面）
    func overrideMBTI(_ type: MBTIType) {
        calculatedMBTI = type
        selectedMBTIType = type
        
        generateReportIfReady()
    }
    
    private func generateReportIfReady() {
        guard let zodiac = selectedZodiac, let mbti = selectedMBTIType else { return }
        generatedReport = PersonalityEngine.generateReport(zodiac: zodiac, mbti: mbti)
    }
    
    /// 继续到个人信息页面
    func goToProfileInfo() {
        testCompleted = false
        withAnimation(StarTheme.smoothAnimation) {
            currentStep = .profileInfo
        }
    }
    
    /// 完成个人信息，进入完成页面
    func completeProfileInfo() {
        withAnimation(StarTheme.smoothAnimation) {
            currentStep = .complete
        }
    }
    
    func completeOnboarding() {
        guard let zodiac = selectedZodiac,
              let mbti = selectedMBTIType ?? calculatedMBTI,
              let report = generatedReport else { return }
        
        let starLabel = report.starLabel
        
        var profile = UserProfile(
            zodiacSign: zodiac,
            mbtiType: mbti,
            nickname: nickname.isEmpty ? "\(zodiac.symbol) 探索者" : nickname,
            starLabel: starLabel
        )
        profile.starLabel = starLabel
        profile.gender = userGender
        profile.birthYear = userBirthYear
        
        UserDataManager.shared.saveProfile(profile)
        UserDataManager.shared.saveReport(report)
        
        let horoscope = HoroscopeEngine.generateDailyHoroscope(zodiac: zodiac, mbti: mbti)
        UserDataManager.shared.saveHoroscope(horoscope)
    }
    
    func goBack() {
        switch currentStep {
        case .zodiac:
            withAnimation(StarTheme.smoothAnimation) {
                currentStep = .inputMethod
            }
        case .mbtiTest:
            withAnimation(StarTheme.smoothAnimation) {
                currentStep = .zodiac
            }
        case .directSelect:
            withAnimation(StarTheme.smoothAnimation) {
                currentStep = .zodiac
            }
        case .profileInfo:
            withAnimation(StarTheme.smoothAnimation) {
                if inputMethod == .quiz {
                    currentStep = .mbtiTest
                    currentQuestionIndex = questions.count - 1
                } else {
                    currentStep = .directSelect
                }
            }
        case .complete:
            withAnimation(StarTheme.smoothAnimation) {
                currentStep = .profileInfo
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
        case .inputMethod: return inputMethod != nil
        case .zodiac: return selectedZodiac != nil
        case .mbtiTest: return mbtiAnswers[questions[currentQuestionIndex].id] != nil
        case .directSelect: return selectedMBTIType != nil
        case .profileInfo, .complete: return true
        }
    }
}
