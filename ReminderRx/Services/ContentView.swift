//
//  ContentView.swift
//  ReminderRx
//
//  Created by ECC Student #5 on 7/2/25.
//

import SwiftUI

enum AppTab{
    case medications
    case camera
}

struct ContentView: View {
    
    @ObservedObject var viewModel = varStore()
    @ObservedObject var medModel: medicationModel
    
    @State private var selectedTab: AppTab = .camera

    var body: some View {
        TabView(selection:$selectedTab){
            MedicationFlowView(selectedTab: $selectedTab,
                               medModel: medModel)
                .tabItem {
                    Label("Calendar", systemImage:"calendar")
                }
                .tag(AppTab.medications)
            
            CameraFlowView(selectedTab: $selectedTab,
                           viewModel: viewModel, medModel: medModel)
                .tabItem{
                    Label("Scan",systemImage:"plus.circle")
                }
                .tag(AppTab.camera)
        }
    }
}
#Preview {
    ContentView(viewModel: varStore(),
                medModel: medicationModel())
}
