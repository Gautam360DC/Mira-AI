//
//  UIColor+Extensions.swift
//  MiraAI
//
//  Created by Gautam on 19/09/25.
//

import Foundation
import UIKit

extension UIColor {
    convenience init(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")
        
        var rgb: UInt64 = 0
        Scanner(string: hexSanitized).scanHexInt64(&rgb)
        
        let r = CGFloat((rgb >> 16) & 0xFF) / 255.0
        let g = CGFloat((rgb >> 8) & 0xFF) / 255.0
        let b = CGFloat(rgb & 0xFF) / 255.0
        
        self.init(red: r, green: g, blue: b, alpha: 1.0)
    }
}

extension UIColor {
    static let neonCyan                 = UIColor(hex: "#00F5FF")       // Glow shadow
    static let skyBlue                  = UIColor(hex: "#00CFFF")       // Gradient start
    static let brightBlue               = UIColor(hex: "#00A6FF")       // Gradient end
    static let hotPink                  = UIColor(hex: "#FF2975")       // TextField border
    static let darkBase                 = UIColor(hex: "#070708")       //Background color
    static let loginViewBorderColor1    = UIColor(hex: "#00e5ff4d")     //Background color
    static let loginViewBorderColor     = UIColor(red: 36, green: 73, blue: 81, alpha: 1.0)     //Border color
    static let loginTextViewBottomViewBGColor     = UIColor(red: 45.0/255.0, green: 94.0/255.0, blue: 104.0/255.0, alpha: 1.0)    //Border color
    
}
