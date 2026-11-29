//
//  SearchField.swift
//  iosApp
//
//  Created by Станислав Панферов on 29.11.2026.
//

import SwiftUI

struct SearchField: View {
    var viewModel : MercuryShopViewModel
    var borderColor : Color = .black
    var borderWidth : CGFloat = 1.0
    var body: some View {
        HStack(alignment: .center, spacing: 2) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField("Введите наименование товара", text: viewModel.bindSearchedProduct())
                .frame(maxWidth: .infinity, alignment: .center)
            Button {
                viewModel.searchedProduct = nil
                viewModel.updateSelectedProduct(viewModel.searchedProduct)
            } label : {
                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(.secondary)
            }
        }
        .overlay(RoundedRectangle(cornerRadius: 4).stroke(borderColor, lineWidth: borderWidth))
    }
}
