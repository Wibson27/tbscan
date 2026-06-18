//
//  HomeView.swift
//  tbscan
//

import SwiftUI
import CoreData

struct HomeView: View {
    @AppStorage(AppStorageKey.workerName) private var workerName = ""
    @AppStorage(AppStorageKey.facilityName) private var facilityName = ""

    @FetchRequest(fetchRequest: HomeView.recentRequest())
    private var records: FetchedResults<ScreeningRecord>

    @State private var showScreening = false

    static func recentRequest() -> NSFetchRequest<ScreeningRecord> {
        let r = ScreeningRecord.fetchRequest()
        r.sortDescriptors = [NSSortDescriptor(key: "scanDate", ascending: false)]
        return r
    }

    private var todayRecords: [ScreeningRecord] {
        records.filter { Calendar.current.isDateInToday($0.scanDate) }
    }

    private func count(_ risk: RiskLevel, in list: [ScreeningRecord]) -> Int {
        list.filter { $0.risk == risk }.count
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppLayout.sectionSpacing) {
                    header
                    todaySummary
                    PrimaryButton(title: "New Screening", systemImage: "camera.fill") {
                        showScreening = true
                    }
                    recentSection
                }
                .padding(AppLayout.screenMargin)
            }
            .background(AppColor.background.ignoresSafeArea())
            .navigationBarHidden(true)
            .fullScreenCover(isPresented: $showScreening) {
                ScreeningFlowView()
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("TBScan").font(.largeTitle).fontWeight(.bold)
                .foregroundColor(AppColor.primaryNavy)
            Text("Hi, \(workerName.isEmpty ? "there" : workerName)")
                .font(.title3).foregroundColor(AppColor.textPrimary)
            if !facilityName.isEmpty {
                Text(facilityName).font(.caption).foregroundColor(AppColor.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var todaySummary: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Today's Screenings")
            if todayRecords.isEmpty {
                Text("No screenings yet today")
                    .font(.subheadline).foregroundColor(AppColor.textSecondary)
            } else {
                HStack {
                    StatCard(count: count(.refer, in: todayRecords), label: "High Risk", color: AppColor.riskRefer)
                    StatCard(count: count(.followUp, in: todayRecords), label: "Follow-Up", color: AppColor.riskFollowUp)
                    StatCard(count: count(.low, in: todayRecords), label: "Low Risk", color: AppColor.riskLow)
                }
                Text("\(todayRecords.count) total today")
                    .font(.caption).foregroundColor(AppColor.textSecondary)
            }
        }
        .card()
    }

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                SectionHeader(title: "Recent")
                Spacer()
            }
            if records.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "doc.text.magnifyingglass")
                        .font(.largeTitle).foregroundColor(AppColor.textSecondary)
                    Text("Start your first screening")
                        .font(.subheadline).foregroundColor(AppColor.textSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
            } else {
                ForEach(Array(records.prefix(3))) { record in
                    NavigationLink {
                        TriageResultView(record: record)
                    } label: {
                        ScreeningCardView(record: record)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
