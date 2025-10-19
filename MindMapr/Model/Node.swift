//
//  Node.swift
//  MindMapr
//
//  Created by SAJAN  on 19/10/25.
//

import Foundation

struct NodeModel: Identifiable, Codable {
    let id: UUID
    var title: String
    var position: Position
    var parent: UUID?     // nil for root
    var children: [UUID]

    init(id: UUID = UUID(), title: String = "New Node", position: Position = Position(), parent: UUID? = nil) {
        self.id = id
        self.title = title
        self.position = position
        self.parent = parent
        self.children = []
    }
}


