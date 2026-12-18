//
//  SampleData.swift
//  optofusion 2
//
//  Static sample catalog and demo account data.
//

import Foundation

enum SampleData {

    // MARK: Images

    private static func image(_ id: String) -> String {
        "https://images.unsplash.com/photo-\(id)?auto=format&fit=crop&w=800&q=80"
    }

    // MARK: Lens options

    static let lensOptions: [LensOption] = [
        LensOption(title: "Zero Power Lens", subtitle: "Frame only, no power needed", priceAdder: 0),
        LensOption(title: "Single Vision", subtitle: "For near or far vision correction", priceAdder: 500),
        LensOption(title: "Bifocal Lens", subtitle: "Two powers in one lens", priceAdder: 1000),
        LensOption(title: "Progressive Lens", subtitle: "Seamless vision at every distance", priceAdder: 2000)
    ]

    // MARK: Reviews

    private static func reviews(for rating: Double) -> [Review] {
        let midRating = rating >= 4.3 ? 4 : 3
        return [
            Review(author: "Rahul Sharma", rating: 5, comment: "Great build quality and very comfortable for all-day wear. The lenses are crystal clear.", date: "2 weeks ago"),
            Review(author: "Priya Verma", rating: midRating, comment: "Looks exactly like the photos. Fits well and feels premium. Delivery was quick too.", date: "1 month ago"),
            Review(author: "Arjun Mehta", rating: 4, comment: "Good value for money. The frame is lightweight and the finish is excellent.", date: "2 months ago")
        ]
    }

    // MARK: Colors

    private static let black = FrameColor(name: "Black", hex: "1C1C1E")
    private static let gold = FrameColor(name: "Gold", hex: "C9A227")
    private static let silver = FrameColor(name: "Silver", hex: "C0C0C0")
    private static let navy = FrameColor(name: "Navy", hex: "162A5A")
    private static let gunmetal = FrameColor(name: "Gunmetal", hex: "4B5563")
    private static let tortoise = FrameColor(name: "Tortoise", hex: "8B5E34")
    private static let rose = FrameColor(name: "Rose", hex: "E8A0A8")
    private static let brown = FrameColor(name: "Brown", hex: "6B4226")
    private static let blue = FrameColor(name: "Blue", hex: "2563EB")
    private static let clear = FrameColor(name: "Clear", hex: "E5E7EB")
    private static let berry = FrameColor(name: "Berry", hex: "9D4EDD")

    // MARK: Products

