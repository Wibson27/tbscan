//
//  EducationView.swift
//  tbscan
//
//  Workflow-oriented education for community health workers.
//

import SwiftUI

struct EducationTopic: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let sections: [(heading: String, body: String)]
}

enum EducationContent {
    static let topics: [EducationTopic] = [
        EducationTopic(icon: "stethoscope", title: "When to Screen a Patient", sections: [
            ("Symptoms that should trigger a screening",
             "Screen any patient with a persistent cough lasting more than two weeks, especially when combined with fever, night sweats, unexplained weight loss, or coughing up blood."),
            ("WHO screening criteria",
             "WHO recommends systematic TB screening for people with TB symptoms and for high-risk groups even without symptoms."),
            ("High-risk groups",
             "People living with HIV, close contacts of confirmed TB patients, malnourished individuals, people with diabetes, and those in crowded settings are at higher risk.")
        ]),
        EducationTopic(icon: "camera.fill", title: "How to Capture a Good X-Ray Photo", sections: [
            ("Use a lightbox or bright screen",
             "Place the chest X-ray film on a lightbox or a bright, even screen so the lung fields are clearly visible."),
            ("Hold the phone parallel",
             "Hold the phone flat and parallel to the X-ray to avoid distortion. Do not photograph at an angle."),
            ("Fill the frame",
             "Move close enough that the X-ray fills the guide frame, including the full lung area, but keep it all in view."),
            ("Avoid glare and shadows",
             "Reduce reflections and your own shadow. Even lighting gives the most reliable screening result."),
            ("Check the preview",
             "Review the captured image before analyzing. If it is blurry or has glare, retake it.")
        ]),
        EducationTopic(icon: "waveform.path.ecg", title: "Understanding Your Screening Results", sections: [
            ("Risk levels",
             "Low Risk = no abnormalities detected. Follow-Up = possible pneumonia indicators. Refer Immediately = possible TB indicators. Inconclusive = the AI could not decide."),
            ("Confidence percentages",
             "The percentages show how strongly the model associates the image with each class. Higher means a stronger indicator — not a probability of disease."),
            ("Why 'Inconclusive' appears",
             "When no class reaches sufficient confidence, the result is inconclusive. This often means poor image quality — try re-scanning."),
            ("What the app cannot do",
             "TBScan only screens for the three classes it was trained on. It cannot detect every condition and never replaces a clinician or confirmatory test.")
        ]),
        EducationTopic(icon: "arrow.right.circle.fill", title: "What to Do After a High-Risk Result", sections: [
            ("Referral process",
             "Refer the patient for confirmatory testing without delay. Generate and share the referral report with the receiving facility."),
            ("Talking to the patient",
             "Explain calmly that this is a screening, not a diagnosis, and that confirmatory tests are needed. Avoid causing panic."),
            ("Confirmatory tests",
             "Sputum smear microscopy, GeneXpert MTB/RIF, and culture are used to confirm TB. GeneXpert also detects rifampicin resistance."),
            ("Contact the TB program",
             "Notify your district TB program coordinator so the patient can be tracked and treated.")
        ]),
        EducationTopic(icon: "globe.asia.australia.fill", title: "TB in Indonesia", sections: [
            ("The burden",
             "Indonesia has the second-highest TB burden in the world, with over 1 million cases each year and more than 140,000 going undiagnosed annually."),
            ("Why early detection matters",
             "Undiagnosed patients continue to spread TB. Early triage and referral break the chain of transmission."),
            ("Your role",
             "Community health workers are critical to the TB response — bringing screening closer to patients who would otherwise wait weeks for a radiologist.")
        ])
    ]
}

struct EducationView: View {
    var body: some View {
        NavigationStack {
            List(EducationContent.topics) { topic in
                NavigationLink {
                    TopicDetailView(topic: topic)
                } label: {
                    HStack(spacing: 14) {
                        Image(systemName: topic.icon)
                            .foregroundColor(AppColor.primaryNavy)
                            .frame(width: 28)
                        Text(topic.title).font(.subheadline)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Learn")
        }
    }
}

struct TopicDetailView: View {
    let topic: EducationTopic

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppLayout.sectionSpacing) {
                ForEach(topic.sections.indices, id: \.self) { i in
                    VStack(alignment: .leading, spacing: 6) {
                        Label(topic.sections[i].heading, systemImage: "circle.fill")
                            .font(.headline)
                            .labelStyle(BulletLabelStyle())
                        Text(topic.sections[i].body)
                            .font(.body)
                            .foregroundColor(AppColor.textPrimary)
                    }
                }
            }
            .padding(AppLayout.screenMargin)
        }
        .background(AppColor.background.ignoresSafeArea())
        .navigationTitle(topic.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct BulletLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Circle().fill(AppColor.primaryNavy).frame(width: 6, height: 6)
            configuration.title
        }
    }
}
