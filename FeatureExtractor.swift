import UIKit
import CoreImage

struct DrawingFeatures {
    var drawing_ratio: Double = 0
    var empty_ratio: Double = 0
    var horizontal_offset: Double = 0
    var vertical_offset: Double = 0
    var normalized_offset_x: Double = 0
    var normalized_offset_y: Double = 0
    var center_distance: Double = 0
    var line_density: Double = 0
    var edge_density_inside: Double = 0
    var bbox_width_ratio: Double = 0
    var bbox_height_ratio: Double = 0
    var bbox_area_ratio: Double = 0
    var bbox_aspect_ratio: Double = 0
    var num_contours: Double = 0
    var largest_contour_area_ratio: Double = 0
    var contour_complexity: Double = 0
    var mean_contour_area: Double = 0
    var std_contour_area: Double = 0
    var lbp_uniformity: Double = 0
    var lbp_entropy: Double = 0
    var gabor_mean: Double = 0
    var gabor_std: Double = 0
    var gabor_max_response: Double = 0
    var gabor_orientation_dominance: Double = 0
    var mean_stroke_length: Double = 0
    var std_stroke_length: Double = 0
    var max_stroke_length: Double = 0
    var num_strokes: Double = 0
    var short_stroke_ratio: Double = 0
    var intensity_mean: Double = 0
    var intensity_std: Double = 0
    var dark_ratio: Double = 0
    var light_ratio: Double = 0
    var mid_ratio: Double = 0
}

