import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
let dir = CommandLine.arguments[1], out = CommandLine.arguments[2]
func load(_ n: String) -> CGImage { let s = CGImageSourceCreateWithURL(URL(fileURLWithPath: dir + "/" + n) as CFURL, nil)!; return CGImageSourceCreateImageAtIndex(s, 0, nil)! }
let l = load("mark-letters-blue.png"), s = load("mark-sun.png"), hz = load("mark-horizon.png")
let W = 960, H = 726
let c = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
let r = CGRect(x: 0, y: 0, width: W, height: H)
c.draw(l, in: r); c.draw(s, in: r); c.draw(hz, in: r)
let img = c.makeImage()!
let data = c.data!.bindMemory(to: UInt8.self, capacity: c.bytesPerRow * H)
var minX = W, minY = H, maxX = 0, maxY = 0
for y in 0..<H { for x in 0..<W { if data[y * c.bytesPerRow + x * 4 + 3] > 8 { minX = min(minX, x); maxX = max(maxX, x); minY = min(minY, y); maxY = max(maxY, y) } } }
let crop = img.cropping(to: CGRect(x: minX, y: minY, width: maxX - minX + 1, height: maxY - minY + 1))!
let d = CGImageDestinationCreateWithURL(URL(fileURLWithPath: out) as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(d, crop, nil); CGImageDestinationFinalize(d)
print(crop.width, crop.height)
