import UIKit

/// 分享服务：生成社交分享海报 (1080x1080)
struct ShareService {
    
    private static let posterSize = CGSize(width: 1080, height: 1080)
    
    // MARK: - 性格名片海报
    static func generatePersonalityCard(profile: UserProfile, report: PersonalityReport) -> UIImage {
        let size = posterSize
        let renderer = UIGraphicsImageRenderer(size: size)
        
        return renderer.image { ctx in
            let context = ctx.cgContext
            
            // 背景：深色渐变
            let colors = [
                UIColor(red: 0.059, green: 0.047, blue: 0.161, alpha: 1.0),   // deepNavy
                UIColor(red: 0.102, green: 0.063, blue: 0.235, alpha: 1.0),   // deepPurple
                UIColor(red: 0.118, green: 0.106, blue: 0.294, alpha: 1.0)    // midnightBlue
            ]
            let colorSpace = CGColorSpaceCreateDeviceRGB()
            let gradient = CGGradient(colorsSpace: colorSpace, colors: colors as CFArray, locations: [0, 0.5, 1.0])!
            context.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: size.width, y: size.height), options: [])
            
            // 装饰圆环
            drawCircleGlow(context: context, center: CGPoint(x: 200, y: 200), radius: 300, color: UIColor(red: 0.424, green: 0.239, blue: 0.988, alpha: 0.05))
            drawCircleGlow(context: context, center: CGPoint(x: 880, y: 800), radius: 250, color: UIColor(red: 0.961, green: 0.827, blue: 0.420, alpha: 0.04))
            
            let centerX = size.width / 2
            
