//
//  TimeOption.swift
//  Eluxia
//
//  Created by admin on 16/9/25.
//

import Foundation

struct TimeOption: Identifiable, Hashable {
    let id: String
    let imageName: String
    let title: String
    let subtitle: String
    
    init(id: String, imageName: String, title: String, subtitle: String) {
        self.id = id; self.imageName = imageName; self.title = title; self.subtitle = subtitle
    }
}


