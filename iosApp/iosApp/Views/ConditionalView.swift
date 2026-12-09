//
//  ConditionalView.swift
//  iosApp
//
//  Created by Станислав Панферов on 09.12.2026.
//

import SwiftUI

struct ConditionalView<Original : View, Current : View>: View {
    let original : Original
    let current : Current
    let matched : Bool
    var body: some View {
        current
    }
    func elseIf<Next : View>(_ condition : @autoclosure () -> Bool, @ViewBuilder _ transform : (Original) -> Next) ->
        ConditionalView<Original, _ConditionalContent<Current, Next>> {
        if matched {
            ConditionalView<Original, _ConditionalContent<Current, Next>>(
                original : original,
                current : ViewBuilder.buildEither(first: current),
                matched : true
            )
        }
        else if condition() {
            ConditionalView<Original, _ConditionalContent<Current, Next>>(
                original : original,
                current : ViewBuilder.buildEither(second: transform(original)),
                matched : true
            )
        }
        else {
            ConditionalView<Original, _ConditionalContent<Current, Next>>(
                original : original,
                current : ViewBuilder.buildEither(first: current),
                matched : false
            )
        }
    }
    @ViewBuilder
    func `else`<Fallback : View>(@ViewBuilder _ transform : (Original) -> Fallback) -> some View {
        if matched {
            current
        }
        else {
            transform(original)
        }
    }
}
extension View {
    func `if`<Next : View>(_ condition : @autoclosure () -> Bool, @ViewBuilder _ transform : (Self) -> Next) ->
        ConditionalView<Self, _ConditionalContent<Next, Self>> {
        if condition() {
            ConditionalView<Self, _ConditionalContent<Next, Self>>(
                original : self,
                current : ViewBuilder.buildEither(first: transform(self)),
                matched : true
            )
        }
        else {
            ConditionalView<Self, _ConditionalContent<Next, Self>>(
                original : self,
                current : ViewBuilder.buildEither(second: self),
                matched : false
            )
        }
    }

}
