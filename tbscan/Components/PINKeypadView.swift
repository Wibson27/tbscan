//
//  PINKeypadView.swift
//  tbscan
//
//  Custom numeric keypad for PIN entry (4 digits). Renders dots that fill
//  in as digits are typed, plus a 3x4 keypad with backspace.
//

import SwiftUI

struct PINKeypadView: View {
    @Binding var pin: String
    let length: Int
    var errored: Bool = false

    var body: some View {
        VStack(spacing: 28) {
            // Dot indicators
            HStack(spacing: 18) {
                ForEach(0..<length, id: \.self) { i in
                    Circle()
                        .fill(i < pin.count
                              ? (errored ? AppColor.riskRefer : AppColor.primaryNavy)
                              : Color.gray.opacity(0.25))
                        .frame(width: 16, height: 16)
                        .scaleEffect(errored ? 1.1 : 1)
                        .animation(.spring(response: 0.25), value: pin.count)
                }
            }

            // 3x4 keypad
            VStack(spacing: 12) {
                ForEach(0..<3, id: \.self) { row in
                    HStack(spacing: 24) {
                        ForEach(1...3, id: \.self) { col in
                            let n = row * 3 + col
                            KeypadKey(label: "\(n)") { tap("\(n)") }
                        }
                    }
                }
                HStack(spacing: 24) {
                    KeypadKey(label: "", disabled: true) {}
                    KeypadKey(label: "0") { tap("0") }
                    KeypadKey(label: "", systemImage: "delete.left.fill") { backspace() }
                }
            }
        }
    }

    private func tap(_ digit: String) {
        guard pin.count < length else { return }
        pin.append(digit)
        UISelectionFeedbackGenerator().selectionChanged()
    }

    private func backspace() {
        guard !pin.isEmpty else { return }
        pin.removeLast()
        UISelectionFeedbackGenerator().selectionChanged()
    }
}

private struct KeypadKey: View {
    let label: String
    var systemImage: String? = nil
    var disabled: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Group {
                if let systemImage {
                    Image(systemName: systemImage).font(.title2)
                } else {
                    Text(label).font(.title)
                }
            }
            .frame(width: 72, height: 72)
            .foregroundColor(disabled ? .clear : AppColor.textPrimary)
            .background(
                Circle().fill(disabled ? Color.clear : AppColor.primaryNavy.opacity(0.06))
            )
        }
        .disabled(disabled)
    }
}
