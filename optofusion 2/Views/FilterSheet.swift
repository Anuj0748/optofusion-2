//
//  FilterSheet.swift
//  optofusion 2
//
//  Filter sheet for price, brand, shape, gender and color.
//

import SwiftUI

struct FilterSheet: View {
    @Environment(SearchViewModel.self) private var vm
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var vm = vm
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    priceSection
                    brandSection
                    shapeSection
                    genderSection
                    colorSection
                }
                .padding(20)
            }
            .background(Color.brandBackground.ignoresSafeArea())
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Reset") {
                        withAnimation { vm.resetFilters() }
                    }
                    .foregroundStyle(Color.brandOrange)
                    .disabled(!vm.hasActiveFilters)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                    }
                    .foregroundStyle(Color.brandNavy)
                }
            }
            .safeAreaInset(edge: .bottom) {
                Button {
                    dismiss()
                } label: {
                    Text("Show \(vm.results.count) products")
                }
                .buttonStyle(PrimaryButtonStyle(color: .brandBlue))
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 16)
                .background(Color.white.shadow(.drop(color: .black.opacity(0.06), radius: 8, y: -2)))
            }
        }
    }

    private var priceSection: some View {
        filterSection(title: "Price") {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 8, alignment: .leading)], spacing: 8) {
                ForEach(PriceRange.allCases) { range in
                    FilterChip(title: range.rawValue, isSelected: vm.priceRange == range) {
                        withAnimation { vm.priceRange = vm.priceRange == range ? nil : range }
                    }
                }
            }
        }
    }

    private var brandSection: some View {
        filterSection(title: "Brand") {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 110), spacing: 8, alignment: .leading)], spacing: 8) {
                ForEach(vm.brands, id: \.self) { brand in
                    FilterChip(title: brand, isSelected: vm.selectedBrands.contains(brand)) {
                        withAnimation {
                            if vm.selectedBrands.contains(brand) { vm.selectedBrands.remove(brand) }
                            else { vm.selectedBrands.insert(brand) }
                        }
                    }
                }
            }
        }
    }

    private var shapeSection: some View {
        filterSection(title: "Frame Shape") {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 8, alignment: .leading)], spacing: 8) {
                ForEach(vm.shapes) { shape in
                    FilterChip(title: shape.title, isSelected: vm.selectedShapes.contains(shape)) {
                        withAnimation {
                            if vm.selectedShapes.contains(shape) { vm.selectedShapes.remove(shape) }
                            else { vm.selectedShapes.insert(shape) }
                        }
                    }
                }
            }
        }
    }

    private var genderSection: some View {
        filterSection(title: "Gender") {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 8, alignment: .leading)], spacing: 8) {
                ForEach(vm.genders) { gender in
                    FilterChip(title: gender.title, isSelected: vm.selectedGenders.contains(gender)) {
                        withAnimation {
                            if vm.selectedGenders.contains(gender) { vm.selectedGenders.remove(gender) }
                            else { vm.selectedGenders.insert(gender) }
                        }
                    }
                }
            }
        }
    }

    private var colorSection: some View {
        filterSection(title: "Color") {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 110), spacing: 8, alignment: .leading)], spacing: 8) {
                ForEach(vm.colors) { color in
                    Button {
                        withAnimation {
                            if vm.selectedColors.contains(color.name) { vm.selectedColors.remove(color.name) }
                            else { vm.selectedColors.insert(color.name) }
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Circle()
                                .fill(Color(hex: color.hex))
                                .frame(width: 14, height: 14)
                                .overlay(Circle().stroke(Color.black.opacity(0.15), lineWidth: 1))
                            Text(color.name)
                                .font(.footnote.weight(.regular))
                                .foregroundStyle(Color.brandNavy)
                                .lineLimit(1)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            vm.selectedColors.contains(color.name) ? Color.brandNavy.opacity(0.1) : Color.white,
                            in: Capsule()
                        )
                        .overlay(
                            Capsule().stroke(
                                vm.selectedColors.contains(color.name) ? Color.brandNavy : Color.brandNavy.opacity(0.15),
                                lineWidth: 1
                            )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    @ViewBuilder
    private func filterSection<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Color.brandNavy)
            content()
        }
    }
}
