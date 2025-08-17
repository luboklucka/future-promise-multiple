//
//  ContentView.swift
//  FuturePromiseMultiple
//
//  Created by Lubo Klucka on 16/08/2025.
//

import SwiftUI

struct ContentView: View {
    
    let fakeApi = FakeApi()
    
    func loadDataWithCompletion() {
        let status = fakeApi.loadDataWithStatus(
            completion: { result, error in
                print(result)
            }
        )
        
        if status != FakeApi.operationalSessionStatus {
            // Cancel the loading and data fetching
        }
    }
    
    var body: some View {
        VStack(spacing: 20) {
            Button {
                loadDataWithCompletion()
            } label: {
                Text("Execute Original function")
            }
            Button {
                fakeApi.testLoadData()
            } label: {
                Text("Execute Fake publisher")
            }
            Button {
                fakeApi.testNestedLoadData()
            } label: {
                Text("Execute Fake Safe publisher")
            }
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
