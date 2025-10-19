//
//  MindMapView.swift
//  MindMapr
//
//  Created by SAJAN  on 19/10/25.
//

import SwiftUI

struct MindMapView: View {
    @StateObject var vm = MindMapViewModel()

    // canvas size (large so you can move nodes)
    let canvasSize = CGSize(width: 2000, height: 2000)

    var body: some View {
        NavigationView {
            GeometryReader { geo in
                ZStack {
                    // background
                    LinearGradient(gradient: Gradient(colors: [Color(.systemGroupedBackground), Color(.systemBackground)]),
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                        .ignoresSafeArea()

                    ScrollView([.horizontal, .vertical]) {
                        ZStack {
                            // big drawing area
                            Color.clear.frame(width: canvasSize.width, height: canvasSize.height)
                            // Lines
                            Canvas { context, size in
                                for pair in vm.parentChildPairs() {
                                    let start = pair.parent.position.cgPoint
                                    let end = pair.child.position.cgPoint

                                    var path = Path()
                                    path.move(to: start)
                                    // simple quadratic curve for nicer connections
                                    let mid = CGPoint(x: (start.x + end.x) / 2, y: (start.y + end.y) / 2)
                                    path.addQuadCurve(to: end, control: CGPoint(x: mid.x, y: mid.y - 40))

                                    context.stroke(path, with: .color(.secondary), lineWidth: 2)
                                    // small circle at child
                                    let circleRect = CGRect(x: end.x - 4, y: end.y - 4, width: 8, height: 8)
                                    context.fill(Path(ellipseIn: circleRect), with: .color(.accentColor.opacity(0.9)))
                                }
                            }
                            .frame(width: canvasSize.width, height: canvasSize.height)

                            // Nodes
                            ForEach(Array(vm.nodes.values)) { node in
                                NodeView(viewModel: vm, node: node)
                                    .position(node.position.cgPoint)
                            }
                        }
                    }
                }
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        HStack {
                            Button {
                                vm.createRoot(title: "Main Topic")
                            } label: {
                                Label("New Map", systemImage: "doc.badge.plus")
                            }
                        }
                    }

                    ToolbarItemGroup(placement: .navigationBarTrailing) {
                        Button {
                            vm.addChild(to: vm.selectedNodeID)
                        } label: {
                            Image(systemName: "plus.circle")
                        }

                        Menu {
                            Button("Add Child", action: { vm.addChild(to: vm.selectedNodeID) })
                            Button("Delete Selected", action: {
                                if let sel = vm.selectedNodeID {
                                    vm.delete(nodeID: sel)
                                }
                            })
                            Button("Reset (clear)", role: .destructive) {
                                vm.nodes.removeAll()
                                vm.rootID = nil
                                vm.selectedNodeID = nil
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                        }
                    }
                }
                .navigationTitle("MindMapr")
            }
        }
    }
}
