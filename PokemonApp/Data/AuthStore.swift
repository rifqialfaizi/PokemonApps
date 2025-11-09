//
//  AuthStore.swift
//  PokemonApp
//
//  Created by Rifqi Alfaizi on 06/11/25.
//

import Foundation
import CouchbaseLiteSwift
import CryptoKit

enum AuthError: Error {
    case userAlreadyExists
    case invalidInput
}

final class AuthStore {
    private let db: Database
    private let collection: Collection
    private let SESSION_DOC_ID = "session::current"
    
    init() throws {
        self.db = try Database(name: "authdb")
        self.collection = try db.defaultCollection()
    }
    
    func register(username: String, password: String) throws -> Bool {
        guard !username.isEmpty, !password.isEmpty else { 
            throw AuthError.invalidInput
        }
        let id = "user::\(username.lowercased())"
        
        // check if user already exists
        if try collection.document(id: id) != nil {
            throw AuthError.userAlreadyExists
        }
        
        let hash = hashPassword(password)
        let doc = MutableDocument(id: id)
            .setString(username, forKey: "username")
            .setString(hash, forKey: "password")
        try collection.save(document: doc)
        
        try saveSession(username: username)
        return true
    }
    
    func login(username: String, password: String) throws -> Bool {
        let id = "user::\(username.lowercased())"
        guard let doc = try collection.document(id: id) else { return false }
        
        let storedHash = doc.string(forKey: "password") ?? ""
        let inputHash = hashPassword(password)
        
        guard storedHash == inputHash else { return false }
        
        try saveSession(username: username)
        return true
    }
    
    func logout() throws {
        if let sessionDoc = try collection.document(id: SESSION_DOC_ID) {
            try collection.delete(document: sessionDoc)
        }
    }
    
    func getCurrentUser() throws -> String? {
        guard let sessionDoc = try collection.document(id: SESSION_DOC_ID) else {
            return nil
        }
        return sessionDoc.string(forKey: "username")
    }
    
    func isLoggedIn() throws -> Bool {
        return try getCurrentUser() != nil
    }
    
    private func saveSession(username: String) throws {
        let sessionDoc = MutableDocument(id: SESSION_DOC_ID)
            .setString(username, forKey: "username")
            .setDate(Date(), forKey: "loginDate")
        try collection.save(document: sessionDoc)
    }
    
    private func hashPassword(_ password: String) -> String {
        let data = Data(password.utf8)
        let hash = SHA256.hash(data: data)
        return hash.compactMap { String(format: "%02x", $0) }.joined()
    }
}
