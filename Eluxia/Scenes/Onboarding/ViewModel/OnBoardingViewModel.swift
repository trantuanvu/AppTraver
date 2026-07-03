//
//  OnBoardingViewModel.swift
//  Eluxia
//
//  Created by admin on 11/8/25.
//

import SwiftUI
import Foundation

class OnBoardingViewModel: ObservableObject {
    
    @Published var currentTab = 0
    
    @Published var onBoardingContent:[OnBoardingStep] = [
       OnBoardingStep(image: "ultimateFlight", title: "Your Ultimate Flight Compation", description: "Nunc ac magna consectetur, iaculis ante a, efficitur sem. Suspendisse id dolor tincidunt,"),
       OnBoardingStep(image: "oneFlight", title: "Your All-in-One Flight Assistant", description: "Nunc ac magna consectetur, iaculis ante a, efficitur sem. Suspendisse id dolor tincidunt,"),
       OnBoardingStep(image: "airTravel", title: "SimpliFying Your Air Travel Experience", description: "Nunc ac magna consectetur, iaculis ante a, efficitur sem. Suspendisse id dolor tincidunt,"),
       OnBoardingStep(image: "journey", title: "Elevating Your Journey to New Heights", description: "Nunc ac magna consectetur, iaculis ante a, efficitur sem. Suspendisse id dolor tincidunt,")
    ]

    func goToNextTab() {
        currentTab += 1
    }
}

