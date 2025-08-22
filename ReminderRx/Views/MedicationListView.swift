import SwiftUI

struct MedicationListView: View {
    @ObservedObject var viewModel: varStore
    @ObservedObject var medModel: medicationModel
    var onSelect: (medicationModel.medication) -> Void

    @State private var rightActive = false
    @State private var isHello = true

    var body: some View {
        let now = Date()
        let before = medModel.allDoses.filter { $0.time < now }
        let after = medModel.allDoses.filter { $0.time >= now }

        NavigationView {
            ZStack {
                VStack {
                    Rectangle()
                        .fill(Color.red)
                        .scaledToFit()
                        //.frame(height: 300)
                        .offset(y: -400)

                    Text("Today")
                        .offset(x: -110, y: -510)
                        .foregroundColor(.white)
                        .fontWeight(.bold)
                        .font(.system(size: 40))

                    Text(now.formatted(date: .abbreviated, time: .omitted))
                        .offset(x: -110, y: -500)
                        .foregroundColor(.white)
                        .font(.system(size: 20))
                }

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {

                        if !before.isEmpty {
                            Text("Past Doses")
                                .foregroundColor(.red)
                                .font(.system(size: 25))
                                .offset(x: 20)

                            ForEach(before) { dose in
                                doseCard(dose: dose)
                            }
                        }

                        Text("Now")
                            .foregroundColor(.red)
                            .offset(x: -145)
                            .font(.system(size: 25))

                        if !after.isEmpty {
                            Text("Upcoming Doses")
                                .foregroundColor(.red)
                                .font(.system(size: 25))
                                .offset(x: 20)

                            ForEach(after) { dose in
                                doseCard(dose: dose)
                            }
                        }
                    }
                    .padding(.bottom, 100)
                }
                .offset(y: 100)

                Rectangle()
                    .fill(Color.red)
                    .frame(height: 100)
                    .offset(y: 730)
            }
            .background(Color.white.ignoresSafeArea())
        }
    }

    func doseCard(dose: medicationModel.Dose) -> some View {
        ZStack {
            Rectangle()
                .fill(Color(red: 9.0, green: 0.7, blue: 0.7))
                .frame(width: 350, height: 100)
                .cornerRadius(15)

            HStack {
                Button(action:{onSelect(dose.medication)}){
                    VStack(alignment: .leading) {
                        Text(dose.name)
                            .foregroundColor(.white)
                            .font(.system(size: 25))
                            .fontWeight(.heavy)

                        Text(dose.time.formatted(date: .omitted, time: .shortened))
                            .font(.caption)
                            .foregroundColor(.white)
                    }
                    .padding()
                }
                .padding(.leading, 10)

                Spacer()

                HStack(spacing: 0) {
                    Rectangle()
                        .fill(Color.red)
                        .frame(height: 40)
                        //.overlay(Text("Left").foregroundColor(.black))

                    Rectangle()
                        .fill(dose.taken ? Color.blue : Color.gray.opacity(0.3))
                        .frame(height: 40)
//                        .overlay(Text(isHello ? "Need to Take" : "Taken").foregroundColor(isHello ? Color.black : Color.white))
//                        .fontWeight(isHello ? .regular : .heavy)
                        .onTapGesture {
                            if let index = medModel.allDoses.firstIndex(where: { $0.id == dose.id }) {
                                medModel.allDoses[index].taken.toggle()
                            }
                            //                            isHello.toggle()
                        }
                }
                .frame(width: 90)
                .cornerRadius(30)
                .overlay(
                    RoundedRectangle(cornerRadius: 50)
                        .stroke(Color.black, lineWidth: 3)
                )
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 4)
    }
}

struct MedicationListView_Previews: PreviewProvider {
    static var previews: some View {
        MedicationListView(
            viewModel: varStore(),
            medModel: medicationModel(),
            onSelect: { _ in }
        )
    }
}
