//
//  Models.swift
//  optofusion 2
//
//  Data models for the OptoFusion eyewear store.
//

import Foundation

// MARK: - Navigation

enum AppTab: Hashable {
    case home, search, wishlist, cart, account
}

// MARK: - Product taxonomy

enum ProductCategory: String, CaseIterable, Identifiable, Hashable {
    case eyeglasses = "Eyeglasses"
    case sunglasses = "Sunglasses"
    case computer = "Computer Glasses"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .eyeglasses: return "eyeglasses"
        case .sunglasses: return "sun.max.fill"
        case .computer: return "desktopcomputer"
        }
    }

    var tagline: String {
        switch self {
        case .eyeglasses: return "Everyday clarity"
        case .sunglasses: return "UV400 protection"
        case .computer: return "Blue light shield"
        }
    }
}

enum FrameShape: String, CaseIterable, Identifiable, Hashable {
    case round, rectangle, square, catEye, aviator, wayfarer, browline, oval

    var id: String { rawValue }

    var title: String {
        switch self {
        case .round: return "Round"
        case .rectangle: return "Rectangle"
        case .square: return "Square"
        case .catEye: return "Cat-Eye"
        case .aviator: return "Aviator"
        case .wayfarer: return "Wayfarer"
        case .browline: return "Browline"
        case .oval: return "Oval"
        }
    }
}

enum Gender: String, CaseIterable, Identifiable, Hashable {
    case men, women, unisex, kids

    var id: String { rawValue }

    var title: String {
        switch self {
        case .men: return "Men"
        case .women: return "Women"
        case .unisex: return "Unisex"
        case .kids: return "Kids"
        }
    }
}

struct FrameColor: Identifiable, Hashable {
    let name: String
    let hex: String

    var id: String { name }

    var isLight: Bool {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)
        let r = Int((value >> 16) & 0xFF)
        let g = Int((value >> 8) & 0xFF)
        let b = Int(value & 0xFF)
        return (r + g + b) / 3 > 160
    }
}

struct LensOption: Identifiable, Hashable {
    let title: String
    let subtitle: String
    let priceAdder: Int

    var id: String { title }
}

struct Review: Identifiable, Hashable {
    let id = UUID()
    let author: String
    let rating: Int
    let comment: String
    let date: String
}

struct ProductSpec: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let value: String
}

// MARK: - Product

struct Product: Identifiable, Hashable {
    let id: UUID
    let name: String
    let brand: String
    let category: ProductCategory
    let price: Int
    let originalPrice: Int
    let shape: FrameShape
    let gender: Gender
    let colors: [FrameColor]
    let imageURLs: [String]
    let summary: String
    let material: String
    let size: String
    let weight: String
    let rating: Double
    let reviewCount: Int
    let reviews: [Review]
    let isTrending: Bool
    let isBestSeller: Bool
    let isNewArrival: Bool
    let isSpecialOffer: Bool

    init(
        name: String,
        brand: String,
        category: ProductCategory,
        price: Int,
        originalPrice: Int,
        shape: FrameShape,
        gender: Gender,
        colors: [FrameColor],
        imageURLs: [String],
        summary: String,
        material: String,
        size: String,
        weight: String,
        rating: Double,
        reviewCount: Int,
        reviews: [Review] = [],
        isTrending: Bool = false,
        isBestSeller: Bool = false,
        isNewArrival: Bool = false,
        isSpecialOffer: Bool = false
    ) {
        self.id = UUID()
        self.name = name
        self.brand = brand
        self.category = category
        self.price = price
        self.originalPrice = originalPrice
        self.shape = shape
        self.gender = gender
        self.colors = colors
        self.imageURLs = imageURLs
        self.summary = summary
        self.material = material
        self.size = size
        self.weight = weight
        self.rating = rating
        self.reviewCount = reviewCount
        self.reviews = reviews
        self.isTrending = isTrending
        self.isBestSeller = isBestSeller
        self.isNewArrival = isNewArrival
        self.isSpecialOffer = isSpecialOffer
    }

