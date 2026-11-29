import Foundation
import CoreGraphics
import ImageIO
let s = CGImageSourceCreateWithURL(URL(fileURLWithPath: CommandLine.arguments[1]) as CFURL, nil)!
let img = CGImageSourceCreateImageAtIndex(s, 0, nil)!
let w = img.width, h = img.height
var d = [UInt8](repeating: 0, count: w*h*4)
let c = CGContext(data: &d, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w*4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
c.draw(img, in: CGRect(x: 0, y: 0, width: w, height: h))
func lum(_ r: Double,_ g: Double,_ b: Double) -> Double { func f(_ v: Double) -> Double { let x = v/255; return x <= 0.03928 ? x/12.92 : pow((x+0.055)/1.055, 2.4) }; return 0.2126*f(r)+0.7152*f(g)+0.0722*f(b) }
let fgs: [(String,(Double,Double,Double))] = [("border #8190A5",(129,144,165)),("border #64748B",(100,116,139)),("label #5E6E84",(94,110,132)),("label #556378",(85,99,120)),("secondary #475569",(71,85,105)),("blue #2563EB",(37,99,235)),("red #B91C1C",(185,28,28))]
var minC = [String: Double]()
var darkest = (1.0, "")
for yy in stride(from: 40, to: h, by: 80) { for xx in stride(from: 711, to: 1210, by: 40) {
  let i = (yy*w+xx)*4; let r = Double(d[i]), g = Double(d[i+1]), b = Double(d[i+2])
  let L = lum(r,g,b); if L < darkest.0 { darkest = (L, String(format: "#%02X%02X%02X", Int(r), Int(g), Int(b))) }
  for (n, f) in fgs { let lf = lum(f.0,f.1,f.2); let cr = (max(L,lf)+0.05)/(min(L,lf)+0.05); minC[n] = min(minC[n] ?? 99, cr) }
}}
print("darkest backdrop pixel in portrait crop:", darkest.1)
for (n, _) in fgs { print(n, String(format: "min contrast %.2f", minC[n]!)) }
