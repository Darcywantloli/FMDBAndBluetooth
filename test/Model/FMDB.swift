//
//  FMDB.swift
//  test
//
//  Created by kokome maxkit on 2025/8/4.
//

import UIKit
import FMDB

class Reseum: NSObject {
    var id = UUID().uuidString
    var name: String
    var age: Int
    
    init(id: String = UUID().uuidString,
         name: String,
         age: Int) {
        self.id = id
        self.name = name
        self.age = age
    }
}

class FMDBDatabase: NSObject {
    static let shared = FMDBDatabase()
    
    var fileName: String = "Reseum.db"
    var filePath: String = ""
    var database: FMDatabase!
    
    private override init() {
        super.init()
        
        self.filePath = NSSearchPathForDirectoriesInDomains(FileManager.SearchPathDirectory.documentDirectory,
                                                            FileManager.SearchPathDomainMask.userDomainMask,
                                                            true)[0] + "/" + self.fileName
        print("filePath: \(self.filePath)")
    }
    
    deinit {
        print("deinit: \(self)")
    }
    
    // 連線至資料庫
    func connectDB() -> Bool {
        var isConnect: Bool = false
        self.database = FMDatabase(path: self.filePath)
        if self.database != nil {
            if self.database.open() {
                isConnect = true
            } else {
                print("未連線至資料庫")
            }
        }
        
        return isConnect
    }
    
    // 創建資料表
    func createTable() {
        let fileManager: FileManager = FileManager.default
        
        if !fileManager.fileExists(atPath: self.filePath) {
            if self.connectDB() {
                let createResumeTable = "CREATE TABLE RESUME(id Varchar(50) NOT NULL PRIMARY KEY, name Varchar(30) NOT NULL, age integer NOT NULL)"
                self.database.executeStatements(createResumeTable)
                print("成功建立資料表於\(self.filePath)")
            }
        } else {
            print("檔案已存在於\(self.filePath)")
        }
    }
    
    // 撈
    func fetchData() -> String {
        var id: String = ""
        
        if self.connectDB() {
            let fetchData: String = "SELECT * FROM RESUME"
            
            do {
                let dataLists: FMResultSet = try database.executeQuery(fetchData, values: nil)
                while dataLists.next() {
                    id = dataLists.string(forColumn: "id") ?? ""
                    print(dataLists.string(forColumn: "id") ?? "", dataLists.string(forColumn: "name") ?? "", dataLists.int(forColumn: "age"))
                }
            } catch {
                print(error.localizedDescription)
            }
        }
        
        return id
    }
    
    // 新增
    func insertData(id: String, name: String, age: Int) {
        if self.connectDB() {
            let insertData = "INSERT INTO RESUME (id, name, age) VALUES (?, ?, ?)"
            
            if self.database.executeUpdate(insertData, withArgumentsIn: [id, name, age]) {
                fetchData()
                print("新增資料成功")
            } else {
                print("error: \(database.lastErrorMessage())")
            }
        }
        
        database.close()
    }
    
    // 刪除
    func deleteData(id: String) {
        if self.connectDB() {
            let deleteData: String = "DELETE FROM RESUME WHERE id = ?"
            
            if self.database.executeUpdate(deleteData, withArgumentsIn: [id]) {
                fetchData()
                print("刪除資料成功")
            } else {
                print("error: \(database.lastErrorMessage())")
            }
        }
    }
    
    // 修改
    func updateData(id: String, name: String, age: Int) {
        if self.connectDB() {
            let updateData: String = "UPDATE RESUME SET name = ?, age = ? WHERE id = ?"
            
            if self.database.executeUpdate(updateData, withArgumentsIn: [name, age, id]) {
                fetchData()
                print("更新資料成功")
            } else {
                print("error: \(database.lastErrorMessage())")
            }
        }
    }
}
