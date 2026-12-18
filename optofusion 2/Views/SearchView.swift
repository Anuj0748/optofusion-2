//
//  SearchView.swift
//  optofusion 2
//
//  Search, suggestions, filters, sorting and two-column results grid.
//

import SwiftUI

struct SearchView: View {
    @Environment(SearchViewModel.self) private var vm
    @FocusState private var isSearchFocused: Bool
    @State private var showFilters = false

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    var body: some View {
        @Bindable var vm = vm
        VStack(spacing: 0) {
            searchBar(query: $vm.query)
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 10)

            if isSearchFocused && !vm.trimmedQuery.isEmpty && !vm.suggestions.isEmpty {
                suggestionsPanel(query: $vm.query)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 10)
            }

            controlsBar
                .padding(.horizontal, 16)
                .padding(.bottom, 10)

            ScrollView(showsIndicators: false) {
                LazyVStack(alignment: .leading, spacing: 14) {
                    if vm.trimmedQuery.isEmpty && !vm.hasActiveFilters {
                        popularSearches
                    }

                    Text("\(vm.results.count) product\(vm.results.count == 1 ? "" : "s")")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(Color.textMuted)
                        .padding(.horizontal, 16)

                    if vm.results.isEmpty {
                        emptyResults
                    } else {
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(vm.results) { product in
                                ProductCard(product: product)
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                }
                .padding(.bottom, 24)
            }
        }
        .background(Color.brandBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showFilters) {
            FilterSheet()
        }
    }

    // MARK: Search bar

    private func searchBar(query: Binding<String>) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Color.brandBlue)
            TextField("Search products, brands, categories...", text: query)
                .focused($isSearchFocused)
                .submitLabel(.search)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .font(.subheadline)
                .onSubmit { isSearchFocused = false }
            if !query.wrappedValue.isEmpty {
                Button {
                    query.wrappedValue = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color.textMuted)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .shadow(color: Color.brandNavy.opacity(0.06), radius: 8, x: 0, y: 3)
    }

    // MARK: Suggestions

    private func suggestionsPanel(query: Binding<String>) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(vm.suggestions.enumerated()), id: \.element) { index, suggestion in
                Button {
                    query.wrappedValue = suggestion
                    isSearchFocused = false
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass")
                            .font(.footnote)
                            .foregroundStyle(Color.textMuted)
                        Text(suggestion)
                            .font(.subheadline)
                            .foregroundStyle(Color.brandNavy)
                            .lineLimit(1)
                        Spacer()
                        Image(systemName: "arrow.up.left")
                            .font(.caption)
                            .foregroundStyle(Color.textMuted)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 11)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                if index < vm.suggestions.count - 1 {
                    Divider().padding(.leading, 38)
                }
            }
        }
        .background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .shadow(color: Color.brandNavy.opacity(0.08), radius: 10, x: 0, y: 4)
    }

    // MARK: Filter and sort bar

    private var controlsBar: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                Button {
                    showFilters = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "slider.horizontal.3")
                        Text("Filters")
                        if vm.activeFilterCount > 0 {
                            Text("\(vm.activeFilterCount)")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(minWidth: 16, minHeight: 16)
                                .background(Color.brandOrange, in: Circle())
                        }
                    }
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Color.brandNavy)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .background(Color.white, in: Capsule())
                    .overlay(Capsule().stroke(Color.brandNavy.opacity(0.15), lineWidth: 1))
                }
                .buttonStyle(.plain)

                Spacer()

                Menu {
                    ForEach(SortOption.allCases) { option in
                        Button {
                            vm.sort = option
                        } label: {
                            Label(option.title, systemImage: option.icon)
                        }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.up.arrow.down")
                        Text(vm.sort.title)
                    }
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Color.brandNavy)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .background(Color.white, in: Capsule())
                    .overlay(Capsule().stroke(Color.brandNavy.opacity(0.15), lineWidth: 1))
                }
            }

            if vm.hasActiveFilters {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(activeFilterChips, id: \.id) { chip in
                            removableChip(chip.title) {
                                withAnimation { chip.remove() }
                            }
                        }
                        Button("Clear all") {
                            withAnimation { vm.resetFilters() }
                        }
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Color.brandOrange)
                    }
                }
            }
        }
    }

    private struct ActiveChip {
        let id: String
        let title: String
        let remove: () -> Void
    }

    private var activeFilterChips: [ActiveChip] {
        var chips: [ActiveChip] = []
        if let range = vm.priceRange {
            chips.append(ActiveChip(id: "price", title: range.rawValue) { vm.priceRange = nil })
        }
        for brand in vm.selectedBrands.sorted() {
            chips.append(ActiveChip(id: "brand-\(brand)", title: brand) { vm.selectedBrands.remove(brand) })
        }
        for shape in vm.selectedShapes.sorted(by: { $0.title < $1.title }) {
            chips.append(ActiveChip(id: "shape-\(shape.rawValue)", title: shape.title) { vm.selectedShapes.remove(shape) })
        }
        for gender in vm.selectedGenders.sorted(by: { $0.title < $1.title }) {
            chips.append(ActiveChip(id: "gender-\(gender.rawValue)", title: gender.title) { vm.selectedGenders.remove(gender) })
        }
        for color in vm.selectedColors.sorted() {
            chips.append(ActiveChip(id: "color-\(color)", title: color) { vm.selectedColors.remove(color) })
        }
        return chips
    }

    private func removableChip(_ title: String, remove: @escaping () -> Void) -> some View {
        HStack(spacing: 6) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.brandNavy)
            Button(action: remove) {
                Image(systemName: "xmark")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(Color.brandNavy)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(Color.brandBlue.opacity(0.1), in: Capsule())
    }

    // MARK: Popular searches

    private var popularSearches: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Popular Searches")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Color.brandNavy)
            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 96), spacing: 8, alignment: .leading)],
                spacing: 8
            ) {
                ForEach(["Aviator", "Blue Light", "Round", "OptoFusion", "Cat-Eye", "Rectangle", "Polarised"], id: \.self) { term in
                    FilterChip(title: term, isSelected: false) {
                        vm.query = term
                        isSearchFocused = false
                    }
                }
            }
        }
        .padding(.horizontal, 16)
    }

    // MARK: Empty results

    private var emptyResults: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle().fill(Color.brandBlue.opacity(0.08)).frame(width: 90, height: 90)
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 34, weight: .light))
                    .foregroundStyle(Color.brandBlue)
            }
            Text("No products found")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(Color.brandNavy)
            Text("Try a different search or clear your filters.")
                .font(.subheadline)
                .foregroundStyle(Color.textMuted)
                .multilineTextAlignment(.center)
            if vm.hasActiveFilters {
                Button("Clear Filters") {
                    withAnimation { vm.resetFilters() }
                }
                .buttonStyle(PrimaryButtonStyle(color: .brandBlue))
                .frame(maxWidth: 200)
                .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .padding(.horizontal, 24)
    }
}

#Preview {
    ContentView()
}
