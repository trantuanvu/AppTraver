//
//  SelectedCard.swift
//  Eluxia
//
//  Created by admin on 27/10/25.
//



import Foundation

struct SelectedCard: Identifiable {
    var id: String { card.id ?? UUID().uuidString }
    let card: TicketTypeModel        // ⬅️ đổi sang TicketTypeModel
    let leg: LegMode?                // .depart / .return_
}
