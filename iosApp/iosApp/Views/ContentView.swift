//
//  ContentView.swift
//  Mercury
//
//  Created by Panferov Stanislav on 21.07.2026.
//

import SwiftUI

struct ContentView: View {
    @State private var viewModel : MercuryShopViewModel = MercuryShopViewModel()
    var body: some View {
        ZStack {
            NavigationStack(path: $viewModel.navigationPath) {
                MainView(viewModel: viewModel)
                    .navigationBarTitleDisplayMode(.automatic)
                    .mainToolbar(viewModel : viewModel)
                    .navigationDestination(for: AppScreens.self) { screen in
                        Group {
                            switch screen {
                            case .main:
                                MainView(viewModel: viewModel)
                            case .catalog:
                                CatalogView(viewModel: viewModel)
                            case .favorites:
                                EmptyView()
                            case .shoppingCart:
                                EmptyView()
                            case .orders:
                                EmptyView()
                            case .about:
                                AboutView()
                            case .contacts:
                                ContactsView()
                            case .questions:
                                QuestionsView()
                            }
                        }
                        .mainToolbar(viewModel : viewModel)
                    }
            }
            FavoritesView(viewModel: viewModel)
                .zIndex(1)
            OrderListView(viewModel: viewModel)
                .zIndex(2)
            ShoppingCartView(viewModel: viewModel)
                .zIndex(3)
            OrderView(viewModel: viewModel)
                .zIndex(4)
            OrderItemsView(viewModel: viewModel)
                .zIndex(5)
        }
        .measureScreen()
        .onAppear {
            viewModel.observeProductUIStates()
            viewModel.observeCartUIStates()
            viewModel.observeOrderUIStates()
            viewModel.observeFavoriteUIStates()
        }
     }
}
extension View {
    @ViewBuilder
    func `if`<TrueContent : View, FalseContent : View>(_ ifPredicate : @autoclosure () -> Bool, @ViewBuilder _ transform: (Self) -> TrueContent,
        else_if elsePredicate : @autoclosure () -> Bool, @ViewBuilder else elseTransform: (Self) -> FalseContent ) -> some View
    {
        if ifPredicate() {
            transform(self)
        }
        else if elsePredicate() {
            elseTransform(self)
        }
        else {
            self
        }
    }
    @ViewBuilder
    func `if`<TrueContent : View, FalseContent : View>(_ predicate : @autoclosure () -> Bool, @ViewBuilder _ transform: (Self) -> TrueContent,
        @ViewBuilder else elseTransform: (Self) -> FalseContent ) -> some View
    {
        if predicate() {
            transform(self)
        }
        else {
            elseTransform(self)
        }
    }
    @ViewBuilder
    func `if`<TrueContent : View>(_ predicate : @autoclosure () -> Bool, @ViewBuilder _ transform: (Self) -> TrueContent) -> some View
    {
        if predicate() {
            transform(self)
        }
        else {
            self
        }
    }
    func screenWidthPortion(_ persent : CGFloat) -> CGFloat {
        let scene : UIWindowScene? = UIApplication.shared.connectedScenes.first as? UIWindowScene
        guard let windowScene = scene else { return 0 }
        guard let window = windowScene.windows.first else { return 0 }
        return window.frame.width * persent
    }
    func screenHeightPortion(_ persent : CGFloat) -> CGFloat {
        let scene : UIWindowScene? = UIApplication.shared.connectedScenes.first as? UIWindowScene
        guard let windowScene = scene else { return 0 }
        guard let window = windowScene.windows.first else { return 0 }
        return window.frame.height * persent
    }
}
