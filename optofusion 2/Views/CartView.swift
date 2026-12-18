//
//  CartView.swift
//  optofusion 2
//
//  Shopping cart with quantity controls, coupons and checkout entry.
//

import SwiftUI

struct CartView: View {
    @Environment(ShopViewModel.self) private var store
    @Environment(TabRouter.self) private var router

    @State private var couponText = ""
    @State private var couponMessage: String?
    @State private var couponSuccess = false

    var body: some View {
        Group {
            if store.cart.isEmpty {
                emptyState
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 14) {
                        ForEach(store.cart) { item in
                            CartItemRow(item: item)
                        }
                        couponCard
                        summaryCard
                        checkoutButton
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 24)
                }
            }
        }
        .background(Color.brandBackground.ignoresSafeArea())
        .navigationTitle("My Cart")
        .navigationBarTitleDisplayMode(.large)
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle().fill(Color.brandBlue.opacity(0.08)).frame(width: 110, height: 110)
                Image(systemName: "bag")
                    .font(.system(size: 44, weight: .light))
                    .foregroundStyle(Color.brandBlue)
            }
            Text("Your cart is empty")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(Color.brandNavy)
            Text("Looks like you haven't added anything yet.")
                .font(.subheadline)
                .foregroundStyle(Color.textMuted)
            Button("Start Shopping") { router.selectedTab = .home }
                .buttonStyle(PrimaryButtonStyle(color: .brandBlue))
                .frame(maxWidth: 220)
                .padding(.top, 6)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: Coupon card

    private var couponCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Coupons & Offers")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Color.brandNavy)

            if let coupon = store.appliedCoupon {
                HStack(spacing: 10) {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(Color.brandGreen)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(coupon.code)
                            .font(.footnote.weight(.bold))
                            .foregroundStyle(Color.brandNavy)
                        Text("You save \(PriceFormatter.rupee(store.couponDiscount))")
                            .font(.caption)
                            .foregroundStyle(Color.textMuted)
                    }
                    Spacer()
                    Button("Remove") {
                        withAnimation {
                            store.removeCoupon()
                            couponMessage = nil
                        }
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.brandOrange)
                }
                .padding(12)
                .background(Color.brandGreen.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            } else {
                HStack(spacing: 8) {
                    TextField("Enter coupon code", text: $couponText)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .font(.subheadline)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(Color.brandBackground, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    Button {
                        applyCoupon()
                    } label: {
                        Text("Apply")
                            .font(.footnote.weight(.bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 11)
                            .background(Color.brandBlue, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }

                if let couponMessage {
                    Text(couponMessage)
                        .font(.caption)
                        .foregroundStyle(couponSuccess ? Color.brandGreen : Color.red)
                }

                VStack(spacing: 8) {
                    ForEach(store.coupons) { coupon in
                        Button {
                            couponText = coupon.code
                            applyCoupon()
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "tag.fill")
                                    .foregroundStyle(Color.brandOrange)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(coupon.code)
                                        .font(.caption.weight(.bold))
                                        .foregroundStyle(Color.brandNavy)
                                    Text(coupon.detail)
                                        .font(.caption2)
                                        .foregroundStyle(Color.textMuted)
                                }
                                Spacer()
                                Text("APPLY")
                                    .font(.caption2.weight(.bold))
                                    .foregroundStyle(Color.brandBlue)
                            }
                            .padding(10)
                            .background(Color.brandBackground, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(14)
        .cardStyle(radius: 16)
    }

    private func applyCoupon() {
        let result = store.applyCoupon(code: couponText)
        couponSuccess = result.success
        couponMessage = result.message
        if result.success { couponText = "" }
    }

    // MARK: Summary

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Price Details")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Color.brandNavy)
            priceRow("Subtotal (\(store.cartCount) item\(store.cartCount == 1 ? "" : "s"))", PriceFormatter.rupee(store.subtotal))
            if store.couponDiscount > 0 {
                priceRow("Coupon Discount", "- " + PriceFormatter.rupee(store.couponDiscount), color: Color.brandGreen)
            }
            priceRow("Delivery Charges", store.deliveryFee == 0 ? "FREE" : PriceFormatter.rupee(store.deliveryFee), color: store.deliveryFee == 0 ? Color.brandGreen : Color.brandNavy)
            if store.deliveryFee > 0 {
                Text("Add items worth \(PriceFormatter.rupee(store.freeDeliveryGap)) more for FREE delivery.")
                    .font(.caption)
                    .foregroundStyle(Color.brandOrange)
            }
            Divider()
            HStack {
                Text("Total Amount")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Color.brandNavy)
                Spacer()
                Text(PriceFormatter.rupee(store.total))
                    .font(.system(size: 18, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color.brandNavy)
            }
        }
        .padding(14)
        .cardStyle(radius: 16)
    }

    private func priceRow(_ title: String, _ value: String, color: Color = .brandNavy) -> some View {
        HStack {
            Text(title)
                .font(.footnote)
                .foregroundStyle(Color.textMuted)
            Spacer()
            Text(value)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(color)
        }
    }

    private var checkoutButton: some View {
        NavigationLink {
            CheckoutView()
        } label: {
            HStack(spacing: 8) {
                Text("Proceed to Checkout")
                Spacer()
                Text(PriceFormatter.rupee(store.total))
            }
        }
        .buttonStyle(PrimaryButtonStyle())
    }
}

// MARK: - Cart item row

struct CartItemRow: View {
    let item: CartItem
    @Environment(ShopViewModel.self) private var store

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            NavigationLink(value: item.product) {
                ProductImage(urlString: item.product.primaryImage)
                    .frame(width: 88, height: 88)
                    .background(Color.brandImageBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 5) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.product.brand.uppercased())
                            .font(.caption2)
                            .foregroundStyle(Color.textMuted)
                        Text(item.product.name)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.brandNavy)
                            .lineLimit(2)
                    }
                    Spacer()
                    Button {
                        withAnimation { store.removeFromCart(item) }
                    } label: {
                        Image(systemName: "trash")
                            .font(.footnote)
                            .foregroundStyle(Color.textMuted)
                    }
                    .buttonStyle(.plain)
                }
                Text("\(item.color.name) • \(item.lens.title)\(item.hasPrescription ? " • Prescription" : "")")
                    .font(.caption)
                    .foregroundStyle(Color.textMuted)
                    .lineLimit(1)
                HStack {
                    Text(PriceFormatter.rupee(item.lineTotal))
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(Color.brandNavy)
                    Spacer()
                    QuantityStepper(
                        quantity: item.quantity,
                        onDecrement: { withAnimation { store.decrement(item) } },
                        onIncrement: { withAnimation { store.increment(item) } }
                    )
                }
            }
        }
        .padding(12)
        .cardStyle(radius: 16)
    }
}
