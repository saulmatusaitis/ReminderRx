//
//  LoadingView.swift
//  ReminderRx
//
//  Created by ECC Student #5 on 7/7/25.
//

import SwiftUI

struct LoadingView: View {
    @ObservedObject var viewModel: varStore
    @ObservedObject var medModel: medicationModel
    var goToSave: (medicationModel.medication) ->Void
    var goToCamera: () ->Void
    @State var isLoading: Bool = true
    
    
    var body: some View {
        VStack(spacing: 24) {
            ProgressView("Extracting text...")
                .onAppear {
                    if isLoading {
                        runOCR()
                            
                    } else{
                        Text("No text found.")
                            .font(.headline)
                        Button("Retake Photo") {
                            goToCamera()
                        }
                    }
                }
            }
        }

    func runOCR() {
        guard let image = viewModel.capturedImage else {
            return
        }
        OCRProcessor.recognizeText(from: image) { lines in
            DispatchQueue.main.async {
                if lines.isEmpty {
                    isLoading = false
                } else {
                    print(lines)
                    viewModel.extractedText = lines
                    
                    let med = medicationModel.parseMedicationInfo(from: lines)
                    medModel.addMedication(med)
                    goToSave(med)
                }
            }
        }
    }
    
    private func runParser() -> medicationModel.medication{
        let text = viewModel.extractedText
        return medicationModel.parseMedicationInfo(from: text)
    }
}
//
//#Preview {
//    LoadingView(viewModel:varStore(),
//                medModel:medicationModel(),
//                goToSave: {},
//                goToCamera: {},
//                isLoading: true)
//}
