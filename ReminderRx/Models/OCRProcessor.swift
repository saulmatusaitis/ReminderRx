//
//  OCRProcessor.swift
//  ReminderRx
//
//  Created by ECC Student #5 on 7/7/25.
//

import Foundation
import Vision
import UIKit

class OCRProcessor {
    static func recognizeText(from image: UIImage, completion: @escaping ([String]) -> Void) {
        guard let cgImage = image.cgImage else {
            completion([])
            return
        }

        let request = VNRecognizeTextRequest { request, error in
            guard let observations = request.results as? [VNRecognizedTextObservation], error == nil else {
                completion([])
                return
            }

            let text = observations.compactMap { $0.topCandidates(1).first?.string }
            completion(text)
        }

        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true

        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                try handler.perform([request])
            } catch {
                print("OCR failed:", error)
                completion([])
            }
        }
    }
    
}


