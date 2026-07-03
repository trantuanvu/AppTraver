//
//  StringOrDouble.swift
//  Eluxia
//
//  Created by admin on 8/10/25.
//

import Foundation

@propertyWrapper
struct StringOrDouble: Decodable {
    var wrappedValue: Double?
    init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if c.decodeNil() { wrappedValue = nil }
        else if let d = try? c.decode(Double.self) { wrappedValue = d }
        else if let s = try? c.decode(String.self) { wrappedValue = Double(s) }
        else { wrappedValue = nil }
    }
    init(wrappedValue: Double?) { self.wrappedValue = wrappedValue }
}

@propertyWrapper
struct StringOrDoubleNonNull: Decodable {
    var wrappedValue: Double
    init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if let d = try? c.decode(Double.self) { wrappedValue = d; return }
        if let s = try? c.decode(String.self), let d = Double(s) { wrappedValue = d; return }
        wrappedValue = 0 // fallback an toàn để không vỡ decode
    }
    init(wrappedValue: Double) { self.wrappedValue = wrappedValue }
}
