//
//  HistoryView.swift
//  tbscan
//

import SwiftUI
import CoreData

struct HistoryView: View {
    @Environment(\.managedObjectContext) private var context

    @FetchRequest(fetchRequest: HistoryView.allRequest())
    private var records: FetchedResults<ScreeningRecord>

    @State private var filter: Filter = .all
    @State private var search = ""

    enum Filter: String, CaseIterable {
        case all = "All"
        case refer = "High Risk"
        case followUp = "Follow-Up"
        case low = "Low Risk"

        var risk: RiskLevel? {
            switch self {
            case .all: return nil
            case .refer: return .refer
            case .followUp: return .followUp
            case .low: return .low
            }
        }
    }

    static func allRequest() -> NSFetchRequest<ScreeningRecord> {
        let r = ScreeningRecord.fetchRequest()
        r.sortDescriptors = [NSSortDescriptor(key: "scanDate", ascending: false)]
        return r
    }

    private var filtered: [ScreeningRecord] {
        records.filter { record in
            let matchesRisk = filter.risk == nil || record.risk == filter.risk
            let matchesSearch = search.isEmpty ||
                record.patientName.localizedCaseInsensitiveContains(search)
            return matchesRisk && matchesSearch
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Filter", selection: $filter) {
                    ForEach(Filter.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, AppLayout.screenMargin)
                .padding(.vertical, 8)

                Text("\(filtered.count) screening\(filtered.count == 1 ? "" : "s")")
                    .font(.caption).foregroundColor(AppColor.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, AppLayout.screenMargin)

                if filtered.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(filtered) { record in
                            ZStack {
                                ScreeningCardView(record: record)
                                NavigationLink {
                                    TriageResultView(record: record)
                                } label: { EmptyView() }.opacity(0)
                            }
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 6, leading: AppLayout.screenMargin, bottom: 6, trailing: AppLayout.screenMargin))
                            .listRowBackground(Color.clear)
                        }
                        .onDelete(perform: delete)
                    }
                    .listStyle(.plain)
                }
            }
            .background(AppColor.background.ignoresSafeArea())
            .navigationTitle("History")
            .searchable(text: $search, prompt: "Search by patient name/ID")
        }
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Spacer()
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 48)).foregroundColor(AppColor.textSecondary)
            Text(search.isEmpty && filter == .all
                 ? "No screenings recorded yet"
                 : "No matching screenings")
                .font(.subheadline).foregroundColor(AppColor.textSecondary)
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    private func delete(at offsets: IndexSet) {
        let toDelete = offsets.map { filtered[$0] }
        for record in toDelete { context.delete(record) }
        try? context.save()
    }
}
