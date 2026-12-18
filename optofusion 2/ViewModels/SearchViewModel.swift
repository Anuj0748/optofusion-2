//
//  SearchViewModel.swift
//  optofusion 2
//
//  Handles search text, suggestions, filters and sorting.
//

import Foundation
import Observation

enum SortOption: String, CaseIterable, Identifiable {
    case relevance = "Relevance"
    case priceLowHigh = "Price: Low to High"
    case priceHighLow = "Price: High to Low"
    case topRated = "Top Rated"
    case biggestDiscount = "Biggest Discount"
    case newest = "New Arrivals"

    var id: String { rawValue }
    var title: String { rawValue }

    var icon: String {
        switch self {
        case .relevance: return "sparkles"
        case .priceLowHigh: return "arrow.up"
        case .priceHighLow: return "arrow.down"
        case .topRated: return "star.fill"
        case .biggestDiscount: return "tag.fill"
        case .newest: return "clock.fill"
        }
    }
}

enum PriceRange: String, CaseIterable, Identifiable {
    case under1000 = "Under ₹1,000"
    case from1000to2000 = "₹1,000 – ₹2,000"
    case from2000to3000 = "₹2,000 – ₹3,000"
    case above3000 = "₹3,000 & Above"

    var id: String { rawValue }

    func contains(_ price: Int) -> Bool {
        switch self {
        case .under1000: return price < 1000
        case .from1000to2000: return price >= 1000 && price <= 2000
        case .from2000to3000: return price > 2000 && price <= 3000
        case .above3000: return price > 3000
        }
    }
}

@Observable
final class SearchViewModel {

    let products: [Product]

    var query: String = ""
    var sort: SortOption = .relevance
    var priceRange: PriceRange?
    var selectedBrands: Set<String> = []
    var selectedShapes: Set<FrameShape> = []
    var selectedGenders: Set<Gender> = []
    var selectedColors: Set<String> = []

    init(products: [Product] = SampleData.products) {
        self.products = products
    }

    var trimmedQuery: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: Filter option sources

    var brands: [String] {
        Array(Set(products.map(\.brand))).sorted()
    }

    var shapes: [FrameShape] {
        FrameShape.allCases.filter { shape in products.contains { $0.shape == shape } }
    }

    var genders: [Gender] {
        Gender.allCases.filter { gender in products.contains { $0.gender == gender } }
    }

    var colors: [FrameColor] {
        var seen = Set<String>()
        var result: [FrameColor] = []
        for product in products {
            for color in product.colors where seen.insert(color.name).inserted {
                result.append(color)
            }
        }
        return result
    }

    var activeFilterCount: Int {
        (priceRange == nil ? 0 : 1)
            + selectedBrands.count
            + selectedShapes.count
            + selectedGenders.count
            + selectedColors.count
    }

    var hasActiveFilters: Bool { activeFilterCount > 0 }

    // MARK: Suggestions

    var suggestions: [String] {
        let q = trimmedQuery.lowercased()
        guard !q.isEmpty else { return [] }
        var pool: [String] = []
        pool.append(contentsOf: products.map(\.name))
        pool.append(contentsOf: products.map(\.brand))
        pool.append(contentsOf: ProductCategory.allCases.map(\.rawValue))
        pool.append(contentsOf: colors.map(\.name))
        pool.append(contentsOf: FrameShape.allCases.map(\.title))
        pool.append(contentsOf: Gender.allCases.map(\.title))
        var seen = Set<String>()
        let matches = pool.filter { $0.lowercased().contains(q) && seen.insert($0.lowercased()).inserted }
        return Array(matches.prefix(6))
    }

    // MARK: Results

    var results: [Product] {
        let q = trimmedQuery.lowercased()
        var filtered = products.filter { product in
            if !q.isEmpty {
                let haystack = (
                    [product.name, product.brand, product.category.rawValue, product.shape.title, product.gender.title]
                        + product.colors.map(\.name)
                )
                .joined(separator: " ")
                .lowercased()
                guard haystack.contains(q) else { return false }
            }
            if let priceRange, !priceRange.contains(product.price) { return false }
            if !selectedBrands.isEmpty, !selectedBrands.contains(product.brand) { return false }
            if !selectedShapes.isEmpty, !selectedShapes.contains(product.shape) { return false }
            if !selectedGenders.isEmpty, !selectedGenders.contains(product.gender) { return false }
            if !selectedColors.isEmpty, !product.colors.contains(where: { selectedColors.contains($0.name) }) { return false }
            return true
        }

        switch sort {
        case .relevance:
            break
        case .priceLowHigh:
            filtered.sort { $0.price < $1.price }
        case .priceHighLow:
            filtered.sort { $0.price > $1.price }
        case .topRated:
            filtered.sort { $0.rating > $1.rating }
        case .biggestDiscount:
            filtered.sort { $0.discountPercent > $1.discountPercent }
        case .newest:
            filtered.sort { ($0.isNewArrival ? 1 : 0) > ($1.isNewArrival ? 1 : 0) }
        }
        return filtered
    }

    func resetFilters() {
        priceRange = nil
        selectedBrands = []
        selectedShapes = []
        selectedGenders = []
        selectedColors = []
    }

    func resetAll() {
        query = ""
        sort = .relevance
        resetFilters()
    }
}
