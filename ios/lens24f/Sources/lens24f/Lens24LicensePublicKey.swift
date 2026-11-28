import Foundation

enum Lens24LicensePublicKey {
  private static let hex =
    "eb62329a41ac2f6f969d07c95e442d24b3ef53d322d2de425faf8765166f1f61"

  static let bytes: Data = {
    var data = Data()
    var index = hex.startIndex
    while index < hex.endIndex {
      let next = hex.index(index, offsetBy: 2)
      let byte = UInt8(String(hex[index..<next]), radix: 16) ?? 0
      data.append(byte)
      index = next
    }
    return data
  }()
}
