//
//  NodeView.swift
//  MindMapr
//
//  Created by SAJAN  on 19/10/25.
//

import SwiftUI

struct NodeView: View {
    @ObservedObject var viewModel: MindMapViewModel
    let node: Node

    // local drag state
    @State private var dragOffset: CGSize = .zero

    var isSelected: Bool { viewModel.selectedNodeID == node.id }

    var body: some View {
        VStack(spacing: 6) {
            TextField("", text: Binding(
                get: { node.title },
                set: { viewModel.updateTitle($0, for: node.id) }
            ))
            .multilineTextAlignment(.center)
            .frame(minWidth: 120, maxWidth: 220)
            .padding(.horizontal, 8)
            .padding(.vertical, 8)
            .background(.ultraThinMaterial)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.accentColor : Color.clear, lineWidth: 2)
            )
            .onTapGesture {
                viewModel.selectedNodeID = node.id
            }
        }
        .shadow(radius: isSelected ? 8 : 3)
        .offset(dragOffset)
        .gesture(drag)
    }

    // Drag gesture updates position in view model
    var drag: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                dragOffset = value.translation
                // live update position visually (temporary)
            }
            .onEnded { value in
                let newPoint = CGPoint(x: node.position.x + value.translation.width,
                                       y: node.position.y + value.translation.height)
                dragOffset = .zero
                viewModel.updatePosition(newPoint, for: node.id)
            }
    }
}
