//
//  MessageCell.swift
//  MiraAI
//
//  Created by Gautam on 03/10/25.
//

import Foundation
import UIKit

// MARK: - MessageCell
class MessageCell: UITableViewCell {
    static let reuseIdentifier = "MessageCell"

    private let bubbleView = UIView()
    private let messageLabel = UILabel()
    private let avatarView = UIImageView()

    private var leadingConstraint: NSLayoutConstraint!
    private var trailingConstraint: NSLayoutConstraint!

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = .clear
        setupViews()
    }

    override var canBecomeFirstResponder: Bool { true }
    override func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
        return action == #selector(copy(_:))
    }
    
    override func copy(_ sender: Any?) {
        UIPasteboard.general.string = messageLabel.text
    }

    
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func setupViews() {
        avatarView.translatesAutoresizingMaskIntoConstraints = false
        bubbleView.translatesAutoresizingMaskIntoConstraints = false
        messageLabel.translatesAutoresizingMaskIntoConstraints = false

        messageLabel.numberOfLines = 0
        messageLabel.font = .systemFont(ofSize: 15)

        bubbleView.layer.cornerRadius = 16
        bubbleView.clipsToBounds = true

        contentView.addSubview(avatarView)
        contentView.addSubview(bubbleView)
        bubbleView.addSubview(messageLabel)

        NSLayoutConstraint.activate([
            bubbleView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            bubbleView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            bubbleView.widthAnchor.constraint(lessThanOrEqualTo: contentView.widthAnchor, multiplier: 0.75),

            messageLabel.topAnchor.constraint(equalTo: bubbleView.topAnchor, constant: 10),
            messageLabel.bottomAnchor.constraint(equalTo: bubbleView.bottomAnchor, constant: -10),
            messageLabel.leadingAnchor.constraint(equalTo: bubbleView.leadingAnchor, constant: 12),
            messageLabel.trailingAnchor.constraint(equalTo: bubbleView.trailingAnchor, constant: -12),

            avatarView.widthAnchor.constraint(equalToConstant: 36),
            avatarView.heightAnchor.constraint(equalToConstant: 36),
            avatarView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            avatarView.centerYAnchor.constraint(equalTo: bubbleView.centerYAnchor)
        ])

        // prepare constraints but don't activate both
        leadingConstraint = bubbleView.leadingAnchor.constraint(equalTo: avatarView.trailingAnchor, constant: 8)
        trailingConstraint = bubbleView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12)
        let longPress = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPress(_:)))
        bubbleView.addGestureRecognizer(longPress)
        bubbleView.isUserInteractionEnabled = true
    }
    
    @objc private func handleLongPress(_ gesture: UILongPressGestureRecognizer) {
        guard gesture.state == .began else { return }
        becomeFirstResponder()

        let menu = UIMenuController.shared
        menu.showMenu(from: bubbleView, rect: bubbleView.bounds)
    }


    func configure(with message: Message) {
        messageLabel.text = message.text

        switch message.role {
        case .user:
            bubbleView.backgroundColor = .systemBlue
            messageLabel.textColor = .white
            avatarView.isHidden = true

            leadingConstraint.isActive = false
            trailingConstraint.isActive = true

        case .assistant:
            bubbleView.backgroundColor = UIColor(white: 0.95, alpha: 1)
            messageLabel.textColor = .black
            avatarView.isHidden = false
            avatarView.image = UIImage(systemName: "brain.head.profile")
            avatarView.tintColor = .neonCyan

            trailingConstraint.isActive = false
            leadingConstraint.isActive = true

        case .system:
            bubbleView.backgroundColor = .clear
            messageLabel.textColor = .secondaryLabel
            avatarView.isHidden = true

            leadingConstraint.isActive = false
            trailingConstraint.isActive = false
        }
    }
}
