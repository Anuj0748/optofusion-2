//
//  CheckoutView.swift
//  optofusion 2
//
//  Checkout flow with address, order summary and payment selection.
//

import SwiftUI

struct CheckoutView: View {
    @Environment(ShopViewModel.self) private var store
    @Environment(TabRouter.self) private var router
    @Environment(\.dismiss) private var dismiss

    @State private var selectedAddressID: UUID?
    @State private var selectedPayment: PaymentMethod = .upi
    @State private var showAddressForm = false
    @State private var placedOrder: Order?

    var body: some View {
        ZStack {
            ScrollView(showsIndicators: false) {
                LazyVStack(alignment: .leading, spacing: 18) {
                    sectionTitle("Delivery Address")
                    addressSection

                    sectionTitle("Order Summary")
                    orderSummary

                    sectionTitle("Payment Method")
                    paymentSection
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .background(Color.brandBackground.ignoresSafeArea())

            if let placedOrder {
                successOverlay(order: placedOrder)
                    .transition(.opacity)
            }
        }
        .navigationTitle("Checkout")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.white, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .safeAreaInset(edge: .bottom) {
            if placedOrder == nil {
                Button {
                    placeOrder()
                } label: {
                    Text("Place Order • \(PriceFormatter.rupee(store.total))")
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(store.cart.isEmpty || selectedAddressID == nil)
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 6)
                .background(Color.white.shadow(.drop(color: .black.opacity(0.07), radius: 12, x: 0, y: -4)))
            }
        }
        .onAppear {
            if selectedAddressID == nil {
                selectedAddressID = store.addresses.first(where: { $0.isDefault })?.id ?? store.addresses.first?.id
            }
        }
        .sheet(isPresented: $showAddressForm) {
            AddressFormView { newAddress in
                store.addAddress(newAddress)
                selectedAddressID = newAddress.id
            }
        }
    }

    // MARK: Address section

    private var addressSection: some View {
        VStack(spacing: 10) {
            ForEach(store.addresses) { address in
                Button {
                    selectedAddressID = address.id
                } label: {
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: selectedAddressID == address.id ? "largecircle.fill.circle" : "circle")
                            .foregroundStyle(selectedAddressID == address.id ? Color.brandBlue : Color.textMuted)
                        VStack(alignment: .leading, spacing: 3) {
                            HStack(spacing: 6) {
                                Text(address.fullName)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(Color.brandNavy)
                                if address.isDefault {
                                    Text("DEFAULT")
                                        .font(.system(size: 9, weight: .bold))
                                        .foregroundStyle(Color.brandBlue)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 3)
                                        .background(Color.brandBlue.opacity(0.1), in: Capsule())
                                }
                            }
                            Text(address.oneLine)
                                .font(.caption)
                                .foregroundStyle(Color.textMuted)
                                .multilineTextAlignment(.leading)
                            Text(address.phone)
                                .font(.caption)
                                .foregroundStyle(Color.textMuted)
                        }
                        Spacer()
                    }
                    .padding(12)
                    .background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(selectedAddressID == address.id ? Color.brandBlue : Color.brandNavy.opacity(0.08), lineWidth: selectedAddressID == address.id ? 1.5 : 1)
                    )
                }
                .buttonStyle(.plain)
            }

