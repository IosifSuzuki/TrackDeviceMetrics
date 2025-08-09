//
//  AESCryptor.swift
//  TrackDeviceMetrics
//
//  Created by unixlord on 09.08.2025.
//

import CryptoKit
import Foundation

class AESCryptor {
  let key : SymmetricKey
  
  init(key: SymmetricKey) {
    self.key = key
  }
  
  func encrypt(_ data: Data) throws -> Data? {
    let iv = try AES.GCM.Nonce(data: Data([UInt8](repeating: 0, count: 12)))
    let sealedBox = try AES.GCM.seal(data, using: key, nonce: iv)
    
    return iv + sealedBox.ciphertext
  }
  
  func decrypt(_ data: Data) throws -> Data? {
    let iv = try AES.GCM.Nonce(data: data.prefix(12))  // First 12 bytes is the IV
    let ciphertext = data.suffix(from: 12)
    
    let sealedBox = try AES.GCM.SealedBox(nonce: iv, ciphertext: ciphertext, tag: Data())
    return try AES.GCM.open(sealedBox, using: key)
  }
  
}
