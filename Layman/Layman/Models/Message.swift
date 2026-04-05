//
//  Message.swift
//  Layman
//
//  Created by Hariom Kumar on 31/03/26.
//

import Foundation

//struct Message: Identifiable, Codable {
//    let id = UUID()
//    let text: String
//    let isUser: Bool
//}

struct Message: Identifiable {
    let id = UUID()
    let text: String
    let isUser: Bool
}
