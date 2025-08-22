//
//  MedicationParser.swift
//  ReminderRx
//
//  Created by ECC Student #5 on 7/9/25.
//

import Foundation
import UserNotifications


class medicationModel: ObservableObject {
    func formattedTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    static func todayAt(hour: Int, minute: Int = 0) -> Date {
        Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: Date())!
    }
    
    static func parseMedicationInfo(from lines: [String]) -> medicationModel.medication {
        var result = medication()
        
        let dosagePattern = "(\\d+(\\.\\d+)?\\s?(mg|mL|mcg|g|tablet|tab))"
        let frequencyPatterns = [
            "once a day", "twice a day",  "daily", "at bedtime", "every morning", "every night"
        ]
        let frequencyPatternsNumbers = ["every \\d+ hours","\\d+ times a day"]
        let instructionKeywords = ["take with food", "on an empty stomach", "as needed", "before meals", "after meals"]
        let instructionStarters = ["take", "apply", "insert", "inhale", "drink", "chew", "swallow"]
        let frequencyDictionary: [String: [Date]] = [
            "once a day": [todayAt(hour: 8)],
            "twice a day": [todayAt(hour:8),todayAt(hour:20)],
            "three times daily": [todayAt(hour: 8), todayAt(hour:2), todayAt(hour:20)],
            "daily": [todayAt(hour:8)],
            "at bedtime": [todayAt(hour:21)],
            "every morning": [todayAt(hour:8)],
            "every night": [todayAt(hour:21)]
        ]
            
        
        for line in lines {
            let lowercaseLine = line.lowercased()
            
            // Find dosage
            if let dosageMatch = medicationModel.matchRegex(dosagePattern, in: lowercaseLine) {
                result.dosage = dosageMatch
                
                // Attempt to extract medication name before dosage
                if let medName = extractMedicationName(before: dosageMatch, in: line) {
                    result.name = medName
                    
                }
            }
            // Find frequency
            for pattern in frequencyPatterns {
                if lowercaseLine.contains(pattern),
                    let times = frequencyDictionary[pattern] {
                     result.times = times
                }
            }
            
            if let times = extractEveryXHours(from: lowercaseLine) {
                result.times = times
            }

            
            for regexPattern in frequencyPatternsNumbers {
                if let matched = medicationModel.matchRegex(regexPattern, in: lowercaseLine),
                   let times = extractTimesPerDay(from: matched) {
                    result.times = times
                }
            }

            // Find instructions
            for starter in instructionStarters {
                if lowercaseLine.starts(with: starter) {
                    result.instructions = line.trimmingCharacters(in: .whitespacesAndNewlines)
                    break
                }
            }

            // Add fallback: predefined keywords (if no full sentence found)
            if result.instructions == "" {
                for phrase in instructionKeywords {
                    if lowercaseLine.contains(phrase) {
                        result.instructions = phrase
                        break
                    }
                }
            }
        }
        
        
        
        if result.times.isEmpty {
            result.times = [todayAt(hour: 8)] // default to once daily in the morning
        }
        
        
        return result
    }
    
    func capitalizeFirstLetterOnly(_ sentence: String) -> String {
        let lowercased = sentence.lowercased()
        guard let first = lowercased.first else { return sentence }
        return String(first).uppercased() + lowercased.dropFirst()
    }

    static func extractTimesPerDay(from text: String) -> [Date]? {
        let pattern = #"(\d+)\s*times\s*a\s*day"#
        
        guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive),
                let match = regex.firstMatch(in: text, options: [], range: NSRange(text.startIndex..., in: text)),
                let range = Range(match.range(at: 1), in: text),
                let timesPerDay = Int(text[range]) else {
            return nil
        }

        return generateTimesPerDay(count: timesPerDay)
    } // function that takes the "... times a day" string and returns an array filled with Dates

    static func generateTimesPerDay(count: Int) -> [Date] {
        let calendar = Calendar.current

        // Start from midnight
        let startOfDay = todayAt(hour:6) // assume people wake up at 6 am
        let interval = 14 / Double(count) // assume people go to sleep at 8 pm
        var times: [Date] = []

        for i in 0..<count {
            if let time = calendar.date(byAdding: .minute, value: Int(interval * 60 * Double(i)), to: startOfDay) {
                times.append(time)
            }
        }
        return times
    } // helper function for extract times per day
    
    static func extractEveryXHours(from text: String) -> [Date]? {
        let pattern = #"every\s*(\d+)\s*hours"#
        
        guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive),
              let match = regex.firstMatch(in: text, options: [], range: NSRange(text.startIndex..., in: text)),
              let range = Range(match.range(at: 1), in: text),
              let hours = Int(text[range]) else {
            return nil
        }

        return generateTimesEveryXHours(interval: hours)
    }
    
    static func generateTimesEveryXHours(interval: Int) -> [Date] {
        var times: [Date] = []
        let calendar = Calendar.current
        var currentHour = 6  // Assume waking hour

        while currentHour < 20 { // Assume sleep at 8 PM
            times.append(todayAt(hour: currentHour))
            currentHour += interval
        }
        return times
    }
    
    
    
    static func extractMedicationName(before dosage: String, in line: String) -> String? {
        guard let range = line.range(of: dosage) else { return nil }
        
        let beforeDosage = line[..<range.lowerBound]
            .trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Take the last 1 or 2 words (depending on the style of text)
        let words = beforeDosage.split(separator: " ")
        guard !words.isEmpty else { return nil }
        
        // Ignore common action words
        let ignoreWords = ["take", "apply", "use", "insert", "inhale", "drink", "chew", "swallow"]
        let filteredWords = words.filter { !ignoreWords.contains($0.lowercased()) }

        guard !filteredWords.isEmpty else { return nil }
        
        // Return last word, or last two words if capitalized (e.g., "Metoprolol Tartrate")
        let last = words.suffix(2)
        return last.joined(separator: " ")
    } // helper function for parsing
    
    static func matchRegex(_ pattern: String, in text: String) -> String? {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive),
              let match = regex.firstMatch(in: text, options: [], range: NSRange(text.startIndex..., in: text)),
              let range = Range(match.range, in: text) else {
            return nil
        }
        return String(text[range])
    } // helper function for parsing
    
    
    func addMedication(_ med: medication) {
        medications.append(med)
    }
    
    func saveMedication(_ oldMed: medication, _ newMed: medication) {
        if let index = medications.firstIndex(where: { $0.id == newMed.id }) {
                medications[index] = newMed
        } else{
            medications.append(newMed)
        }
    }
    
    
    func refreshAllDoses() {
        var doses: [Dose] = []
        for med in medications {
            for time in med.times {
                let newDose = Dose(medication: med, time: time)
                doses.append(newDose)
            }
        }
        self.allDoses = doses.sorted { $0.time < $1.time }
    }

    
    func deleteMedication(_ med: medication) {
        medications.removeAll { $0.id == med.id }
        refreshAllDoses()
    }
    
    
    
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                print("✅ Notification permission granted")
            } else {
                print("❌ Notification permission denied: \(error?.localizedDescription ?? "unknown error")")
            }
        }
    }

    func scheduleNotification(for med: medication) {
        for time in med.times {
            let content = UNMutableNotificationContent()
            content.title = "Time to take \(med.name)"
            content.body = "Dosage: \(med.dosage)\nInstructions: \(med.instructions)"
            content.sound = .default

            let calendar = Calendar.current
            let components = calendar.dateComponents([.hour, .minute], from: time)

            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            
            let id = "\(med.id.uuidString)-\(components.hour ?? 0)-\(components.minute ?? 0)"
            let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)

            UNUserNotificationCenter.current().add(request) { error in
                if let error = error {
                    print("Failed to schedule notification: \(error)")
                }
            }
        }
    }

    func removeNotifications(for med: medication) {
        let ids = med.times.map { time -> String in
            let components = Calendar.current.dateComponents([.hour, .minute], from: time)
            return "\(med.id.uuidString)-\(components.hour ?? 0)-\(components.minute ?? 0)"
        }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ids)
    }
    
        
    struct medication: Identifiable, Equatable {
        let id: UUID
        var name: String
        var times: [Date]
        var dosage: String
        var instructions: String

        init(
            id: UUID = UUID(),
            name: String = "No name found",
            times: [Date] = [],
            dosage: String = "No dosage found",
            instructions: String = "No instructions found"
        ) {
            self.id = id
            self.name = name
            self.times = times
            self.dosage = dosage
            self.instructions = instructions
        }
    } // struct of every medicine you take
    
    struct Dose: Identifiable{
        let id = UUID()
        var medication: medication
        var time: Date = Date()
        
        var taken: Bool = false
        var name: String { medication.name }

    } // every dose of every medicine you take
    
    let med1: medication // example medicine
    
    @Published var medications: [medication] = [] // list of all medications, unsorted
    @Published var currMedication: medication = medicationModel.medication() // used for saveView to store the current medicine you are chosing
    @Published var allDoses: [Dose] = []
    
    
    init() {
        med1 = medication(name: "Ozempic",
                          times: [medicationModel.todayAt(hour:8), medicationModel.todayAt(hour:14), medicationModel.todayAt(hour:22)],
                          dosage: "0.25mgs", instructions: "Inject in lower abdomen") // example medicine
        medications = [med1]
        
    }
}
