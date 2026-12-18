//
//  AccountView.swift
//  optofusion 2
//
//  Account screen with profile, orders, addresses, prescriptions, settings and help.
//

import SwiftUI

struct AccountView: View {
    @Environment(ShopViewModel.self) private var store
    @Environment(TabRouter.self) private var router
    @AppStorage("pushNotifications") private var pushNotifications = true
    @AppStorage("orderUpdates") private var orderUpdates = true
    @AppStorage("offersAndPromotions") private var offersAndPromotions = true
    @AppStorage("faceIdLock") private var faceIdLock = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: 20) {
                profileCard
                statsRow
                menuList
                signOutButton
                versionText
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .background(Color.brandBackground.ignoresSafeArea())
        .navigationTitle("Account")
        .navigationBarTitleDisplayMode(.large)
    }

    // MARK: Profile

    private var profileCard: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(LinearGradient(colors: [Color.brandBlue, Color.brandNavy], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 62, height: 62)
                Text("AT")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text("Anuj Singh Thakur")
                    .font(.system(size: 19, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.brandNavy)
                Text("anuj@optofusion.com")
                    .font(.footnote)
                    .foregroundStyle(Color.textMuted)
                Text("Premium Member")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.brandOrange)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.brandOrange.opacity(0.1), in: Capsule())
            }
            Spacer()
        }
        .padding(14)
        .cardStyle(radius: 18)
    }

    // MARK: Stats

    private var statsRow: some View {
        HStack(spacing: 12) {
            statCard(title: "Orders", value: "\(store.orders.count)", icon: "shippingbox.fill")
            statCard(title: "Wishlist", value: "\(store.wishlistCount)", icon: "heart.fill")
            statCard(title: "Prescriptions", value: "\(store.prescriptions.count)", icon: "doc.text.fill")
        }
    }

    private func statCard(title: String, value: String, icon: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundStyle(Color.brandBlue)
            Text(value)
                .font(.system(size: 18, weight: .heavy, design: .rounded))
                .foregroundStyle(Color.brandNavy)
            Text(title)
                .font(.caption)
                .foregroundStyle(Color.textMuted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .cardStyle(radius: 16)
    }

    // MARK: Menu

    private var menuList: some View {
        VStack(spacing: 10) {
            NavigationLink { OrdersView() } label: {
                AccountRow(icon: "shippingbox.fill", title: "My Orders", subtitle: "\(store.orders.count) order\(store.orders.count == 1 ? "" : "s") placed", tint: .brandBlue)
            }
            .buttonStyle(.plain)

            NavigationLink { AddressesView() } label: {
                AccountRow(icon: "mappin.and.ellipse", title: "Saved Addresses", subtitle: "\(store.addresses.count) address\(store.addresses.count == 1 ? "" : "es") saved", tint: .brandOrange)
            }
            .buttonStyle(.plain)

            NavigationLink { PrescriptionView() } label: {
                AccountRow(icon: "eyeglasses", title: "Prescription Details", subtitle: "\(store.prescriptions.count) saved", tint: .brandNavy)
            }
            .buttonStyle(.plain)

            NavigationLink { SettingsView() } label: {
                AccountRow(icon: "gearshape.fill", title: "Settings", subtitle: "Notifications, privacy & more", tint: .brandGreen)
            }
            .buttonStyle(.plain)

            NavigationLink { HelpSupportView() } label: {
                AccountRow(icon: "questionmark.circle.fill", title: "Help & Support", subtitle: "FAQs and contact us", tint: .brandBlue)
            }
            .buttonStyle(.plain)
        }
    }

    private var signOutButton: some View {
        Button {
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                Text("Log Out")
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Color.red)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(Color.red.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var versionText: some View {
        Text("OptoFusion v1.0.0 • Build 1")
            .font(.caption)
            .foregroundStyle(Color.textMuted)
            .frame(maxWidth: .infinity)
            .padding(.top, 4)
    }
}

// MARK: - Account row

struct AccountRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let tint: Color

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(tint.opacity(0.12))
                    .frame(width: 38, height: 38)
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(tint)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.brandNavy)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(Color.textMuted)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.textMuted)
        }
        .padding(12)
        .cardStyle(radius: 14)
    }
}

// MARK: - Orders view

struct OrdersView: View {
    @Environment(ShopViewModel.self) private var store

    var body: some View {
        Group {
            if store.orders.isEmpty {
                ContentUnavailableView(
                    "No orders yet",
                    systemImage: "shippingbox",
                    description: Text("Your placed orders will appear here.")
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 12) {
                        ForEach(store.orders) { order in
                            orderCard(order)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 24)
                }
            }
        }
        .background(Color.brandBackground.ignoresSafeArea())
        .navigationTitle("My Orders")
        .navigationBarTitleDisplayMode(.large)
    }

