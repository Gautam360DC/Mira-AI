//
//  UIView+Extensions.swift
//  MiraAI
//
//  Created by Gautam on 19/09/25.
//

import Foundation
import UIKit

//MARK: - GRADIENT
extension UIView {
    func applyGradient(
        colors: [UIColor],
        startPoint: CGPoint = CGPoint(x: 0.0, y: 0.5),
        endPoint: CGPoint = CGPoint(x: 1.0, y: 0.5),
        cornerRadius: CGFloat = 0
    ) {
        // Check if gradient already exists
        let gradientLayer: CAGradientLayer
        if let existingLayer = layer.sublayers?.first(where: { $0 is CAGradientLayer }) as? CAGradientLayer {
            gradientLayer = existingLayer
        } else {
            gradientLayer = CAGradientLayer()
            layer.insertSublayer(gradientLayer, at: 0)
        }
        
        gradientLayer.frame = bounds
        gradientLayer.colors = colors.map { $0.cgColor }
        gradientLayer.startPoint = startPoint
        gradientLayer.endPoint = endPoint
        gradientLayer.cornerRadius = cornerRadius
    }
}


//MARK: - ROUND CORNERS
extension UIView {
    /// Apply corner radius to specific corners
    func roundCorners(_ corners: UIRectCorner, radius: CGFloat) {
        let path = UIBezierPath(
            roundedRect: self.bounds,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        let mask = CAShapeLayer()
        mask.path = path.cgPath
        self.layer.mask = mask
    }
}

//MARK: - SHADOW WITH CORNER RADIUS
extension UIView {
    func applyShadowWithCornerRadius(cornerRadius: CGFloat, shadowColor: UIColor = .black, shadowOpacity: Float = 0.7, shadowOffset: CGSize = CGSize(width: 0, height: 2), shadowRadius: CGFloat = 4, borderColor: UIColor? = nil, borderWidth: CGFloat = 0) {
        // Ensure shadow is applied to the layer
        layer.masksToBounds = false
        layer.shadowColor = shadowColor.cgColor
        layer.shadowOpacity = shadowOpacity
        layer.shadowOffset = shadowOffset
        layer.shadowRadius = shadowRadius
        
        // Create a shadow path with the specified corner radius
        layer.shadowPath = UIBezierPath(roundedRect: bounds, cornerRadius: cornerRadius).cgPath
        
        // Apply corner radius to the view's content (clips to bounds)
        layer.cornerRadius = cornerRadius
        clipsToBounds = false // Ensure shadow is not clipped
        
        // Apply border if specified
        if let borderColor = borderColor {
            layer.borderColor = borderColor.cgColor
            layer.borderWidth = borderWidth
        }
        
        // Update shadow path and border on bounds change (e.g., during layout)
        let updateShadowAndBorder: () -> Void = { [weak self] in
            guard let self = self else { return }
            self.layer.shadowPath = UIBezierPath(roundedRect: self.bounds, cornerRadius: cornerRadius).cgPath
            if let borderColor = borderColor {
                self.layer.borderColor = borderColor.cgColor
                self.layer.borderWidth = borderWidth
            }
        }
        updateShadowAndBorder()
        
        // Add observer for layout changes to update shadow path and border
        addObserver(self, forKeyPath: #keyPath(bounds), options: .new, context: nil)
        
        // Remove observer when view is deallocated
        objc_setAssociatedObject(self, "shadowUpdateObserver", updateShadowAndBorder, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }
    
    override open func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        if keyPath == #keyPath(bounds) {
            if let updateShadowAndBorder = objc_getAssociatedObject(self, "shadowUpdateObserver") as? () -> Void {
                updateShadowAndBorder()
            }
        }
    }
}
