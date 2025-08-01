//
//  Service.swift
//  HomeService
//
//  Created by umtlab03im03 on 31/3/25.
//

import Foundation
struct Service: Codable, Identifiable {
    let serviceId: String
    let serviceName: String
    let description: String
    let unitPrice: Double
    let unitType: String
    
    var id: String { serviceId }
}
