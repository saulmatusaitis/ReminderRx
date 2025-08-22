//
//  CameraFlowView.swift
//  ReminderRx
//
//  Created by ECC Student #5 on 7/10/25.
//

import SwiftUI


enum CameraFlowScreen{
    case camera
    case loading
    case save(medicationModel.medication)
}


struct CameraFlowView: View {
    @Binding var selectedTab: AppTab
    @State private var screen: CameraFlowScreen = .camera
    @StateObject var viewModel = varStore()
    @StateObject var medModel = medicationModel()
    
    var body: some View {
        switch screen {
        case .camera:
            CameraView { image in
                if let image = image {
                    viewModel.capturedImage = image
                    screen = .loading
                }
            }
            
        case .loading:
            LoadingView(
                viewModel: viewModel, medModel: medModel,
                goToSave: { med in screen = .save(med) },
                goToCamera: { screen = .camera }
            )
            
        case .save(let med):
            MedicationSaveView(med:med,
                               medModel:medModel,
                               goToList: {selectedTab = .medications
                screen = .camera}, goToCamera: {screen = .camera})
        }
    }
}
//
//#Preview {
//    CameraFlowView(, viewModel: varStore())
//}