    static let products: [Product] = [
        // Eyeglasses
        Product(
            name: "Aster Round Metal Eyeglasses",
            brand: "OptoFusion Signature",
            category: .eyeglasses,
            price: 1299,
            originalPrice: 2499,
            shape: .round,
            gender: .unisex,
            colors: [black, gold, silver],
            imageURLs: [image("1511499767150-a48a237f0083"), image("1574258495973-f010dfbb5371")],
            summary: "Slim stainless-steel round frames with adjustable nose pads. A timeless shape that suits almost every face.",
            material: "Stainless Steel",
            size: "Medium (52-18-140)",
            weight: "14 g",
            rating: 4.6,
            reviewCount: 1284,
            reviews: reviews(for: 4.6),
            isTrending: true,
            isBestSeller: true
        ),
        Product(
            name: "Titan Matte Rectangle Frames",
            brand: "OptoFusion Pro",
            category: .eyeglasses,
            price: 1799,
            originalPrice: 3299,
            shape: .rectangle,
            gender: .men,
            colors: [black, navy, gunmetal],
            imageURLs: [image("1574258495973-f010dfbb5371"), image("1556306535-0f09a537f0a3")],
            summary: "Sharp matte-finish rectangle frames built for the modern workspace. Lightweight with a sturdy hinge.",
            material: "TR90 Polymer",
            size: "Large (54-18-145)",
            weight: "16 g",
            rating: 4.5,
            reviewCount: 942,
            reviews: reviews(for: 4.5),
            isBestSeller: true
        ),
        Product(
            name: "Luna Cat-Eye Acetate Frames",
            brand: "Luna Studio",
            category: .eyeglasses,
            price: 2199,
            originalPrice: 3999,
            shape: .catEye,
            gender: .women,
            colors: [tortoise, rose, black],
            imageURLs: [image("1591076482161-42ce6da69f67"), image("1556306535-0f09a537f0a3")],
            summary: "Hand-polished acetate cat-eye frames with a gentle lift at the corners. Confident and elegant.",
            material: "Acetate",
            size: "Medium (53-17-142)",
            weight: "21 g",
            rating: 4.7,
            reviewCount: 688,
            reviews: reviews(for: 4.7),
            isNewArrival: true
        ),
        Product(
            name: "Verve Browline Classic",
            brand: "OptoFusion Heritage",
            category: .eyeglasses,
            price: 1499,
            originalPrice: 2799,
            shape: .browline,
            gender: .unisex,
            colors: [black, brown, gold],
            imageURLs: [image("1574258495973-f010dfbb5371"), image("1584036553516-bf83210aa16c")],
            summary: "Retro browline design with a bold upper rim and slim lower metal edge. A smart heritage look.",
            material: "Acetate & Metal",
            size: "Medium (51-19-145)",
            weight: "19 g",
            rating: 4.4,
            reviewCount: 517,
            reviews: reviews(for: 4.4),
            isTrending: true
        ),
        Product(
            name: "Orbit Rimless Titanium",
            brand: "AirLite",
            category: .eyeglasses,
            price: 2899,
            originalPrice: 4999,
            shape: .round,
            gender: .unisex,
            colors: [silver, gold, gunmetal],
            imageURLs: [image("1511499767150-a48a237f0083"),image("1574258495973-f010dfbb5371")],
            summary: "Ultra-light rimless titanium frames. You will forget you are wearing them, all day long.",
            material: "Beta Titanium",
            size: "Medium (50-19-140)",
            weight: "9 g",
            rating: 4.8,
            reviewCount: 356,
            reviews: reviews(for: 4.8),
            isSpecialOffer: true
        ),
        Product(
            name: "Nova Square Full-Rim",
            brand: "OptoFusion Signature",
            category: .eyeglasses,
            price: 999,
            originalPrice: 1999,
            shape: .square,
            gender: .men,
            colors: [black, blue, gunmetal],
            imageURLs: [image("1577803645773-f96470509666"), image("1500634245200-e5245c7574ef")],
            summary: "Everyday square frames with a clean full-rim profile. Strong, flexible and budget friendly.",
            material: "TR90 Polymer",
            size: "Medium (53-17-143)",
            weight: "15 g",
            rating: 4.3,
            reviewCount: 1532,
            reviews: reviews(for: 4.3),
            isBestSeller: true,
            isSpecialOffer: true
        ),

        // Sunglasses
        Product(
            name: "Solaris Aviator Sunglasses",
            brand: "OptoFusion Sun",
            category: .sunglasses,
            price: 1999,
            originalPrice: 3499,
            shape: .aviator,
            gender: .unisex,
            colors: [gold, black, silver],
            imageURLs: [image("1572635196237-14b3f281503f"), image("1508296695146-257a814070b4")],
            summary: "Classic teardrop aviators with polarised UV400 lenses. A bold look for bright days.",
            material: "Metal",
            size: "Large (58-14-140)",
            weight: "24 g",
            rating: 4.6,
            reviewCount: 1108,
            reviews: reviews(for: 4.6),
            isTrending: true,
            isBestSeller: true
        ),
        Product(
            name: "Breeze Wayfarer Polarised",
            brand: "Coast",
            category: .sunglasses,
            price: 1599,
            originalPrice: 2999,
            shape: .wayfarer,
            gender: .unisex,
            colors: [black, tortoise],
            imageURLs: [image("1509695507497-903c140c43b0"), image("1473496169904-658ba7c44d8a")],
            summary: "The all-time favourite wayfarer shape with polarised lenses that cut glare instantly.",
            material: "Acetate",
            size: "Medium (54-18-145)",
            weight: "22 g",
            rating: 4.5,
            reviewCount: 874,
            reviews: reviews(for: 4.5),
            isTrending: true
        ),
        Product(
            name: "Coral Oversized Square Shades",
            brand: "Luna Studio",
            category: .sunglasses,
            price: 1799,
            originalPrice: 3199,
            shape: .square,
            gender: .women,
            colors: [black, brown, rose],
            imageURLs: [image("1591076482161-42ce6da69f67"), image("1473496169904-658ba7c44d8a")],
            summary: "Oversized square shades with a soft matte finish. Instant movie-star style with full UV cover.",
            material: "Acetate",
            size: "Large (56-16-142)",
            weight: "25 g",
            rating: 4.4,
            reviewCount: 312,
            reviews: reviews(for: 4.4),
            isNewArrival: true
        ),
        Product(
            name: "Velocity Sport Wrap Shades",
            brand: "OptoFusion Active",
            category: .sunglasses,
            price: 2499,
            originalPrice: 4299,
            shape: .rectangle,
            gender: .men,
            colors: [black, blue],
            imageURLs: [image("1574258495973-f010dfbb5371"),image("1511499767150-a48a237f0083")],
            summary: "Wrap-around sport shades with rubber grip arms. Built for running, riding and driving.",
            material: "Nylon & Rubber",
            size: "Large (60-14-135)",
            weight: "20 g",
            rating: 4.6,
            reviewCount: 421,
            reviews: reviews(for: 4.6),
            isNewArrival: true,
            isSpecialOffer: true
        ),

        // Computer Glasses
        Product(
            name: "ScreenGuard Blue Light Round",
            brand: "OptoFusion Tech",
            category: .computer,
            price: 1099,
            originalPrice: 1999,
            shape: .round,
            gender: .unisex,
            colors: [black, clear, navy],
            imageURLs: [image("1511499767150-a48a237f0083"), image("1500634245200-e5245c7574ef")],
            summary: "Blue-light blocking round frames that reduce eye strain during long screen hours.",
            material: "TR90 Polymer",
            size: "Medium (52-18-142)",
            weight: "13 g",
            rating: 4.5,
            reviewCount: 1326,
            reviews: reviews(for: 4.5),
            isTrending: true,
            isBestSeller: true
        ),
        Product(
            name: "Focus Blue-Light Rectangle",
            brand: "OptoFusion Tech",
            category: .computer,
            price: 1399,
            originalPrice: 2599,
            shape: .rectangle,
            gender: .men,
            colors: [black, navy, gunmetal],
            imageURLs: [image("1577803645773-f96470509666"), image("1574258495973-f010dfbb5371")],
            summary: "Slim rectangle frames with anti-glare blue-light lenses for office and gaming.",
            material: "TR90 Polymer",
            size: "Medium (54-18-144)",
            weight: "15 g",
            rating: 4.4,
            reviewCount: 765,
            reviews: reviews(for: 4.4),
            isBestSeller: true
        ),
        Product(
            name: "Zen Gaming Blue Light Pro",
            brand: "OptoFusion Active",
            category: .computer,
            price: 1699,
            originalPrice: 2999,
            shape: .wayfarer,
            gender: .unisex,
            colors: [black, gunmetal],
            imageURLs: [image("1473496169904-658ba7c44d8a"), image("1508296695146-257a814070b4")],
            summary: "Wide-view gaming frames with amber-tinted blue-light filters for late-night sessions.",
            material: "Acetate",
            size: "Large (55-17-145)",
            weight: "18 g",
            rating: 4.7,
            reviewCount: 298,
            reviews: reviews(for: 4.7),
            isNewArrival: true
        ),
        Product(
            name: "Calm Cat-Eye Screen Frames",
            brand: "Luna Studio",
            category: .computer,
            price: 1599,
            originalPrice: 2899,
            shape: .catEye,
            gender: .women,
            colors: [rose, tortoise, berry],
            imageURLs: [image("1591076482161-42ce6da69f67"),image("1511499767150-a48a237f0083")],
            summary: "Soft cat-eye computer glasses with blue-light filter and anti-fatigue coating.",
            material: "Acetate",
            size: "Medium (52-17-140)",
            weight: "19 g",
            rating: 4.6,
            reviewCount: 354,
            reviews: reviews(for: 4.6),
            isNewArrival: true,
            isSpecialOffer: true
        )
    ]

