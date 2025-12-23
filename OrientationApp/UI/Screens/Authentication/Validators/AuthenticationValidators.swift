//
//  AuthenticationValidators.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 22.12.2025.
//

import Foundation

// TODO: LATER DEVIDE INTO SEPRATE FUNCTIONS (FUNCTION PER INPUT)
enum AuthenticationValidators {
    static func normalizeEmail(_ email: String) -> String {
        email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }
    
    static func normalizeName(_ name: String) -> String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    static func validateLogin(
        email: String,
        password: String
    ) -> String? {
        let email = normalizeEmail(email)
        
        if email.isEmpty {
            return "Please enter your email"
        }
        
        if !isValidEmail(email) {
            return "Please enter a valid email address"
        }
        
        if password.isEmpty {
            return "Please enter password"
        }
        
        return nil
    }
    
    static func validateRegister(
        firstName: String,
        lastName: String,
        email: String,
        password: String,
        confirmPassword: String
    ) -> String? {
        let firstName = normalizeName(firstName)
        let lastName = normalizeName(lastName)
        let email = normalizeEmail(email)
        
        if firstName.isEmpty {
            return "Please enter your first name"
        }
        if lastName.isEmpty {
            return "Please enter yout last name"
        }
        
        if email.isEmpty {
            return "Please enter yout email"
        }
        if !isValidEmail(email) {
            return "Please enter a valid email address"
        }
        
        if password.count < 6 {
            return "Password must be at leas 6 characters."
        }
        if confirmPassword.isEmpty {
            return "Please confirm your password"
        }
        if password != confirmPassword {
            return "Passwords do not match"
        }
        
        return nil
    }
    
    private static func isValidEmail(_ email: String) -> Bool {
        let pattern = #"^\S+@\S+\.\S+$"#
        return email.range(of: pattern, options: .regularExpression) != nil
    }
}