            Button {
                showAddressForm = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "plus.circle.fill")
                        .foregroundStyle(Color.brandBlue)
                    Text("Add New Address")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.brandBlue)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Color.brandBlue.opacity(0.35), style: StrokeStyle(lineWidth: 1, dash: [5]))
                )
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: Order summary

    private var orderSummary: some View {
        VStack(spacing: 12) {
            ForEach(store.cart) { item in
                HStack(spacing: 10) {
                    ProductImage(urlString: item.product.primaryImage)
                        .frame(width: 46, height: 46)
                        .background(Color.brandImageBackground, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.product.name)
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(Color.brandNavy)
                            .lineLimit(1)
                        Text("Qty \(item.quantity) • \(item.lens.title)")
                            .font(.caption2)
                            .foregroundStyle(Color.textMuted)
                    }
                    Spacer()
                    Text(PriceFormatter.rupee(item.lineTotal))
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Color.brandNavy)
                }
            }
            Divider()
            summaryRow("Subtotal", store.subtotal)
            if store.couponDiscount > 0 {
                summaryRow("Coupon Discount", -store.couponDiscount, color: .brandGreen)
            }
            summaryRow("Delivery", store.deliveryFee, freeText: true)
            Divider()
            HStack {
                Text("Total")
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

    private func summaryRow(_ title: String, _ amount: Int, color: Color = .brandNavy, freeText: Bool = false) -> some View {
        HStack {
            Text(title)
                .font(.footnote)
                .foregroundStyle(Color.textMuted)
            Spacer()
            Text(freeText && amount == 0 ? "FREE" : (amount < 0 ? "- " : "") + PriceFormatter.rupee(abs(amount)))
                .font(.footnote.weight(.semibold))
                .foregroundStyle(freeText && amount == 0 ? Color.brandGreen : color)
        }
    }

    // MARK: Payment section

    private var paymentSection: some View {
        VStack(spacing: 10) {
            ForEach(PaymentMethod.allCases) { method in
                Button {
                    selectedPayment = method
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: selectedPayment == method ? "largecircle.fill.circle" : "circle")
                            .foregroundStyle(selectedPayment == method ? Color.brandBlue : Color.textMuted)
                        Image(systemName: method.icon)
                            .font(.system(size: 18))
                            .foregroundStyle(Color.brandNavy)
                            .frame(width: 26)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(method.rawValue)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Color.brandNavy)
                            Text(method.subtitle)
                                .font(.caption)
                                .foregroundStyle(Color.textMuted)
                        }
                        Spacer()
                    }
                    .padding(12)
                    .background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(selectedPayment == method ? Color.brandBlue : Color.brandNavy.opacity(0.08), lineWidth: selectedPayment == method ? 1.5 : 1)
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: Helpers

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 17, weight: .bold, design: .rounded))
            .foregroundStyle(Color.brandNavy)
            .padding(.top, 4)
    }

    private func placeOrder() {
        guard let id = selectedAddressID,
              let address = store.addresses.first(where: { $0.id == id }) else { return }
        let order = store.placeOrder(address: address, payment: selectedPayment)
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            placedOrder = order
        }
    }

    private func successOverlay(order: Order) -> some View {
        VStack(spacing: 20) {
            Spacer()
            ZStack {
                Circle().fill(Color.brandGreen.opacity(0.12)).frame(width: 110, height: 110)
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 70))
                    .foregroundStyle(Color.brandGreen)
            }
            Text("Order Placed!")
                .font(.system(size: 26, weight: .heavy, design: .rounded))
                .foregroundStyle(Color.brandNavy)
            Text("Your order \(order.orderNumber) has been confirmed.")
                .font(.subheadline)
                .foregroundStyle(Color.textMuted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            VStack(spacing: 6) {
                Text("Total Paid: \(PriceFormatter.rupee(order.total))")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Color.brandNavy)
                Text("Payment: \(order.paymentMethod.rawValue)")
                    .font(.caption)
                    .foregroundStyle(Color.textMuted)
                Text("Estimated delivery: 3 - 5 business days")
                    .font(.caption)
                    .foregroundStyle(Color.textMuted)
            }
            .padding(14)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .padding(.horizontal, 32)

            Button {
                dismiss()
                router.selectedTab = .home
            } label: {
                Text("Continue Shopping")
            }
            .buttonStyle(PrimaryButtonStyle(color: .brandGreen))
            .frame(maxWidth: 260)
            .padding(.top, 4)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.brandBackground.ignoresSafeArea())
    }
}

// MARK: - Address form

struct AddressFormView: View {
    @Environment(\.dismiss) private var dismiss
    let onSave: (Address) -> Void

    @State private var fullName = ""
    @State private var phone = ""
    @State private var line1 = ""
    @State private var line2 = ""
    @State private var city = ""
    @State private var state = ""
    @State private var pincode = ""
    @State private var isDefault = false

    private var isValid: Bool {
        !fullName.trimmingCharacters(in: .whitespaces).isEmpty
            && !phone.trimmingCharacters(in: .whitespaces).isEmpty
            && !line1.trimmingCharacters(in: .whitespaces).isEmpty
            && !city.trimmingCharacters(in: .whitespaces).isEmpty
            && !pincode.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Contact") {
                    TextField("Full Name", text: $fullName)
                    TextField("Phone Number", text: $phone)
                }
                Section("Address") {
                    TextField("Address Line 1", text: $line1)
                    TextField("Address Line 2 (optional)", text: $line2)
                    TextField("City", text: $city)
                    TextField("State", text: $state)
                    TextField("Pincode", text: $pincode)
                }
                Section {
                    Toggle("Set as default address", isOn: $isDefault)
                }
            }
            .navigationTitle("New Address")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        let address = Address(
                            fullName: fullName,
                            phone: phone,
                            line1: line1,
                            line2: line2,
                            city: city,
                            state: state,
                            pincode: pincode,
                            isDefault: isDefault
                        )
                        onSave(address)
                        dismiss()
                    }
                    .disabled(!isValid)
                    .fontWeight(.semibold)
                }
            }
        }
    }
}