    // MARK: Coupons

    static let coupons: [Coupon] = [
        Coupon(code: "OPTO20", detail: "20% off up to ₹600 on orders above ₹1,500", percentOff: 20, maxDiscount: 600, minSubtotal: 1500),
        Coupon(code: "FUSION10", detail: "10% off up to ₹300 on orders above ₹999", percentOff: 10, maxDiscount: 300, minSubtotal: 999),
        Coupon(code: "PREMIUM15", detail: "15% off up to ₹800 on orders above ₹2,500", percentOff: 15, maxDiscount: 800, minSubtotal: 2500)
    ]

    // MARK: Account

    static let addresses: [Address] = [
        Address(
            fullName: "Anuj Singh Thakur",
            phone: "98765 43210",
            line1: "B-204, Green Residency",
            line2: "Sector 62",
            city: "Noida",
            state: "Uttar Pradesh",
            pincode: "201301",
            isDefault: true
        ),
        Address(
            fullName: "Anuj Singh Thakur",
            phone: "98765 43210",
            line1: "OptoFusion Tech Park, Tower B",
            line2: "Sector 132",
            city: "Noida",
            state: "Uttar Pradesh",
            pincode: "201304"
        )
    ]

    static let prescriptions: [Prescription] = [
        Prescription(
            name: "Anuj Singh – Single Vision",
            rightEye: "SPH -1.25 | CYL -0.50 | AXIS 90",
            leftEye: "SPH -1.00 | CYL -0.25 | AXIS 85",
            notes: "Use high-index 1.60 lenses. No bifocal required.",
            dateAdded: Date().addingTimeInterval(-60 * 60 * 24 * 45)
        )
    ]
}
