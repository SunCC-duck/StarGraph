import Foundation
import SwiftUI

/// 用户数据管理器：使用UserDefaults进行本地持久化（MVP版）
class UserDataManager: ObservableObject {
    static let shared = UserDataManager()
    
    private let defaults = UserDefaults.standard
    private let profileKey = "user_profile"
    private let reportsKey = "personality_reports"
    private let horoscopeKey = "daily_horoscope"
    private let matchesKey = "match_history"
    
    @Published var userProfile: UserProfile?
    @Published var personalityReport: PersonalityReport?
    @Published var dailyHoroscope: DailyHoroscope?
    @Published var matchHistory: [MatchResult] = []
    
    private init() { loadAll() }
    
    func saveProfile(_ profile: UserProfile) {
        userProfile = profile
        if let data = try? JSONEncoder().encode(profile) { defaults.set(data, forKey: profileKey) }
    }
    
    func loadProfile() -> UserProfile? {
        guard let data = defaults.data(forKey: profileKey) else { return nil }
        return try? JSONDecoder().decode(UserProfile.self, from: data)
    }
    
    func saveReport(_ report: PersonalityReport) {
        personalityReport = report
        if let data = try? JSONEncoder().encode(report) { defaults.set(data, forKey: reportsKey) }
    }
    
    func saveHoroscope(_ horoscope: DailyHoroscope) {
        dailyHoroscope = horoscope
        if let data = try? JSONEncoder().encode(horoscope) { defaults.set(data, forKey: horoscopeKey) }
    }
    
    func loadHoroscope() -> DailyHoroscope? {
        guard let data = defaults.data(forKey: horoscopeKey) else { return nil }
        let horoscope = try? JSONDecoder().decode(DailyHoroscope.self, from: data)
        if let h = horoscope, Calendar.current.isDate(h.date, inSameDayAs: Date()) { return h }
        return nil
    }
    
    func saveMatch(_ match: MatchResult) {
        matchHistory.insert(match, at: 0)
        if let data = try? JSONEncoder().encode(matchHistory) { defaults.set(data, forKey: matchesKey) }
    }
    
    func loadMatches() -> [MatchResult] {
        guard let data = defaults.data(forKey: matchesKey) else { return [] }
        return (try? JSONDecoder().decode([MatchResult].self, from: data)) ?? []
    }
    
    private func loadAll() {
        userProfile = loadProfile()
        if let data = defaults.data(forKey: reportsKey) { personalityReport = try? JSONDecoder().decode(PersonalityReport.self, from: data) }
        dailyHoroscope = loadHoroscope()
        matchHistory = loadMatches()
    }
    
    func resetAll() {
        userProfile = nil; personalityReport = nil; dailyHoroscope = nil; matchHistory = []
        defaults.removeObject(forKey: profileKey)
        defaults.removeObject(forKey: reportsKey)
        defaults.removeObject(forKey: horoscopeKey)
        defaults.removeObject(forKey: matchesKey)
    }
}