func extractFeatures(from image: UIImage) -> DrawingFeatures? {
    let maxSize: CGFloat = 300
    let scale = min(maxSize / image.size.width, maxSize / image.size.height, 1.0)
    let newSize = CGSize(width: image.size.width * scale, height: image.size.height * scale)
    UIGraphicsBeginImageContextWithOptions(newSize, true, 1.0)
    UIColor.white.setFill()
    UIRectFill(CGRect(origin: .zero, size: newSize))
    image.draw(in: CGRect(origin: .zero, size: newSize))
    let resized = UIGraphicsGetImageFromCurrentImageContext() ?? image
    UIGraphicsEndImageContext()

    guard let cgImage = resized.cgImage else { return nil }

    let width = cgImage.width
    let height = cgImage.height
    let totalPixels = width * height

    guard let pixelData = getGrayPixels(cgImage: cgImage, width: width, height: height) else { return nil }

    let threshold = otsuThreshold(pixels: pixelData)
    var binaryPixels = [Bool](repeating: false, count: totalPixels)
    var drawingPixelCount = 0

    for i in 0..<totalPixels {
        if pixelData[i] > threshold {
            binaryPixels[i] = true
            drawingPixelCount += 1
        }
    }

    guard drawingPixelCount > 0 else { return nil }

    var features = DrawingFeatures()
    let totalD = Double(totalPixels)
    let drawingD = Double(drawingPixelCount)

    features.drawing_ratio = drawingD / totalD
    features.empty_ratio = 1.0 - features.drawing_ratio

    var minX = width, maxX = 0, minY = height, maxY = 0
    var sumX = 0.0, sumY = 0.0

    for y in 0..<height {
        for x in 0..<width {
            if binaryPixels[y * width + x] {
                if x < minX { minX = x }
                if x > maxX { maxX = x }
                if y < minY { minY = y }
                if y > maxY { maxY = y }
                sumX += Double(x)
                sumY += Double(y)
            }
        }
    }

    let centerX = sumX / drawingD
    let centerY = sumY / drawingD
    let pageCX = Double(width) / 2.0
    let pageCY = Double(height) / 2.0

    features.horizontal_offset = centerX - pageCX
    features.vertical_offset = centerY - pageCY
    features.normalized_offset_x = abs(features.horizontal_offset) / pageCX
    features.normalized_offset_y = abs(features.vertical_offset) / pageCY
    features.center_distance = sqrt(
        features.normalized_offset_x * features.normalized_offset_x +
        features.normalized_offset_y * features.normalized_offset_y
    )

    let bboxW = maxX - minX + 1
    let bboxH = maxY - minY + 1
    features.bbox_width_ratio = Double(bboxW) / Double(width)
    features.bbox_height_ratio = Double(bboxH) / Double(height)
    features.bbox_area_ratio = Double(bboxW * bboxH) / totalD
    features.bbox_aspect_ratio = bboxH > 0 ? Double(bboxW) / Double(bboxH) : 0

    let edges = sobelEdges(pixels: pixelData, width: width, height: height)
    let edgeCount = edges.filter { $0 }.count
    features.line_density = Double(edgeCount) / totalD
    features.edge_density_inside = drawingPixelCount > 0 ? Double(edgeCount) / drawingD : 0

    var roiPixels = [UInt8]()
    for y in minY...maxY {
        for x in minX...maxX {
            roiPixels.append(pixelData[y * width + x])
        }
    }

    if !roiPixels.isEmpty {
        let mean = roiPixels.map { Double($0) }.reduce(0, +) / Double(roiPixels.count)
        features.intensity_mean = 255.0 - mean
        features.intensity_std = sqrt(
            roiPixels.map { pow(Double($0) - mean, 2) }.reduce(0, +) / Double(roiPixels.count)
        )
        let darkCount = roiPixels.filter { $0 > 191 }.count
        let lightCount = roiPixels.filter { $0 < 64 }.count
        features.dark_ratio = Double(darkCount) / Double(roiPixels.count)
        features.light_ratio = Double(lightCount) / Double(roiPixels.count)
        features.mid_ratio = 1.0 - features.dark_ratio - features.light_ratio
    }

    let lbpResult = simpleLBP(pixels: pixelData, width: width, height: height,
                               x1: minX, y1: minY, x2: maxX, y2: maxY)
    features.lbp_uniformity = lbpResult.uniformity
    features.lbp_entropy = lbpResult.entropy

    let gaborResult = simpleGabor(pixels: pixelData, width: width, height: height)
    features.gabor_mean = gaborResult.mean
    features.gabor_std = gaborResult.std
    features.gabor_max_response = gaborResult.maxResponse
    features.gabor_orientation_dominance = gaborResult.dominance

    let strokeResult = simpleStrokeStats(edges: edges, width: width, height: height)
    features.mean_stroke_length = strokeResult.mean
    features.std_stroke_length = strokeResult.std
    features.max_stroke_length = strokeResult.max
    features.num_strokes = strokeResult.count
    features.short_stroke_ratio = strokeResult.shortRatio

    features.num_contours = Double(countSimpleContours(binary: binaryPixels, width: width, height: height))
    features.largest_contour_area_ratio = features.drawing_ratio
    features.contour_complexity = features.num_contours > 0 ? features.line_density / (features.drawing_ratio + 0.001) : 0
    features.mean_contour_area = drawingD / max(features.num_contours, 1)
    features.std_contour_area = features.mean_contour_area * 0.5

    print("=== DEBUG ===")
    print("drawing_ratio: \(features.drawing_ratio)")
    print("intensity_mean: \(features.intensity_mean)")
    print("dark_ratio: \(features.dark_ratio)")
    print("gabor_mean: \(features.gabor_mean)")
    print("line_density: \(features.line_density)")
    print("=============")

    return features
}

