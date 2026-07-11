import Foundation
import FirebaseFirestore
import FirebaseAuth
import Combine

struct Student: Identifiable, Codable {
    var id: String = UUID().uuidString
    var name: String
    var age: Int
    var gender: Gender
    var photoCount: Int = 0

    enum Gender: String, Codable {
        case male, female
        var emoji: String {
            switch self {
            case .male: return "👦"
            case .female: return "👧"
            }
        }
    }
}

class StudentStore: ObservableObject {
    static let shared = StudentStore()
    @Published var students: [Student] = []
    private let db = Firestore.firestore()
    private var listener: ListenerRegistration?

    private init() {}

    var userID: String? {
        Auth.auth().currentUser?.uid
    }

    func fetchStudents() {
        guard let uid = userID else { return }
        listener?.remove()
        listener = db.collection("users").document(uid)
            .collection("students")
            .order(by: "name")
            .addSnapshotListener { snapshot, error in
                guard let documents = snapshot?.documents else { return }
                self.students = documents.compactMap { doc in
                    try? doc.data(as: Student.self)
                }
            }
    }

    func addStudent(_ student: Student) {
        guard let uid = userID else { return }
        try? db.collection("users").document(uid)
            .collection("students")
            .document(student.id)
            .setData(from: student)
    }

    func deleteStudent(_ student: Student) {
        guard let uid = userID else { return }
        db.collection("users").document(uid)
            .collection("students")
            .document(student.id)
            .delete()
    }

    func stopListening() {
        listener?.remove()
    }
}
