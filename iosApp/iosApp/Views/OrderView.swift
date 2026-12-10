//
//  OrderView.swift
//  iosApp
//
//  Created by Panferov Stanislav on 19.09.2026.
//

import SwiftUI
import shared;

struct OrderView: View {
    var viewModel : MercuryShopViewModel
    @Environment(\.screenSize) private var screenSize
    var body: some View {
        if viewModel.isOrderOpen {
             ZStack {
                Color.black.opacity(0.4)
                    .contentShape(Rectangle())
                    .ignoresSafeArea()
                    .onTapGesture {
                        viewModel.currentOrder = nil
                    }
                VStack(alignment: .center, spacing: 10) {
                    HStack(alignment: .center) {
                        IconButton(action: { viewModel.currentOrder = nil }, image: "Closed", width: 15, height: 15, padding: 10, shape: Circle(), backgroundColor: .red)
                    }
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    Divider()
                        .frame(maxWidth: .infinity, maxHeight: 2, alignment: .leading)
                    ScrollView {
                        Grid(alignment: .leading, horizontalSpacing: 10, verticalSpacing: 10) {
                            Group {
                                GridRow {
                                    Text("Дата создания:")
                                    Text(viewModel.currentOrder?.creationDate.toFormattedString() ?? viewModel.defaultDateStr)
                                        .textControlStyle(stretchHorizontally: true)
                                }
                                GridRow {
                                    Text("ФИО заказчика:")
                                    if viewModel.isOrderEditable {
                                        TextField("", text: viewModel.bindOrderClientName())
                                            .textControlStyle()
                                    }
                                    else {
                                        Text(viewModel.currentOrder?.clientName ?? "")
                                            .textControlStyle(stretchHorizontally: true)
                                    }
                                }
                                GridRow {
                                    Text("Сумма:")
                                    if viewModel.isOrderEditable {
                                        TextField("", value: viewModel.bindOrderAmount(), format: .number)
                                            .textControlStyle()
                                            .keyboardType(.decimalPad)
                                    }
                                    else {
                                        Text(viewModel.currentOrder?.amount.formatted(.number.precision(.fractionLength(2))) ?? "0.00")
                                            .textControlStyle(stretchHorizontally: true)
                                    }
                                }
                                GridRow {
                                    Text("Статус:")
                                    Text(viewModel.currentOrder?.status.label ?? "None")
                                        .textControlStyle(stretchHorizontally: true)
                                }
                            }
                            .disabled(!viewModel.isOrderEditable)
                            GridRow {
                                HStack(alignment: .center) {
                                    DialogButton(action: { viewModel.isOrderItemsOpen = true }, label: "Позиции заказа", width: screenSize.width / 3, height: 40, backgroundColor: .main, foregroundColor: .white, borderColor: .main, borderWidth: 1)
                                }
                                .gridCellColumns(2)
                                .frame(maxWidth: .infinity)
                            }
                            GridRow {
                                HStack(alignment: .center, spacing: 20) {
                                     DialogButton(action: { viewModel.saveOrder() }, label: "Сохранить", width: screenSize.width / 3, height: 40, backgroundColor: .main, foregroundColor: .white, borderColor: .main, borderWidth: 1)
                                    DialogButton(action: { viewModel.saveOrder(true) }, label: "Сохранить и закрыть", width: screenSize.width / 3, height: 40, backgroundColor: .main, foregroundColor: .white, borderColor: .main, borderWidth: 1)
                                }
                                .gridCellColumns(2)
                                .frame(maxWidth: .infinity)
                                .disabled(!viewModel.isOrderEditable)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .foregroundStyle(.black)
                        .background(.clear)
                        .font(.custom("Arial", size: 12).weight(.regular))
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .scrollIndicators(.visible, axes: .vertical)
                    .scrollIndicators(.automatic, axes: .horizontal)
                    .background(.clear)
                }
                .frame(maxWidth: screenSize.width * 0.8, maxHeight: screenSize.height * 0.8)
                .padding(.horizontal, 10)
                .padding(.vertical, 10)
                .background(RoundedRectangle(cornerRadius: 8).fill(.white))
            }
            .transition(.asymmetric(insertion: .scale.combined(with: .opacity), removal: .opacity))
        }
    }
}
