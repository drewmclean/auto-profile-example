//
//  ContentView.swift
//  AutoProfileExample
//
//  Created by Andrew McLean on 3/22/26.
//

import SwiftUI

struct ContentView: View {
    @State private var simulator = AppLaunchSimulator()

    var body: some View {
        VStack(spacing: 16) {
            Text("Signpost Test Harness")
                .font(.headline)

            Text("Phase: \(simulator.phase)")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if simulator.isRunning {
                ProgressView()
            }

            Button("Run Again") {
                Task {
                    await simulator.runFullLaunchSimulation()
                }
            }
            .disabled(simulator.isRunning)
        }
        .padding()
        .task {
            await simulator.runFullLaunchSimulation()
        }
    }
}

