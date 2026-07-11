import SwiftUI
import CoreML
import FirebaseFirestore
import FirebaseAuth

struct PhotoConfirmView: View {
    let image: UIImage
    var onCancel: () -> Void
    @State private var showStudentSelect = false
    @State private var selectedStudent: Student? = nil
    @State private var studentSelected = false
    @State private var showAnalyzing = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            VStack {
                LinearGradient(
                    colors: [Color.black.opacity(0.7), Color.clear],
                    startPoint: .top, endPoint: .bottom
                )
                .frame(height: 140)
                Spacer()
            }
            .ignoresSafeArea()

            VStack {
                Spacer()
                LinearGradient(
                    colors: [Color.clear, Color.black.opacity(0.85)],
                    startPoint: .top, endPoint: .bottom
                )
                .frame(height: 200)
            }
            .ignoresSafeArea()

            VStack {
                HStack {
                    Spacer()
                    Text("Fotoğrafı Onayla")
                        .font(.headline)
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.5), radius: 4)
                    Spacer()
                }
                .padding(.top, 55)

                Spacer()

                VStack(spacing: 20) {
                    HStack(spacing: 80) {
                        Button { onCancel() } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 70, height: 70)
                                .background(.black.opacity(0.5))
                                .clipShape(Circle())
                                .overlay(Circle().stroke(.white.opacity(0.4), lineWidth: 2))
                        }

                        Button { showStudentSelect = true } label: {
                            Image(systemName: "checkmark")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 70, height: 70)
                                .background(LinearGradient(
                                    colors: [Color(hex: "#e94560"), Color(hex: "#533483")],
                                    startPoint: .topLeading, endPoint: .bottomTrailing))
                                .clipShape(Circle())
                                .shadow(color: Color(hex: "#e94560").opacity(0.6), radius: 12)
                        }
                    }
                    .padding(.bottom, 60)
                }
            }
        }
        .sheet(isPresented: $showStudentSelect) {
            StudentSelectView { student in
                selectedStudent = student
                studentSelected = true
                showStudentSelect = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    showAnalyzing = true
                }
            }
        }
        .fullScreenCover(isPresented: $showAnalyzing) {
            if let student = selectedStudent {
                AnalyzingView(
                    image: image,
                    student: student,
                    onComplete: {
                        showAnalyzing = false
                        onCancel()
                    }
                )
            }
        }
    }
}

struct AnalyzingView: View {
    let image: UIImage
    let student: Student
    var onComplete: () -> Void

    @State private var phase = 0
    @State private var result: AnalysisResult? = nil
    @State private var showResult = false
    @State private var scale: CGFloat = 0.8
    @State private var opacity: Double = 0

