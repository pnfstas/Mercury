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
    var borderColor : Color = .gray
    var borderWidth : CGFloat = 1
    func body(content: Content) -> some View {
        content
            .if(stretchHorizontally) { curContent in
                curContent
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else: { curContent in
                curContent
                    .if(width > 0) { curContent in
                        curContent
                            .frame(width: width)
                    }
            }
        .textFieldStyle(.plain)
        .frame(height: height)
        .if(backgroundColor != nil) { curContent in
            curContent
                .background(backgroundColor)
        }
        .padding(.horizontal, padding[.horizontal])
        .padding(.vertical, padding[.vertical])
        .border(borderColor, width: borderWidth)
    }
}
extension View {
    func textControlStyle(width : CGFloat = 0, height : CGFloat = 35, stretchHorizontally : Bool = false,
        padding : [EdgeSet : CGFloat] = [.horizontal : 8, .vertical : 4], borderColor : Color = .gray, borderWidth : CGFloat = 1) -> some View {
        modifier(TextControlStyleViewModifier(width : width, height : height, stretchHorizontally : stretchHorizontally, padding : padding, borderColor : borderColor,
            borderWidth : borderWidth))
    }
}
