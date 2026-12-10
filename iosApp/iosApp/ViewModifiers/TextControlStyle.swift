//
//  TextControlStyle.swift
//  iosApp
//
//  Created by Станислав Панферов on 01.12.2026.
//

enum EdgeSet {
    case horizontal
    case vertical
}

import SwiftUI

struct TextControlStyleViewModifier: ViewModifier {
    var width : CGFloat = 0
    var height : CGFloat = 35
    var stretchHorizontally : Bool = false
    var padding : [EdgeSet : CGFloat] = [.horizontal : 8, .vertical : 4]
    var backgroundColor : Color? = nil
    var borderColor : Color = .borderDefault
    var borderWidth : CGFloat = 1
    func body(content: Content) -> some View {
        content
            .textFieldStyle(.plain)
            .padding(.horizontal, padding[.horizontal])
            .padding(.vertical, padding[.vertical])
            .frame(height: height)
            .if(stretchHorizontally) { $0.frame(maxWidth: .infinity, alignment: .leading) }
            .elseIf(width > 0) { $0.frame(width: width) }
            .if(backgroundColor != nil) { $0.background(backgroundColor) }
            .border(borderColor, width: borderWidth)
    }
}
extension View {
    func textControlStyle(width : CGFloat = 0, height : CGFloat = 35, stretchHorizontally : Bool = false,
        padding : [EdgeSet : CGFloat] = [.horizontal : 8, .vertical : 4], backgroundColor : Color? = nil,
        borderColor : Color = .borderDefault, borderWidth : CGFloat = 1) -> some View {
            modifier(TextControlStyleViewModifier(width : width, height : height, stretchHorizontally : stretchHorizontally, padding : padding,
                backgroundColor : backgroundColor, borderColor : borderColor, borderWidth : borderWidth))
    }
}
