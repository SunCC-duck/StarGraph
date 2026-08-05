import Foundation

/// 性格解读引擎：基于规则引擎+模板变量，生成星座×MBTI组合的性格报告
struct PersonalityEngine {
    
    /// 生成完整的性格解读报告
    static func generateReport(zodiac: ZodiacSign, mbti: MBTIType) -> PersonalityReport {
        let comboTag = "\(zodiac.symbol) \(zodiac.rawValue) · \(mbti.code)"
        let starLabel = generateStarLabel(zodiac: zodiac, mbti: mbti)
        let keywords = generateKeywords(zodiac: zodiac, mbti: mbti)
        let strengths = generateStrengths(zodiac: zodiac, mbti: mbti)
        let blindSpots = generateBlindSpots(zodiac: zodiac, mbti: mbti)
        let careers = generateCareerDirections(zodiac: zodiac, mbti: mbti)
        let social = generateSocialStyle(zodiac: zodiac, mbti: mbti)
        let elementAnalysis = generateElementAnalysis(zodiac: zodiac)
        let summary = generateOverallSummary(zodiac: zodiac, mbti: mbti, starLabel: starLabel)
        
        return PersonalityReport(
            comboTag: comboTag,
            starLabel: starLabel,
            keywords: keywords,
            strengths: strengths,
            blindSpots: blindSpots,
            careerDirections: careers,
            socialStyle: social,
            elementAnalysis: elementAnalysis,
            overallSummary: summary
        )
    }
    
    private static func generateStarLabel(zodiac: ZodiacSign, mbti: MBTIType) -> String {
        let eiPrefix = mbti.ei == .e ? "外向" : "内省"
        let snPrefix = mbti.sn == .n ? "洞察" : "务实"
        let tfPrefix = mbti.tf == .t ? "理性" : "感性"
        let jpSuffix = mbti.jp == .j ? "策划师" : "探索者"
        
        switch zodiac.element {
        case .fire: return "热血\(tfPrefix)\(jpSuffix)"
        case .earth: return "稳重\(snPrefix)\(jpSuffix)"
        case .air: return "灵动\(eiPrefix)\(jpSuffix)"
        case .water: return "深邃\(tfPrefix)\(jpSuffix)"
        }
    }
    
    private static func generateKeywords(zodiac: ZodiacSign, mbti: MBTIType) -> [String] {
        var keywords = zodiac.traits.prefix(3).map { $0 }
        switch mbti.ei {
        case .e: keywords.append("善于社交")
        case .i: keywords.append("独立思考")
        }
        switch mbti.sn {
        case .n: keywords.append("富有远见")
        case .s: keywords.append("关注细节")
        }
        switch mbti.tf {
        case .t: keywords.append("逻辑严谨")
        case .f: keywords.append("共情力强")
        }
        switch mbti.jp {
        case .j: keywords.append("规划力强")
        case .p: keywords.append("灵活应变")
        }
        return Array(keywords.prefix(7))
    }
    
    private static func generateStrengths(zodiac: ZodiacSign, mbti: MBTIType) -> [String] {
        var strengths: [String] = []
        switch zodiac {
        case .aries: strengths += ["天生的开拓者", "执行力超强"]
        case .taurus: strengths += ["极度可靠", "持久稳定"]
        case .gemini: strengths += ["信息处理极快", "多线程能力"]
        case .cancer: strengths += ["情感触觉敏锐", "保护欲强"]
        case .leo: strengths += ["天生的激励者", "创造力充沛"]
        case .virgo: strengths += ["精益求精", "规划周密"]
        case .libra: strengths += ["调和矛盾的高手", "审美在线"]
        case .scorpio: strengths += ["洞察力极强", "意志坚定"]
        case .sagittarius: strengths += ["视野开阔", "乐观积极"]
        case .capricorn: strengths += ["自律力超群", "目标感强"]
        case .aquarius: strengths += ["创新思维", "独立思考"]
        case .pisces: strengths += ["艺术感知力", "共情能力"]
        }
        if mbti.ei == .e { strengths.append("社交能量充沛") } else { strengths.append("深度思考力强") }
        if mbti.sn == .n { strengths.append("大局观出色") } else { strengths.append("落地能力强") }
        if mbti.tf == .t { strengths.append("决策理性客观") } else { strengths.append("人际关系敏锐") }
        return Array(strengths.prefix(5))
    }
    
