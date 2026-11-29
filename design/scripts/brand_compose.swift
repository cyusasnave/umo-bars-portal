import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
// usage: brand_compose <out> <size> <bgHex|none> <markWidthFraction> <piece...>
let a = CommandLine.arguments
let out = a[1], size = Int(a[2])!, bg = a[3], frac = Double(a[4])!
let pieces = a[5...].map { CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithURL(URL(fileURLWithPath: $0) as CFURL, nil)!, 0, nil)! }
let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
if bg != "none" {
  let v = Int(bg, radix: 16)!
  ctx.setFillColor(CGColor(red: CGFloat((v >> 16) & 255) / 255, green: CGFloat((v >> 8) & 255) / 255, blue: CGFloat(v & 255) / 255, alpha: 1))
  ctx.fill(CGRect(x: 0, y: 0, width: size, height: size))
}
let w = Double(size) * frac
let h = w * Double(pieces[0].height) / Double(pieces[0].width)
let rect = CGRect(x: (Double(size) - w) / 2, y: (Double(size) - h) / 2, width: w, height: h)
for p in pieces { ctx.draw(p, in: rect) }
let d = CGImageDestinationCreateWithURL(URL(fileURLWithPath: out) as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(d, ctx.makeImage()!, nil); CGImageDestinationFinalize(d)
