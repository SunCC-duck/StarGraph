import Foundation

/// 每日运势引擎：基于规则引擎生成个性化运势卡片

struct DailyOverview: Codable {
    var dayName: String
    var rating: Int
    var shortTip: String
}

struct HoroscopeEngine {
    
    static func generateDailyHoroscope(zodiac: ZodiacSign, mbti: MBTIType, date: Date = Date()) -> DailyHoroscope {
        let seed = dailySeed(zodiac: zodiac, date: date)
        let overall = pseudoRandomRating(seed: seed, range: 2...5)
        let loveBase = pseudoRandomRating(seed: seed + 1, range: 1...5)
        let careerBase = pseudoRandomRating(seed: seed + 2, range: 1...5)
        let wealthBase = pseudoRandomRating(seed: seed + 3, range: 1...5)
        let healthBase = pseudoRandomRating(seed: seed + 4, range: 1...5)
        let love = adjustByMbti(rating: loveBase, mbti: mbti, dimension: .tf)
        let career = adjustByMbti(rating: careerBase, mbti: mbti, dimension: .jp)
        let luckyColor = luckyColors[seed % luckyColors.count]
        let luckyNumber = (seed % 9) + 1
        let (good, avoid) = generateAdvice(zodiac: zodiac, mbti: mbti, seed: seed)
        let motto = generateDailyMotto(zodiac: zodiac, mbti: mbti, seed: seed, overall: overall)
        let description = generateDescription(zodiac: zodiac, mbti: mbti, overall: overall)
        return DailyHoroscope(date: date, overallRating: overall, loveRating: love, careerRating: career, wealthRating: wealthBase, healthRating: healthBase, luckyColor: luckyColor, luckyNumber: luckyNumber, goodThings: good, avoidThings: avoid, dailyMotto: motto, description: description)
    }
    
    private static func dailySeed(zodiac: ZodiacSign, date: Date) -> Int {
        let calendar = Calendar.current
        let dayOfYear = calendar.ordinality(of: .day, in: .year, for: date) ?? 1
        let zodiacIndex = ZodiacSign.allCases.firstIndex(of: zodiac) ?? 0
        return (dayOfYear * 7 + zodiacIndex * 13 + 42)
    }
    
    private static func pseudoRandomRating(seed: Int, range: ClosedRange<Int>) -> Int {
        var x = seed & 0x7FFFFFFF
        x = ((x * 1103515245) + 12345) & 0x7FFFFFFF
        let normalized = Double(x) / Double(0x7FFFFFFF)
        let raw = Int(normalized * Double(range.upperBound - range.lowerBound + 1)) + range.lowerBound
        return min(max(raw, range.lowerBound), range.upperBound)
    }
    
    private static func adjustByMbti(rating: Int, mbti: MBTIType, dimension: AdjustmentDimension) -> Int {
        switch dimension {
        case .tf: return mbti.tf == .f ? min(rating + 1, 5) : rating
        case .jp: return mbti.jp == .j ? min(rating + 1, 5) : rating
        }
    }
    
    enum AdjustmentDimension { case tf, jp }
    
    static let luckyColors = ["薰衣草紫", "深海蓝", "玫瑰金", "翡翠绿", "落日橙", "月光银", "珊瑚粉", "星空靛", "琥珀黄", "薄荷青", "珍珠白", "酒红"]
    
    private static func generateAdvice(zodiac: ZodiacSign, mbti: MBTIType, seed: Int) -> (good: [String], avoid: [String]) {
        let goodPool: [String] = {
            var base = ["读一本好书", "给朋友发条问候", "整理工作桌面", "尝试一道新菜", "去公园散步", "学习一个新技能", "整理照片回忆", "听一首老歌", "写日记反思"]
            if mbti.ei == .e { base += ["约朋友喝杯咖啡", "参加一个线下活动"] }
            if mbti.ei == .i { base += ["独自看一部电影", "给自己一段独处时光"] }
            if mbti.sn == .n { base += ["记录一个灵感想法", "规划未来三个月目标"] }
            if mbti.jp == .p { base += ["来一场说走就走的小旅行", "换个新发型"] }
            return base
        }()
        let avoidPool = ["冲动消费", "过度内耗", "与他人比较", "拖延重要决策", "熬夜追剧", "吃太多甜食", "翻旧账", "对自己的严苛批判"]
        let g1 = goodPool[seed % goodPool.count]
        let g2 = goodPool[(seed + 3) % goodPool.count]
        let a1 = avoidPool[(seed + 1) % avoidPool.count]
        let a2 = avoidPool[(seed + 4) % avoidPool.count]
        return (good: [g1, g2], avoid: [a1, a2])
    }
    