    private func orderCard(_ order: Order) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(order.orderNumber)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Color.brandNavy)
                Spacer()
                Text("Confirmed")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.brandGreen)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.brandGreen.opacity(0.1), in: Capsule())
            }
            Text(order.date.formatted(date: .abbreviated, time: .shortened))
                .font(.caption)
                .foregroundStyle(Color.textMuted)
            VStack(spacing: 6) {
                ForEach(order.items) { item in
                    HStack(spacing: 8) {
                        ProductImage(urlString: item.product.primaryImage)
                            .frame(width: 34, height: 34)
                            .background(Color.brandImageBackground, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        Text("\(item.product.name) x\(item.quantity)")
                            .font(.caption)
                            .foregroundStyle(Color.textMuted)
                            .lineLimit(1)
                        Spacer()
                        Text(PriceFormatter.rupee(item.lineTotal))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.brandNavy)
                    }
                }
            }
            Divider()
            HStack {
                Text("\(order.itemCount) item\(order.itemCount == 1 ? "" : "s") • \(order.paymentMethod.rawValue)")
                    .font(.caption)
                    .foregroundStyle(Color.textMuted)
                Spacer()
                Text(PriceFormatter.rupee(order.total))
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Color.brandNavy)
            }
        }
        .padding(14)
        .cardStyle(radius: 16)
    }
}

// MARK: - Addresses view

struct AddressesView: View {
    @Environment(ShopViewModel.self) private var store
    @State private var showAddressForm = false

    var body: some View {
        Group {
            if store.addresses.isEmpty {
                ContentUnavailableView(
                    "No addresses saved",
                    systemImage: "mappin.slash",
                    description: Text("Add a delivery address to speed up checkout.")
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 12) {
                        ForEach(store.addresses) { address in
                            addressCard(address)
                        }
                        Button {
                            showAddressForm = true
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "plus.circle.fill")
                                Text("Add New Address")
                            }
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.brandBlue)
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
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 24)
                }
            }
        }
        .background(Color.brandBackground.ignoresSafeArea())
        .navigationTitle("Saved Addresses")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAddressForm = true
                } label: {
                    Image(systemName: "plus")
                }
                .foregroundStyle(Color.brandNavy)
            }
        }
        .sheet(isPresented: $showAddressForm) {
            AddressFormView { newAddress in
                store.addAddress(newAddress)
            }
        }
    }

    private func addressCard(_ address: Address) -> some View {
        VStack(alignment: .leading, spacing: 6) {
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
                Spacer()
                Button {
                    withAnimation { store.deleteAddress(address) }
                } label: {
                    Image(systemName: "trash")
                        .font(.footnote)
                        .foregroundStyle(Color.textMuted)
                }
                .buttonStyle(.plain)
            }
            Text(address.oneLine)
                .font(.caption)
                .foregroundStyle(Color.textMuted)
                .multilineTextAlignment(.leading)
            Text(address.phone)
                .font(.caption)
                .foregroundStyle(Color.textMuted)
            if !address.isDefault {
                Button {
                    store.setDefaultAddress(address)
                } label: {
                    Text("Set as default")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.brandBlue)
                }
                .buttonStyle(.plain)
                .padding(.top, 2)
            }
        }
        .padding(12)
        .cardStyle(radius: 14)
    }
}

// MARK: - Prescription view

struct PrescriptionView: View {
    @Environment(ShopViewModel.self) private var store
    @State private var showForm = false

    var body: some View {
        Group {
            if store.prescriptions.isEmpty {
                ContentUnavailableView(
                    "No prescriptions saved",
                    systemImage: "doc.text",
                    description: Text("Add your prescription details for a perfect fit.")
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 12) {
                        ForEach(store.prescriptions) { prescription in
                            prescriptionCard(prescription)
                        }
                        Button {
                            showForm = true
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "plus.circle.fill")
                                Text("Add Prescription")
                            }
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.brandBlue)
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
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 24)
                }
            }
        }
        .background(Color.brandBackground.ignoresSafeArea())
        .navigationTitle("Prescription Details")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showForm = true } label: { Image(systemName: "plus") }
                    .foregroundStyle(Color.brandNavy)
            }
        }
        .sheet(isPresented: $showForm) {
            PrescriptionFormView { prescription in
                store.addPrescription(prescription)
            }
        }
    }

    private func prescriptionCard(_ prescription: Prescription) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(prescription.name)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Color.brandNavy)
                Spacer()
                Text(prescription.dateAdded.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundStyle(Color.textMuted)
            }
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Right Eye")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Color.brandBlue)
                    Text(prescription.rightEye)
                        .font(.caption)
                        .foregroundStyle(Color.textMuted)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("Left Eye")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Color.brandBlue)
                    Text(prescription.leftEye)
                        .font(.caption)
                        .foregroundStyle(Color.textMuted)
                }
            }
            if !prescription.notes.isEmpty {
                Text(prescription.notes)
                    .font(.caption)
                    .foregroundStyle(Color.textMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(14)
        .cardStyle(radius: 16)
    }
}

