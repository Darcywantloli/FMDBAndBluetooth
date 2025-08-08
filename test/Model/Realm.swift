//
//  Realm.swift
//  test
//
//  Created by kokome maxkit on 2025/8/6.
//

import Foundation
import RealmSwift

class ReseumRealm: Object {
    @Persisted(primaryKey: true) var _id: ObjectId
    @Persisted var name: String
    @Persisted var age: Int
    
    convenience init(name: String, age: Int) {
        self.init()
        
        self.name = name
        self.age = age
    }
}

class RealmDatabase: NSObject {
    
    static let shared = RealmDatabase()
    
    func add(table: ReseumRealm) {
        let realm = try! Realm()
        try! realm.write {
            realm.add(table)
        }
    }
}
