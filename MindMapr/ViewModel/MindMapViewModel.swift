//
//  MindMapViewModel.swift
//  MindMapr
//
//  Created by SAJAN  on 19/10/25.
//

import Foundation
import SwiftUI
import Combine

final class MindMapViewModel: ObservableObject {
    @Published private(set) var nodes: [UUID: NodeModel] = [:]
    @Published var rootID: UUID?
    @Published var selectedNodeID: UUID?

    private let storageKey = "mindmapr_saved_map_v1"

    init() {
        load()
        if rootID == nil {
            createRoot(title: "Main Topic")
        }
    }

    // MARK: - CRUD

    func createRoot(title: String = "Main Topic") {
        let root = NodeModel(title: title, position: Position(x: 400, y: 200))
        nodes[root.id] = root
        rootID = root.id
        selectedNodeID = root.id
        save()
    }

    func addChild(to parentID: UUID?) {
        guard let parentID = parentID ?? rootID, let parent = nodes[parentID] else { return }
        // place new node offset from parent
        let newPos = Position(x: parent.position.x + 140, y: parent.position.y + 40)
        var child = NodeModel(title: "Idea", position: newPos, parent: parentID)
        nodes[child.id] = child
        nodes[parentID]?.children.append(child.id)
        selectedNodeID = child.id
        save()
    }

    func delete(nodeID: UUID) {
        guard nodes[nodeID] != nil else { return }
        // remove from parent children
        if let parent = nodes[nodeID]?.parent {
            nodes[parent]?.children.removeAll { $0 == nodeID }
        } else if nodeID == rootID {
            // deleting root - clear everything
            nodes.removeAll()
            rootID = nil
            selectedNodeID = nil
            save()
            return
        }
        // recursive delete children
        func removeRecursively(_ id: UUID) {
            let children = nodes[id]?.children ?? []
            for c in children { removeRecursively(c) }
            nodes[id] = nil
        }
        removeRecursively(nodeID)
        if selectedNodeID == nodeID { selectedNodeID = rootID }
        save()
    }

    func updateTitle(_ text: String, for id: UUID) {
        nodes[id]?.title = text
        save()
    }

    func updatePosition(_ point: CGPoint, for id: UUID) {
        nodes[id]?.position.update(from: point)
        // Don't save continuously for performance; but for MVP we save.
        save()
    }

    // MARK: - Persistence

    private func save() {
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = .prettyPrinted
            let container = SaveContainer(nodes: Array(nodes.values), rootID: rootID)
            let data = try encoder.encode(container)
            UserDefaults.standard.set(data, forKey: storageKey)
        } catch {
            print("Save error:", error)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else { return }
        do {
            let decoder = JSONDecoder()
            let container = try decoder.decode(SaveContainer.self, from: data)
            var temp: [UUID: NodeModel] = [:]
            for node in container.nodes { temp[node.id] = node }
            self.nodes = temp
            self.rootID = container.rootID
        } catch {
            print("Load error:", error)
        }
    }

    // Helper for Canvas lines: return pairs parent -> child
    func parentChildPairs() -> [(parent: NodeModel, child: NodeModel)] {
        var result: [(NodeModel, NodeModel)] = []
        for node in nodes.values {
            for childID in node.children {
                if let child = nodes[childID] {
                    result.append((node, child))
                }
            }
        }
        return result
    }
}

// MARK: - Persistence containers
private struct SaveContainer: Codable {
    let nodes: [NodeModel]
    let rootID: UUID?
}

