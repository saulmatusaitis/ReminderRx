//
//  MedicationFlowView.swift
//  ReminderRx
//
//  Created by ECC Student #5 on 7/10/25.
//

import SwiftUI

enum MedicationFlowScreen{
    case save(medicationModel.medication)
    case list
    case detail(medicationModel.medication)
}

struct MedicationFlowView: View {
    
    @Binding var selectedTab: AppTab
    @State private var screen: MedicationFlowScreen = .list
    @StateObject var viewModel = varStore()
    @StateObject var medModel = medicationModel()

    var body: some View {
        VStack{
            switch screen {
            case .list:
                MedicationListView(
                    viewModel: viewModel,
                    medModel: medModel,
                    onSelect: { selectedMed in
                        screen = .detail(selectedMed)
                    }
                )
                
            case .detail(let med):
                MedicationDetailView(medModel:medModel,
                                     med: med,
                                     onEdit: {screen = .save(med)},
                                     onBack: {screen = .list}
                )
                
            case .save(let med):
                MedicationSaveView(
                    med: med, medModel: medModel,
                    goToList: {screen = .list},
                    goToCamera: {selectedTab = .camera}
                )
            }
        }
        .onAppear{
            medModel.requestNotificationPermission()
        }
    }
}
//
//#Preview {
//    MedicationFlowView(selectedTab: Binding<AppTab>)
//}
