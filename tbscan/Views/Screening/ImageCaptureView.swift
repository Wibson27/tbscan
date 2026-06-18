//
//  ImageCaptureView.swift
//  tbscan
//
//  Two input methods (camera / photo library) and a preview-before-analyze state.
//

import SwiftUI
import PhotosUI

struct ImageCaptureView: View {
    @ObservedObject var vm: ScreeningViewModel
    @Binding var path: [ScreeningStep]

    @State private var showCamera = false
    @State private var pickerItem: PhotosPickerItem?

    var body: some View {
        ScrollView {
            VStack(spacing: AppLayout.sectionSpacing) {
                if let image = vm.xrayImage {
                    previewState(image)
                } else {
                    chooseState
                }
            }
            .padding(AppLayout.screenMargin)
        }
        .background(AppColor.background.ignoresSafeArea())
        .navigationTitle("Capture X-Ray")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                VStack(spacing: 2) {
                    Text("Capture X-Ray").font(.headline)
                    Text("Step 2 of 2").font(.caption).foregroundColor(AppColor.textSecondary)
                }
            }
        }
        .fullScreenCover(isPresented: $showCamera) {
            CameraCaptureView { image in
                vm.xrayImage = image
            }
        }
        .onChange(of: pickerItem) { newItem in
            guard let newItem else { return }
            Task {
                if let data = try? await newItem.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    vm.xrayImage = image
                }
            }
        }
    }

    // MARK: Choose state

    private var chooseState: some View {
        VStack(spacing: 16) {
            Button { showCamera = true } label: {
                optionCard(icon: "camera.fill", title: "Take Photo",
                           subtitle: "Use the camera with an alignment guide")
            }

            PhotosPicker(selection: $pickerItem, matching: .images) {
                optionCard(icon: "photo.on.rectangle", title: "Choose from Library",
                           subtitle: "Select an existing X-ray image")
            }
        }
    }

    private func optionCard(icon: String, title: String, subtitle: String) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title)
                .foregroundColor(AppColor.primaryNavy)
                .frame(width: 44)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.headline).foregroundColor(AppColor.textPrimary)
                Text(subtitle).font(.caption).foregroundColor(AppColor.textSecondary)
            }
            Spacer()
            Image(systemName: "chevron.right").foregroundColor(AppColor.textSecondary)
        }
        .card()
    }

    // MARK: Preview state

    private func previewState(_ image: UIImage) -> some View {
        VStack(spacing: 16) {
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity)
                .cornerRadius(AppLayout.cardRadius)

            patientSummary

            VStack(spacing: 12) {
                PrimaryButton(title: "Analyze X-Ray", systemImage: "waveform.path.ecg") {
                    path.append(.processing)
                }
                SecondaryButton(title: "Retake / Choose Another") {
                    vm.xrayImage = nil
                    pickerItem = nil
                }
            }
        }
    }

    private var patientSummary: some View {
        HStack(spacing: 12) {
            Image(systemName: "person.fill").foregroundColor(AppColor.primaryNavy)
            VStack(alignment: .leading, spacing: 2) {
                Text(vm.patientName).font(.subheadline).fontWeight(.semibold)
                Text("\(vm.patientAge) yrs · \(vm.patientSex)")
                    .font(.caption).foregroundColor(AppColor.textSecondary)
            }
            Spacer()
        }
        .card()
    }
}

// MARK: - Full-screen camera UI

struct CameraCaptureView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var camera = CameraController()
    @State private var showTips = true
    let onCapture: (UIImage) -> Void

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            switch camera.status {
            case .ready, .configuring:
                CameraPreview(session: camera.session).ignoresSafeArea()
                overlay
            case .denied:
                deniedState
            default:
                ProgressView().tint(.white)
            }
        }
        .onAppear { camera.start() }
        .onDisappear { camera.stop() }
        .onChange(of: camera.capturedImage) { image in
            if let image {
                onCapture(image)
                dismiss()
            }
        }
    }

    private var overlay: some View {
        VStack {
            HStack {
                Button { dismiss() } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title)
                        .foregroundColor(.white.opacity(0.9))
                }
                Spacer()
                Button { withAnimation { showTips.toggle() } } label: {
                    Image(systemName: "info.circle.fill")
                        .font(.title2).foregroundColor(.white.opacity(0.9))
                }
            }
            .padding()

            if showTips {
                VStack(alignment: .leading, spacing: 4) {
                    Text("• Ensure even lighting — avoid glare")
                    Text("• Hold phone parallel to the X-ray")
                    Text("• Include the full lung area")
                }
                .font(.caption)
                .foregroundColor(.white)
                .padding()
                .background(.black.opacity(0.5))
                .cornerRadius(10)
                .padding(.horizontal)
            }

            Spacer()

            RoundedRectangle(cornerRadius: 12)
                .stroke(.white, lineWidth: 2)
                .frame(height: 380)
                .overlay(alignment: .bottom) {
                    Text("Align chest X-ray within frame")
                        .font(.caption).foregroundColor(.white)
                        .padding(6)
                        .background(.black.opacity(0.5))
                        .cornerRadius(6)
                        .padding(.bottom, 8)
                }
                .padding(.horizontal, 24)

            Spacer()

            Button { camera.capture() } label: {
                Circle()
                    .fill(.white)
                    .frame(width: 70, height: 70)
                    .overlay(Circle().stroke(.white.opacity(0.6), lineWidth: 4).frame(width: 82, height: 82))
            }
            .padding(.bottom, 40)
        }
    }

    private var deniedState: some View {
        VStack(spacing: 16) {
            Image(systemName: "camera.fill").font(.largeTitle).foregroundColor(.white)
            Text("Camera access is needed to photograph X-rays.")
                .foregroundColor(.white).multilineTextAlignment(.center)
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            .foregroundColor(.white).fontWeight(.semibold)
            Button("Close") { dismiss() }.foregroundColor(.white.opacity(0.7))
        }
        .padding()
    }
}