            // ------- 星座符号 (大号emoji) -------
            let symbolAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 120),
                .foregroundColor: UIColor.white
            ]
            let symbolStr = NSAttributedString(string: profile.zodiacSign.symbol, attributes: symbolAttrs)
            let symbolSize = symbolStr.size()
            symbolStr.draw(at: CGPoint(x: centerX - symbolSize.width / 2, y: 80))
            
            // ------- MBTI 类型 (大字) -------
            let mbtiAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 80, weight: .bold),
                .foregroundColor: UIColor(red: 0.961, green: 0.827, blue: 0.420, alpha: 1.0)
            ]
            let mbtiStr = NSAttributedString(string: profile.mbtiType.code, attributes: mbtiAttrs)
            let mbtiSize = mbtiStr.size()
            mbtiStr.draw(at: CGPoint(x: centerX - mbtiSize.width / 2, y: 230))
            
            // ------- 类型名称 -------
            let nameAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 32, weight: .medium),
                .foregroundColor: UIColor(red: 0.424, green: 0.239, blue: 0.988, alpha: 1.0)
            ]
            let nameStr = NSAttributedString(string: profile.mbtiType.name, attributes: nameAttrs)
            let nameSize = nameStr.size()
            nameStr.draw(at: CGPoint(x: centerX - nameSize.width / 2, y: 330))
            
            // ------- 星格标签 -------
            if !report.starLabel.isEmpty {
                let labelAttrs: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 44, weight: .bold),
                    .foregroundColor: UIColor(red: 0.961, green: 0.827, blue: 0.420, alpha: 1.0)
                ]
                let labelStr = NSAttributedString(string: report.starLabel, attributes: labelAttrs)
                let labelSize = labelStr.size()
                
                // 标签背景
                let bgRect = CGRect(x: centerX - labelSize.width / 2 - 30, y: 400, width: labelSize.width + 60, height: 60)
                let bgPath = UIBezierPath(roundedRect: bgRect, cornerRadius: 15)
                UIColor(red: 0.961, green: 0.827, blue: 0.420, alpha: 0.12).setFill()
                bgPath.fill()
                
                labelStr.draw(at: CGPoint(x: centerX - labelSize.width / 2, y: 410))
            }
            
            // ------- 关键词 -------
            var yPos: CGFloat = 500
            let keywordAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 24, weight: .medium),
                .foregroundColor: UIColor.white.withAlphaComponent(0.7)
            ]
            
            for keyword in report.keywords.prefix(4) {
                let kwStr = NSAttributedString(string: keyword, attributes: keywordAttrs)
                let kwSize = kwStr.size()
                let kwBgRect = CGRect(x: centerX - kwSize.width / 2 - 20, y: yPos, width: kwSize.width + 40, height: 44)
                let kwPath = UIBezierPath(roundedRect: kwBgRect, cornerRadius: 22)
                UIColor.white.withAlphaComponent(0.08).setFill()
                kwPath.fill()
                kwStr.draw(at: CGPoint(x: centerX - kwSize.width / 2, y: yPos + 8))
                yPos += 56
            }
            
            // ------- 星座信息 -------
            yPos += 20
            let infoAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 22),
                .foregroundColor: UIColor.white.withAlphaComponent(0.5)
            ]
            let infoStr = NSAttributedString(string: "\(profile.zodiacSign.rawValue) · \(profile.zodiacSign.element.rawValue) · 守护星: \(profile.zodiacSign.rulingPlanet)", attributes: infoAttrs)
            let infoSize = infoStr.size()
            infoStr.draw(at: CGPoint(x: centerX - infoSize.width / 2, y: yPos))
            
            // ------- 分隔线 -------
            yPos += 60
            let lineY = yPos
            context.setStrokeColor(UIColor.white.withAlphaComponent(0.15).cgColor)
            context.setLineWidth(1)
            context.move(to: CGPoint(x: 120, y: lineY))
            context.addLine(to: CGPoint(x: size.width - 120, y: lineY))
            context.strokePath()
            
            // ------- 水印 -------
            yPos += 30
            let watermarkAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 22, weight: .medium),
                .foregroundColor: UIColor(red: 0.961, green: 0.827, blue: 0.420, alpha: 0.4)
            ]
            let watermarkStr = NSAttributedString(string: "via 星格图谱", attributes: watermarkAttrs)
            let watermarkSize = watermarkStr.size()
            watermarkStr.draw(at: CGPoint(x: centerX - watermarkSize.width / 2, y: yPos + 80))
            
            // ------- 底部装饰 -------
            let bottomDecoAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 20),
                .foregroundColor: UIColor.white.withAlphaComponent(0.25)
            ]
            let bottomStr = NSAttributedString(string: "与星辰对话，与自我相遇", attributes: bottomDecoAttrs)
            let bottomSize = bottomStr.size()
            bottomStr.draw(at: CGPoint(x: centerX - bottomSize.width / 2, y: yPos + 130))
        }
    }
    
    // MARK: - 匹配结果海报
    static func generateMatchPoster(user: UserProfile, result: MatchResult) -> UIImage {
        let size = posterSize
        let renderer = UIGraphicsImageRenderer(size: size)
        
        return renderer.image { ctx in
            let context = ctx.cgContext
            
            // 背景渐变
            let colors = [
                UIColor(red: 0.059, green: 0.047, blue: 0.161, alpha: 1.0),
                UIColor(red: 0.161, green: 0.063, blue: 0.176, alpha: 1.0),
                UIColor(red: 0.118, green: 0.106, blue: 0.294, alpha: 1.0)
            ]
            let colorSpace = CGColorSpaceCreateDeviceRGB()
            let gradient = CGGradient(colorsSpace: colorSpace, colors: colors as CFArray, locations: [0, 0.5, 1.0])!
            context.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: size.width, y: size.height), options: [])
            
            let centerX = size.width / 2
            let gold = UIColor(red: 0.961, green: 0.827, blue: 0.420, alpha: 1.0)
            
            // ------- 两个星座符号 -------
            let symbolAttrs1: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 100),
                .foregroundColor: UIColor.white
            ]
            let sym1 = NSAttributedString(string: user.zodiacSign.symbol, attributes: symbolAttrs1)
            let sym1Size = sym1.size()
            sym1.draw(at: CGPoint(x: centerX - 200 - sym1Size.width / 2, y: 140))
            
            let sym2 = NSAttributedString(string: result.targetZodiac.symbol, attributes: symbolAttrs1)
            let sym2Size = sym2.size()
            sym2.draw(at: CGPoint(x: centerX + 200 - sym2Size.width / 2, y: 140))
            
            // ------- 星座名称 -------
            let nameAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 32, weight: .medium),
                .foregroundColor: UIColor.white.withAlphaComponent(0.7)
            ]
            let name1 = NSAttributedString(string: user.zodiacSign.rawValue, attributes: nameAttrs)
            let name1Size = name1.size()
            name1.draw(at: CGPoint(x: centerX - 200 - name1Size.width / 2, y: 260))
            
            let name2 = NSAttributedString(string: result.targetZodiac.rawValue, attributes: nameAttrs)
            let name2Size = name2.size()
            name2.draw(at: CGPoint(x: centerX + 200 - name2Size.width / 2, y: 260))
            
            // ------- MBTI类型 -------
            let mbtiAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 24, weight: .bold),
                .foregroundColor: UIColor(red: 0.424, green: 0.239, blue: 0.988, alpha: 0.8)
            ]
            let mbti1 = NSAttributedString(string: user.mbtiType.code, attributes: mbtiAttrs)
            let mbti1Size = mbti1.size()
            mbti1.draw(at: CGPoint(x: centerX - 200 - mbti1Size.width / 2, y: 300))
            
            let mbti2 = NSAttributedString(string: result.targetMBTI.code, attributes: mbtiAttrs)
            let mbti2Size = mbti2.size()
            mbti2.draw(at: CGPoint(x: centerX + 200 - mbti2Size.width / 2, y: 300))
            
            // ------- 连线符号 -------
            let heartAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 60),
                .foregroundColor: gold
            ]
            let heart = NSAttributedString(string: "💫", attributes: heartAttrs)
            let heartSize = heart.size()
            heart.draw(at: CGPoint(x: centerX - heartSize.width / 2, y: 200))
            
            // ------- 匹配分数 (大字) -------
            let scoreAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 120, weight: .heavy),
                .foregroundColor: gold
            ]
            let scoreStr = NSAttributedString(string: "\(result.overallScore)", attributes: scoreAttrs)
            let scoreSize = scoreStr.size()
            scoreStr.draw(at: CGPoint(x: centerX - scoreSize.width / 2, y: 350))
            
            // 分数标签
            let pctAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 40, weight: .medium),
                .foregroundColor: gold
            ]
            let pctStr = NSAttributedString(string: "% 匹配度", attributes: pctAttrs)
            let pctSize = pctStr.size()
            pctStr.draw(at: CGPoint(x: centerX - pctSize.width / 2, y: 480))
            
            // ------- 维度详情 -------
            var yPos: CGFloat = 560
            let dimensions: [(String, Int)] = [
                ("思维同步", result.thinkingSync),
                ("情感共鸣", result.emotionalResonance),
                ("生活节奏", result.lifeRhythm)
            ]
            
            for (label, score) in dimensions {
                let labelAttrs: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 26, weight: .medium),
                    .foregroundColor: UIColor.white.withAlphaComponent(0.7)
                ]
                let lbl = NSAttributedString(string: label, attributes: labelAttrs)
                lbl.draw(at: CGPoint(x: 180, y: yPos))
                
                // 进度条背景
                let barBgRect = CGRect(x: 380, y: yPos + 8, width: 400, height: 16)
                let barBgPath = UIBezierPath(roundedRect: barBgRect, cornerRadius: 8)
                UIColor.white.withAlphaComponent(0.1).setFill()
                barBgPath.fill()
                
                // 进度条前景
                let filledWidth = CGFloat(score) / 100.0 * 400
                let barFgRect = CGRect(x: 380, y: yPos + 8, width: filledWidth, height: 16)
                let barFgPath = UIBezierPath(roundedRect: barFgRect, cornerRadius: 8)
                gold.setFill()
                barFgPath.fill()
                
                // 分数值
                let valAttrs: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 26, weight: .bold),
                    .foregroundColor: gold
                ]
                let val = NSAttributedString(string: "\(score)", attributes: valAttrs)
                val.draw(at: CGPoint(x: 800, y: yPos))
                
                yPos += 56
            }
            
            // ------- 亮点 -------
            yPos += 30
            if let first = result.highlights.first {
                let hlAttrs: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 28, weight: .medium),
                    .foregroundColor: UIColor.white.withAlphaComponent(0.6)
                ]
                let hl = NSAttributedString(string: "✨ \(first)", attributes: hlAttrs)
                let hlSize = hl.size()
                hl.draw(at: CGPoint(x: centerX - hlSize.width / 2, y: yPos))
            }
            
            // ------- 水印 -------
            let wmAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 24, weight: .medium),
                .foregroundColor: gold.withAlphaComponent(0.35)
            ]
            let wm = NSAttributedString(string: "via 星格图谱", attributes: wmAttrs)
            let wmSize = wm.size()
            wm.draw(at: CGPoint(x: centerX - wmSize.width / 2, y: size.height - 100))
        }
    }
    
    // MARK: - 每日运势海报
    static func generateHoroscopeCard(horoscope: DailyHoroscope, profile: UserProfile) -> UIImage {
        let size = posterSize
        let renderer = UIGraphicsImageRenderer(size: size)
        
        return renderer.image { ctx in
            let context = ctx.cgContext
            
            let colors = [
                UIColor(red: 0.059, green: 0.047, blue: 0.161, alpha: 1.0),
                UIColor(red: 0.102, green: 0.063, blue: 0.235, alpha: 1.0),
                UIColor(red: 0.059, green: 0.047, blue: 0.161, alpha: 1.0)
            ]
            let colorSpace = CGColorSpaceCreateDeviceRGB()
            let gradient = CGGradient(colorsSpace: colorSpace, colors: colors as CFArray, locations: [0, 0.5, 1.0])!
            context.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: size.width, y: size.height), options: [])
            
            let centerX = size.width / 2
            let gold = UIColor(red: 0.961, green: 0.827, blue: 0.420, alpha: 1.0)
            
            // ------- 日期 -------
            let dateFormatter = DateFormatter()
            dateFormatter.locale = Locale(identifier: "zh_CN")
            dateFormatter.dateFormat = "yyyy年MM月dd日 EEEE"
            
            let dateAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 32, weight: .medium),
                .foregroundColor: UIColor.white.withAlphaComponent(0.7)
            ]
            let dateStr = NSAttributedString(string: dateFormatter.string(from: horoscope.date), attributes: dateAttrs)
            let dateSize = dateStr.size()
            dateStr.draw(at: CGPoint(x: centerX - dateSize.width / 2, y: 80))
            
            // ------- 星座 & MBTI -------
            let comboAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 28),
                .foregroundColor: gold.withAlphaComponent(0.6)
            ]
            let comboStr = NSAttributedString(string: "\(profile.zodiacSign.symbol) \(profile.zodiacSign.rawValue) · \(profile.mbtiType.code)", attributes: comboAttrs)
            let comboSize = comboStr.size()
            comboStr.draw(at: CGPoint(x: centerX - comboSize.width / 2, y: 130))
            
            // ------- 等级星级 -------
            var yPos: CGFloat = 200
            let starStr = NSAttributedString(string: "今日运势", attributes: [
                .font: UIFont.systemFont(ofSize: 36, weight: .semibold),
                .foregroundColor: gold
            ])
            let starSize = starStr.size()
            starStr.draw(at: CGPoint(x: centerX - starSize.width / 2, y: yPos))
            
            yPos += 65
            
            // 星级
            let starChars: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 50),
                .foregroundColor: gold
            ]
            let emptyStar: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 50),
                .foregroundColor: UIColor.white.withAlphaComponent(0.2)
            ]
            
            let starWidth: CGFloat = 50 * 5 + 8 * 4
            var xStart = centerX - starWidth / 2
            for i in 1...5 {
                let s = NSAttributedString(string: i <= horoscope.overallRating ? "★" : "☆", attributes: i <= horoscope.overallRating ? starChars : emptyStar)
                s.draw(at: CGPoint(x: xStart, y: yPos))
                xStart += 58
            }
            
            // ------- 幸运色 -------
            yPos += 90
            let lcLabelAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 26),
                .foregroundColor: UIColor.white.withAlphaComponent(0.5)
            ]
            let lcLabel = NSAttributedString(string: "幸运色", attributes: lcLabelAttrs)
            let lcLabelSize = lcLabel.size()
            lcLabel.draw(at: CGPoint(x: 200, y: yPos))
            
            let lcValueAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 30, weight: .semibold),
                .foregroundColor: gold
            ]
            let lcValue = NSAttributedString(string: "🎨 \(horoscope.luckyColor)", attributes: lcValueAttrs)
            lcValue.draw(at: CGPoint(x: 200 + lcLabelSize.width + 30, y: yPos - 2))
            
            // ------- 幸运数字 -------
            yPos += 50
            let lnLabel = NSAttributedString(string: "幸运数字", attributes: lcLabelAttrs)
            let lnLabelSize = lnLabel.size()
            lnLabel.draw(at: CGPoint(x: 200, y: yPos))
            
            let lnValue = NSAttributedString(string: "\(horoscope.luckyNumber)", attributes: lcValueAttrs)
            lnValue.draw(at: CGPoint(x: 200 + lnLabelSize.width + 30, y: yPos - 2))
            
            // ------- 箴言 -------
            yPos += 90
            let mottoAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 32, weight: .bold),
                .foregroundColor: gold
            ]
            let motto = NSAttributedString(string: "\"\(horoscope.dailyMotto)\"", attributes: mottoAttrs)
            let mottoSize = motto.size()
            motto.draw(at: CGPoint(x: centerX - mottoSize.width / 2, y: yPos))
            
            // ------- 运势描述 -------
            yPos += 100
            let descAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 24),
                .foregroundColor: UIColor.white.withAlphaComponent(0.6)
            ]
            
            let rect = CGRect(x: 120, y: yPos, width: size.width - 240, height: 200)
            let desc = horoscope.description as NSString
            desc.draw(in: rect, withAttributes: descAttrs)
            
            // ------- 各维度 -------
            yPos += 220
            let dims: [(String, Int, UIColor)] = [
                ("爱情", horoscope.loveRating, UIColor(red: 0.910, green: 0.706, blue: 0.722, alpha: 1.0)),
                ("事业", horoscope.careerRating, UIColor(red: 0.290, green: 0.424, blue: 0.969, alpha: 1.0)),
                ("财运", horoscope.wealthRating, UIColor(red: 0.290, green: 0.871, blue: 0.502, alpha: 1.0)),
                ("健康", horoscope.healthRating, UIColor(red: 0.404, green: 0.910, blue: 0.976, alpha: 1.0))
            ]
            
            let dimWidth = (size.width - 240) / 4
            for (index, (label, rating, color)) in dims.enumerated() {
                let dx = 120 + CGFloat(index) * dimWidth
                
                let lAttrs: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 22, weight: .medium),
                    .foregroundColor: UIColor.white.withAlphaComponent(0.6)
                ]
                let l = NSAttributedString(string: label, attributes: lAttrs)
                let lSize = l.size()
                l.draw(at: CGPoint(x: dx + dimWidth / 2 - lSize.width / 2, y: yPos))
                
                // 星星
                for i in 1...5 {
                    let star = NSAttributedString(
                        string: i <= rating ? "★" : "☆",
                        attributes: [
                            .font: UIFont.systemFont(ofSize: 20),
                            .foregroundColor: i <= rating ? color : UIColor.white.withAlphaComponent(0.2)
                        ]
                    )
                    star.draw(at: CGPoint(x: dx + 10 + CGFloat(i - 1) * 24, y: yPos + 30))
                }
            }
            
            // ------- 水印 -------
            let wmAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 24, weight: .medium),
                .foregroundColor: gold.withAlphaComponent(0.35)
            ]
            let wm = NSAttributedString(string: "via 星格图谱", attributes: wmAttrs)
            let wmSize = wm.size()
            wm.draw(at: CGPoint(x: centerX - wmSize.width / 2, y: size.height - 80))
        }
    }
    
    // MARK: - Helpers
    private static func drawCircleGlow(context: CGContext, center: CGPoint, radius: CGFloat, color: UIColor) {
        context.setFillColor(color.cgColor)
        context.fillEllipse(in: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
    }
}
