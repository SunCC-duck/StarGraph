import SwiftUI

/// AI 问答对话 Sheet
struct AIQASheetView: View {
    let zodiac: ZodiacSign
    let mbti: MBTIType
    @Binding var remainingQuestions: Int
    
    @Environment(\.dismiss) private var dismiss
    @State private var messages: [AIMessage] = []
    @State private var inputText: String = ""
    @State private var isLoading: Bool = false
    @State private var errorMessage: String? = nil
    @State private var showQuickQuestions: Bool = true
    
    private let deviceId = "ios-device-" + (UIDevice.current.identifierForVendor?.uuidString ?? "unknown")
    
    struct AIMessage: Identifiable {
        let id = UUID()
        let content: String
        let isUser: Bool
        let timestamp: Date
    }
    
    private var systemPrompt: ChatMessage {
        ChatMessage(
            role: "system",
            content: """
            你是一位专业的MBTI性格分析师和占星顾问，精通16种人格类型和12星座的深度解读。
            
            用户的基本信息：
            - 星座：\(zodiac.symbol) \(zodiac.rawValue)
            - MBTI类型：\(mbti.code)（\(mbti.name)）
            - 认知功能栈：\(mbti.cognitiveStack)
            - 星座元素：\(zodiac.element.rawValue)
            - 守护星：\(zodiac.rulingPlanet)
            - 星座特质：\(zodiac.traits.joined(separator: "、"))
            
            要求：
            1. 用中文回答，语气温暖专业
            2. 结合用户的星座和MBTI类型进行分析
            3. 回答简洁，每次控制在200字以内
            4. 如果不确定或不了解，诚实地说不知道
            5. 不要给出医疗、法律等专业建议
            6. 鼓励用户深入了解自己的性格特质
            """
        )
    }
    
    let quickQuestions = [
        "什么是Ni内倾直觉？",
        "我的主导功能是什么？",
        "我的优势和盲点？"
    ]
    
    var body: some View {
        ZStack {
            StarTheme.backgroundGradient
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                headerView
                
                // Messages
                ScrollViewReader { scrollProxy in
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 16) {
                            // 欢迎消息
                            welcomeMessage
                            
                            // 聊天消息
                            ForEach(messages) { message in
                                chatBubble(message: message)
                            }
                            
                            // 加载指示器
                            if isLoading {
                                loadingBubble
                            }
                            
                            // 错误提示
                            if let error = errorMessage {
                                errorBubble(error)
                            }
                            
                            // 快捷问题
                            if showQuickQuestions && remainingQuestions > 0 {
                                quickQuestionsView
                            }
                            
                            // 用完提示
                            if remainingQuestions <= 0 && messages.isEmpty {
                                noMoreQuestionsView
                            }
                            
                            Color.clear.frame(height: 20)
                                .id("bottom")
                        }
                        .padding(.horizontal, 16)
                    }
                    .onChange(of: messages.count) { _ in
                        withAnimation {
                            scrollProxy.scrollTo("bottom", anchor: .bottom)
                        }
                    }
                    .onChange(of: isLoading) { val in
                        if val {
                            withAnimation {
                                scrollProxy.scrollTo("bottom", anchor: .bottom)
                            }
                        }
                    }
                }
                
                // 剩余次数提示
                if remainingQuestions > 0 {
                    Text("今日剩余提问: \(remainingQuestions) 次")
                        .font(.system(size: 11, design: .rounded))
                        .foregroundColor(StarTheme.textTertiary)
                        .padding(.bottom, 8)
                }
                