    private static func generateBlindSpots(zodiac: ZodiacSign, mbti: MBTIType) -> [String] {
        var spots: [String] = []
        switch zodiac {
        case .aries: spots.append("可能过于急躁，缺少耐心")
        case .taurus: spots.append("有时过于固执，难以及时转向")
        case .gemini: spots.append("注意力容易分散，难以深耕")
        case .cancer: spots.append("情绪波动较大，容易内耗")
        case .leo: spots.append("可能需要更多外界认可")
        case .virgo: spots.append("容易陷入过度分析，行动延迟")
        case .libra: spots.append("选择困难，事事求平衡")
        case .scorpio: spots.append("有时过于戒备，信任门槛高")
        case .sagittarius: spots.append("直言不讳可能忽略他人感受")
        case .capricorn: spots.append("对自己和他人要求过高")
        case .aquarius: spots.append("情感表达可能显得疏离")
        case .pisces: spots.append("边界感较弱，容易牺牲自我")
        }
        if mbti.ei == .i { spots.append("社交场合可能消耗过快") }
        if mbti.sn == .n { spots.append("有时忽略现实细节") }
        if mbti.tf == .t { spots.append("可能被误解为冷漠") }
        if mbti.jp == .j { spots.append("应对突发变化时可能焦虑") }
        return Array(spots.prefix(4))
    }
    
    private static func generateCareerDirections(zodiac: ZodiacSign, mbti: MBTIType) -> [String] {
        let combo = "\(zodiac)\(mbti.code)"
        switch combo {
        case let c where c.contains("INTJ") || c.contains("ENTJ"): return ["战略咨询", "科技创业", "金融分析", "工程管理"]
        case let c where c.contains("INTP") || c.contains("ENTP"): return ["科学研究", "产品设计", "法律顾问", "创意写作"]
        case let c where c.contains("INFJ") || c.contains("ENFJ"): return ["心理咨询", "教育培训", "非营利组织", "人力资源管理"]
        case let c where c.contains("INFP") || c.contains("ENFP"): return ["艺术创作", "社交媒体", "品牌策划", "心理咨询"]
        case let c where c.contains("ISTJ") || c.contains("ESTJ"): return ["项目管理", "审计", "行政管理", "军事/警务"]
        case let c where c.contains("ISFJ") || c.contains("ESFJ"): return ["医疗服务", "客户关系", "行政助理", "社区服务"]
        case let c where c.contains("ISTP") || c.contains("ESTP"): return ["工程技术", "体育运动", "应急响应", "自由职业"]
        case let c where c.contains("ISFP") || c.contains("ESFP"): return ["时尚设计", "表演艺术", "旅游行业", "美容/健康"]
        default: return ["创意产业", "教育咨询", "科技行业", "社会服务"]
        }
    }
    
    private static func generateSocialStyle(zodiac: ZodiacSign, mbti: MBTIType) -> String {
        let zodiacStyle: String = {
            switch zodiac.element {
            case .fire: return "你在人群中像一团火焰，温暖而有感染力。你习惯主动发起对话，用热情点燃氛围。"
            case .earth: return "你的社交风格沉稳可靠，不喜欢浮夸的寒暄。你更享受小范围的深度交流，是朋友圈中那个值得信赖的倾听者。"
            case .air: return "你天生是社交场的宠儿，话题切换自如，思维跳跃灵动。你享受与人交流想法的过程，总能带来新鲜的视角。"
            case .water: return "你的社交细腻温柔，不追求数量而重质量。你能敏锐察觉到他人的情绪变化，是朋友心中最暖的避风港。"
            }
        }()
        let mbtiStyle: String = {
            if mbti.ei == .e && mbti.sn == .n { return "你喜爱思想碰撞的对话，讨厌肤浅的闲聊。" }
            if mbti.ei == .e && mbti.sn == .s { return "你擅长用具体事例和幽默感拉近距离，是氛围组担当。" }
            if mbti.ei == .i && mbti.sn == .n { return "你偏爱一对一深谈，话题往往围绕理念、未来和意义。" }
            if mbti.ei == .i && mbti.sn == .s { return "你虽不多话，但总能提供切实可行的建议，让人感到安心。" }
            return ""
        }()
        return "\(zodiacStyle)\n\n\(mbtiStyle)"
    }
    
    private static func generateElementAnalysis(zodiac: ZodiacSign) -> String {
        return "你所属的\(zodiac.element.rawValue)星座（\(zodiac.rawValue)），守护星为\(zodiac.rulingPlanet)。\(zodiac.element.description)。这奠定了你性格中\(zodiac.traits.prefix(2).joined(separator: "、"))的核心底色。"
    }
    
    private static func generateOverallSummary(zodiac: ZodiacSign, mbti: MBTIType, starLabel: String) -> String {
        return """
        你好，"\(starLabel)"。
        
        \(zodiac.symbol) \(zodiac.rawValue)赋予你\(zodiac.traits.prefix(2).joined(separator: "与"))的能量，而\(mbti.code)（\(mbti.name)）则塑造了你独特的思考与行为模式。
        
        星座与MBTI的交汇并非宿命的标注，而是自我觉察的起点。当我们理解了自己性格中的"惯性轨道"，就拥有了选择"换轨"的自由。
        
        你的「星格图谱」标签：\(starLabel)
        愿你以此为了解自己的第一束星光，在探索之路上，既欣赏自己的独特，也拥抱自己有待成长的部分。
        """
    }
}
