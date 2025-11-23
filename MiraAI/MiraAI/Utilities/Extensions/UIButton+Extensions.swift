//
//  UIButton+Extensions.swift
//  MiraAI
//
//  Created by Gautam on 22/09/25.
//

import Foundation
import UIKit

private var activityIndicatorKey: UInt8 = 0
private var originalTitleKey: UInt8 = 1

extension UIButton {

    private var activityIndicator: UIActivityIndicatorView? {
        get { objc_getAssociatedObject(self, &activityIndicatorKey) as? UIActivityIndicatorView }
        set { objc_setAssociatedObject(self, &activityIndicatorKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }

    private var originalTitle: String? {
        get { objc_getAssociatedObject(self, &originalTitleKey) as? String }
        set { objc_setAssociatedObject(self, &originalTitleKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }

    /// Show loader with custom title, respecting the button's text color and font
    func showLoading(title loadingTitle: String? = nil, spinnerOnLeft: Bool = true) {
        isEnabled = false
        originalTitle = title(for: .normal)
        setTitle(loadingTitle ?? originalTitle, for: .normal)

        if activityIndicator == nil {
            let indicator = UIActivityIndicatorView(style: .medium)
            indicator.color = titleColor(for: .normal) // match text color
            indicator.hidesWhenStopped = true
            addSubview(indicator)
            indicator.translatesAutoresizingMaskIntoConstraints = false

            if let titleLabel = self.titleLabel {
                NSLayoutConstraint.activate([
                    indicator.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
                    spinnerOnLeft
                        ? indicator.trailingAnchor.constraint(equalTo: titleLabel.leadingAnchor, constant: -8)
                        : indicator.leadingAnchor.constraint(equalTo: titleLabel.trailingAnchor, constant: 8)
                ])
            } else {
                NSLayoutConstraint.activate([
                    indicator.centerXAnchor.constraint(equalTo: centerXAnchor),
                    indicator.centerYAnchor.constraint(equalTo: centerYAnchor)
                ])
            }

            activityIndicator = indicator
        }

        activityIndicator?.startAnimating()
    }

    /// Hide loader and restore original title
    func hideLoading() {
        isEnabled = true
        setTitle(originalTitle, for: .normal)
        activityIndicator?.stopAnimating()
    }
}