func exportFeaturesToJSON(features: DrawingFeatures) -> String {
    let dict: [String: Double] = [
        "drawing_ratio": features.drawing_ratio,
        "empty_ratio": features.empty_ratio,
        "horizontal_offset": features.horizontal_offset,
        "vertical_offset": features.vertical_offset,
        "normalized_offset_x": features.normalized_offset_x,
        "normalized_offset_y": features.normalized_offset_y,
        "center_distance": features.center_distance,
        "line_density": features.line_density,
        "edge_density_inside": features.edge_density_inside,
        "bbox_width_ratio": features.bbox_width_ratio,
        "bbox_height_ratio": features.bbox_height_ratio,
        "bbox_area_ratio": features.bbox_area_ratio,
        "bbox_aspect_ratio": features.bbox_aspect_ratio,
        "num_contours": features.num_contours,
        "largest_contour_area_ratio": features.largest_contour_area_ratio,
        "contour_complexity": features.contour_complexity,
        "mean_contour_area": features.mean_contour_area,
        "std_contour_area": features.std_contour_area,
        "lbp_uniformity": features.lbp_uniformity,
        "lbp_entropy": features.lbp_entropy,
        "gabor_mean": features.gabor_mean,
        "gabor_std": features.gabor_std,
        "gabor_max_response": features.gabor_max_response,
        "gabor_orientation_dominance": features.gabor_orientation_dominance,
        "mean_stroke_length": features.mean_stroke_length,
        "std_stroke_length": features.std_stroke_length,
        "max_stroke_length": features.max_stroke_length,
        "num_strokes": features.num_strokes,
        "short_stroke_ratio": features.short_stroke_ratio,
        "intensity_mean": features.intensity_mean,
        "intensity_std": features.intensity_std,
        "dark_ratio": features.dark_ratio,
        "light_ratio": features.light_ratio,
        "mid_ratio": features.mid_ratio
    ]
    if let data = try? JSONSerialization.data(withJSONObject: dict, options: .prettyPrinted),
       let str = String(data: data, encoding: .utf8) {
        return str
    }
    return "{}"
}

func getGrayPixels(cgImage: CGImage, width: Int, height: Int) -> [UInt8]? {
    var pixels = [UInt8](repeating: 0, count: width * height)
    let colorSpace = CGColorSpaceCreateDeviceGray()
    guard let context = CGContext(
        data: &pixels, width: width, height: height,
        bitsPerComponent: 8, bytesPerRow: width,
        space: colorSpace, bitmapInfo: CGImageAlphaInfo.none.rawValue
    ) else { return nil }
    context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
    return pixels
}

func otsuThreshold(pixels: [UInt8]) -> UInt8 {
    var hist = [Int](repeating: 0, count: 256)
    for p in pixels { hist[Int(p)] += 1 }
    let total = pixels.count
    var sumB = 0.0, wB = 0, maxVar = 0.0, threshold: UInt8 = 128
    let sum = (0..<256).reduce(0.0) { $0 + Double($1) * Double(hist[$1]) }
    for t in 0..<256 {
        wB += hist[t]
        if wB == 0 { continue }
        let wF = total - wB
        if wF == 0 { break }
        sumB += Double(t) * Double(hist[t])
        let mB = sumB / Double(wB)
        let mF = (sum - sumB) / Double(wF)
        let varBetween = Double(wB) * Double(wF) * (mB - mF) * (mB - mF)
        if varBetween > maxVar { maxVar = varBetween; threshold = UInt8(t) }
    }
    return threshold
}

func sobelEdges(pixels: [UInt8], width: Int, height: Int) -> [Bool] {
    var edges = [Bool](repeating: false, count: width * height)
    for y in 1..<(height - 1) {
        for x in 1..<(width - 1) {
            let gx = Int(pixels[(y-1)*width+(x+1)]) - Int(pixels[(y-1)*width+(x-1)])
                   + 2*Int(pixels[y*width+(x+1)]) - 2*Int(pixels[y*width+(x-1)])
                   + Int(pixels[(y+1)*width+(x+1)]) - Int(pixels[(y+1)*width+(x-1)])
            let gy = Int(pixels[(y+1)*width+(x-1)]) - Int(pixels[(y-1)*width+(x-1)])
                   + 2*Int(pixels[(y+1)*width+x]) - 2*Int(pixels[(y-1)*width+x])
                   + Int(pixels[(y+1)*width+(x+1)]) - Int(pixels[(y-1)*width+(x+1)])
            edges[y*width+x] = sqrt(Double(gx*gx + gy*gy)) > 30
        }
    }
    return edges
}