struct PrescriptionFormView: View {
    @Environment(\.dismiss) private var dismiss
    let onSave: (Prescription) -> Void

    @State private var name = ""
    @State private var rightEye = ""
    @State private var leftEye = ""
    @State private var notes = ""

    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
            && !rightEye.trimmingCharacters(in: .whitespaces).isEmpty
            && !leftEye.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Prescription Name") {
                    TextField("e.g. Anuj – Single Vision", text: $name)
                }
                Section("Eye Power") {
                    TextField("Right Eye (SPH / CYL / AXIS)", text: $rightEye)
                    TextField("Left Eye (SPH / CYL / AXIS)", text: $leftEye)
                }
                Section("Notes") {
                    TextField("Lens type, coating, etc.", text: $notes, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle("Add Prescription")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        let prescription = Prescription(
                            name: name,
                            rightEye: rightEye,
                            leftEye: leftEye,
                            notes: notes,
                            dateAdded: Date()
                        )
                        onSave(prescription)
                        dismiss()
                    }
                    .disabled(!isValid)
                    .fontWeight(.semibold)
                }
            }
        }
    }
}

// MARK: - Settings view

struct SettingsView: View {
    @AppStorage("pushNotifications") private var pushNotifications = true
    @AppStorage("orderUpdates") private var orderUpdates = true
    @AppStorage("offersAndPromotions") private var offersAndPromotions = true
    @AppStorage("faceIdLock") private var faceIdLock = false
    @AppStorage("darkMode") private var darkMode = false

    var body: some View {
        Form {
            Section("Notifications") {
                Toggle("Push Notifications", isOn: $pushNotifications)
                Toggle("Order Updates", isOn: $orderUpdates)
                Toggle("Offers & Promotions", isOn: $offersAndPromotions)
            }
            Section("Privacy & Security") {
                Toggle("Face ID Lock", isOn: $faceIdLock)
                Toggle("Dark Mode", isOn: $darkMode)
            }
            Section("About") {
                HStack {
                    Text("App Version")
                    Spacer()
                    Text("1.0.0")
                        .foregroundStyle(Color.textMuted)
                }
                HStack {
                    Text("Build")
                    Spacer()
                    Text("1")
                        .foregroundStyle(Color.textMuted)
                }
                Link("Terms & Conditions", destination: URL(string: "https://www.apple.com")!)
                Link("Privacy Policy", destination: URL(string: "https://www.apple.com")!)
            }
            Section {
                Button("Clear Cache") { }
                    .foregroundStyle(Color.brandBlue)
                Button("Delete Account") { }
                    .foregroundStyle(Color.red)
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.large)
    }
}

// MARK: - Help & support view

struct HelpSupportView: View {
    private let faqs: [(String, String)] = [
        ("How do I apply a coupon?", "Enter the coupon code on the cart screen and tap Apply. Available coupons are listed below the input field."),
        ("Can I return a frame?", "Yes. Frames can be returned within 14 days of delivery in original condition."),
        ("How do prescription lenses work?", "Choose a lens type on the product page and toggle prescription. We use your saved prescription automatically."),
        ("How long does delivery take?", "Standard delivery takes 3 to 5 business days. Express delivery is available at checkout."),
        ("Is there free delivery?", "Yes. Orders above ₹999 qualify for free delivery.")
    ]

    var body: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: 14) {
                contactCard
                Text("Frequently Asked Questions")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Color.brandNavy)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 4)
                ForEach(faqs, id: \.0) { faq in
                    DisclosureGroup {
                        Text(faq.1)
                            .font(.footnote)
                            .foregroundStyle(Color.textMuted)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 6)
                    } label: {
                        Text(faq.0)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.brandNavy)
                    }
                    .padding(12)
                    .cardStyle(radius: 14)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .background(Color.brandBackground.ignoresSafeArea())
        .navigationTitle("Help & Support")
        .navigationBarTitleDisplayMode(.large)
    }

    private var contactCard: some View {
        VStack(spacing: 10) {
            Text("Need help? We are here for you.")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Color.brandNavy)
                .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 10) {
                contactButton(icon: "phone.fill", title: "Call Us", color: .brandGreen)
                contactButton(icon: "envelope.fill", title: "Email", color: .brandBlue)
                contactButton(icon: "bubble.left.and.bubble.right.fill", title: "Chat", color: .brandOrange)
            }
        }
        .padding(14)
        .cardStyle(radius: 16)
    }

    private func contactButton(icon: String, title: String, color: Color) -> some View {
        Button {
        } label: {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundStyle(color)
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.brandNavy)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(color.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
