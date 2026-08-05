import Foundation

/// 性格解读引擎：基于规则引擎+模板变量，生成星座×MBTI组合的性格报告
struct PersonalityEngine {
    
    /// 生成完整的性格解读报告（包含V2.0高级内容）
    static func generateReport(zodiac: ZodiacSign, mbti: MBTIType, isPremium: Bool = false) -> PersonalityReport {
        let comboTag = "\(zodiac.symbol) \(zodiac.rawValue) · \(mbti.code)"
        let starLabel = generateStarLabel(zodiac: zodiac, mbti: mbti)
        let keywords = generateKeywords(zodiac: zodiac, mbti: mbti)
        let strengths = generateStrengths(zodiac: zodiac, mbti: mbti)
        let blindSpots = generateBlindSpots(zodiac: zodiac, mbti: mbti)
        let careers = generateCareerDirections(zodiac: zodiac, mbti: mbti)
        let social = generateSocialStyle(zodiac: zodiac, mbti: mbti)
        let elementAnalysis = generateElementAnalysis(zodiac: zodiac)
        let summary = generateOverallSummary(zodiac: zodiac, mbti: mbti, starLabel: starLabel)
        
        let extendedKeywords: [String]? = isPremium ? generatePremiumKeywords(zodiac: zodiac, mbti: mbti) : nil
        let extendedCareers: [String]? = isPremium ? generateExtendedCareers(zodiac: zodiac, mbti: mbti) : nil
        let sceneAdvice: SceneAdvice? = isPremium ? generatePremiumContent(zodiac: zodiac, mbti: mbti) : nil
        
        return PersonalityReport(
            comboTag: comboTag,
            starLabel: starLabel,
            keywords: keywords,
            strengths: strengths,
            blindSpots: blindSpots,
            careerDirections: careers,
            socialStyle: social,
            elementAnalysis: elementAnalysis,
            overallSummary: summary,
            isPremium: isPremium,
            aiGeneratedContent: [:],
            extendedKeywords: extendedKeywords,
            extendedCareers: extendedCareers,
            sceneAdvice: sceneAdvice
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
    
    /// V2.0: 生成高级版关键词（8个）
    private static func generatePremiumKeywords(zodiac: ZodiacSign, mbti: MBTIType) -> [String] {
        var keywords = generateKeywords(zodiac: zodiac, mbti: mbti)
        // 额外添加星座特有的深度关键词
        switch zodiac {
        case .aries: keywords.append("开拓精神")
        case .taurus: keywords.append("持久耐力")
        case .gemini: keywords.append("信息整合")
        case .cancer: keywords.append("情感滋养")
        case .leo: keywords.append("舞台魅力")
        case .virgo: keywords.append("系统思维")
        case .libra: keywords.append("平衡艺术")
        case .scorpio: keywords.append("蜕变力量")
        case .sagittarius: keywords.append("哲学视野")
        case .capricorn: keywords.append("长期主义")
        case .aquarius: keywords.append("前瞻创新")
        case .pisces: keywords.append("灵性直觉")
        }
        return Array(keywords.prefix(8))
    }
    
    /// V2.0: 生成扩展版职业方向（8个）
    private static func generateExtendedCareers(zodiac: ZodiacSign, mbti: MBTIType) -> [String] {
        let base = generateCareerDirections(zodiac: zodiac, mbti: mbti)
        let extra: [String]
        switch zodiac.element {
        case .fire: extra = ["创业导师", "演讲/培训", "品牌营销", "户外探险领队"]
        case .earth: extra = ["投资理财", "农业/生态", "高级技工", "供应链管理"]
        case .air: extra = ["媒体传播", "数据分析", "外交/公关", "高等教育"]
        case .water: extra = ["文学创作", "医疗护理", "公益事业", "灵性疗愈"]
        }
        return base + extra
    }
    
    /// V2.0: 生成高级场景建议（职场、恋爱、社交）
    static func generatePremiumContent(zodiac: ZodiacSign, mbti: MBTIType) -> SceneAdvice {
        let workplace: String = {
            let zodiacStyle: String
            switch zodiac.element {
            case .fire: zodiacStyle = "你天生具有领导气质和开拓精神，在职场中适合承担需要快速决策和推动力的角色。不要害怕成为团队的引擎，但要学会倾听那些步调不同的人——他们的意见往往是你盲区的补全。你的热情有时会让人觉得强势，适时用幽默和亲和力调和，会让你的影响力加倍。"
            case .earth: zodiacStyle = "你的职场风格是稳重而深耕的，不追求一时的光芒，而是用持续的产出赢得信任。你适合需要耐心和细致的工作环境，但也要警惕过于保守导致的停滞。试着每隔一段时间跳出舒适区，接受一个新的挑战或学习一项跨界技能，这会让你的职业道路更加宽广。"
            case .air: zodiacStyle = "你在职场中是天然的联结者和创想家，擅长跨部门协作和头脑风暴。你的灵活思维让你在变化中游刃有余，但要注意把好想法落地为可执行的方案。找一个能帮你把关细节的搭档，会让你的才华真正转化为成果。你的沟通天赋是稀缺资源，善用它来搭建桥梁而非仅仅展示自己。"
            case .water: zodiacStyle = "你在职场中如同润滑剂，能敏锐感知团队氛围并适时调节。你适合需要共情力和洞察力的岗位，如人文关怀、创意策划等领域。但要小心不要因为过度共情而背负太多他人的情绪负担，学会设立情感边界才能走得更远。你的直觉是你最宝贵的职场导航仪，相信它。"
            }
            let mbtiStyle: String
            if mbti.jp == .j { mbtiStyle = "同时，你的规划倾向让你善于制定清晰的职业路径，但也需要偶尔接受计划之外的机会。" }
            else { mbtiStyle = "同时，你的灵活特质让你善于抓住突发的机遇，但偶尔也需要为目标设定明确的里程碑。" }
            return zodiacStyle + "\n\n" + mbtiStyle
        }()
        
        let love: String = {
            let zodiacStyle: String
            switch zodiac.element {
            case .fire: zodiacStyle = "在恋爱中你热情似火，追求充满激情和新鲜感的关系。你喜欢主动出击，但也需要学会在热恋期过后经营平淡中的温度。真正适合你的人，是那个能欣赏你的光芒，同时又能在你疲惫时给你一个安静港湾的人。试着放慢节奏，享受那些不需要刻意制造高潮的日常瞬间。"
            case .earth: zodiacStyle = "你的爱情观是务实而深沉的，不追求浪漫的花招，而是用行动默默守护。你是一个值得托付终身的伴侣，但有时你的慢热会被误解为不够在意。不妨偶尔为对方准备一个小惊喜，用你擅长的方式——比如一顿精心准备的晚餐，来表达你的深情。安全感是你最大的爱情货币。"
            case .air: zodiacStyle = "你在恋爱中最看重的是精神层面的共鸣和有趣的对话。你需要一个能跟上你思维跳跃的伴侣，一个愿意和你探讨人生也在深夜聊无厘头话题的人。但也要记住，爱情不止是思想的碰撞，还需要肢体和情感上实实在在的靠近。偶尔放下逻辑，安心感受当下的温存。"
            case .water: zodiacStyle = "你的爱情像深海一样浓烈而细腻，你能感知到伴侣每一个微小的情绪变化。你渴望灵魂深处的连接，但也容易在关系中失去自我边界。请记住：真正的亲密不是融合，而是两个完整的人在靠近。给自己留出自我滋养的空间，你的爱会因此更有力量。"
            }
            let mbtiStyle: String
            if mbti.tf == .f { mbtiStyle = "你以情感优先的处事方式让你在恋爱中特别温柔体贴，对方能从你的每一个小举动中感受到被爱。" }
            else { mbtiStyle = "你理性的思维方式让你在感情中保持清醒，但别忘了，有时候对方需要的不是解决方案，而是一个温暖的拥抱。" }
            return zodiacStyle + "\n\n" + mbtiStyle
        }()
        
        let social: String = {
            let zodiacStyle: String
            switch zodiac.element {
            case .fire: zodiacStyle = "你在社交场合是天然的焦点，你的热情和感染力能够迅速点燃气氛。朋友们喜欢你带来的能量和勇气，你总是那个说「走，我们去试试」的人。不过也要注意，不是每个人都和你的节奏一样快，给内向的朋友一些安静交流的空间，会让你的社交圈更加多元和深厚。"
            case .earth: zodiacStyle = "你的社交方式是小而精的，你不追求广泛的社交网络，而是用心维护几个知心好友。你是朋友心中最可靠的靠山，他们知道在需要帮助时你一定会出现。但也不要完全拒绝新人进入你的世界，偶尔开放自己的圈子，可能会有意想不到的收获。"
            case .air: zodiacStyle = "你的社交网络像一张不断扩张的思维地图，你喜欢结识不同领域、不同背景的人。你的魅力在于你能和任何人聊起来，让每个人都觉得被理解。但要注意的是，广度有时会牺牲深度——记得在那些真正重要的人身上多花时间，建立几个可以袒露脆弱的深度关系。"
            case .water: zodiacStyle = "你在社交中像一个温柔的情感雷达，能在人群中找到那个最需要关注的人。你不追求成为焦点，但你的存在本身就是一种安抚。不过要保护好自己的能量，不要成为所有人的「情绪树洞」而忽略了自己的需求。选择性地付出，你的温柔才不会被消耗殆尽。"
            }
            let mbtiStyle: String
            if mbti.ei == .e { mbtiStyle = "你外向的天性让社交对你来说是一种充电而非消耗，尽情享受人群中的每一刻吧。" }
            else { mbtiStyle = "你内向的天性意味着你需要精选社交场合，选择那些让你感到舒适和有意义的小圈子接触。" }
            return zodiacStyle + "\n\n" + mbtiStyle
        }()
        
        return SceneAdvice(workplace: workplace, love: love, social: social)
    }
}
