import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(selectedTab: $selectedTab)
                .tabItem {
                    Image(systemName: selectedTab == 0 ? "house.fill" : "house")
                    Text("今日")
                }
                .tag(0)
            
            ReportView()
                .tabItem {
                    Image(systemName: selectedTab == 1 ? "doc.text.fill" : "doc.text")
                    Text("报告")
                }
                .tag(1)
            
            MatchView()
                .tabItem {
                    Image(systemName: selectedTab == 2 ? "heart.fill" : "heart")
                    Text("匹配")
                }
                .tag(2)
            
            ProfileView()
                .tabItem {
                    Image(systemName: selectedTab == 3 ? "person.fill" : "person")
                    Text("我的")
                }
                .tag(3)
        }
        .tint(StarTheme.gold)
        .onAppear {
            // 自定义 TabBar 外观
            let appearance = UITabBarAppearance()
            appearance.configureWithTransparentBackground()
            appearance.backgroundEffect = UIBlurEffect(style: .dark)
            appearance.backgroundColor = UIColor(StarTheme.deepNavy).withAlphaComponent(0.8)
            
            let itemAppearance = UITabBarItemAppearance()
            itemAppearance.normal.iconColor = UIColor(StarTheme.textTertiary)
            itemAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor(StarTheme.textTertiary)]
            itemAppearance.selected.iconColor = UIColor(StarTheme.gold)
            itemAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor(StarTheme.gold)]
            
            appearance.stackedLayoutAppearance = itemAppearance
            appearance.inlineLayoutAppearance = itemAppearance
            appearance.compactInlineLayoutAppearance = itemAppearance
            
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}
