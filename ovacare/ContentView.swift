//
//  ContentView.swift
//  ovacare
//
//  Created by SAIL01 on 29/11/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack {
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(.tint)
            Text("Hello, swift")
        }
        .padding()
    }
}

#Preview {
    AIMealPlanView()
}
