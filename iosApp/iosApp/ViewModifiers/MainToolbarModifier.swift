//
//  MainToolbarModifier.swift
//  iosApp
//
//  Created by Panferov Stanislav on 17.08.2026.
//

import SwiftUI

struct MainToolbarModifier : ViewModifier {
    var viewModel : MercuryShopViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.screenSize) private var screenSize
    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .toolbar(.hidden, for: .navigationBar)
            .safeAreaInset(edge: .top, spacing: 0) {
                VStack(alignment: .center, spacing: 0) {
                    HStack(alignment: .center) {
                        if viewModel.navigationPath.count > 0 {
                            Button(action: {viewModel.navigationPath.removeLast()}) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 20, weight: .semibold))
                                    .foregroundColor(.black)
                            }
                            .buttonStyle(.plain)
                        }
                        SearchField(viewModel: viewModel)
                            .frame(maxWidth: .infinity, alignment: .center)
                        Divider()
                        HStack(alignment: .center, spacing: 1) {
                            MainToolbarButton(appScreen: AppScreens.catalog, action: { viewModel.navigationPath.append(AppScreens.catalog) })
                            MainToolbarButton(appScreen: AppScreens.favorites, action: { viewModel.navigationPath.append(AppScreens.favorites) })
                            MainToolbarButton(appScreen: AppScreens.shoppingCart, action: { viewModel.isShoppingCartOpen.toggle() })
                            MainToolbarButton(appScreen: AppScreens.orders, action: { viewModel.isOrderListOpen.toggle() })
                            Group {
                                if viewModel.isMenuOpen {
                                    MainToolbarButton(systemName: "multiply", description: "Меню", fgColor: .black, bkColor: .clear,
                                                      action: { viewModel.isMenuOpen.toggle() })
                                    .font(.system(size: 20, weight: .semibold))
                                }
                                else {
                                    MainToolbarButton(imageName: "Menu", description: "Меню", fgColor: .black, bkColor: .clear,
                                                      action: { viewModel.isMenuOpen.toggle() })
                                }
                            }
                        }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity)
                    HStack {
                        Image("Mercury")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 88, height: 44)
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    Divider()
                }
                .background(.menu)
                .environment(\.screenSize, screenSize)
                .mainToolbarMenu(viewModel : viewModel)
            }
            .frame(maxWidth: .infinity, alignment: .top)
            .navigationTitle(viewModel.navigationPath.last?.description ?? "")
            .navigationBarBackButtonHidden(viewModel.navigationPath.count > 0)
        
    }
}
extension View {
    func mainToolbar(viewModel : MercuryShopViewModel) -> some View {
        modifier(MainToolbarModifier(viewModel : viewModel))
    }
}
