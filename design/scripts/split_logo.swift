import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

// Splits the Umo logo into aligned layers: letters (white and brand blue), sun, horizon.
let input = CommandLine.arguments[1]
let outDir = CommandLine.arguments[2]
guard let src = CGImageSourceCreateWithURL(URL(fileURLWithPath: input) as CFURL, nil),
      let img = CGImageSourceCreateImageAtIndex(src, 0, nil) else { fatalError("load") }
let w = img.width, h = img.height
let cs = CGColorSpaceCreateDeviceRGB()
var data = [UInt8](repeating: 0, count: w * h * 4)
let ctx = CGContext(data: &data, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4, space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
ctx.draw(img, in: CGRect(x: 0, y: 0, width: w, height: h))

let sunBottom = 3260, horizonBottom = 3600
enum Layer { case lettersWhite, lettersBlue, sun, horizon }
func classify(_ i: Int) -> Int {
    let a = Int(data[i+3]); if a == 0 { return 0 }
    let r = Int(data[i]) * 255 / a, g = Int(data[i+1]) * 255 / a, b = Int(data[i+2]) * 255 / a
    if b > r + 30 && b > g + 10 { return 1 }
    if r > 170 && g > 110 && b < 140 && r > b + 60 { return 2 }
    return 0
}

// bounding box of the mark (everything above horizonBottom)
var minX = w, maxX = 0, minY = h, maxY = 0
for y in 0..<horizonBottom { for x in 0..<w { if classify((y*w+x)*4) != 0 { minX = min(minX,x); maxX = max(maxX,x); minY = min(minY,y); maxY = max(maxY,y) } } }
let pad = 24
let crop = CGRect(x: minX - pad, y: minY - pad, width: (maxX - minX) + 2*pad, height: (maxY - minY) + 2*pad)
print("bbox", minX, minY, maxX, maxY)

func makeLayer(_ layer: Layer) -> CGImage {
    var out = [UInt8](repeating: 0, count: w * h * 4)
    for y in 0..<horizonBottom {
        for x in 0..<w {
            let i = (y*w+x)*4
            let k = classify(i); let a = data[i+3]
            switch layer {
            case .lettersWhite where k == 1:
                out[i] = a; out[i+1] = a; out[i+2] = a; out[i+3] = a
            case .lettersBlue where k == 1:
                out[i] = data[i]; out[i+1] = data[i+1]; out[i+2] = data[i+2]; out[i+3] = a
            case .sun where k == 2 && y < sunBottom:
                out[i] = data[i]; out[i+1] = data[i+1]; out[i+2] = data[i+2]; out[i+3] = a
            case .horizon where k == 2 && y >= sunBottom:
                out[i] = data[i]; out[i+1] = data[i+1]; out[i+2] = data[i+2]; out[i+3] = a
            default: break
            }
        }
    }
    let c = CGContext(data: &out, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w*4, space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    return c.makeImage()!.cropping(to: crop)!
}

func save(_ image: CGImage, _ name: String, width: Int) {
    let scale = Double(width) / Double(image.width)
    let tw = width, th = Int((Double(image.height) * scale).rounded())
    let c = CGContext(data: nil, width: tw, height: th, bitsPerComponent: 8, bytesPerRow: 0, space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.interpolationQuality = .high
    c.draw(image, in: CGRect(x: 0, y: 0, width: tw, height: th))
    let url = URL(fileURLWithPath: outDir).appendingPathComponent(name)
    let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(dest, c.makeImage()!, nil)
    CGImageDestinationFinalize(dest)
    print("wrote", name, tw, th)
}

save(makeLayer(.lettersWhite), "mark-letters-white.png", width: 960)
save(makeLayer(.lettersBlue), "mark-letters-blue.png", width: 960)
save(makeLayer(.sun), "mark-sun.png", width: 960)
save(makeLayer(.horizon), "mark-horizon.png", width: 960)
