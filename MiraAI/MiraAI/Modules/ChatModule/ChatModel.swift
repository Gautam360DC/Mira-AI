//
//  ChatModel.swift
//  MiraAI
//
//  Created by Gautam on 03/10/25.
//

import Foundation

// MARK: - Models
struct Message {
    enum Role {
        case user, assistant, system
    }
    let id: UUID
    let role: Role
    var text: String
    let date: Date
    var isSending: Bool = false
    var isError: Bool = false
}

struct InitiateCallResponse: Decodable {
    let reply: String?
}
