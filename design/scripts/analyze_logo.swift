import Foundation
import CoreGraphics
import ImageIO

let path = CommandLine.arguments[1]
guard let src = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil),
      let img = CGImageSourceCreateImageAtIndex(src, 0, nil) else { fatalError("load") }
let w = img.width, h = img.height
var data = [UInt8](repeating: 0, count: w * h * 4)
let cs = CGColorSpaceCreateDeviceRGB()
let ctx = CGContext(data: &data, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4, space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
ctx.draw(img, in: CGRect(x: 0, y: 0, width: w, height: h))

func kind(_ i: Int) -> Int {
    let r = Int(data[i]), g = Int(data[i+1]), b = Int(data[i+2]), a = Int(data[i+3])
    if a < 128 { return 0 }
    if b > r + 40 && b > g + 20 { return 1 } // blue
    if r > 180 && g > 130 && b < 120 { return 2 } // gold
    return 0
}
// per row summary, sampled every 1% of height
let step = max(1, h / 100)
var y = 0
while y < h {
    var blue = 0, gold = 0, gminX = w, gmaxX = 0, bminX = w, bmaxX = 0
    for x in 0..<w {
        let k = kind((y * w + x) * 4)
        if k == 1 { blue += 1; bminX = min(bminX, x); bmaxX = max(bmaxX, x) }
        if k == 2 { gold += 1; gminX = min(gminX, x); gmaxX = max(gmaxX, x) }
    }
    if blue + gold > 0 {
        print(String(format: "y=%5d (%.3f) blue=%5d [%d-%d] gold=%5d [%d-%d]", y, Double(y)/Double(h), blue, bminX, bmaxX, gold, gminX, gmaxX))
    }
    y += step
}