    let phases = [
        "Görsel işleniyor...",
        "Özellikler çıkarılıyor...",
        "Model tahmin yapıyor...",
        "Sonuç hazırlanıyor..."
    ]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#1a1a2e"), Color(hex: "#16213e"), Color(hex: "#0f3460")],
                startPoint: .topLeading, endPoint: .bottomTrailing
            ).ignoresSafeArea()

            if showResult, let res = result {
                ScrollView {
                    VStack(spacing: 28) {
                        Text(res.emoji)
                            .font(.system(size: 90))
                            .scaleEffect(scale)
                            .opacity(opacity)

                        VStack(spacing: 8) {
                            Text(res.label)
                                .font(.system(size: 36, weight: .bold))
                                .foregroundColor(res.color)
                                .opacity(opacity)
                            Text(student.name)
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.6))
                                .opacity(opacity)
                        }

                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Image(systemName: res.label == "⚠️ Şiddet İçerikli" ? "exclamationmark.triangle.fill" : "doc.text.fill")
                                    .foregroundColor(res.label == "⚠️ Şiddet İçerikli" ? Color(hex: "FF0000") : Color(hex: "#e94560"))
                                Text(res.label == "⚠️ Şiddet İçerikli" ? "Uyarı" : "Analiz Sonucu")
                                    .font(.headline).foregroundColor(.white)
                            }
                            Text(res.interpretation)
                                .font(.callout)
                                .foregroundColor(.white.opacity(0.8))
                                .fixedSize(horizontal: false, vertical: true)

                            if res.label != "⚠️ Şiddet İçerikli" {
                                Text("Bu sonuç destekleyici nitelikte olup tanısal değildir.")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.4))
                                    .multilineTextAlignment(.center)
                                    .frame(maxWidth: .infinity)
                            }
                        }
                        .padding()
                        .background(res.label == "⚠️ Şiddet İçerikli" ?
                            AnyView(Color(hex: "FF0000").opacity(0.15)) :
                            AnyView(Color.white.opacity(0.08)))
                        .cornerRadius(16)
                        .opacity(opacity)

                        if res.label != "⚠️ Şiddet İçerikli" {
                            Button { saveAndComplete(result: res) } label: {
                                HStack {
                                    Image(systemName: "checkmark.circle.fill")
                                    Text("Kaydet ve Kapat").font(.headline)
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity).padding()
                                .background(LinearGradient(
                                    colors: [Color(hex: "#e94560"), Color(hex: "#533483")],
                                    startPoint: .leading, endPoint: .trailing))
                                .cornerRadius(14)
                            }
                            .opacity(opacity)
                        } else {
                            Button { onComplete() } label: {
                                HStack {
                                    Image(systemName: "xmark.circle.fill")
                                    Text("Kapat").font(.headline)
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity).padding()
                                .background(Color(hex: "FF0000").opacity(0.8))
                                .cornerRadius(14)
                            }
                            .opacity(opacity)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 60)
                    .padding(.bottom, 40)
                }
            } else {
                VStack(spacing: 32) {
                    Spacer()
                    ZStack {
                        Circle()
                            .stroke(Color(hex: "#e94560").opacity(0.3), lineWidth: 3)
                            .frame(width: 140, height: 140)
                        Circle()
                            .stroke(Color(hex: "#533483").opacity(0.3), lineWidth: 3)
                            .frame(width: 110, height: 110)
                        Image(uiImage: image)
                            .resizable().scaledToFill()
                            .frame(width: 80, height: 80)
                            .clipShape(Circle())
                    }
                    .scaleEffect(scale)

                    VStack(spacing: 12) {
                        Text("Analiz Ediliyor")
                            .font(.title2.bold()).foregroundColor(.white)
                        Text(phases[min(phase, phases.count - 1)])
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.6))
                            .animation(.easeInOut, value: phase)
                    }

                    ProgressView(value: Double(phase + 1), total: Double(phases.count))
                        .tint(Color(hex: "#e94560"))
                        .padding(.horizontal, 40)

                    Spacer()
                }
            }
        }
        .onAppear { startAnalysis() }
    }

    func startAnalysis() {
        withAnimation(.easeInOut(duration: 0.5)) { scale = 1.0 }
        for i in 0..<phases.count {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.7) {
                phase = i
            }
        }
        DispatchQueue.global(qos: .userInitiated).async {
            let res = runCoreMLModel(image: image)
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                result = res
                withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                    showResult = true
                    scale = 1.0
                    opacity = 1.0
                }
            }
        }
    }

    func saveAndComplete(result: AnalysisResult) {
        guard let uid = Auth.auth().currentUser?.uid else { onComplete(); return }
        let db = Firestore.firestore()

        let data: [String: Any] = [
            "studentId": student.id,
            "studentName": student.name,
            "emotionLabel": result.label,
            "emoji": result.emoji,
            "interpretation": result.interpretation,
            "imageURL": "",
            "date": Timestamp(date: Date())
        ]

        db.collection("users").document(uid)
            .collection("students").document(student.id)
            .collection("analyses")
            .addDocument(data: data)

        db.collection("users").document(uid)
            .collection("students").document(student.id)
            .updateData(["photoCount": FieldValue.increment(Int64(1))])

        let homeRecord = HomeAnalysisRecord(
            id: UUID().uuidString,
            studentName: student.name,
            emotionLabel: result.label,
            emoji: result.emoji,
            interpretation: result.interpretation,
            date: Date()
        )
        AnalysisStore.shared.addAnalysis(homeRecord)
        onComplete()
    }
}