    var primaryImage: String { imageURLs.first ?? "" }

    var discountPercent: Int {
        guard originalPrice > price, originalPrice > 0 else { return 0 }
        return Int(((Double(originalPrice - price) / Double(originalPrice)) * 100).rounded())
    }

    var specs: [ProductSpec] {
        [
            ProductSpec(title: "Brand", value: brand),
            ProductSpec(title: "Category", value: category.rawValue),
            ProductSpec(title: "Frame Shape", value: shape.title),
            ProductSpec(title: "Frame Material", value: material),
            ProductSpec(title: "Gender", value: gender.title),
            ProductSpec(title: "Frame Size", value: size),
            ProductSpec(title: "Weight", value: weight),
            ProductSpec(title: "Warranty", value: "1 Year Manufacturer Warranty")
        ]
    }
}

// MARK: - Cart

struct CartItem: Identifiable, Hashable {
    let id = UUID()
    let product: Product
    let color: FrameColor
    let lens: LensOption
    let hasPrescription: Bool
    var quantity: Int

    var unitPrice: Int { product.price + lens.priceAdder }
    var lineTotal: Int { unitPrice * quantity }
}

// MARK: - Coupons

struct Coupon: Identifiable, Hashable {
    let code: String
    let detail: String
    let percentOff: Int
    let maxDiscount: Int
    let minSubtotal: Int

    var id: String { code }

    func discount(on subtotal: Int) -> Int {
        guard subtotal >= minSubtotal else { return 0 }
        let raw = subtotal * percentOff / 100
        return min(raw, maxDiscount)
    }
}

// MARK: - Address

struct Address: Identifiable, Hashable {
    let id: UUID
    var fullName: String
    var phone: String
    var line1: String
    var line2: String
    var city: String
    var state: String
    var pincode: String
    var isDefault: Bool

    init(
        id: UUID = UUID(),
        fullName: String,
        phone: String,
        line1: String,
        line2: String = "",
        city: String,
        state: String,
        pincode: String,
        isDefault: Bool = false
    ) {
        self.id = id
        self.fullName = fullName
        self.phone = phone
        self.line1 = line1
        self.line2 = line2
        self.city = city
        self.state = state
        self.pincode = pincode
        self.isDefault = isDefault
    }

    var oneLine: String {
        var parts = [line1]
        if !line2.isEmpty { parts.append(line2) }
        parts.append(city)
        parts.append("\(state) - \(pincode)")
        return parts.joined(separator: ", ")
    }
}

// MARK: - Prescription

struct Prescription: Identifiable, Hashable {
    let id = UUID()
    var name: String
    var rightEye: String
    var leftEye: String
    var notes: String
    var dateAdded: Date
}

// MARK: - Payment

enum PaymentMethod: String, CaseIterable, Identifiable, Hashable {
    case upi = "UPI"
    case card = "Credit / Debit Card"
    case netBanking = "Net Banking"
    case cod = "Cash on Delivery"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .upi: return "indianrupeesign.circle.fill"
        case .card: return "creditcard.fill"
        case .netBanking: return "building.columns.fill"
        case .cod: return "banknote.fill"
        }
    }

    var subtitle: String {
        switch self {
        case .upi: return "GPay, PhonePe, Paytm and more"
        case .card: return "Visa, Mastercard, RuPay, Amex"
        case .netBanking: return "All major Indian banks"
        case .cod: return "Pay in cash when it arrives"
        }
    }
}

// MARK: - Order

struct Order: Identifiable, Hashable {
    let id = UUID()
    let orderNumber: String
    let items: [CartItem]
    let subtotal: Int
    let discount: Int
    let deliveryFee: Int
    let total: Int
    let paymentMethod: PaymentMethod
    let address: Address
    let date: Date

    var itemCount: Int { items.reduce(0) { $0 + $1.quantity } }
}
