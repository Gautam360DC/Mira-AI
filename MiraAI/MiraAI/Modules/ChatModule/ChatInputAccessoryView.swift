//
//  ChatInputAccessoryView.swift
//  MiraAI
//
//  Created by Gautam on 03/10/25.
//

import Foundation
import UIKit

class ChatInputAccessoryView: UIView {
    private let maxTextViewHeight: CGFloat = 120   // max growth
    
    let textView: UITextView = {
        let tv = UITextView()
        tv.font = UIFont.systemFont(ofSize: 16)
        tv.isScrollEnabled = false   // will toggle dynamically
        tv.backgroundColor = .secondarySystemBackground
        tv.layer.cornerRadius = 16
        tv.textContainerInset = UIEdgeInsets(top: 8, left: 12, bottom: 8, right: 12)
        return tv
    }()
    
    let sendButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Send", for: .normal)
        btn.setTitleColor(.neonCyan, for: .normal)
        btn.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        btn.setContentHuggingPriority(.required, for: .horizontal)
        btn.setContentCompressionResistancePriority(.required, for: .horizontal)
        return btn
    }()
    
    let attachButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("+", for: .normal)
        btn.setTitleColor(.neonCyan, for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 24)
        btn.setContentHuggingPriority(.required, for: .horizontal)
        btn.setContentCompressionResistancePriority(.required, for: .horizontal)
        return btn
    }()
    
    let micButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("🎤", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 22)
        btn.setContentHuggingPriority(.required, for: .horizontal)
        btn.setContentCompressionResistancePriority(.required, for: .horizontal)
        return btn
    }()
    
    private var textViewHeightConstraint: NSLayoutConstraint!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }
    
    private func setup() {
        backgroundColor = .systemBackground
        autoresizingMask = .flexibleHeight
        
        let stack = UIStackView(arrangedSubviews: [attachButton, micButton, textView, sendButton])
        stack.axis = .horizontal
        stack.alignment = .center
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            stack.bottomAnchor.constraint(equalTo: safeAreaLayoutGuide.bottomAnchor, constant: -8),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
        ])
        
        // constrain textView height
        textViewHeightConstraint = textView.heightAnchor.constraint(equalToConstant: 36)
        textViewHeightConstraint.isActive = true
        
        textView.setContentHuggingPriority(.defaultLow, for: .horizontal)
        textView.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    }
    
    // Important: Return actual height for system to animate
    override var intrinsicContentSize: CGSize {
        let textHeight = textView.sizeThatFits(CGSize(width: textView.bounds.width, height: .greatestFiniteMagnitude)).height
        let totalHeight = min(textHeight, maxTextViewHeight) + 16 // add padding
        return CGSize(width: UIView.noIntrinsicMetric, height: totalHeight)
    }
    
    /// Call this from `textViewDidChange`
    func adjustTextViewHeight() {
        let size = textView.sizeThatFits(CGSize(width: textView.bounds.width, height: .greatestFiniteMagnitude))
        textViewHeightConstraint.constant = min(size.height, maxTextViewHeight)
        textView.isScrollEnabled = size.height > maxTextViewHeight
        
        // Only invalidate intrinsic size — UIKit animates the height properly
        invalidateIntrinsicContentSize()
    }
}