struct AnalysisResult {
    let label: String
    let confidence: Float
    let emoji: String
    let color: Color
    let interpretation: String
}

func checkViolence(image: UIImage) -> String? {
    guard let features = extractFeatures(from: image) else { return nil }
    do {
        let model = try ViolenceDetector(configuration: MLModelConfiguration())
        let input = ViolenceDetectorInput(
            drawing_ratio: features.drawing_ratio,
            empty_ratio: features.empty_ratio,
            horizontal_offset: features.horizontal_offset,
            vertical_offset: features.vertical_offset,
            normalized_offset_x: features.normalized_offset_x,
            normalized_offset_y: features.normalized_offset_y,
            center_distance: features.center_distance,
            line_density: features.line_density,
            edge_density_inside: features.edge_density_inside,
            bbox_width_ratio: features.bbox_width_ratio,
            bbox_height_ratio: features.bbox_height_ratio,
            bbox_area_ratio: features.bbox_area_ratio,
            bbox_aspect_ratio: features.bbox_aspect_ratio,
            num_contours: features.num_contours,
            largest_contour_area_ratio: features.largest_contour_area_ratio,
            contour_complexity: features.contour_complexity,
            mean_contour_area: features.mean_contour_area,
            std_contour_area: features.std_contour_area,
            lbp_uniformity: features.lbp_uniformity,
            lbp_entropy: features.lbp_entropy,
            gabor_mean: features.gabor_mean,
            gabor_std: features.gabor_std,
            gabor_max_response: features.gabor_max_response,
            gabor_orientation_dominance: features.gabor_orientation_dominance,
            mean_stroke_length: features.mean_stroke_length,
            std_stroke_length: features.std_stroke_length,
            max_stroke_length: features.max_stroke_length,
            num_strokes: features.num_strokes,
            short_stroke_ratio: features.short_stroke_ratio,
            intensity_mean: features.intensity_mean,
            intensity_std: features.intensity_std,
            dark_ratio: features.dark_ratio,
            light_ratio: features.light_ratio,
            mid_ratio: features.mid_ratio
        )
        let output = try model.prediction(input: input)
        return output.violenceLabel
    } catch {
        print("Violence detector hatası: \(error)")
        return nil
    }
}

