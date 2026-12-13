//
//  FavoritesView.swift
//  iosApp
//
//  Created by Panferov Stanislav on 13.08.2026.
//

import SwiftUI
import shared

struct FavoritesView: View {
    var viewModel : MercuryShopViewModel
    @Environment(\.screenSize) private var screenSize
    var body: some View {
        if viewModel.isFavoritesOpen {
            ZStack {
                Color.black.opacity(0.4)
                    .contentShape(Rectangle())
                    .ignoresSafeArea()
                    .onTapGesture {
                        viewModel.isFavoritesOpen = false
                    }
                VStack(alignment: .center, spacing: 10) {
                    HStack(alignment: .center) {
                        IconButton(action: { viewModel.isFavoritesOpen = false }, image: "Closed", width: 15, height: 15, padding: 10, shape: Circle(), backgroundColor: .red)
                    }
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    Divider()
                        .frame(maxWidth: .infinity, maxHeight: 2, alignment: .leading)
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 7) {
                            ForEach(viewModel.favoriteUIStates, id: \.productId) { favoriteUIState in
                                let productId : Int = Int(favoriteUIState.productId)
                                let element : ProductUIStateItem? = viewModel.productUIStates.first { $0.id == productId }
                                if let product = element?.uiState {
                                    let priceDescr : String = product.priceDescr
                                    let quantityRounded = product.quantity.rounded(.towardZero)
                                    let quantityDescr : String = quantityRounded.formatted(.number.precision(.fractionLength(0)))
                                    HStack(alignment: .center, spacing: 2) {
                                        AsyncImage(url: URL(string: product.image)) { image in
                                            image
                                                .resizable()
                                                .scaledToFit()
                                        } placeholder: {
                                            ProgressView()
                                        }
                                        .frame(width: screenSize.width / 8, height: screenSize.width / 8)
                                        VStack(alignment: .center, spacing: 10) {
                                            Text(product.title)
                                            Text(product.descr)
                                        }
                                        .frame(maxWidth: .infinity)
                                        DialogButton(action: { viewModel.editingFavorite = favoriteUIState }, label: "...", width: 30, height: 30,
                                            backgroundColor: .buttonDefault, foregroundColor: .black, borderColor: .borderDefault, borderWidth: 1)
                                        .anchorPreference(key: EditFavoriteButtonAnchorKey.self, value: .bounds) { anchor in
                                            [productId : anchor]
                                        }
                                        Text(priceDescr)
                                            .frame(width: screenSize.width / 8)
                                        Text(quantityDescr)
                                            .frame(width: screenSize.width / 8)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .foregroundStyle(.black)
                                    .background(favoriteUIState.productId == viewModel.selectedFavoriteProduct?.productId ? Color.cyan : Color.clear)
                                    .font(.custom("Arial", size: 12).weight(.regular))
                                    .onTapGesture(count: 1) {
                                        viewModel.updateSelectedFavoriteProduct(favoriteUIState)
                                    }
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .scrollIndicators(.visible, axes: .vertical)
                    .background(.clear)
                    .safeAreaInset(edge: .top) {
                        ControlGroup {
                            DialogButton(action: { viewModel.removeProductFromFavorites() }, label: "Удалить", width: 100, height: 30, backgroundColor: .clear, foregroundColor: .black, borderColor: .main, borderWidth: 1, opacity: viewModel.removeProductFromFavoritesOpacity)
                            DialogButton(action: { viewModel.removeAllFromFavorites() }, label: "Очистить", width: 100, height: 30, backgroundColor: .clear, foregroundColor: .black, borderColor: .main, borderWidth: 1, opacity: viewModel.removeAllFromFavoritesOpacity)
                        }
                        .frame(maxWidth: .infinity)
                        .background(.menu)
                        .controlGroupStyle(.navigation)
                    }
                }
                .frame(maxWidth: screenSize.width * 0.8, maxHeight: screenSize.height * 0.8)
                .padding(.horizontal, 10)
                .padding(.vertical, 10)
                .background(RoundedRectangle(cornerRadius: 8).fill(.white))
                .editFavorite(viewModel: viewModel)
             }
        }
    }
}
