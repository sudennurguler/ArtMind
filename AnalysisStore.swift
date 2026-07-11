import Foundation
import Combine
import FirebaseFirestore
import FirebaseAuth

class AnalysisStore: ObservableObject {
    static let shared = AnalysisStore()
    @Published var recentAnalyses: [HomeAnalysisRecord] = []

    private init() {}

    func fetchRecentAnalyses() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        let db = Firestore.firestore()

        db.collection("users").document(uid)
            .collection("students")
            .getDocuments { snapshot, _ in
                guard let studentDocs = snapshot?.documents else { return }
                var allAnalyses: [HomeAnalysisRecord] = []
                let group = DispatchGroup()

                for studentDoc in studentDocs {
                    let studentName = studentDoc.data()["name"] as? String ?? ""
                    let studentId = studentDoc.documentID
                    group.enter()

                    db.collection("users").document(uid)
                        .collection("students").document(studentId)
                        .collection("analyses")
                        .order(by: "date", descending: true)
                        .limit(to: 3)
                        .getDocuments { aSnapshot, _ in
                            defer { group.leave() }
                            guard let aDocs = aSnapshot?.documents else { return }
                            for doc in aDocs {
                                let data = doc.data()
                                guard let label = data["emotionLabel"] as? String,
                                      let emoji = data["emoji"] as? String,
                                      let interpretation = data["interpretation"] as? String,
                                      let timestamp = data["date"] as? Timestamp else { continue }
                                allAnalyses.append(HomeAnalysisRecord(
                                    id: doc.documentID,
                                    studentName: studentName,
                                    emotionLabel: label,
                                    emoji: emoji,
                                    interpretation: interpretation,
                                    date: timestamp.dateValue()
                                ))
                            }
                        }
                }

                group.notify(queue: .main) {
                    self.recentAnalyses = allAnalyses.sorted { $0.date > $1.date }
                }
            }
    }

    func addAnalysis(_ record: HomeAnalysisRecord) {
        DispatchQueue.main.async {
            self.recentAnalyses.insert(record, at: 0)
        }
    }
}

struct HomeAnalysisRecord: Identifiable {
    let id: String
    let studentName: String
    let emotionLabel: String
    let emoji: String
    let interpretation: String
    let date: Date

    var dateString: String {
        let f = DateFormatter()
        f.dateFormat = "dd MMM, HH:mm"
        f.locale = Locale(identifier: "tr_TR")
        return f.string(from: date)
    }
}
