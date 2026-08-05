import Foundation

enum Element: String, Codable {
    case fire = "火象"
    case earth = "土象"
    case air = "风象"
    case water = "水象"
    
    var description: String {
        switch self {
        case .fire: return "热情奔放，充满行动力与创造力"
        case .earth: return "脚踏实地，务实稳健，注重实际"
        case .air: return "思维活跃，善于沟通与思辨"
        case .water: return "情感丰富，直觉敏锐，内心深邃"
        }
    }
    
    var color: String {
        switch self {
        case .fire: return "red"
        case .earth: return "green"
        case .air: return "yellow"
        case .water: return "blue"
        }
    }
}

enum ZodiacSign: String, CaseIterable, Codable {
    case aries = "白羊座"
    case taurus = "金牛座"
    case gemini = "双子座"
    case cancer = "巨蟹座"
    case leo = "狮子座"
    case virgo = "处女座"
    case libra = "天秤座"
    case scorpio = "天蝎座"
    case sagittarius = "射手座"
    case capricorn = "摩羯座"
    case aquarius = "水瓶座"
    case pisces = "双鱼座"
    
    var symbol: String {
        switch self {
        case .aries: return "♈"
        case .taurus: return "♉"
        case .gemini: return "♊"
        case .cancer: return "♋"
        case .leo: return "♌"
        case .virgo: return "♍"
        case .libra: return "♎"
        case .scorpio: return "♏"
        case .sagittarius: return "♐"
        case .capricorn: return "♑"
        case .aquarius: return "♒"
        case .pisces: return "♓"
        }
    }
    
    var element: Element {
        switch self {
        case .aries, .leo, .sagittarius: return .fire
        case .taurus, .virgo, .capricorn: return .earth
        case .gemini, .libra, .aquarius: return .air
        case .cancer, .scorpio, .pisces: return .water
        }
    }
    
    var dateRange: String {
        switch self {
        case .aries: return "3月21日 - 4月19日"
        case .taurus: return "4月20日 - 5月20日"
        case .gemini: return "5月21日 - 6月21日"
        case .cancer: return "6月22日 - 7月22日"
        case .leo: return "7月23日 - 8月22日"
        case .virgo: return "8月23日 - 9月22日"
        case .libra: return "9月23日 - 10月23日"
        case .scorpio: return "10月24日 - 11月22日"
        case .sagittarius: return "11月23日 - 12月21日"
        case .capricorn: return "12月22日 - 1月19日"
        case .aquarius: return "1月20日 - 2月18日"
        case .pisces: return "2月19日 - 3月20日"
        }
    }
    
    var rulingPlanet: String {
        switch self {
        case .aries: return "火星"
        case .taurus: return "金星"
        case .gemini: return "水星"
        case .cancer: return "月亮"
        case .leo: return "太阳"
        case .virgo: return "水星"
        case .libra: return "金星"
        case .scorpio: return "冥王星"
        case .sagittarius: return "木星"
        case .capricorn: return "土星"
        case .aquarius: return "天王星"
        case .pisces: return "海王星"
        }
    }
    
    var traits: [String] {
        switch self {
        case .aries: return ["勇敢", "热情", "冲动", "领导力", "直率"]
        case .taurus: return ["稳重", "务实", "固执", "忠诚", "耐心"]
        case .gemini: return ["机智", "好奇", "多变", "善于沟通", "灵活"]
        case .cancer: return ["敏感", "温柔", "怀旧", "保护欲强", "直觉敏锐"]
        case .leo: return ["自信", "慷慨", "骄傲", "创造力", "热情"]
        case .virgo: return ["细心", "理性", "完美主义", "务实", "勤奋"]
        case .libra: return ["优雅", "公正", "犹豫", "社交达人", "追求和谐"]
        case .scorpio: return ["深沉", "执着", "神秘", "洞察力强", "激情"]
        case .sagittarius: return ["乐观", "自由", "冒险", "直率", "哲学思辨"]
        case .capricorn: return ["自律", "务实", "坚韧", "野心", "责任感"]
        case .aquarius: return ["独立", "创新", "理性", "人道主义", "独特"]
        case .pisces: return ["浪漫", "敏感", "富有想象力", "共情力强", "艺术气质"]
        }
    }
    
    static func fromBirthDate(month: Int, day: Int) -> ZodiacSign? {
        switch (month, day) {
        case (3, 21...31), (4, 1...19): return .aries
        case (4, 20...30), (5, 1...20): return .taurus
        case (5, 21...31), (6, 1...21): return .gemini
        case (6, 22...30), (7, 1...22): return .cancer
        case (7, 23...31), (8, 1...22): return .leo
        case (8, 23...31), (9, 1...22): return .virgo
        case (9, 23...30), (10, 1...23): return .libra
        case (10, 24...31), (11, 1...22): return .scorpio
        case (11, 23...30), (12, 1...21): return .sagittarius
        case (12, 22...31), (1, 1...19): return .capricorn
        case (1, 20...31), (2, 1...18): return .aquarius
        case (2, 19...29), (3, 1...20): return .pisces
        default: return nil
        }
    }
}
