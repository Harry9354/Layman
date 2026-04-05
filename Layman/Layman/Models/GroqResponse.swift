//
//  GroqResponse.swift
//  Layman
//
//  Created by Hariom Kumar on 03/04/26.
//

import Foundation

struct GroqResponse: Codable {
    let choices: [Choice]
    
    struct Choice: Codable {
        let message: MessageContent
    }
    
    struct MessageContent: Codable {
        let content: String
    }
}
