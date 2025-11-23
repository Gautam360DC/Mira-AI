//
//  CandidateFeedbackListView.swift
//  MiraAI
//
//  Created by Gautam on 21/11/25.
//

import Foundation
import SwiftUI
 
// CandidateFeedbackList.swift
// SwiftUI implementation of the provided Candidate Feedback List screen.
// This example loads the uploaded header image from the local path:
// /mnt/data/image (15).png
// Replace usage with your asset catalog image name for production.
 
struct Candidate: Identifiable {
    let id = UUID()
    let name: String
    let aiStatus: AIStatus
    let aiRating: String? // e.g. "3.0 - Average - Hire"
    let createdAt: Date
}
 
enum AIStatus {
    case passed, failed, incomplete, onHold
 
    var label: String {
        switch self {
        case .passed: return "PASSED"
        case .failed: return "FAILED"
        case .incomplete: return "INCOMPLETE"
        case .onHold: return "ON HOLD"
        }
    }
 
    var color: Color {
        switch self {
        case .passed: return Color.green
        case .failed: return Color.red
        case .incomplete: return Color.gray
        case .onHold: return Color.yellow
        }
    }
}
 
struct CandidateFeedbackListView: View {
    // Sample data — replace with real model/data source
    @State private var items: [Candidate] = [
        .init(name: "Prateek", aiStatus: .passed, aiRating: "3.0 - Average - Hire", createdAt: Date().addingTimeInterval(-3600)),
        .init(name: "Prateek", aiStatus: .incomplete, aiRating: nil, createdAt: Date().addingTimeInterval(-4500)),
        .init(name: "Prateek", aiStatus: .incomplete, aiRating: nil, createdAt: Date().addingTimeInterval(-5400)),
        .init(name: "Prateek", aiStatus: .failed, aiRating: "1.5 - Poor - Rejected", createdAt: Date().addingTimeInterval(-14400)),
        .init(name: "Prateek", aiStatus: .incomplete, aiRating: nil, createdAt: Date().addingTimeInterval(-20000)),
        .init(name: "Prateek", aiStatus: .passed, aiRating: "1.0 - Poor - Rejected", createdAt: Date().addingTimeInterval(-22000)),
        .init(name: "Prateek", aiStatus: .failed, aiRating: "2.7 - Below Average - On Hold", createdAt: Date().addingTimeInterval(-28800))
    ]
 
    var body: some View {
        VStack(spacing: 16) {
            HeaderView()
                .frame(height: 80)
 
            // Table header
            HStack {
                Text("S.NO").font(.caption).foregroundColor(.secondary).frame(width: 50, alignment: .leading)
                Text("NAME").font(.caption).foregroundColor(.secondary).frame(maxWidth: .infinity, alignment: .leading)
                Text("AI STATUS").font(.caption).foregroundColor(.secondary).frame(width: 120, alignment: .center)
                Text("AI RATING").font(.caption).foregroundColor(.secondary).frame(width: 160, alignment: .center)
                Text("CREATED AT").font(.caption).foregroundColor(.secondary).frame(width: 160, alignment: .center)
                Text("ACTION").font(.caption).foregroundColor(.secondary).frame(width: 120, alignment: .center)
            }
            .padding(.horizontal)
 
            // List
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(Array(zip(items.indices, items)), id: \ .1.id) { index, item in
                        CandidateRowView(index: index+1, candidate: item)
                            .background(Color.white)
                            .overlay(Divider(), alignment: .bottom)
                    }
                }
                .background(Color(UIColor.systemGroupedBackground))
            }
        }
        .background(LinearGradient(gradient: Gradient(colors: [Color.purple, Color.pink]), startPoint: .topLeading, endPoint: .bottomTrailing).edgesIgnoringSafeArea(.all))
    }
}
 
private struct HeaderView: View {
    var body: some View {
        ZStack(alignment: .leading) {
            // Try to load the uploaded local image. In production, use an Asset catalog image.
            if let uiImage = UIImage(contentsOfFile: "/mnt/data/image (15).png") {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .overlay(Color.black.opacity(0.25))
                    .clipped()
            } else {
                Rectangle().fill(Color.white.opacity(0.15))
            }
 
            Text("Candidate Feedback List")
                .font(.title3).bold()
                .padding(.leading, 20)
                .foregroundColor(.black)
        }
        .cornerRadius(12)
        .padding(.horizontal)
        .shadow(radius: 4)
    }
}
 
private struct CandidateRowView: View {
    let index: Int
    let candidate: Candidate
 
    var body: some View {
        HStack(spacing: 16) {
            Text("\(index)")
                .font(.body).bold()
                .frame(width: 50, alignment: .leading)
 
            Text(candidate.name)
                .frame(maxWidth: .infinity, alignment: .leading)
 
            StatusBadge(status: candidate.aiStatus)
                .frame(width: 120, alignment: .center)
 
            if let rating = candidate.aiRating {
                RatingBadge(text: rating)
                    .frame(width: 160, alignment: .center)
            } else {
                RatingBadge(text: "NaN - N/A")
                    .frame(width: 160, alignment: .center)
            }
 
            Text(Self.format(date: candidate.createdAt))
                .frame(width: 160, alignment: .center)
 
            CallFeedbackButton()
                .frame(width: 120, alignment: .center)
        }
        .padding(.vertical, 18)
        .padding(.horizontal)
    }
 
    static func format(date: Date) -> String {
        let df = DateFormatter()
        df.dateFormat = "dd/MM/yyyy, h:mm:ss a"
        return df.string(from: date)
    }
}
 
private struct StatusBadge: View {
    let status: AIStatus
 
    var body: some View {
        Text(status.label)
            .font(.caption).bold()
            .padding(.vertical, 6).padding(.horizontal, 10)
            .background(status.color.opacity(0.15))
            .foregroundColor(.primary)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(status.color, lineWidth: 0)
            )
            .cornerRadius(8)
    }
}
 
private struct RatingBadge: View {
    let text: String
 
    var body: some View {
        Text(text)
            .font(.caption).bold()
            .padding(.vertical, 6).padding(.horizontal, 10)
            .background(RoundedRectangle(cornerRadius: 12).fill(Color(UIColor.systemGray5)))
            .foregroundColor(.primary)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.clear))
            .cornerRadius(12)
    }
}
 
private struct CallFeedbackButton: View {
    var body: some View {
        Button(action: { /* open feedback */ }) {
            Text("Call Feedback")
                .font(.subheadline).bold()
                .padding(.vertical, 12)
                .padding(.horizontal, 18)
                .background(
                    LinearGradient(gradient: Gradient(colors: [Color.blue.opacity(0.9), Color.blue]), startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .foregroundColor(.white)
                .cornerRadius(12)
                .shadow(color: Color.blue.opacity(0.25), radius: 8, x: 0, y: 6)
        }
    }
}
 
struct CandidateFeedbackListView_Previews: PreviewProvider {
    static var previews: some View {
        CandidateFeedbackListView()
    }
}
