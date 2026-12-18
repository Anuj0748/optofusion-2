//
//  WishlistView.swift
//  optofusion 2
//
//  Saved products with move-to-cart and remove actions.
//

import SwiftUI

struct WishlistView: View {
    @Environment(ShopViewModel.self) private var store
    @Environment(TabRouter.self) private var router

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    var body: some View {
        Group {
            if store.wishlist.isEmpty {
                emptyState
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(alignment: .leading, spacing: 14) {
                        Text("\(store.wishlist.count) saved item\(store.wishlist.count == 1 ? "" : "s")")
                            .font(.footnote.weight(.medium))
                            .foregroundStyle(Color.textMuted)
                            .padding(.horizontal, 16)

                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(store.wishlist) { product in
                                WishlistCard(product: product)
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 24)
                }
            }
        }
        .background(Color.brandBackground.ignoresSafeArea())
        .navigationTitle("My Wishlist")
        .navigationBarTitleDisplayMode(.large)
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle().fill(Color.brandBlue.opacity(0.08)).frame(width: 110, height: 110)
                Image(systemName: "heart")
                    .font(.system(size: 44, weight: .light))
                    .foregroundStyle(Color.brandBlue)
            }
            Text("Your wishlist is empty")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(Color.brandNavy)
            Text("Tap the heart on any product to save it here.")
                .font(.subheadline)
                .foregroundStyle(Color.textMuted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Button("Explore Products") { router.selectedTab = .search }
                .buttonStyle(PrimaryButtonStyle(color: .brandBlue))
                .frame(maxWidth: 220)
                .padding(.top, 6)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct WishlistCard: View {
    let product: Product
    @Environment(ShopViewModel.self) private var store

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .topTrailing) {
                NavigationLink(value: product) {
                    ProductImage(urlString: product.primaryImage)
                        .frame(height: 130)
                        .frame(maxWidth: .infinity)
                        .background(Color.brandImageBackground)
                        .clipped()
                }
                .buttonStyle(.plain)

                Button {
                    withAnimation { store.removeFromWishlist(product) }
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(Color.brandNavy)
                        .frame(width: 26, height: 26)
                        .background(.white.opacity(0.92), in: Circle())
                        .shadow(color: .black.opacity(0.08), radius: 4, x: 0, y: 2)
                }
                .buttonStyle(.plain)
                .padding(8)
            }

            VStack(alignment: .leading, spacing: 4) {
                NavigationLink(value: product) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(product.brand.uppercased())
                            .font(.caption2)
                            .foregroundStyle(Color.textMuted)
                        Text(product.name)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.brandNavy)
                            .lineLimit(1)
                    }
                }
                .buttonStyle(.plain)

                HStack(spacing: 6) {
                    Text(PriceFormatter.rupee(product.price))
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(Color.brandNavy)
                    Text(PriceFormatter.rupee(product.originalPrice))
                        .font(.caption)
                        .strikethrough()
                        .foregroundStyle(Color.textMuted)
                }

                Button {
                    withAnimation { store.moveWishlistItemToCart(product) }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "cart.badge.plus")
                            .font(.system(size: 11))
                        Text("Move to Cart")
                            .font(.caption.weight(.bold))
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background(Color.brandNavy, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
                .padding(.top, 4)
            }
            .padding(.horizontal, 10)
            .padding(.bottom, 12)
        }
        .cardStyle()
    }
}
