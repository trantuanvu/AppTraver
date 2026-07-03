//
//  OnBoardingStep.swift
//  Eluxia
//
//  Created by admin on 11/8/25.
//

import Foundation
//Hashable
struct OnBoardingStep :Identifiable {
    let id = UUID()
    let image: String
    let title: String
    let description: String
}


