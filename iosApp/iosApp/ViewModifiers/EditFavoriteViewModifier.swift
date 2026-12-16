//
//  EditFavoriteViewModifier.swift
//  iosApp
//
//  Created by Станислав Панферов on 13.12.2026.
//

import SwiftUI

struct EditFavoriteButtonAnchorKey : PreferenceKey {
    static var defaultValue : [Int : Anchor<CGRect>] = [:]
    static func reduce(value: inout [Int : Anchor<CGRect>], nextValue: () -> [Int : Anchor<CGRect>]) {
        return value.merge(nextValue(), uniquingKeysWith: { $1 })
    }
}

struct PopoverBackgroundShape : Shape {
    var arrowWidth : CGFloat = 20
    var arrowHeight : CGFloat = 10
    var cornerRadius : CGFloat = 14
    func path(in rect: CGRect) -> Path {
        let popoverRect : CGRect = CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: rect.height)
        let arrowStartPoint : CGPoint = CGPoint(x: popoverRect.midX - arrowWidth / 2, y: popoverRect.minY)
        let arrowEdgePoint : CGPoint = CGPoint(x: popoverRect.midX, y: rect.minY - arrowHeight)
        let arrowEndPoint : CGPoint = CGPoint(x: popoverRect.midX + arrowWidth / 2, y: popoverRect.minY)
        var pathRoundedRect : Path = Path(roundedRect: popoverRect, cornerRadius: cornerRadius)
        var pathTriangle : Path = {
            var path : Path = Path()
            path.move(to: arrowStartPoint)
            path.addLine(to: arrowEdgePoint)
            path.addLine(to: arrowEndPoint)
            path.closeSubpath()
            return path
        }()
        return pathRoundedRect.union(pathTriangle)
    }
}

extension PopoverBackgroundShape {
    func styled(isRotated : Bool = false, backgroundColor : Color = .modalDefault, borderColor : Color = .buttonDefault, borderWidth : CGFloat = 1) -> some View {
        ZStack {
            self
                .fill(backgroundColor)
                .ignoresSafeArea()
            self
                .stroke(borderColor, lineWidth: borderWidth)
        }
        .if(isRotated) {
            $0.rotationEffect(.degrees(180))
        }
    }
}

struct PopoverBackground : View {
    var isRotated : Bool = false
    var arrowWidth : CGFloat = 20
    var arrowHeight : CGFloat = 10
    var cornerRadius : CGFloat = 8
    var backgroundColor : Color = .modalDefault
    var borderColor : Color = .buttonDefault
    var borderWidth : CGFloat = 1
    var body : some View {
        let shape : PopoverBackgroundShape = PopoverBackgroundShape(arrowWidth: arrowWidth, arrowHeight: arrowHeight, cornerRadius: cornerRadius)
        ZStack {
            shape
                .fill(backgroundColor)
                .ignoresSafeArea()
            shape
                .stroke(borderColor, lineWidth: borderWidth)
        }
        .if(isRotated) {
            $0.rotationEffect(.degrees(180))
        }
    }
}

struct EditFavoriteViewModifier: ViewModifier {
    var viewModel : MercuryShopViewModel
    func body(content: Content) -> some View {
        if let editingFavorite = viewModel.editingFavorite {
            content
                .overlayPreferenceValue(EditFavoriteButtonAnchorKey.self) { anchors in
                    ZStack(alignment: .topLeading) {
                        Color.black.opacity(0.4)
                            .contentShape(Rectangle())
                            .ignoresSafeArea()
                            .onTapGesture {
                                viewModel.editingFavorite = nil
                            }
                        GeometryReader { proxy in
                            if let anchor = anchors[Int(editingFavorite.productId)] {
                                let rect = proxy[anchor]
                                let parentWidth : CGFloat = proxy.size.width
                                let parentHeight : CGFloat = proxy.size.height
                                let arrowWidth : CGFloat = 20
                                let arrowHeight : CGFloat = 10
                                let modalWidth : CGFloat = parentWidth / 2
                                let modalHeight : CGFloat = 120 - arrowHeight
                                let isShowBelow : Bool = parentHeight - modalHeight - arrowHeight >= rect.maxY
                                let modalOffsetX : CGFloat = rect.midX - modalWidth / 2
                                let modalOffsetY : CGFloat = isShowBelow ? rect.maxY + arrowHeight : rect.minY - arrowHeight - modalHeight
                                if modalOffsetY >= 0 {
                                    VStack(alignment: .center, spacing: 10) {
                                        TextField("", text: viewModel.bindFavoriteComment())
                                            .textControlStyle(backgroundColor : Color(uiColor: .white))
                                        HStack(alignment: .center, spacing: 10) {
                                            DialogButton(action: { viewModel.applyFavoriteEditing() }, label: "OK", width: 70, height: 30,
                                                         backgroundColor: .buttonDefault, foregroundColor: .black, borderColor: .buttonDefault, borderWidth: 1)
                                            DialogButton(action: { viewModel.editingFavorite = nil }, label: "Cancel", width: 70, height: 30,
                                                         backgroundColor: .buttonDefault, foregroundColor: .black, borderColor: .buttonDefault, borderWidth: 1)
                                        }
                                        .padding(.vertical, 10)
                                    }
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 20)
                                    .frame(width: modalWidth, height: modalHeight)
                                    .background {
                                        PopoverBackground(isRotated: !isShowBelow, arrowWidth: arrowWidth, arrowHeight: arrowHeight)
                                    }
                                    .offset(x: modalOffsetX, y: modalOffsetY)
                                }
                            }
                        }
                    }
                }
        }
        else {
            content
        }
    }
}

extension View {
    func editFavorite(viewModel : MercuryShopViewModel) -> some View {
        return modifier(EditFavoriteViewModifier(viewModel: viewModel))
    }
}
