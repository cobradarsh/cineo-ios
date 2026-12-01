import SwiftUI

enum Tab: Int, CaseIterable {
    case home, charge, trips, health, remote
    var title: String {
        switch self {
        case .home: return "Home"; case .charge: return "Charge"
        case .trips: return "Trips"; case .health: return "Health"; case .remote: return "Remote"
        }
    }
    var glyph: String {
        switch self {
        case .home: return "bolt.car.fill"
        case .charge: return "bolt.fill"
        case .trips: return "point.topleft.down.to.point.bottomright.curvepath.fill"
        case .health: return "cross.case.fill"
        case .remote: return "dot.radiowaves.left.and.right"
        }
    }
}

final class AppRouter: ObservableObject {
    // CINEO_TAB lets CI launch straight onto a tab for screenshots.
    @Published var tab: Tab = {
        switch ProcessInfo.processInfo.environment["CINEO_TAB"] {
        case "charge": return .charge
        case "trips": return .trips
        case "health": return .health
        case "remote": return .remote
        default: return .home
        }
    }()
}

@main
struct XEVApp: App {
    @StateObject private var store = VehicleStore()
    @StateObject private var router = AppRouter()

    init() { Self.styleBars() }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .environmentObject(router)
                .preferredColorScheme(.dark)
                .tint(Palette.gold)
        }
    }

    static func styleBars() {
        let tab = UITabBarAppearance()
        tab.configureWithTransparentBackground()
        tab.backgroundColor = UIColor(Palette.bg1).withAlphaComponent(0.86)
        tab.backgroundEffect = UIBlurEffect(style: .systemUltraThinMaterialDark)
        let sel = UIColor(Palette.gold), norm = UIColor(Palette.inkFaint)
        for item in [tab.stackedLayoutAppearance, tab.inlineLayoutAppearance, tab.compactInlineLayoutAppearance] {
            item.selected.iconColor = sel
            item.normal.iconColor = norm
            item.selected.titleTextAttributes = [.foregroundColor: sel,
                .font: UIFont(name: "Oxanium-Medium", size: 10) ?? .systemFont(ofSize: 10)]
            item.normal.titleTextAttributes = [.foregroundColor: norm,
                .font: UIFont(name: "Oxanium-Medium", size: 10) ?? .systemFont(ofSize: 10)]
        }
        UITabBar.appearance().standardAppearance = tab
        UITabBar.appearance().scrollEdgeAppearance = tab

        let nav = UINavigationBarAppearance()
        nav.configureWithTransparentBackground()
        nav.titleTextAttributes = [.foregroundColor: UIColor(Palette.ink)]
        nav.largeTitleTextAttributes = [.foregroundColor: UIColor(Palette.ink)]
        UINavigationBar.appearance().standardAppearance = nav
        UINavigationBar.appearance().scrollEdgeAppearance = nav
    }
}

struct RootView: View {
    @EnvironmentObject var router: AppRouter
    var body: some View {
        TabView(selection: $router.tab) {
            HomeView().tag(Tab.home)
                .tabItem { Label(Tab.home.title, systemImage: Tab.home.glyph) }
            ChargingView().tag(Tab.charge)
                .tabItem { Label(Tab.charge.title, systemImage: Tab.charge.glyph) }
            TripsView().tag(Tab.trips)
                .tabItem { Label(Tab.trips.title, systemImage: Tab.trips.glyph) }
            HealthView().tag(Tab.health)
                .tabItem { Label(Tab.health.title, systemImage: Tab.health.glyph) }
            RemoteView().tag(Tab.remote)
                .tabItem { Label(Tab.remote.title, systemImage: Tab.remote.glyph) }
        }
        // cineo://tab/<home|charge|trips|health|remote> — used for the handoff and CI screenshots
        .onOpenURL { url in
            guard url.scheme == "cineo" else { return }
            let name = url.host ?? url.pathComponents.last ?? "home"
            switch name {
            case "charge": router.tab = .charge
            case "trips": router.tab = .trips
            case "health": router.tab = .health
            case "remote": router.tab = .remote
            default: router.tab = .home
            }
        }
    }
}
