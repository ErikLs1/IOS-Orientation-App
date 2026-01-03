//
//  ISeeder.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 03.01.2026.
//

import SwiftData

protocol ISeeder {
    var name: String { get }
    func seed(in context: ModelContext) throws
}
