//
//  LanguageManager.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 23.12.2025.
//

import Foundation
import SwiftUI
import Combine

final class LanguageManager: ObservableObject {
    private enum Keys {
        static let appLanguage = "app.language"
    }

    @Published var language: AppLanguage {
        didSet {
            UserDefaults.standard.set(language.rawValue, forKey: Keys.appLanguage)
        }
    }

    init() {
        let raw = UserDefaults.standard.string(forKey: Keys.appLanguage)
        self.language = AppLanguage(rawValue: raw ?? "") ?? .english
    }

    /// SwiftUI will use this to resolve LocalizedStringKey / String Catalog strings
    var locale: Locale {
        Locale(identifier: language.localeIdentifier)
    }
}
