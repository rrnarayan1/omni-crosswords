//
//  CrosswordCellView.swift
//  crosswords
//
//  Created by Rohan Narayan on 7/23/20.
//  Copyright © 2020 Rohan Narayan. All rights reserved.
//

import SwiftUI

struct CrosswordCellView: View, Equatable {
    @Environment(\.colorScheme) var colorScheme

    var value: String
    var correctValue: String?
    var receivedHelp: Bool?
    var symbol: Int
    var tag: Int
    var onTap: (Int) -> Void
    var boxWidth: CGFloat
    var isErrorTrackingEnabled: Bool
    var isFocused: Bool
    var isHighlighted: Bool
    var isExtraHighlighted: Bool

    static func == (lhs: CrosswordCellView, rhs: CrosswordCellView) -> Bool {
        if lhs.tag != rhs.tag {
            return false
        }
        if (lhs.value != rhs.value) || (lhs.isFocused != rhs.isFocused)
            || (lhs.isHighlighted != rhs.isHighlighted)
            || (lhs.receivedHelp != rhs.receivedHelp)
            || (lhs.isErrorTrackingEnabled != rhs.isErrorTrackingEnabled)
            || (lhs.boxWidth != rhs.boxWidth)
            || (lhs.isExtraHighlighted != rhs.isExtraHighlighted)
        {
            return false
        }
        return true
    }

    var body: some View {
        return ZStack(alignment: .center) {
            Color.init(self.getBackgroundColor())
            if self.isEditable() {
                Text(self.value)
                    .font(.system(size: self.getFontSize()))
                    .padding(self.boxWidth / 30)
            }
            if self.hasCircle() {
                Circle()
                    .stroke(lineWidth: 0.5)
                    .frame(width: self.boxWidth * 0.9)
            }
        }
        .overlay(alignment: .topLeading) {
            // clue number
            if self.hasClueNumber() {
                Text(String(self.symbol % 1000))
                    .font(.system(size: self.boxWidth / 4))
                    .padding(self.boxWidth / 30)
            }
        }
        .overlay(alignment: .bottomTrailing) {
            if self.isEditable() && (self.receivedHelp ?? false) {
                Ramp()
                    .frame(width: self.boxWidth / 5, height: self.boxWidth / 5, alignment: .bottomTrailing)
                    .foregroundColor(.orange)
                    .padding(self.boxWidth / 30)
            }
        }
        .onTapGesture {
            self.onTap(self.tag)
        }
        .border(.black, width: 0.25)
        .contentShape(Rectangle())
    }

    func getFontSize() -> CGFloat {
        if self.value.count == 1 {
            return 0.7 * self.boxWidth
        }
        return (self.boxWidth) / CGFloat(self.value.count)
    }

    func getBackgroundColor() -> UIColor {
        if !self.isEditable() {
            // Block cell
            return UIColor.black
        } else if self.isErrorTrackingEnabled && !self.value.isEmpty && self.value != self.correctValue {
            // Error tracking is enabled and cell is incorrect
            var baseAlpha = 0.4
            baseAlpha += self.hasShade() ? 0.2 : 0.0
            if self.isHighlighted {
                if self.isFocused {
                    return UIColor.systemRed.withAlphaComponent(baseAlpha + 0.2)
                } else {
                    return UIColor.systemRed.withAlphaComponent(baseAlpha + 0.1)
                }
            } else {
                return UIColor.systemRed.withAlphaComponent(baseAlpha)
            }
        } else if self.isHighlighted {
            // Highlighted cell
            var baseAlpha = 0.2
            baseAlpha += self.hasShade() ? 0.2 : 0.0
            if self.colorScheme == .dark {
                if self.isFocused {
                    return UIColor.systemBlue.withAlphaComponent(baseAlpha + 0.6)
                } else {
                    return UIColor.systemBlue.withAlphaComponent(baseAlpha + 0.3)
                }
            } else {
                if self.isFocused {
                    return UIColor.systemBlue.withAlphaComponent(baseAlpha + 0.4)
                } else {
                    return UIColor.systemBlue.withAlphaComponent(baseAlpha)
                }
            }
        } else if self.isExtraHighlighted {
            if self.colorScheme == .dark {
                return UIColor.systemYellow.withAlphaComponent(0.5)
            } else {
                return UIColor.systemYellow.withAlphaComponent(0.4)
            }
        } else if self.hasShade() {
            return UIColor.systemGray
        } else {
            return self.colorScheme == .dark ? UIColor.systemGray2 : UIColor.systemBackground
        }
    }

    func isEditable() -> Bool {
        return self.value != "."
    }

    func hasCircle() -> Bool {
        // 1000 means cell should be circled,
        // 10000 means cell should be shaded
        return self.symbol >= 1000 && self.symbol < 10000
    }

    func hasClueNumber() -> Bool {
        return self.symbol % 1000 > 0
    }

    func hasShade() -> Bool {
        return self.symbol >= 10000
    }
}
