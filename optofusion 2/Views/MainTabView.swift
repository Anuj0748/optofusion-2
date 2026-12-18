//
//  MainTabView.swift
//  optofusion 2
//
//  Root tab navigation with five tabs.
//

import SwiftUI
import Observation

@Observable
final class TabRouter {
    var selectedTab: AppTab = .home
}

struct MainTabView: View {
    @Environment(ShopViewModel.self) private var store
    @Environment(TabRouter.self) private var router

    var body: some View {
        @Bindable var router = router
        TabView(selection: $router.selectedTab) {
            NavigationStack {
                HomeView().shopDestinations()
            }
            .tabItem { Label("Home", systemImage: "house.fill") }
            .tag(AppTab.home)

            NavigationStack {
                SearchView().shopDestinations()
            }
            .tabItem { Label("Search", systemImage: "magnifyingglass") }
            .tag(AppTab.search)

            NavigationStack {
                WishlistView().shopDestinations()
            }
            .tabItem { Label("Wishlist", systemImage: "heart") }
            .tag(AppTab.wishlist)
            .badge(store.wishlistCount)

            NavigationStack {
                CartView().shopDestinations()
            }
            .tabItem { Label("Cart", systemImage: "bag") }
            .tag(AppTab.cart)
            .badge(store.cartCount)

            NavigationStack {
                AccountView().shopDestinations()
            }
            .tabItem { Label("Account", systemImage: "person.crop.circle") }
            .tag(AppTab.account)
        }
        .tint(Color.brandNavy)
    }
}

// MARK: - Shared navigation destination

struct ShopDestinations: ViewModifier {
    func body(content: Content) -> some View {
        content.navigationDestination(for: Product.self) { product in
            ProductDetailView(product: product)
        }
    }
}

extension View {
    func shopDestinations() -> some View {
        modifier(ShopDestinations())
    }
}
