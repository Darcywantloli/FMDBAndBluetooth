//
//  MainVC.swift
//  test
//
//  Created by kokome maxkit on 2025/8/6.
//

import UIKit
import IQKeyboardManagerSwift

class MainVC: UIViewController {
    
    // MARK: - IBOutlet
    
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var ageLabel: UILabel!
    @IBOutlet weak var nameTextField: UITextField!
    @IBOutlet weak var ageTextField: UITextField!
    @IBOutlet weak var saveButton: UIButton!
    @IBOutlet weak var updateButton: UIButton!
    @IBOutlet weak var deleteButton: UIButton!
    
    let database = FMDBDatabase.shared
    
    // MARK: - View
    
    override func viewDidLoad() {
        super.viewDidLoad()

        database.createTable()
    }
    
    // MARK: - Navigation
    
    // MARK: - IBAction
    @IBAction func saveData(_ sender: Any) {
        let name = nameTextField.text ?? ""
        let age = ageTextField.text ?? ""
        
        database.insertData(id: UUID().uuidString, name: name, age: Int(age) ?? 0)
    }
    
    @IBAction func updateData(_ sender: Any) {
        let id = database.fetchData()
        let name = nameTextField.text ?? ""
        let age = ageTextField.text ?? ""
        
        database.updateData(id: id, name: name, age: Int(age) ?? 0)
    }
    
    @IBAction func deleteData(_ sender: Any) {
        let deleteID = database.fetchData()
        
        database.deleteData(id: deleteID)
    }
}
