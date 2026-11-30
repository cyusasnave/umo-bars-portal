import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
let dir = CommandLine.arguments[1]
func load(_ n: String) -> CGImage { let s = CGImageSourceCreateWithURL(URL(fileURLWithPath: dir + "/" + n) as CFURL, nil)!; return CGImageSourceCreateImageAtIndex(s, 0, nil)! }
let l = load("mark-letters-white.png"), s = load("mark-sun.png"), hz = load("mark-horizon.png")
let W = 1100, H = 860
let c = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
c.setFillColor(red: 0x37/255, green: 0x51/255, blue: 0xB2/255, alpha: 1); c.fill(CGRect(x: 0, y: 0, width: W, height: H))
let r = CGRect(x: 70, y: 67, width: 960, height: 726)
c.draw(l, in: r); c.draw(s, in: r); c.draw(hz, in: r)
let d = CGImageDestinationCreateWithURL(URL(fileURLWithPath: dir + "/../preview-on-blue.png") as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(d, c.makeImage()!, nil); CGImageDestinationFinalize(d)
