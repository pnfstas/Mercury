//
//  FavoritesView.swift
//  iosApp
//
//  Created by Panferov Stanislav on 13.08.2026.
//

import SwiftUI
import shared

struct PopoverButtonStyleViewModifier : ViewModifier {
    func body(content: Content) -> some View {
        content
            .buttonStyle(.plain)
            .frame(width: 50, height: 30)
            .padding(.horizontal, 7)
            .padding(.vertical, 5)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 4).fill(.buttonDefault)
                    RoundedRectangle(cornerRadius: 4).stroke(.borderDefault, lineWidth: 1)
                }
            )
            .multilineTextAlignment(.center)
            .foregroundStyle(.black)
            .font(.custom("Arial", size: 14).weight(.bold))
    }
}
extension View {
    func popoverButtonStyle() -> some View {
        return modifier(PopoverButtonStyleViewModifier())
    }
}

struct EditFavoriteButtonAnchorKey : PreferenceKey {
    static var defaultValue : [Int : Anchor<CGRect>] = [:]
    static func reduce(value: inout [Int : Anchor<CGRect>], nextValue: () -> [Int : Anchor<CGRect>]) {
        return value.merge(nextValue(), uniquingKeysWith: { $1 })
    }
}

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
                        /*
                        .overlayPreferenceValue(EditFavoriteButtonAnchorKey.self) { anchors in
                            if let editingFavorite = viewModel.editingFavorite {
                                GeometryReader { proxy in
                                    let anchor = anchors[Int(editingFavorite.productId)] ?? Anchor<CGRect>()
                                    let rect = proxy[anchor]
                                    Color.clear
                                        .position(x: rect.midX, y: rect.midY)
                                        .frame(width: rect.width, height: rect.height)
                                        .popover(item: viewModel.bindEditingFavorite(), arrowEdge: .top) { favoriteUIState in
                                            VStack(alignment: .center, spacing: 10) {
                                                TextField("", text: viewModel.bindFavoriteComment())
                                                    .textControlStyle(backgroundColor : Color(uiColor: .white))
                                                HStack(alignment: .center, spacing: 10) {
                                                    DialogButton( action: { viewModel.applyFavoriteEditing() }, label: "OK", width: 70, height: 30,
                                                                  backgroundColor: .buttonDefault, foregroundColor: .black, borderColor: .buttonDefault, borderWidth: 1)
                                                    DialogButton( action: { viewModel.editingFavorite = nil }, label: "Cancel", width: 70, height: 30, backgroundColor: .buttonDefault, foregroundColor: .black, borderColor: .buttonDefault, borderWidth: 1)
                                                }
                                            }
                                            .padding(10)
                                            .frame(width: screenSize.width / 2, height: 120)
                                            .background {
                                                Rectangle()
                                                    .fill(.modalDefault)
                                                    .ignoresSafeArea()
                                            }
                                            .presentationCompactAdaptation(.popover)
                                            .presentationCornerRadius(8)
                                        }
                                }
                            }
                        }
                        */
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
            }
        }
    }
}
