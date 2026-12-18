//
//  HomeView.swift
//  optofusion 2
//
//  Home screen with branded header, promo banner, categories and product shelves.
//

import SwiftUI

struct HomeView: View {
    @Environment(ShopViewModel.self) private var store
    @Environment(SearchViewModel.self) private var searchViewModel
    @Environment(TabRouter.self) private var router

    private let gridColumns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    private var bestSellers: [Product] {
        Array(store.products.filter(\.isBestSeller).prefix(6))
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: 26) {
                header
                searchButton
                PromoBanner { router.selectedTab = .search }
                categorySection
                ProductCarousel(
                    title: "Trending Now",
                    subtitle: "Most loved frames this week",
                    products: store.products.filter(\.isTrending)
                )
                bestSellersSection
                ProductCarousel(
                    title: "New Arrivals",
                    subtitle: "Fresh frames, just landed",
                    products: store.products.filter(\.isNewArrival)
                )
                ProductCarousel(
                    title: "Special Offers",
                    subtitle: "Limited-time deals you will love",
                    products: store.products.filter(\.isSpecialOffer)
                )
                footer
            }
            .padding(.top, 6)
            .padding(.bottom, 28)
        }
        .background(Color.brandBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    // MARK: Header

    private var header: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(LinearGradient(colors: [Color.brandNavy, Color.brandBlue], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 44, height: 44)
                Image(systemName: "eyeglasses")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 1) {
                Text("OptoFusion")
                    .font(.system(size: 23, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color.brandNavy)
                Text("Style Your Vision")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color.brandOrange)
            }

            Spacer()

            IconBadgeButton(systemName: "heart", badge: store.wishlistCount) {
                router.selectedTab = .wishlist
            }
            IconBadgeButton(systemName: "bag", badge: store.cartCount) {
                router.selectedTab = .cart
            }
        }
        .padding(.horizontal, 16)
    }

    private var searchButton: some View {
        Button {
            router.selectedTab = .search
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(Color.brandBlue)
                Text("Search eyeglasses, sunglasses...")
                    .font(.subheadline)
                    .foregroundStyle(Color.textMuted)
                Spacer()
                Image(systemName: "slider.horizontal.3")
                    .foregroundStyle(Color.brandNavy)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .shadow(color: Color.brandNavy.opacity(0.06), radius: 8, x: 0, y: 3)
            .padding(.horizontal, 16)
        }
        .buttonStyle(.plain)
    }

    // MARK: Categories

    private var categorySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Shop by Category", subtitle: "Find the right pair for every moment")
            HStack(spacing: 12) {
                ForEach(ProductCategory.allCases) { category in
                    Button {
                        searchViewModel.query = category.rawValue
                        router.selectedTab = .search
                    } label: {
                        CategoryTile(
                            category: category,
                            count: store.products.filter { $0.category == category }.count
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
        }
    }

    // MARK: Best sellers

    private var bestSellersSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(
                title: "Best Sellers",
                subtitle: "Top rated by our customers",
                actionTitle: "See All"
            ) {
                searchViewModel.query = ""
                router.selectedTab = .search
            }
            LazyVGrid(columns: gridColumns, spacing: 16) {
                ForEach(bestSellers) { product in
                    ProductCard(product: product)
                }
            }
            .padding(.horizontal, 16)
        }
    }

    // MARK: Footer

    private var footer: some View {
        VStack(spacing: 4) {
            Text("OptoFusion – Style Your Vision")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Color.brandNavy)
            Text("Free delivery on orders above ₹999")
                .font(.caption)
                .foregroundStyle(Color.textMuted)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 4)
    }
}

#Preview {
    ContentView()
}
