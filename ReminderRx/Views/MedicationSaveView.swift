//
//  MedicationSaveView.swift
//  ReminderRx
//
//  Created by ECC Student #5 on 7/2/25.
//

import SwiftUI

struct MedicationSaveView: View {
//    
//    @ObservedObject var viewModel: varStore
     
    
    @ObservedObject var medModel: medicationModel
    var med: medicationModel.medication
    var goToList: () -> Void
    var goToCamera: () -> Void

    
    @State private var name: String
    @State private var dosage: String
    @State private var frequency: [Date]
    @State private var instructions: String
    
    @State private var showDeleteConfirmation = false
    
    init(
        med: medicationModel.medication,
        medModel: medicationModel,
        goToList: @escaping () -> Void,
        goToCamera: @escaping () -> Void
    ) {
        self.med = med
        self.goToList = goToList
        self.medModel = medModel
        self.goToCamera = goToCamera
        
        _name = State(initialValue: med.name)
        _dosage = State(initialValue: med.dosage)
        _frequency = State(initialValue: med.times)
        _instructions = State(initialValue: med.instructions)
    }

    
    var body: some View {
        ZStack (alignment:.top){
            Color.white
                .ignoresSafeArea()
            ScrollView {
                VStack(spacing: 20) {
                    ZStack {
                            Color.red
                                .ignoresSafeArea(.container, edges: .top)

                            Text(med.name)
                                .font(.system(size: 40))
                                .foregroundColor(.white)
                                .fontWeight(.heavy)
                                .padding(.top, 60)
                        }
                        .frame(height: 120)
                    // Medication Info Card
                    VStack(spacing: 20) {
                        // Name
                        ZStack {
                            RoundedRectangle(cornerRadius: 15)
                                .fill(Color(red: 9.0, green: 0.7, blue: 0.7))
                                .frame(width: 350, height: 100)

                            VStack(alignment: .leading, spacing: 5) {
                                Text("Name")
                                    .foregroundColor(.white)
                                    .fontWeight(.heavy)
                                    .font(.system(size: 25))
                                TextField("Medication Name", text: $name)
                                    .foregroundColor(.white)
                                    .font(.system(size: 19))
                            }
                            .padding(.horizontal, 30)
                        }

                        // Dosage
                        ZStack {
                            RoundedRectangle(cornerRadius: 15)
                                .fill(Color(red: 9.0, green: 0.7, blue: 0.7))
                                .frame(width: 350, height: 100)

                            VStack(alignment: .leading, spacing: 5) {
                                Text("Dosage")
                                    .foregroundColor(.white)
                                    .fontWeight(.heavy)
                                    .font(.system(size: 25))
                                TextField("Medication Dosage", text: $dosage)
                                    .foregroundColor(.white)
                                    .font(.system(size: 19))
                            }
                            .padding(.horizontal, 30)
                        }

                        // Instructions
                        ZStack {
                            RoundedRectangle(cornerRadius: 15)
                                .fill(Color(red: 9.0, green: 0.7, blue: 0.7))
                                .frame(width: 350, height: 100)

                            VStack(alignment: .leading, spacing: 5) {
                                Text("Instructions")
                                    .foregroundColor(.white)
                                    .fontWeight(.heavy)
                                    .font(.system(size: 25))
                                TextField("Medication Instructions", text: $instructions)
                                    .foregroundColor(.white)
                                    .font(.system(size: 19))
                            }
                            .padding(.horizontal, 30)
                        }

                        // Frequency / Times
                        ZStack {
                            RoundedRectangle(cornerRadius: 15)
                                .fill(Color(red: 9.0, green: 0.7, blue: 0.7))
                                .frame(width: 350)
                            
                            VStack(spacing: 10) {
                                Text("Frequency (Times to Take Medication)")
                                    .foregroundColor(.white)
                                    .fontWeight(.heavy)
                                    .font(.system(size: 22))

                                ForEach(frequency.indices, id: \.self) { index in
                                    HStack {
                                        DatePicker(
                                            "Time \(index + 1)",
                                            selection: Binding(
                                                get: { frequency[index] },
                                                set: { newValue in frequency[index] = newValue }
                                            ),
                                            displayedComponents: .hourAndMinute
                                        )
                                        .labelsHidden()

                                        Button(action: {
                                            frequency.remove(at: index)
                                        }) {
                                            Image(systemName: "minus.circle.fill")
                                                .foregroundColor(.white)
                                        }
                                    }
                                }

                                Button(action: {
                                    frequency.append(Date())
                                }) {
                                    HStack {
                                        Image(systemName: "plus.circle.fill")
                                        Text("Add Time")
                                    }
                                    .foregroundColor(.white)
                                }
                                .padding(.top, 4)
                            }
                            .padding()
                        }
                    }

                    // Buttons
                    VStack(spacing: 10) {
                        HStack {
                            Button("Cancel") {
                                goToList()
                            }
                            .padding()
                            .foregroundColor(.red)

                            Spacer()

                            Button("Save") {
                                let updatedMed = medicationModel.medication(
                                    id: med.id,
                                    name: name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "No name found" : name,
                                    times: frequency,
                                    dosage: dosage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "No dosage found" : dosage,
                                    instructions: instructions.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "No instructions found" : instructions
                                )

                                medModel.saveMedication(med, updatedMed)
                                medModel.refreshAllDoses()
                                medModel.scheduleNotification(for: updatedMed)
                                goToList()
                            }
                            .padding()
                        }
                        .frame(width: 350)

                        Button("Retake Photo") {
                            showDeleteConfirmation = true
                        }
                        .alert("Are you sure?", isPresented: $showDeleteConfirmation) {
                            Button("Cancel", role: .cancel) {}
                            Button("Continue", role: .destructive) {
                                medModel.deleteMedication(med)
                                medModel.removeNotifications(for: med)
                                goToCamera()
                            }
                        } message: {
                            Text("This will delete this medication. Continue?")
                        }
                    }
                    .padding(.top)
                }
                .padding(.bottom, 50)
                
                
            }
//            Rectangle()
//                .fill(Color.red)
//                .scaledToFit()
//                .offset(x: 0, y: -450)
//            Text(med.name)
//                .font(.system(size: 40))
//                .foregroundColor(.white)
//                .fontWeight(.heavy)
//                .offset(x: 0, y: -300)
//            
//            Rectangle()
//                .fill(Color.red)
//                .offset(x: 0, y: 680)
        }

        
        
        
        
        
        
//        VStack{
//            Text("Name")
//            TextField("Medication Name",text: $name)
//            Text("Dosage")
//            TextField("Medication Dosage",text: $dosage)
//            Text("Instructions")
//            TextField("Medication Instructions",text: $instructions)
//            
//            Text("Frequency (Times to Take Medication)")
//                .font(.headline)
//                .padding(.top)
//            
//            ForEach(frequency.indices, id: \.self) { index in
//                HStack {
//                    DatePicker(
//                        "Time \(index + 1)",
//                        selection: Binding(
//                            get: { frequency[index] },
//                            set: { newValue in frequency[index] = newValue }
//                        ),
//                        displayedComponents: .hourAndMinute
//                    )
//                    .labelsHidden()
//                    
//                    Button(action: {
//                        frequency.remove(at: index)
//                    }) {
//                        Image(systemName: "minus.circle.fill")
//                            .foregroundColor(.red)
//                    }
//                    .buttonStyle(BorderlessButtonStyle())
//                }
//                .padding(.horizontal)
//            }
//            
//            Button(action: {
//                frequency.append(Date())
//            }) {
//                HStack {
//                    Image(systemName: "plus.circle.fill")
//                    Text("Add Time")
//                }
//            }
//            .padding(.top, 8)
//            
//            
//            
//            .padding()
//            
//            
//            Button("Cancel") {
//                goToList()
//            }
//            .padding()
//            .foregroundColor(.red)
//            
//            
//            Button("Save"){
//                let updatedMed = medicationModel.medication(
//                    id: med.id, name: name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "No name found" : name,
//                    times: frequency,
//                    dosage: dosage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "No dosage found" : dosage,
//                    instructions: instructions.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "No instructions found" : instructions
//                )
//                
//                // You could replace this with a ViewModel callback
//                medModel.saveMedication(med, updatedMed)
//                medModel.refreshAllDoses()
//                medModel.scheduleNotification(for: updatedMed)
//                
//                
//                for i in medModel.medications{
//                    print(i.name)
//                }
//                for i in medModel.allDoses{
//                    print(i.name, i.time)
//                }
//                goToList()
//            } .padding()
//            Button("Retake Photo"){
//                showDeleteConfirmation = true
//            }
//            .alert("Are you sure?", isPresented: $showDeleteConfirmation) {
//                Button("Cancel", role: .cancel) {}
//                
//                Button("Continue", role: .destructive) {
//                    // Remove the medication from the model
//                    medModel.deleteMedication(med)
//                    medModel.removeNotifications(for: med)
//                    
//                    // Then go to camera
//                    goToCamera()
//                }
//            } message: {
//                Text("This will delete this medication. Continue?")
//            }
//        }
    }
}

//#Preview {
//    MedicationSaveView(viewModel: varStore(),
//                       medModel: medicationModel(),
//                       goToList: {},
//                       goToCamera: {})
//}