func runCoreMLModel(image: UIImage) -> AnalysisResult? {
    // Önce violence kontrolü
    if let violenceResult = checkViolence(image: image) {
        if violenceResult == "Violence" {
            return AnalysisResult(
                label: "⚠️ Şiddet İçerikli",
                confidence: 1.0,
                emoji: "⚠️",
                color: Color(hex: "FF0000"),
                interpretation: "Bu çizimde bıçak, kılıç veya benzeri şiddet içerikli öğeler tespit edildi. Lütfen bir uzmanla görüşün ve çocukla bu konuda konuşun."
            )
        }
    }

    guard let features = extractFeatures(from: image) else { return nil }

    do {
        let model = try EmotionClassifier_v7(configuration: MLModelConfiguration())
        let input = EmotionClassifier_v7Input(
            drawing_ratio: features.drawing_ratio,
            empty_ratio: features.empty_ratio,
            horizontal_offset: features.horizontal_offset,
            vertical_offset: features.vertical_offset,
            normalized_offset_x: features.normalized_offset_x,
            normalized_offset_y: features.normalized_offset_y,
            center_distance: features.center_distance,
            line_density: features.line_density,
            edge_density_inside: features.edge_density_inside,
            bbox_width_ratio: features.bbox_width_ratio,
            bbox_height_ratio: features.bbox_height_ratio,
            bbox_area_ratio: features.bbox_area_ratio,
            bbox_aspect_ratio: features.bbox_aspect_ratio,
            lbp_uniformity: features.lbp_uniformity,
            lbp_entropy: features.lbp_entropy,
            gabor_mean: features.gabor_mean,
            gabor_std: features.gabor_std,
            gabor_max_response: features.gabor_max_response,
            gabor_orientation_dominance: features.gabor_orientation_dominance,
            mean_stroke_length: features.mean_stroke_length,
            std_stroke_length: features.std_stroke_length,
            max_stroke_length: features.max_stroke_length,
            num_strokes: features.num_strokes,
            short_stroke_ratio: features.short_stroke_ratio,
            intensity_mean: features.intensity_mean,
            intensity_std: features.intensity_std,
            dark_ratio: features.dark_ratio,
            light_ratio: features.light_ratio,
            mid_ratio: features.mid_ratio
        )
        let output = try model.prediction(input: input)
        let label = output.emotionLabel
        let probs = output.classProbability
        let confidence = Float(probs[label] ?? 0)

        switch label {
        case "Happiness":
            return AnalysisResult(
                label: "Mutluluk", confidence: confidence, emoji: "😊",
                color: Color(hex: "#2ecc71"),
                interpretation: "Çizimde pozitif duygusal ifadelerle ilişkilendirilen görsel özellikler gözlemlendi. Literatürde dengeli sayfa kullanımı ve açık, akıcı çizgi yapısı; duygusal açıdan dengeli ve ifade özgürlüğü yüksek bir ruh halinin görsel yansıması olarak ele alınmaktadır (Malchiodi, 2012). Sayfanın büyük bölümünü kaplayan kompozisyon, çocuğun kendini özgürce ifade edebildiğine işaret edebilir. Merkeze yakın yerleşim ise güvenli bir psikolojik alan algısıyla ilişkilendirilmektedir (Koppitz, 1968). Bu bulgular tek başına tanısal değer taşımamakla birlikte, olumlu duygusal bir sürecin destekleyici göstergesi olarak değerlendirilebilir."
            )
        case "Sadness":
            return AnalysisResult(
                label: "Üzüntü", confidence: confidence, emoji: "😢",
                color: Color(hex: "#3498db"),
                interpretation: "Çizimde içe kapanma veya duygusal çekilmeyle ilişkilendirilen görsel örüntüler gözlemlendi. Sınırlı sayfa kullanımı ve küçük figür boyutu, psikolojik literatürde düşük öz-yeterlilik algısı, güvensizlik veya duygusal geri çekilmeyle ilişkili bir örüntü olarak tanımlanmaktadır (Dağlıoğlu ve ark., 2010). Hafif veya silik çizgi baskısı ise düşük enerji düzeyi ya da içselleştirme eğiliminin görsel bir yansıması olabilir. Bu bulgular, çocuğun duygusal ihtiyaçlarına yönelik daha dikkatli bir gözlem yapılmasını destekler niteliktedir; ancak kesin bir psikolojik değerlendirme için uzman görüşü alınması önerilir."
            )
        case "Fear":
            return AnalysisResult(
                label: "Korku", confidence: confidence, emoji: "😨",
                color: Color(hex: "#9b59b6"),
                interpretation: "Çizimde kaygı veya duygusal gerginlikle ilişkilendirilen görsel özellikler gözlemlendi. Yoğun ve baskılı çizgi yapısı, psikolojik literatürde içsel gerilim, kaygı veya duygusal stresle ilişkili bir gösterge olarak değerlendirilmektedir (Malchiodi, 2012). Merkez dışı sayfa yerleşimi ise Koppitz duygusal göstergelerine göre güvensizlik veya çevresel kaygıyla ilişkili olabilir. House-Tree-Person testine dayanan değerlendirme çerçevelerinde yoğun gölgeleme örüntüleri de benzer biçimde iç gerilimin dışavurumu olarak yorumlanmaktadır (Buck, 1948). Bu bulgular destekleyici nitelikte olup, uzman rehberliğinde daha kapsamlı bir değerlendirme yapılması önerilir."
            )
        default:
            return nil
        }
    } catch {
        print("CoreML hatası: \(error)")
        return nil
    }
}
