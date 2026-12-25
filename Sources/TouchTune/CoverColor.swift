import AppKit
import ImageIO

/// Mixes the most present colors of a cover into a single one.
enum CoverColor {
    /// OKLab: a color space where mixing and comparing match what the eye sees.
    struct Lab {
        var l = 0.0, a = 0.0, b = 0.0
        var chroma: Double { (a * a + b * b).squareRoot() }
        func distance(to o: Lab) -> Double { ((l - o.l) * (l - o.l) + (a - o.a) * (a - o.a) + (b - o.b) * (b - o.b)).squareRoot() }
    }

    static func color(of artwork: Data) -> NSColor? {
        let side = 48
        guard let source = CGImageSourceCreateWithData(artwork as CFData, nil),
              let image = CGImageSourceCreateThumbnailAtIndex(source, 0, [
                  kCGImageSourceCreateThumbnailFromImageAlways: true, kCGImageSourceThumbnailMaxPixelSize: side,
              ] as CFDictionary),
              let context = CGContext(data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side * 4,
                                      space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        else { return nil }
        context.draw(image, in: CGRect(x: 0, y: 0, width: side, height: side))
        guard let data = context.data else { return nil }
        let bytes = data.bindMemory(to: UInt8.self, capacity: side * side * 4)
        return mix((0 ..< side * side).map { SIMD3(Double(bytes[$0 * 4]), Double(bytes[$0 * 4 + 1]), Double(bytes[$0 * 4 + 2])) / 255 })
    }

    static func mix(_ pixels: [SIMD3<Double>]) -> NSColor? {
        // Count close colors together, most present first.
        var buckets: [Int: (sum: Lab, count: Double)] = [:]
        for p in pixels {
            let lab = lab(p), key = Int(p.x * 7.99) << 6 | Int(p.y * 7.99) << 3 | Int(p.z * 7.99)
            let old = buckets[key] ?? (Lab(), 0)
            buckets[key] = (Lab(l: old.sum.l + lab.l, a: old.sum.a + lab.a, b: old.sum.b + lab.b), old.count + 1)
        }
        var groups: [(color: Lab, count: Double)] = []
        for (_, bucket) in buckets.sorted(by: { ($0.value.count, $0.key) > ($1.value.count, $1.key) }) {
            let n = bucket.count, c = Lab(l: bucket.sum.l / n, a: bucket.sum.a / n, b: bucket.sum.b / n)
            if let i = groups.firstIndex(where: { $0.color.distance(to: c) < 0.12 }) {
                let g = groups[i], total = g.count + n
                groups[i] = (average([(g.color, g.count), (c, n)]), total)
            } else {
                groups.append((c, n))
            }
        }

        // Black, white and grey backgrounds count less, or most covers would give grey.
        let top = groups.map { ($0.color, $0.count * ($0.color.chroma < 0.04 ? 0.05 : 1)) }.sorted { $0.1 > $1.1 }.prefix(3)
        guard let first = top.first else { return nil }
        var result = average(Array(top))

        // Mixing opposite colors fades them: give back the vividness they had.
        let total = top.reduce(0) { $0 + $1.1 }
        let vividness = top.reduce(0) { $0 + $1.0.chroma * $1.1 } / total
        let hue = result.chroma > 0.02 ? result : first.0
        if hue.chroma > 0.001 {
            result.a = hue.a / hue.chroma * vividness
            result.b = hue.b / hue.chroma * vividness
        }
        result.l = min(max(result.l, 0.5), 0.88) // visible on the Touch Bar's black
        return rgb(result)
    }

    private static func average(_ colors: [(Lab, Double)]) -> Lab {
        let total = colors.reduce(0) { $0 + $1.1 }
        return colors.reduce(into: Lab()) { $0.l += $1.0.l * $1.1 / total; $0.a += $1.0.a * $1.1 / total; $0.b += $1.0.b * $1.1 / total }
    }

    // Conversions from https://bottosson.github.io/posts/oklab/
    static func lab(_ c: SIMD3<Double>) -> Lab {
        func linear(_ v: Double) -> Double { v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4) }
        let r = linear(c.x), g = linear(c.y), b = linear(c.z)
        let l = cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b)
        let m = cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b)
        let s = cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b)
        return Lab(l: 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
                   a: 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
                   b: 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s)
    }

    private static func rgb(_ c: Lab) -> NSColor {
        func gamma(_ v: Double) -> Double { let v = min(max(v, 0), 1); return v <= 0.0031308 ? v * 12.92 : 1.055 * pow(v, 1 / 2.4) - 0.055 }
        let l = pow(c.l + 0.3963377774 * c.a + 0.2158037573 * c.b, 3)
        let m = pow(c.l - 0.1055613458 * c.a - 0.0638541728 * c.b, 3)
        let s = pow(c.l - 0.0894841775 * c.a - 1.2914855480 * c.b, 3)
        return NSColor(srgbRed: gamma(4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s),
                       green: gamma(-1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s),
                       blue: gamma(-0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s), alpha: 1)
    }
}
