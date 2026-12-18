//
//  ProductComponents.swift
//  optofusion 2
//
//  Product image loader, cards, carousel, category tiles and promo banner.
//

import SwiftUI

// MARK: - Remote image with placeholder

struct ProductImage: View {
    let urlString: String

    var body: some View {
        AsyncImage(url: URL(string: urlString)) { phase in
            switch phase {

            case .success(let image):
                image
                    .resizable()
                    .scaledToFit()

            case .failure(let error):
                placeholder(showProgress: false)
                    .onAppear {
                        print("❌ IMAGE FAILED")
                        print("URL:", urlString)
                        print("ERROR:", error.localizedDescription)
                    }

            case .empty:
                placeholder(showProgress: true)

            @unknown default:
                placeholder(showProgress: false)
            }
        }
    }

    private func placeholder(showProgress: Bool) -> some View {
        ZStack {
            Color.brandImageBackground

            Image(systemName: "eyeglasses")
                .font(.system(size: 34, weight: .light))
                .foregroundStyle(Color.brandNavy.opacity(0.3))

            if showProgress {
                ProgressView()
                    .tint(Color.brandBlue)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}


// MARK: - Product card

struct ProductCard: View {
    let product: Product
    @Environment(ShopViewModel.self) private var store

    var body: some View {
        ZStack(alignment: .topTrailing) {
            NavigationLink(value: product) {
                cardContent
            }
            .buttonStyle(.plain)

            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    store.toggleWishlist(product)
                }
            } label: {
                Image(systemName: store.isWishlisted(product) ? "heart.fill" : "heart")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(store.isWishlisted(product) ? Color.red : Color.brandNavy)
                    .frame(width: 30, height: 30)
                    .background(.white.opacity(0.92), in: Circle())
                    .shadow(color: .black.opacity(0.08), radius: 4, x: 0, y: 2)
            }
            .buttonStyle(.plain)
            .padding(8)
        }
        .cardStyle()
    }

    private var cardContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .topLeading) {
                ProductImage(urlString: product.primaryImage)
                    .frame(height: 130)
                    .frame(maxWidth: .infinity)
                    .background(Color.brandImageBackground)
                    .clipped()

                if product.discountPercent > 0 {
                    Text("\(product.discountPercent)% OFF")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 4)
                        .background(Color.brandOrange, in: Capsule())
                        .padding(8)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(product.brand.uppercased())
                    .font(.caption2)
                    .foregroundStyle(Color.textMuted)
                    .lineLimit(1)
                Text(product.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.brandNavy)
                    .lineLimit(1)
                HStack(spacing: 6) {
                    Text(PriceFormatter.rupee(product.price))
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(Color.brandNavy)
                    if product.originalPrice > product.price {
                        Text(PriceFormatter.rupee(product.originalPrice))
                            .font(.caption)
                            .strikethrough()
                            .foregroundStyle(Color.textMuted)
                    }
                }
                HStack(spacing: 4) {
                    RatingStars(rating: product.rating, size: 9)
                    Text(String(format: "%.1f", product.rating))
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Color.brandNavy)
                    Text("(\(product.reviewCount))")
                        .font(.caption2)
                        .foregroundStyle(Color.textMuted)
                }
            }
            .padding(.horizontal, 10)
            .padding(.bottom, 12)
        }
    }
}

// MARK: - Horizontal product carousel

struct ProductCarousel: View {
    let title: String
    let subtitle: String
    let products: [Product]
    @Environment(TabRouter.self) private var router

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: title, subtitle: subtitle, actionTitle: "See All") {
                router.selectedTab = .search
            }
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 14) {
                    ForEach(products) { product in
                        ProductCard(product: product)
                            .frame(width: 168)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
            }
        }
    }
}

// MARK: - Category tile

struct CategoryTile: View {
    let category: ProductCategory
    let count: Int

    private var tint: Color {
        switch category {
        case .eyeglasses: return .brandNavy
        case .sunglasses: return .brandOrange
        case .computer: return .brandBlue
        }
    }

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle().fill(tint.opacity(0.12)).frame(width: 46, height: 46)
                Image(systemName: category.icon)
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(tint)
            }
            Text(category.rawValue)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(Color.brandNavy)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.85)
            Text("\(count) styles")
                .font(.caption2)
                .foregroundStyle(Color.textMuted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .padding(.horizontal, 6)
        .cardStyle(radius: 18)
    }
}

// MARK: - Promo banner

struct PromoBanner: View {
    let action: () -> Void

    var body: some View {
        ZStack(alignment: .leading) {
            LinearGradient(
                colors: [Color.brandNavy, Color.brandBlue],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(Color.brandOrange)
                .frame(width: 110, height: 110)
                .offset(x: 295, y: -58)
            Circle()
                .fill(Color.white.opacity(0.08))
                .frame(width: 170, height: 170)
                .offset(x: 245, y: 45)

            HStack {
                VStack(alignment: .leading, spacing: 7) {
                    Text("MONSOON SALE")
                        .font(.system(size: 11, weight: .bold))
                        .tracking(1.5)
                        .foregroundStyle(.white.opacity(0.85))
                    Text("Up to 50% Off\nPremium Eyewear")
                        .font(.system(size: 21, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(action: action) {
                        HStack(spacing: 6) {
                            Text("Shop Now")
                            Image(systemName: "arrow.right")
                        }
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(Color.brandNavy)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 9)
                        .background(Color.white, in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 4)
                }

                Spacer(minLength: 8)

                Image(systemName: "eyeglasses")
                    .font(.system(size: 58, weight: .light))
                    .foregroundStyle(.white.opacity(0.92))
                    .rotationEffect(.degrees(-8))
            }
            .padding(20)
        }
        .frame(height: 186)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(Color.white.opacity(0.15), lineWidth: 1))
        .shadow(color: Color.brandNavy.opacity(0.25), radius: 16, x: 0, y: 8)
        .padding(.horizontal, 16)
    }
}
