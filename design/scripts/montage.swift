import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
let args = Array(CommandLine.arguments.dropFirst())
let out = args.last!, ins = args.dropLast()
let imgs = ins.map { CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithURL(URL(fileURLWithPath: $0) as CFURL, nil)!, 0, nil)! }
let w = imgs.reduce(0) { $0 + $1.width + 12 } - 12, h = imgs.map { $0.height }.max()!
let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1)); ctx.fill(CGRect(x: 0, y: 0, width: w, height: h))
var x = 0
for i in imgs { ctx.draw(i, in: CGRect(x: x, y: h - i.height, width: i.width, height: i.height)); x += i.width + 12 }
let d = CGImageDestinationCreateWithURL(URL(fileURLWithPath: out) as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(d, ctx.makeImage()!, nil); CGImageDestinationFinalize(d)
