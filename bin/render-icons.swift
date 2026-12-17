// Run from the project root with swift bin/render-icons.swift.
import AppKit

// The cover represents one character across forms. Gameplay keeps its distinct sprites.
let wisp = NSImage(contentsOfFile: "tool/cover-wisp.svg")!
let android = "android/app/src/main/res"
let appIcon = "ios/Glyph/Assets.xcassets/AppIcon.appiconset"
let rock = NSColor(srgbRed: 31/255, green: 26/255, blue: 25/255, alpha: 1)
let cream = NSColor(srgbRed: 253/255, green: 241/255, blue: 223/255, alpha: 1)

func render(_ path: String, pixels: Int, padding: CGFloat = 0, background: NSColor? = rock) throws {
    let alpha: CGImageAlphaInfo = background == nil ? .premultipliedLast : .noneSkipLast
    let context = CGContext(
        data: nil, width: pixels, height: pixels, bitsPerComponent: 8,
        bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
        bitmapInfo: alpha.rawValue
    )!
    let bounds = NSRect(x: 0, y: 0, width: pixels, height: pixels)
    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
    (background ?? .clear).setFill()
    bounds.fill(using: .copy)
    let inset = bounds.width * padding
    wisp.draw(in: bounds.insetBy(dx: inset, dy: inset))
    NSGraphicsContext.current = nil
    let bitmap = NSBitmapImageRep(cgImage: context.makeImage()!)
    let png = bitmap.representation(using: .png, properties: [:])!
    try png.write(to: URL(fileURLWithPath: path), options: .atomic)
}

struct Catalog: Decodable {
    struct Icon: Decodable, Hashable {
        let filename, size, scale: String
    }
    let images: [Icon]
}

let data = try Data(contentsOf: URL(fileURLWithPath: "\(appIcon)/Contents.json"))
let catalog = try JSONDecoder().decode(Catalog.self, from: data)
for icon in Set(catalog.images) {
    let points = Double(icon.size.split(separator: "x")[0])!
    let scale = Double(icon.scale.dropLast())!
    // The sprite already has enough margin for the iOS mask.
    try render("\(appIcon)/\(icon.filename)", pixels: Int(points * scale), background: cream)
}

for (density, scale) in ["mdpi": 1.0, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4] {
    let folder = "\(android)/mipmap-\(density)"
    try render("\(folder)/ic_launcher.png", pixels: Int(48 * scale), padding: 0.05)
    // Android masks the 108 dp foreground. Keep Nib and both sparks in the centre.
    try render("\(folder)/ic_launcher_foreground.png", pixels: Int(108 * scale),
               padding: 0.19, background: nil)
}
