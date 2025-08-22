//
//  MedicationViewModel.swift
//  ReminderRx
//
//  Created by ECC Student #5 on 7/7/25.
//

import Foundation
import SwiftUI


class varStore: ObservableObject {
    @Published var capturedImage: UIImage?
    @Published var extractedText: [String] = []
    
    @Published var navigateToCameraScreen = true //initially camera is on
    @Published var navigateToSaveScreen = false
    @Published var navigateToLoadScreen = false

    var hasExtractedText: Bool {
        !extractedText.isEmpty
    }

    func reset() {
        capturedImage = nil
        extractedText = []
    }
    
    
}


