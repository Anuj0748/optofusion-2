//
//  ContentView.swift
//  optofusion 2
//
//  Root view of OptoFusion – Style Your Vision.
//

import SwiftUI

struct ContentView: View {
    @State private var store = ShopViewModel()
    @State private var searchViewModel = SearchViewModel()
    @State private var router = TabRouter()

    var body: some View {
        MainTabView()
            .environment(store)
            .environment(searchViewModel)
            .environment(router)
            .preferredColorScheme(.light)
    }
}

#Preview {
    ContentView()
}
