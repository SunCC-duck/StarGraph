import SwiftUI
import Combine

/// 首页 ViewModel：管理每日运势与快捷入口
class HomeViewModel: ObservableObject {
    
    @Published var dailyHoroscope: DailyHoroscope?
    @Published var isLoading: Bool = false
    @Published var refreshMessage: String = ""
    
    private let dataManager = UserDataManager.shared
    
    var userProfile: UserProfile? { dataManager.userProfile }
    var personalityReport: PersonalityReport? { dataManager.personalityReport }
    
    init() {
        loadHoroscope()
    }
    
    func loadHoroscope() {
        // 优先加载缓存的今日运势
        if let cached = dataManager.loadHoroscope() {
            dailyHoroscope = cached
            return
        }
        
        // 生成新的运势
        generateHoroscope()
    }
    
    func refreshHoroscope() {
        withAnimation(StarTheme.smoothAnimation) {
            isLoading = true
        }
        
        // 模拟轻微延迟，带来仪式感
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
            self?.generateHoroscope()
            withAnimation(StarTheme.smoothAnimation) {
                self?.isLoading = false
            }
            self?.showRefreshMessage()
        }
    }
    
    private func generateHoroscope() {
        guard let zodiac = userProfile?.zodiacSign,
              let mbti = userProfile?.mbtiType else { return }
        
        let horoscope = HoroscopeEngine.generateDailyHoroscope(zodiac: zodiac, mbti: mbti)
        dailyHoroscope = horoscope
        dataManager.saveHoroscope(horoscope)
    }
    
    private func showRefreshMessage() {
        let messages = [
            "星光已为你重新排列 ✨",
            "今日运势已更新 🌟",
            "宇宙的讯息已送达 💫",
            "好运正在加载中... 🌙"
        ]
        refreshMessage = messages.randomElement() ?? "运势已更新"
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            withAnimation { self?.refreshMessage = "" }
        }
    }
    
    // MARK: - 运势星级
    func starRating(for score: Int) -> String {
        String(repeating: "⭐", count: score)
    }
    
    // MARK: - 日期格式化
    var todayString: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "MM月dd日 EEEE"
        return formatter.string(from: Date())
    }
    
    // MARK: - 问候语
    var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 6..<12: return "早安"
        case 12..<14: return "午安"
        case 14..<18: return "下午好"
        case 18..<22: return "晚上好"
        default: return "夜深了"
        }
    }
}
