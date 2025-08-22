//
//  MedicationDetailView.swift
//  ReminderRx
//
//  Created by ECC Student #5 on 7/9/25.
//

import SwiftUI

struct MedicationDetailView: View {
    @ObservedObject var medModel: medicationModel
    let med: medicationModel.medication
    var onEdit: () -> Void
    var onBack: () -> Void
    
    
    var body: some View {
        ZStack{
            Color.white
                .ignoresSafeArea()
            ScrollView {
                ZStack {
                    VStack(spacing:10) {
                        Text("Schedule")
                            .font(.system(size: 25))
                            .foregroundColor(.white)
                            .fontWeight(.heavy)
                            .padding()
                        Rectangle()
                            .fill(Color.white)
                            .frame(width: 300, height: 1)
                        // Day labels
                        HStack(spacing: 12) {
                            ForEach(["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"], id: \.self) { day in
                                Text(day)
                                    .font(.system(size: 18))
                                    .foregroundColor(.white)
                                    .fontWeight(.heavy)
                            }
                        }
                        
                        // Green day circles
                        HStack(spacing: 15) {
                            ForEach(0..<7) { _ in
                                Circle()
                                    .frame(width: 30, height: 30)
                                    .foregroundColor(.green)
                            }
                        }
                        
                        // Divider
                        Rectangle()
                            .fill(Color.white)
                            .frame(width: 300, height: 1)
                        
                        // List of times
                        VStack(spacing: 4) {
                            ForEach(med.times, id: \.self) { time in
                                Text(time.formatted(date: .omitted, time: .shortened))
                                    .foregroundColor(.white)
                                    .font(.system(size: 17))
                            }
                        }
                        .padding(.bottom,10)
                    }
                    .background(
                        RoundedRectangle(cornerRadius:15)
                            .fill(Color(red:9.0,green:0.7,blue:0.7))
                            .frame(width:350)
                    )
                    .padding()
                }
                ZStack{
                    Rectangle()
                        .fill(Color(red: 9.0, green: 0.7, blue: 0.7))
                        .frame(width: 350, height: 100)
                        .cornerRadius(15)
                    Text("Dose")
                        .foregroundColor(.white)
                        .fontWeight(.heavy)
                        .offset(x: -120, y: -25)
                        .font(.system(size: 25))
                    Rectangle()
                        .fill(Color.white)
                        .frame(width: 300, height: 1)
                        .offset(x: 0, y: -9)
                    Text(med.dosage)
                        .foregroundColor(.white)
                        .offset(x: -125, y: 10)
                        .font(.system(size: 19))

                }
                ZStack{
                    Rectangle()
                        .fill(Color(red: 9.0, green: 0.7, blue: 0.7))
                        .frame(width: 350, height: 100)
                        .cornerRadius(15)
                        .padding()
                    Text("Instructions")
                        .foregroundColor(.white)
                        .fontWeight(.heavy)
                        .offset(x: -80, y: -25)
                        .font(.system(size: 25))
                    Rectangle()
                        .fill(Color.white)
                        .frame(width: 300, height: 1)
                        .offset(x: 0, y: -9)
                    Text(med.instructions)
                        .foregroundColor(.white)
                        .offset(x: 0, y: 20)
                        .font(.system(size: 19))
                        .frame(maxWidth:300,alignment: .leading)
                        .fixedSize(horizontal:false,vertical:true)

                }
                ZStack{
                    Rectangle()
                        .fill(Color(red: 9.0, green: 0.7, blue: 0.7))
                        .frame(width: 350, height: 120)
                        .cornerRadius(15)
                    Text("Warnings and Side Effects")
                        .foregroundColor(.white)
                        .fontWeight(.heavy)
                        .offset(x: 00, y: -35)
                        .font(.system(size: 25))
                    Rectangle()
                        .fill(Color.white)
                        .frame(width: 300, height: 1)
                        .offset(x: 0, y: -16)
                }
                ZStack{
                    Rectangle()
                        .fill(Color(red: 9.0, green: 0.7, blue: 0.7))
                        .frame(width: 350, height: 100)
                        .cornerRadius(15)
                        .padding()
                    Text("Personal Notes")
                        .foregroundColor(.white)
                        .fontWeight(.heavy)
                        .offset(x: -65, y: -25)
                        .font(.system(size: 25))
                    Rectangle()
                        .fill(Color.white)
                        .frame(width: 300, height: 1)
                        .offset(x: 0, y: -9)
                }
            }
            .offset(x: 0, y: 100)
                
                
                Rectangle()
                    .fill(Color.red)
                    .scaledToFit()
                    .offset(x: 0, y: -450)
                Text(med.name)
                    .font(.system(size: 40))
                    .foregroundColor(.white)
                    .fontWeight(.heavy)
                    .offset(x: 0, y: -300)
                
                Rectangle()
                    .fill(Color.red)
                    .offset(x: 0, y: 730)
                Button("← Back") {
                    onBack()
                }
                .padding()
                .foregroundColor(.blue)
                .font(.system(size: 20))
                .offset(x: -140, y: -245)

                Button("Edit") {
                    onEdit()
                }
                .padding()
                .foregroundColor(.blue)
                .font(.system(size: 20))
                .offset(x: 140, y: -245)
                
                
            
        }
    }
}

#Preview {
    MedicationDetailView(medModel: medicationModel(), med: medicationModel.medication(), onEdit: {}, onBack: {})
}