                // 输入栏
                inputBar
            }
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        HStack {
            Text("💬")
                .font(.system(size: 22))
            Text("问星格向导")
                .font(StarTheme.headlineFont(size: 18))
                .foregroundColor(StarTheme.gold)
            
            Spacer()
            
            Text("\(mbti.code) · \(zodiac.symbol)")
                .font(.system(size: 11, design: .rounded))
                .foregroundColor(StarTheme.textTertiary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(StarTheme.cardBackground)
                .cornerRadius(6)
            
            Spacer()
            
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(StarTheme.textTertiary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(StarTheme.deepNavy.opacity(0.8))
        .overlay(
            Rectangle()
                .fill(StarTheme.cardBorder)
                .frame(height: 1),
            alignment: .bottom
        )
    }
    
    // MARK: - 欢迎消息
    private var welcomeMessage: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Spacer()
                Text("👋 你好！我是你的星格向导")
                    .font(StarTheme.bodyFont(size: 13))
                    .foregroundColor(StarTheme.textTertiary)
                Spacer()
            }
            HStack {
                Spacer()
                Text("关于你的 \(mbti.code) (\(mbti.name)) 和 \(zodiac.symbol) \(zodiac.rawValue)\n有任何问题都可以问我")
                    .font(StarTheme.captionFont())
                    .foregroundColor(StarTheme.textTertiary)
                    .multilineTextAlignment(.center)
                Spacer()
            }
        }
        .padding(.top, 12)
    }
    
    // MARK: - 聊天气泡
    private func chatBubble(message: AIMessage) -> some View {
        HStack(alignment: .top, spacing: 8) {
            if message.isUser {
                Spacer(minLength: 60)
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(message.content)
                        .font(StarTheme.bodyFont(size: 14))
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(StarTheme.primaryPurple.opacity(0.8))
                        .cornerRadius(16, corners: [.topLeft, .topRight, .bottomLeft])
                }
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 12))
                            .foregroundColor(StarTheme.gold)
                            .padding(6)
                            .background(StarTheme.gold.opacity(0.1))
                            .cornerRadius(12)
                        
                        Text(message.content)
                            .font(StarTheme.bodyFont(size: 14))
                            .foregroundColor(StarTheme.textPrimary)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(StarTheme.cardBackground)
                            .cornerRadius(16, corners: [.topLeft, .topRight, .bottomRight])
                    }
                }
                
                Spacer(minLength: 60)
            }
        }
    }
    
    // MARK: - 加载气泡
    private var loadingBubble: some View {
        HStack {
            Image(systemName: "sparkles")
                .font(.system(size: 12))
                .foregroundColor(StarTheme.gold)
                .padding(6)
                .background(StarTheme.gold.opacity(0.1))
                .cornerRadius(12)
            
            HStack(spacing: 6) {
                Circle()
                    .fill(StarTheme.gold.opacity(0.6))
                    .frame(width: 6, height: 6)
                    .scaleEffect(1.0)
                    .animation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true), value: UUID())
                
                Circle()
                    .fill(StarTheme.gold.opacity(0.4))
                    .frame(width: 6, height: 6)
                    .scaleEffect(0.7)
                    .animation(.easeInOut(duration: 0.6).delay(0.2).repeatForever(autoreverses: true), value: UUID())
                
                Circle()
                    .fill(StarTheme.gold.opacity(0.3))
                    .frame(width: 6, height: 6)
                    .scaleEffect(0.5)
                    .animation(.easeInOut(duration: 0.6).delay(0.4).repeatForever(autoreverses: true), value: UUID())
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(StarTheme.cardBackground)
            .cornerRadius(16, corners: [.topLeft, .topRight, .bottomRight])
            
            Spacer()
        }
    }
    
    // MARK: - 错误气泡
    private func errorBubble(_ error: String) -> some View {
        HStack {
            Spacer()
            VStack(spacing: 8) {
                Text(error)
                    .font(StarTheme.captionFont())
                    .foregroundColor(StarTheme.errorRed)
                    .multilineTextAlignment(.center)
                
                Button("重试") {
                    retryLastQuestion()
                }
                .font(StarTheme.captionFont())
                .foregroundColor(StarTheme.gold)
            }
            .padding(12)
            .background(StarTheme.errorRed.opacity(0.1))
            .cornerRadius(12)
            Spacer()
        }
    }
    
    // MARK: - 快捷问题
    private var quickQuestionsView: some View {
        VStack(spacing: 8) {
            Text("快速提问")
                .font(.system(size: 10, design: .rounded))
                .foregroundColor(StarTheme.textTertiary.opacity(0.6))
            
            FlowLayout(spacing: 8) {
                ForEach(quickQuestions, id: \.self) { question in
                    Button {
                        askQuickQuestion(question)
                    } label: {
                        Text(question)
                            .font(StarTheme.captionFont(size: 11))
                            .foregroundColor(StarTheme.gold)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(StarTheme.gold.opacity(0.1))
                            .cornerRadius(16)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(StarTheme.gold.opacity(0.2), lineWidth: 1)
                            )
                    }
                }
            }
        }
        .padding(.top, 8)
    }
    
    // MARK: - 用完提示
    private var noMoreQuestionsView: some View {
        VStack(spacing: 10) {
            Image(systemName: "lock.fill")
                .font(.system(size: 28))
                .foregroundColor(StarTheme.gold.opacity(0.4))
            
            Text("今日免费提问次数已用完")
                .font(StarTheme.bodyFont())
                .foregroundColor(StarTheme.textSecondary)
            
            Text("升级高级版享无限次AI问答")
                .font(StarTheme.captionFont())
                .foregroundColor(StarTheme.textTertiary)
        }
        .padding(.top, 40)
    }
    
    // MARK: - 输入栏
    private var inputBar: some View {
        HStack(spacing: 10) {
            TextField("输入你的问题...", text: $inputText)
                .font(StarTheme.bodyFont(size: 14))
                .foregroundColor(StarTheme.textPrimary)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(StarTheme.cardBackground)
                .cornerRadius(20)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(StarTheme.cardBorder, lineWidth: 1)
                )
                .disabled(isLoading || remainingQuestions <= 0)
            
            Button {
                sendMessage()
            } label: {
                Image(systemName: "paperplane.fill")
                    .font(.system(size: 16))
                    .foregroundColor(StarTheme.deepNavy)
                    .frame(width: 40, height: 40)
                    .background(
                        inputText.trimmingCharacters(in: .whitespaces).isEmpty || isLoading || remainingQuestions <= 0
                            ? StarTheme.gold.opacity(0.3)
                            : StarTheme.gold
                    )
                    .cornerRadius(20)
            }
            .disabled(inputText.trimmingCharacters(in: .whitespaces).isEmpty || isLoading || remainingQuestions <= 0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(StarTheme.deepNavy.opacity(0.9))
        .overlay(
            Rectangle()
                .fill(StarTheme.cardBorder)
                .frame(height: 1),
            alignment: .top
        )
    }
    
    // MARK: - Actions
    private func sendMessage() {
        let text = inputText.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty, !isLoading, remainingQuestions > 0 else { return }
        
        let userMessage = AIMessage(content: text, isUser: true, timestamp: Date())
        messages.append(userMessage)
        showQuickQuestions = false
        inputText = ""
        errorMessage = nil
        remainingQuestions = max(0, remainingQuestions - 1)
        
        performChat(userContent: text)
    }
    
    private func askQuickQuestion(_ question: String) {
        guard !isLoading, remainingQuestions > 0 else { return }
        
        let userMessage = AIMessage(content: question, isUser: true, timestamp: Date())
        messages.append(userMessage)
        showQuickQuestions = false
        errorMessage = nil
        remainingQuestions = max(0, remainingQuestions - 1)
        
        performChat(userContent: question)
    }
    
    private func retryLastQuestion() {
        guard let lastUserMessage = messages.last(where: { $0.isUser }) else { return }
        errorMessage = nil
        performChat(userContent: lastUserMessage.content)
    }
    
    private func performChat(userContent: String) {
        isLoading = true
        
        // 加入最近的对话历史（最多保留6条）
        let recentHistory: [ChatMessage] = messages.suffix(6).map { msg in
            ChatMessage(role: msg.isUser ? "user" : "assistant", content: msg.content)
        }
        let historyMessages = [systemPrompt] + recentHistory + [ChatMessage(role: "user", content: userContent)]
        
        Task {
            do {
                let response = try await AIAPIService.shared.chat(
                    messages: historyMessages,
                    deviceId: deviceId,
                    maxTokens: 500,
                    temperature: 0.7
                )
                
                await MainActor.run {
                    isLoading = false
                    if let reply = response, !reply.isEmpty {
                        let aiMessage = AIMessage(content: reply, isUser: false, timestamp: Date())
                        messages.append(aiMessage)
                    } else {
                        errorMessage = "AI 暂时没有回复，请稍后再试"
                    }
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                    if let aiError = error as? AIAPIError {
                        errorMessage = aiError.localizedDescription
                    } else {
                        errorMessage = "网络异常，请稍后重试"
                    }
                }
            }
        }
    }
}

// MARK: - 自定义圆角扩展
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners
    
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}
