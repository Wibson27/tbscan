//
//  PatientInfoView.swift
//  tbscan
//

import SwiftUI

struct PatientInfoView: View {
    @ObservedObject var vm: ScreeningViewModel
    @Binding var path: [ScreeningStep]

    var body: some View {
        Form {
            Section {
                TextField("Patient name or ID", text: $vm.patientName)
                TextField("Age", text: $vm.patientAge)
                    .keyboardType(.numberPad)
                Picker("Sex", selection: $vm.patientSex) {
                    Text("Male").tag("Male")
                    Text("Female").tag("Female")
                }
                .pickerStyle(.segmented)
            } header: {
                Text("Patient Details")
            }

            Section {
                symptomToggle("Persistent cough (>2 weeks)", $vm.symptomPersistentCough)
                symptomToggle("Unexplained weight loss", $vm.symptomWeightLoss)
                symptomToggle("Night sweats", $vm.symptomNightSweats)
                symptomToggle("Fever", $vm.symptomFever)
                symptomToggle("Chest pain", $vm.symptomChestPain)
                symptomToggle("Coughing blood", $vm.symptomCoughingBlood)
                symptomToggle("Fatigue / weakness", $vm.symptomFatigue)
            } header: {
                Text("Symptoms")
            } footer: {
                Text("Check any symptoms the patient reports.")
            }

            Section {
                TextField("Additional observations (optional)", text: $vm.additionalNotes, axis: .vertical)
                    .lineLimit(3, reservesSpace: true)
            } header: {
                Text("Notes")
            }

            Section {
                PrimaryButton(title: "Continue to X-Ray Scan",
                              systemImage: "arrow.right",
                              enabled: vm.canContinueFromPatientInfo) {
                    path.append(.capture)
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }
        }
        .navigationTitle("Patient Information")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                VStack(spacing: 2) {
                    Text("Patient Information").font(.headline)
                    Text("Step 1 of 2").font(.caption).foregroundColor(AppColor.textSecondary)
                }
            }
        }
    }

    private func symptomToggle(_ label: String, _ binding: Binding<Bool>) -> some View {
        Toggle(label, isOn: binding)
            .tint(AppColor.primaryNavy)
    }
}
