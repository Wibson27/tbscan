//
//  TriageResultView.swift
//  tbscan
//
//  The triage decision screen. Works in two modes:
//   - .new: from the screening flow (shows Save).
//   - .review: from History (already saved; no Save button).
//

import SwiftUI

enum ResultMode { case new, review }

struct TriageResultView: View {
    let mode: ResultMode
    private let vm: ScreeningViewModel?
    private let savedData: ResultDisplayData?
    var onFinish: (() -> Void)?

    @Environment(\.managedObjectContext) private var context
    @AppStorage(AppStorageKey.workerName) private var workerName = ""
    @AppStorage(AppStorageKey.facilityName) private var facilityName = ""
    @AppStorage(AppStorageKey.district) private var district = ""

    @State private var shareImage: UIImage?
    @State private var showShare = false
    @State private var showFullImage = false

    init(vm: ScreeningViewModel, mode: ResultMode, onFinish: @escaping () -> Void) {
        self.mode = mode
        self.vm = vm
        self.savedData = nil
        self.onFinish = onFinish
    }

    init(record: ScreeningRecord) {
        self.mode = .review
        self.vm = nil
        self.savedData = ResultDisplayData(record: record)
        self.onFinish = nil
    }

    private var data: ResultDisplayData? {
        if let savedData { return savedData }
        if let vm { return ResultDisplayData(vm: vm) }
        return nil
    }

    var body: some View {
        Group {
            if let data {
                content(data)
            } else {
                errorState
            }
        }
        .background(AppColor.background.ignoresSafeArea())
        .navigationTitle("Screening Result")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(mode == .new)
        .sheet(isPresented: $showShare) {
            if let shareImage {
                ActivityView(items: [shareImage])
            }
        }
    }

    private func content(_ data: ResultDisplayData) -> some View {
        ScrollView {
            VStack(spacing: AppLayout.sectionSpacing) {
                riskBanner(data.risk)
                    .onAppear { hapticForRisk(data.risk) }
                patientCard(data)
                if let image = data.image {
                    Image(uiImage: image)
                        .resizable().scaledToFit()
                        .frame(maxWidth: .infinity)
                        .cornerRadius(AppLayout.cardRadius)
                        .onTapGesture { showFullImage = true }
                        .fullScreenCover(isPresented: $showFullImage) {
                            fullImageView(image)
                        }
                }
                ConfidenceChartView(result: data.result)
                actionCard(data.risk)
                DisclaimerBanner()
                actionButtons(data)
            }
            .padding(AppLayout.screenMargin)
        }
    }

    private func riskBanner(_ risk: RiskLevel) -> some View {
        HStack(spacing: 12) {
            Image(systemName: risk.iconName).font(.title)
            Text(risk.title)
                .font(.title2).fontWeight(.bold)
                .fixedSize(horizontal: false, vertical: true)
            Spacer()
        }
        .foregroundColor(.white)
        .padding(AppLayout.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(risk.color)
        .cornerRadius(AppLayout.cardRadius)
    }

    private func patientCard(_ data: ResultDisplayData) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "person.fill").foregroundColor(AppColor.primaryNavy)
                Text(data.patientName).font(.headline)
                Spacer()
                Text("\(data.patientAge) yrs · \(data.patientSex)")
                    .font(.subheadline).foregroundColor(AppColor.textSecondary)
            }
            if !data.symptoms.isEmpty {
                FlowChips(items: data.symptoms)
            }
            Text(data.scanDate.formatted(date: .abbreviated, time: .shortened))
                .font(.caption).foregroundColor(AppColor.textSecondary)
            if let notes = data.notes {
                Text(notes).font(.caption).foregroundColor(AppColor.textPrimary)
            }
        }
        .card()
    }

    private func actionCard(_ risk: RiskLevel) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "Recommended Action")
            Text(risk.recommendationTitle).font(.subheadline).fontWeight(.semibold)
            Text(risk.recommendationBody).font(.subheadline).foregroundColor(AppColor.textPrimary)
        }
        .card()
    }

    private func actionButtons(_ data: ResultDisplayData) -> some View {
        VStack(spacing: 12) {
            if mode == .new {
                PrimaryButton(title: vm?.isSaved == true ? "Saved ✓" : "Save Screening",
                              systemImage: "square.and.arrow.down",
                              enabled: vm?.isSaved != true) {
                    vm?.save(context: context)
                }
            }
            SecondaryButton(title: "Share Referral Report", systemImage: "square.and.arrow.up") {
                Task { @MainActor in
                    let img = ReferralReportGenerator.makeImage(
                        data: data, workerName: workerName,
                        facilityName: facilityName, district: district)
                    if let img {
                        shareImage = img
                        showShare = true
                    }
                }
            }
            if mode == .new {
                Button("New Screening") { onFinish?() }
                    .foregroundColor(AppColor.primaryNavy)
                    .padding(.top, 4)
            }
        }
    }

    private func fullImageView(_ image: UIImage) -> some View {
        ZStack(alignment: .topTrailing) {
            Color.black.ignoresSafeArea()
            Image(uiImage: image).resizable().scaledToFit()
            Button { showFullImage = false } label: {
                Image(systemName: "xmark.circle.fill").font(.title).foregroundColor(.white)
            }
            .padding()
        }
    }

    private func hapticForRisk(_ risk: RiskLevel) {
        // Only fire in .new mode; reviewing history shouldn't buzz the phone.
        guard mode == .new else { return }
        let gen = UINotificationFeedbackGenerator()
        switch risk {
        case .low: gen.notificationOccurred(.success)
        case .followUp: gen.notificationOccurred(.warning)
        case .refer: gen.notificationOccurred(.error)
        case .inconclusive: break
        }
    }

    private var errorState: some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle").font(.largeTitle)
                .foregroundColor(AppColor.riskFollowUp)
            Text(vm?.errorMessage ?? "No result available.")
                .multilineTextAlignment(.center)
                .foregroundColor(AppColor.textSecondary)
            if mode == .new {
                Button("Back to Home") { onFinish?() }.fontWeight(.semibold)
            }
        }
        .padding()
    }
}

// Simple wrapping chip layout for symptoms.
struct FlowChips: View {
    let items: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(items, id: \.self) { SymptomChip(text: $0) }
        }
    }
}
