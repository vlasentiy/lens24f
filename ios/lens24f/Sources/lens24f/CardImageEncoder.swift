import CoreGraphics
import ImageIO
import UIKit
import UniformTypeIdentifiers

enum CardImageEncoder {
  // OpenCV / repacked buffers use R,G,B,A byte order at increasing addresses.
  private static let outputBitmapInfo = CGBitmapInfo(
    rawValue: CGImageAlphaInfo.premultipliedLast.rawValue
  )

  /// JPEG quality shared with Android `Bitmap.compress(JPEG, 85, …)` in the Lens24 SDK.
  static let jpegCompressionQuality: CGFloat = 0.85

  /// Encodes a card preview as base64 JPEG (same format as Android `cardImageBase64`).
  static func base64JPEG(from image: UIImage?, quality: CGFloat = jpegCompressionQuality) -> String? {
    guard let cgImage = repackedCGImage(from: image?.cgImage) else { return nil }
    return encodeJPEG(cgImage, quality: quality)
  }

  private static func encodeJPEG(_ cgImage: CGImage, quality: CGFloat) -> String? {
    let data = NSMutableData()
    guard let destination = CGImageDestinationCreateWithData(
      data as CFMutableData,
      UTType.jpeg.identifier as CFString,
      1,
      nil
    ) else {
      return nil
    }

    let options = [kCGImageDestinationLossyCompressionQuality: quality] as CFDictionary
    CGImageDestinationAddImage(destination, cgImage, options)
    guard CGImageDestinationFinalize(destination) else { return nil }
    return (data as Data).base64EncodedString()
  }

  private static func repackedCGImage(from source: CGImage?) -> CGImage? {
    guard let source else { return nil }

    let width = source.width
    let height = source.height
    guard width > 0, height > 0 else { return nil }

    if let fromBytes = repackFromPixelBytes(source, width: width, height: height) {
      return fromBytes
    }

    return repackByDrawing(source, width: width, height: height)
  }

  /// UIKit bitmap contexts (e.g. after `UIGraphicsGetImageFromCurrentImageContext`) often use
  /// little-endian BGRA; OpenCV export uses RGBA (`kCGImageAlphaPremultipliedLast`).
  private static func usesBGRAPixelOrder(_ source: CGImage) -> Bool {
    guard source.bitmapInfo.intersection(.byteOrderMask) == .byteOrder32Little else {
      return false
    }
    switch source.alphaInfo {
    case .premultipliedFirst, .first, .noneSkipFirst:
      return true
    default:
      return false
    }
  }

  private static func repackFromPixelBytes(
    _ source: CGImage,
    width: Int,
    height: Int
  ) -> CGImage? {
    guard let provider = source.dataProvider,
          let srcCFData = provider.data
    else {
      return nil
    }

    let srcData = srcCFData as Data
    let srcBytesPerRow = source.bytesPerRow
    guard srcBytesPerRow > 0 else { return nil }

    let srcBytesPerPixel = srcBytesPerRow / width
    let destBytesPerRow = width * 4
    var rgba = Data(count: destBytesPerRow * height)

    let copied: Bool = rgba.withUnsafeMutableBytes { destRaw in
      guard let destBase = destRaw.baseAddress?.assumingMemoryBound(to: UInt8.self) else {
        return false
      }

      return srcData.withUnsafeBytes { srcRaw in
        guard let srcBase = srcRaw.baseAddress?.assumingMemoryBound(to: UInt8.self) else {
          return false
        }

        switch srcBytesPerPixel {
        case 4:
          let bgra = usesBGRAPixelOrder(source)
          for row in 0..<height {
            let srcRow = srcBase.advanced(by: row * srcBytesPerRow)
            let destRow = destBase.advanced(by: row * destBytesPerRow)
            if bgra {
              for column in 0..<width {
                let srcIndex = column * 4
                let destIndex = column * 4
                destRow[destIndex] = srcRow[srcIndex + 2]
                destRow[destIndex + 1] = srcRow[srcIndex + 1]
                destRow[destIndex + 2] = srcRow[srcIndex]
                destRow[destIndex + 3] = srcRow[srcIndex + 3]
              }
            } else {
              memcpy(destRow, srcRow, destBytesPerRow)
            }
          }
          return true

        case 3:
          for row in 0..<height {
            let srcRow = srcBase.advanced(by: row * srcBytesPerRow)
            let destRow = destBase.advanced(by: row * destBytesPerRow)
            for column in 0..<width {
              let srcIndex = column * 3
              let destIndex = column * 4
              destRow[destIndex] = srcRow[srcIndex]
              destRow[destIndex + 1] = srcRow[srcIndex + 1]
              destRow[destIndex + 2] = srcRow[srcIndex + 2]
              destRow[destIndex + 3] = 255
            }
          }
          return true

        case 1, 2:
          for row in 0..<height {
            let srcRow = srcBase.advanced(by: row * srcBytesPerRow)
            let destRow = destBase.advanced(by: row * destBytesPerRow)
            for column in 0..<width {
              let gray = srcRow[column * srcBytesPerPixel]
              let destIndex = column * 4
              destRow[destIndex] = gray
              destRow[destIndex + 1] = gray
              destRow[destIndex + 2] = gray
              destRow[destIndex + 3] = 255
            }
          }
          return true

        default:
          return false
        }
      }
    }

    guard copied else { return nil }
    return makeCGImage(from: rgba, width: width, height: height, bytesPerRow: destBytesPerRow)
  }

  private static func repackByDrawing(
    _ source: CGImage,
    width: Int,
    height: Int
  ) -> CGImage? {
    guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB),
          let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: colorSpace,
            bitmapInfo: outputBitmapInfo.rawValue
          )
    else {
      return nil
    }

    context.draw(source, in: CGRect(x: 0, y: 0, width: width, height: height))
    return context.makeImage()
  }

  private static func makeCGImage(
    from rgba: Data,
    width: Int,
    height: Int,
    bytesPerRow: Int
  ) -> CGImage? {
    guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }

    let copiedData: CFData? = rgba.withUnsafeBytes { buffer in
      guard let base = buffer.baseAddress else { return nil }
      return CFDataCreate(nil, base.assumingMemoryBound(to: UInt8.self), rgba.count)
    }
    guard let copiedData,
          let provider = CGDataProvider(data: copiedData)
    else {
      return nil
    }

    return CGImage(
      width: width,
      height: height,
      bitsPerComponent: 8,
      bitsPerPixel: 32,
      bytesPerRow: bytesPerRow,
      space: colorSpace,
      bitmapInfo: outputBitmapInfo,
      provider: provider,
      decode: nil,
      shouldInterpolate: false,
      intent: .defaultIntent
    )
  }
}
