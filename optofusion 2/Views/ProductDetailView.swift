//
//  ProductDetailView.swift
//  optofusion 2
//
//  Product detail with gallery, options, specs and reviews.
//

import SwiftUI

struct ProductDetailView: View {
    let product: Product

    @Environment(ShopViewModel.self) private var store
    @Environment(TabRouter.self) private var router

    @State private var selectedImage = 0
    @State private var selectedColor: FrameColor?
    @State private var selectedLens: LensOption = SampleData.lensOptions[0]
    @State private var hasPrescription = false
    @State private var showAddedAlert = false

    private var activeColor: FrameColor {
        selectedColor ?? product.colors.first ?? FrameColor(name: "Black", hex: "1C1C1E")
    }

    private var payablePrice: Int {
        product.price + selectedLens.priceAdder
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                gallery
                titleBlock
                colorSection
                lensSection
                prescriptionSection
                specsSection
                reviewsSection
            }
            .padding(.bottom, 28)
        }
        .background(Color.brandBackground.ignoresSafeArea())
        .safeAreaInset(edge: .bottom) { bottomBar }
        .navigationTitle(product.brand)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.white, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .onAppear {
            if selectedColor == nil {
                selectedColor = product.colors.first
            }
        }
        .alert("Added to Cart", isPresented: $showAddedAlert) {
            Button("View Cart") { router.selectedTab = .cart }
            Button("Continue Shopping", role: .cancel) { }
        } message: {
            Text("\(product.name) has been added to your cart.")
        }
    }

    // MARK: Gallery

    private var gallery: some View {
        ZStack(alignment: .topLeading) {
            TabView(selection: $selectedImage) {
                ForEach(Array(product.imageURLs.enumerated()), id: \.offset) { index, url in
                    ProductImage(urlString: url)
                        .frame(maxWidth: .infinity)
                        .frame(height: 310)
                        .background(Color.white)
                        .clipped()
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .automatic))
            .frame(height: 320)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(Color.brandNavy.opacity(0.06), lineWidth: 1)
            )
            .padding(.horizontal, 16)
            .padding(.top, 12)

            if product.discountPercent > 0 {
                Text("\(product.discountPercent)% OFF")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(Color.brandOrange, in: Capsule())
                    .padding(.leading, 28)
                    .padding(.top, 24)
            }
        }
    }

    // MARK: Title

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(product.brand.uppercased())
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.textMuted)
                Spacer()
                Text(product.category.rawValue)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.brandBlue)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(Color.brandBlue.opacity(0.1), in: Capsule())
            }

            Text(product.name)
                .font(.system(size: 24, weight: .heavy, design: .rounded))
                .foregroundStyle(Color.brandNavy)

            HStack(spacing: 8) {
                HStack(spacing: 3) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 12))
                        .foregroundStyle(Color.brandStars)
                    Text(String(format: "%.1f", product.rating))
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(Color.brandNavy)
                }
                Text("(\(product.reviewCount) reviews)")
                    .font(.subheadline)
                    .foregroundStyle(Color.textMuted)
                Spacer()
                if product.isSpecialOffer {
                    Text("Limited Offer")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Color.brandOrange)
                }
            }

            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(PriceFormatter.rupee(payablePrice))
                    .font(.system(size: 26, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color.brandNavy)
                if product.originalPrice > product.price {
                    Text(PriceFormatter.rupee(product.originalPrice))
                        .font(.subheadline)
                        .strikethrough()
                        .foregroundStyle(Color.textMuted)
                }
                if product.discountPercent > 0 {
                    Text("\(product.discountPercent)% OFF")
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(Color.brandGreen)
                }
            }

            Text("Inclusive of all taxes")
                .font(.caption)
                .foregroundStyle(Color.textMuted)

            Text(product.summary)
                .font(.subheadline)
                .foregroundStyle(Color.textMuted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 16)
    }

    // MARK: Color

    private var colorSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Frame Color: \(activeColor.name)")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Color.brandNavy)
            HStack(spacing: 12) {
                ForEach(product.colors) { color in
                    Button {
                        selectedColor = color
                    } label: {
                        ZStack {
                            Circle()
                                .fill(Color(hex: color.hex))
                                .frame(width: 34, height: 34)
                                .overlay(Circle().stroke(Color.black.opacity(0.12), lineWidth: 1))
                            if activeColor == color {
                                Circle()
                                    .stroke(Color.brandBlue, lineWidth: 2)
                                    .frame(width: 42, height: 42)
                                Image(systemName: "checkmark")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundStyle(color.isLight ? Color.brandNavy : .white)
                            }
                        }
                        .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.horizontal, 16)
    }

    // MARK: Lens

    private var lensSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Choose Lens Type")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Color.brandNavy)
            VStack(spacing: 10) {
                ForEach(SampleData.lensOptions) { lens in
                    Button {
                        selectedLens = lens
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: selectedLens == lens ? "largecircle.fill.circle" : "circle")
                                .foregroundStyle(selectedLens == lens ? Color.brandBlue : Color.textMuted)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(lens.title)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(Color.brandNavy)
                                Text(lens.subtitle)
                                    .font(.caption)
                                    .foregroundStyle(Color.textMuted)
                            }
                            Spacer()
                            Text(lens.priceAdder == 0 ? "Free" : "+ \(PriceFormatter.rupee(lens.priceAdder))")
                                .font(.footnote.weight(.bold))
                                .foregroundStyle(lens.priceAdder == 0 ? Color.brandGreen : Color.brandNavy)
                        }
                        .padding(12)
                        .background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(selectedLens == lens ? Color.brandBlue : Color.brandNavy.opacity(0.08), lineWidth: selectedLens == lens ? 1.5 : 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.horizontal, 16)
    }

    // MARK: Prescription

    private var prescriptionSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Prescription Lens")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(Color.brandNavy)
                    Text("Use your saved prescription for a perfect fit.")
                        .font(.caption)
                        .foregroundStyle(Color.textMuted)
                }
                Spacer()
                Toggle("", isOn: $hasPrescription)
                    .labelsHidden()
                    .tint(Color.brandBlue)
            }

            if hasPrescription {
                if let prescription = store.prescriptions.first {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(prescription.name)
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(Color.brandNavy)
                        Text("Right Eye: \(prescription.rightEye)")
                            .font(.caption)
                            .foregroundStyle(Color.textMuted)
                        Text("Left Eye: \(prescription.leftEye)")
                            .font(.caption)
                            .foregroundStyle(Color.textMuted)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.brandBlue.opacity(0.06), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                } else {
                    Text("No saved prescription found. Add one from your account.")
                        .font(.caption)
                        .foregroundStyle(Color.textMuted)
                }
            }
        }
        .padding(14)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .padding(.horizontal, 16)
    }

    // MARK: Specs

    private var specsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Specifications")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Color.brandNavy)
            VStack(spacing: 0) {
                ForEach(Array(product.specs.enumerated()), id: \.element.id) { index, spec in
                    HStack {
                        Text(spec.title)
                            .font(.footnote)
                            .foregroundStyle(Color.textMuted)
                        Spacer()
                        Text(spec.value)
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(Color.brandNavy)
                            .multilineTextAlignment(.trailing)
                    }
                    .padding(.vertical, 9)
                    if index < product.specs.count - 1 {
                        Divider()
                    }
                }
            }
        }
        .padding(14)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .padding(.horizontal, 16)
    }

    // MARK: Reviews

    private var reviewsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Ratings & Reviews")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Color.brandNavy)

            HStack(spacing: 16) {
                VStack(spacing: 2) {
                    Text(String(format: "%.1f", product.rating))
                        .font(.system(size: 34, weight: .heavy, design: .rounded))
                        .foregroundStyle(Color.brandNavy)
                    RatingStars(rating: product.rating, size: 12)
                    Text("\(product.reviewCount) ratings")
                        .font(.caption)
                        .foregroundStyle(Color.textMuted)
                }
                .frame(width: 90)

                VStack(alignment: .leading, spacing: 4) {
                    ForEach(5...5, id: \.self) { _ in
                        HStack(spacing: 6) {
                            Text("5★")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Color.brandNavy)
                                .frame(width: 30, alignment: .leading)
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Capsule().fill(Color.brandBackground).frame(height: 6)
                                    Capsule().fill(Color.brandStars).frame(width: geo.size.width * 0.72, height: 6)
                                }
                            }
                            .frame(height: 6)
                            Text("72%")
                                .font(.caption2)
                                .foregroundStyle(Color.textMuted)
                                .frame(width: 34, alignment: .trailing)
                        }
                    }
                }
            }
            .padding(12)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))

            ForEach(product.reviews) { review in
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        ZStack {
                            Circle().fill(Color.brandBlue.opacity(0.12)).frame(width: 32, height: 32)
                            Text(String(review.author.prefix(1)))
                                .font(.footnote.weight(.bold))
                                .foregroundStyle(Color.brandBlue)
                        }
                        VStack(alignment: .leading, spacing: 0) {
                            Text(review.author)
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(Color.brandNavy)
                            Text(review.date)
                                .font(.caption2)
                                .foregroundStyle(Color.textMuted)
                        }
                        Spacer()
                        RatingStars(rating: Double(review.rating), size: 10)
                    }
                    Text(review.comment)
                        .font(.footnote)
                        .foregroundStyle(Color.textMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(12)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
        .padding(.horizontal, 16)
    }

    // MARK: Bottom bar

    private var bottomBar: some View {
        HStack(spacing: 12) {
            Button {
                withAnimation { store.toggleWishlist(product) }
            } label: {
                Image(systemName: store.isWishlisted(product) ? "heart.fill" : "heart")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(store.isWishlisted(product) ? Color.red : Color.brandNavy)
                    .frame(width: 52, height: 52)
                    .background(Color.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Color.brandNavy.opacity(0.15), lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)

            Button {
                store.addToCart(product: product, color: activeColor, lens: selectedLens, hasPrescription: hasPrescription)
                showAddedAlert = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "cart.badge.plus")
                    Text("Add to Cart • \(PriceFormatter.rupee(payablePrice))")
                }
            }
            .buttonStyle(PrimaryButtonStyle())
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 6)
        .background(Color.white.shadow(.drop(color: .black.opacity(0.07), radius: 12, x: 0, y: -4)))
    }
}
