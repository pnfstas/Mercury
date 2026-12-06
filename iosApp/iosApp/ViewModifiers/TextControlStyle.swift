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
    var borderColor : Color = .gray
    var borderWidth : CGFloat = 1
    func body(content: Content) -> some View {
        Group {
            if stretchHorizontally {
                content
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            else if width > 0 {
                content
                    .frame(width: width)
            }
            else {
                content
            }
        }
        .frame(height: height)
        .textFieldStyle(.plain)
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