func simpleLBP(pixels: [UInt8], width: Int, height: Int,
               x1: Int, y1: Int, x2: Int, y2: Int) -> (uniformity: Double, entropy: Double) {
    var hist = [Double](repeating: 0, count: 10)
    var count = 0
    for y in max(1, y1)..<min(height-1, y2) {
        for x in max(1, x1)..<min(width-1, x2) {
            let center = pixels[y*width+x]
            var code = 0
            let neighbors = [
                pixels[(y-1)*width+(x-1)], pixels[(y-1)*width+x],
                pixels[(y-1)*width+(x+1)], pixels[y*width+(x+1)],
                pixels[(y+1)*width+(x+1)], pixels[(y+1)*width+x],
                pixels[(y+1)*width+(x-1)], pixels[y*width+(x-1)]
            ]
            for n in neighbors { if n >= center { code += 1 } }
            hist[min(code, 9)] += 1
            count += 1
        }
    }
    if count == 0 { return (0, 0) }
    let norm = hist.map { $0 / Double(count) }
    let uniformity = (norm.first ?? 0) + (norm.last ?? 0)
    let entropy = -norm.filter { $0 > 0 }.map { $0 * log2($0) }.reduce(0, +)
    return (uniformity, entropy)
}

func simpleGabor(pixels: [UInt8], width: Int, height: Int) -> (mean: Double, std: Double, maxResponse: Double, dominance: Double) {
    var hSum = 0.0, vSum = 0.0
    var count = 0
    for y in 1..<(height-1) {
        for x in 1..<(width-1) {
            let h = Double(pixels[y*width+(x+1)]) + Double(pixels[y*width+(x-1)])
            let v = Double(pixels[(y+1)*width+x]) + Double(pixels[(y-1)*width+x])
            hSum += h
            vSum += v
            count += 1
        }
    }
    guard count > 0 else { return (0, 0, 0, 0) }
    let responses = [hSum / Double(count), vSum / Double(count)]
    let mean = responses.reduce(0, +) / Double(responses.count)
    let std = sqrt(responses.map { pow($0 - mean, 2) }.reduce(0, +) / Double(responses.count))
    let maxR = responses.max() ?? 0
    let dominance = mean > 0 ? (maxR - mean) / mean : 0
    return (mean, std, maxR, dominance)
}

func simpleStrokeStats(edges: [Bool], width: Int, height: Int) -> (mean: Double, std: Double, max: Double, count: Double, shortRatio: Double) {
    var lengths = [Double]()
    var visited = [Bool](repeating: false, count: edges.count)
    for y in 0..<height {
        for x in 0..<width {
            let idx = y * width + x
            if edges[idx] && !visited[idx] {
                var len = 0
                var stack = [(x, y)]
                while !stack.isEmpty {
                    let (cx, cy) = stack.removeLast()
                    let cidx = cy * width + cx
                    if cx < 0 || cx >= width || cy < 0 || cy >= height || visited[cidx] || !edges[cidx] { continue }
                    visited[cidx] = true
                    len += 1
                    stack.append((cx+1, cy))
                    stack.append((cx-1, cy))
                    stack.append((cx, cy+1))
                    stack.append((cx, cy-1))
                }
                if len > 0 { lengths.append(Double(len)) }
            }
        }
    }
    guard !lengths.isEmpty else { return (0, 0, 0, 0, 0) }
    let mean = lengths.reduce(0, +) / Double(lengths.count)
    let std = sqrt(lengths.map { pow($0 - mean, 2) }.reduce(0, +) / Double(lengths.count))
    let maxL = lengths.max() ?? 0
    let shortRatio = Double(lengths.filter { $0 < 10 }.count) / Double(lengths.count)
    return (mean, std, maxL, Double(lengths.count), shortRatio)
}

func countSimpleContours(binary: [Bool], width: Int, height: Int) -> Int {
    var visited = [Bool](repeating: false, count: binary.count)
    var count = 0
    for y in 0..<height {
        for x in 0..<width {
            let idx = y * width + x
            if binary[idx] && !visited[idx] {
                var stack = [(x, y)]
                while !stack.isEmpty {
                    let (cx, cy) = stack.removeLast()
                    let cidx = cy * width + cx
                    if cx < 0 || cx >= width || cy < 0 || cy >= height || visited[cidx] || !binary[cidx] { continue }
                    visited[cidx] = true
                    stack.append((cx+1, cy))
                    stack.append((cx-1, cy))
                    stack.append((cx, cy+1))
                    stack.append((cx, cy-1))
                }
                count += 1
            }
        }
    }
    return count
}