    private static func generateDailyMotto(zodiac: ZodiacSign, mbti: MBTIType, seed: Int, overall: Int) -> String {
        if overall >= 4 {
            let pool = ["星光不负赶路人，今天的你格外闪耀 ✨", "宇宙在你这边，大胆去做吧！", "你的能量正在峰值，抓住这个好时机", "好运正在向你靠近，记得微笑迎接"]
            return pool[seed % pool.count]
        } else if overall >= 3 {
            let pool = ["平凡的一天也有小确幸，留心发现", "按自己的节奏来，不必着急", "保持平和的心态，一切都会水到渠成", "也许今天不会有大惊喜，但一定有小温暖"]
            return pool[seed % pool.count]
        } else {
            let pool = ["今天的低潮是为了明天更好的起跳", "累了就休息，这不是退缩，是积蓄", "阴天也有云朵的温柔，照顾好自己", "不是每天都要满分，及格就很好"]
            return pool[seed % pool.count]
        }
    }
    
    private static func generateDescription(zodiac: ZodiacSign, mbti: MBTIType, overall: Int) -> String {
        let prefix: String = {
            switch overall {
            case 5: return "今日整体运势极佳，\(zodiac.symbol) \(zodiac.rawValue)的能量与你的\(mbti.code)特质完美契合。"
            case 4: return "今天运势不错，各方面都有良好的表现。"
            case 3: return "今日运势平稳，适合按部就班地推进事务。"
            case 2: return "今天可能需要多一些耐心，运势稍有起伏。"
            default: return "今天宜放慢节奏，多给自己一些空间和温柔。"
            }
        }()
        let tip: String = {
            switch mbti.code {
            case "INTJ": return "建议今天适当放下计划，接受一些预料之外的变化。"
            case "INTP": return "不妨把思考中的某个想法付诸实践，哪怕只是一小步。"
            case "ENTJ": return "今天适合审视大局，但别忘了关心身边人的感受。"
            case "ENTP": return "灵感纷至沓来，记得筛选出最重要的那一个专注执行。"
            case "INFJ": return "信任你的直觉，它今天特别灵敏。"
            case "INFP": return "做一件让自己开心的小事，灵感会在放松时降临。"
            case "ENFJ": return "今天你特别有感染力，不妨主动带动身边的人。"
            case "ENFP": return "保持开放的心态，今天可能有意外的美好邂逅。"
            case "ISTJ": return "按清单完成今天的任务，你会很有成就感。"
            case "ISFJ": return "为在乎的人做一件小事，温暖会回流。"
            case "ESTJ": return "效率是你的名片，今天适合处理积压的任务。"
            case "ESFJ": return "今天很适合联络亲朋好友，你的关心会被珍惜。"
            case "ISTP": return "用行动而非言语表达自己，今天格外有效。"
            case "ISFP": return "用你的方式记录今天的感受，它值得被记住。"
            case "ESTP": return "今天适合走出舒适区，尝试一些新鲜事。"
            case "ESFP": return "做你自己就是最好的表演，享受聚光灯吧。"
            default: return "跟随内心的声音，做当下最想做的事。"
            }
        }()
        return "\(prefix)\n\n\(tip)"
    }
    
    /// 生成一周运势趋势（7天概览）
    static func generateWeeklyTrend(zodiac: ZodiacSign, baseDate: Date = Date()) -> [DailyOverview] {
        let calendar = Calendar.current
        let dayNames = ["周一", "周二", "周三", "周四", "周五", "周六", "周日"]
        
        // 根据星座元素确定峰值日
        let peakDayIndex: Int
        switch zodiac.element {
        case .fire: peakDayIndex = 1    // 周二
        case .earth: peakDayIndex = 3   // 周四
        case .air: peakDayIndex = 5     // 周六
        case .water: peakDayIndex = 0   // 周一
        }
        
        // 计算周一的日期
        var components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: baseDate)
        components.weekday = 2 // 周一
        let mondayDate = calendar.date(from: components) ?? baseDate
        
        let tipPools: [[String]] = [
            ["适合开启新计划", "直觉敏锐的一天", "能量充沛的好日子", "宜社交宜出门", "适合深度思考"],
            ["沟通运在线", "财运小有惊喜", "适合团队协作", "灵感源源不断", "宜整理收纳"],
            ["注意情绪调节", "适合处理琐事", "今日宜静不宜动", "关注身体健康", "避免冲动决策"],
        ]
        
        var results: [DailyOverview] = []
        for i in 0..<7 {
            let daySeed = i * 7 + peakDayIndex * 13 + 42
            
            var rating: Int
            if i == peakDayIndex {
                rating = 5
            } else if i == (peakDayIndex + 3) % 7 || i == (peakDayIndex + 4) % 7 {
                rating = max(1, 5 - abs(i - peakDayIndex))
            } else {
                let baseRating = max(1, 4 - abs(i - peakDayIndex) / 2)
                rating = baseRating
            }
            // 为周末两天稍微调高评分
            if i >= 5 && rating < 3 { rating = 3 }
            
            let poolIndex: Int
            if rating >= 4 { poolIndex = 0 }
            else if rating >= 3 { poolIndex = 1 }
            else { poolIndex = 2 }
            let tip = tipPools[poolIndex][(daySeed + i) % tipPools[poolIndex].count]
            
            results.append(DailyOverview(dayName: dayNames[i], rating: rating, shortTip: tip))
        }
        return results
    }
}
