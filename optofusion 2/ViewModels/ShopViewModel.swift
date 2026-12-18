//
//  ShopViewModel.swift
//  optofusion 2
//
//  Single source of truth for catalog, cart, wishlist, orders and account data.
//

import Foundation
import Observation

@Observable
final class ShopViewModel {

    let products: [Product] = SampleData.products
    let coupons: [Coupon] = SampleData.coupons

    var cart: [CartItem] = []
    var wishlist: [Product] = []
    var orders: [Order] = []
    var addresses: [Address] = SampleData.addresses
    var prescriptions: [Prescription] = SampleData.prescriptions
    var appliedCoupon: Coupon?

    // MARK: Totals

    var cartCount: Int { cart.reduce(0) { $0 + $1.quantity } }
    var wishlistCount: Int { wishlist.count }
    var subtotal: Int { cart.reduce(0) { $0 + $1.lineTotal } }
    var couponDiscount: Int { appliedCoupon?.discount(on: subtotal) ?? 0 }

    var deliveryFee: Int {
        guard !cart.isEmpty else { return 0 }
        return (subtotal - couponDiscount) >= 999 ? 0 : 49
    }

    var total: Int { max(0, subtotal - couponDiscount + deliveryFee) }

    var freeDeliveryGap: Int { max(0, 999 - (subtotal - couponDiscount)) }

    // MARK: Wishlist

    func isWishlisted(_ product: Product) -> Bool {
        wishlist.contains { $0.id == product.id }
    }

    func toggleWishlist(_ product: Product) {
        if let index = wishlist.firstIndex(where: { $0.id == product.id }) {
            wishlist.remove(at: index)
        } else {
            wishlist.insert(product, at: 0)
        }
    }

    func removeFromWishlist(_ product: Product) {
        wishlist.removeAll { $0.id == product.id }
    }

    func moveWishlistItemToCart(_ product: Product) {
        guard let color = product.colors.first, let lens = SampleData.lensOptions.first else { return }
        addToCart(product: product, color: color, lens: lens, hasPrescription: false)
        removeFromWishlist(product)
    }

    // MARK: Cart

    func addToCart(product: Product, color: FrameColor, lens: LensOption, hasPrescription: Bool, quantity: Int = 1) {
        if let index = cart.firstIndex(where: {
            $0.product.id == product.id && $0.color == color && $0.lens == lens && $0.hasPrescription == hasPrescription
        }) {
            cart[index].quantity = min(cart[index].quantity + quantity, 10)
        } else {
            cart.append(CartItem(product: product, color: color, lens: lens, hasPrescription: hasPrescription, quantity: quantity))
        }
    }

    func removeFromCart(_ item: CartItem) {
        cart.removeAll { $0.id == item.id }
        if cart.isEmpty { appliedCoupon = nil }
    }

    func increment(_ item: CartItem) {
        updateQuantity(item, to: item.quantity + 1)
    }

    func decrement(_ item: CartItem) {
        updateQuantity(item, to: item.quantity - 1)
    }

    func updateQuantity(_ item: CartItem, to quantity: Int) {
        guard let index = cart.firstIndex(where: { $0.id == item.id }) else { return }
        cart[index].quantity = min(max(quantity, 1), 10)
    }

    // MARK: Coupons

    func applyCoupon(code: String) -> (success: Bool, message: String) {
        let cleaned = code.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard !cleaned.isEmpty else { return (false, "Enter a coupon code.") }
        guard let coupon = coupons.first(where: { $0.code == cleaned }) else {
            return (false, "Invalid coupon code.")
        }
        guard subtotal >= coupon.minSubtotal else {
            let gap = coupon.minSubtotal - subtotal
            return (false, "Add items worth \(PriceFormatter.rupee(gap)) more to use \(coupon.code).")
        }
        appliedCoupon = coupon
        let saved = coupon.discount(on: subtotal)
        return (true, "\(coupon.code) applied. You save \(PriceFormatter.rupee(saved)).")
    }

    func removeCoupon() {
        appliedCoupon = nil
    }

    // MARK: Addresses

    func addAddress(_ address: Address) {
        var newAddress = address
        if addresses.isEmpty {
            newAddress.isDefault = true
        } else if newAddress.isDefault {
            for index in addresses.indices { addresses[index].isDefault = false }
        }
        addresses.append(newAddress)
    }

    func deleteAddress(_ address: Address) {
        addresses.removeAll { $0.id == address.id }
        if !addresses.isEmpty, !addresses.contains(where: { $0.isDefault }) {
            addresses[0].isDefault = true
        }
    }

    func setDefaultAddress(_ address: Address) {
        for index in addresses.indices {
            addresses[index].isDefault = addresses[index].id == address.id
        }
    }

    // MARK: Prescriptions

    func addPrescription(_ prescription: Prescription) {
        prescriptions.insert(prescription, at: 0)
    }

    // MARK: Orders

    @discardableResult
    func placeOrder(address: Address, payment: PaymentMethod) -> Order {
        let number = "OF" + String(format: "%06d", Int.random(in: 100000...999999))
        let order = Order(
            orderNumber: number,
            items: cart,
            subtotal: subtotal,
            discount: couponDiscount,
            deliveryFee: deliveryFee,
            total: total,
            paymentMethod: payment,
            address: address,
            date: Date()
        )
        orders.insert(order, at: 0)
        cart.removeAll()
        appliedCoupon = nil
        return order
    }
}
