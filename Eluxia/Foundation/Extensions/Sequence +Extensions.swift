//
//  Sequence +Extensions.swift
//  Eluxia
//
//  Created by admin on 4/10/25.
//

import Foundation

extension Sequence {
    /// Trả về mảng đã khử trùng lặp theo một "key" hashable do bạn chỉ định
    func uniqued<Key: Hashable>(on key: (Element) -> Key) -> [Element] {
        var seen = Set<Key>()
        return self.filter { seen.insert(key($0)).inserted }
    }
}
