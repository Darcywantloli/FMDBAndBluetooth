//
//  BluetoothButtonVC.swift
//  test
//
//  Created by kokome maxkit on 2025/8/6.
//

import UIKit
import CoreBluetooth

class BluetoothButtonVC: UIViewController {

    @IBOutlet weak var peripheralTableView: UITableView!
    @IBOutlet weak var clickLabel: UILabel!
    
    let bluetoothService = BluetoothService.shared
    
    private var peripherals: [CBPeripheral] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        bluetoothService.startScan()
        bluetoothService.delegate = self
        
        setupTableView()
    }

    func setupTableView() {
        peripheralTableView.delegate = self
        peripheralTableView.dataSource = self

        peripheralTableView.register(UINib(nibName: "PeripheralTableViewCell", bundle: nil),
                                     forCellReuseIdentifier: PeripheralTableViewCell.identifier)
    }
}

extension BluetoothButtonVC: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return peripherals.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: PeripheralTableViewCell.identifier,
                                                       for: indexPath) as? PeripheralTableViewCell else {
            fatalError("PeripheralTableViewCell Can't Loaded！")
        }
        
        cell.nameLabel.text = peripherals[indexPath.row].name
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: false)
                
        bluetoothService.connectPeripheral(peripheral: peripherals[indexPath.row])
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 44
    }
}

extension BluetoothButtonVC: BluetoothServiceDelegate {
    func characteristicValueUpdated(value: String) {
        DispatchQueue.main.async {
            if value == "AA==" {
                self.clickLabel.text = "來按我呀"
            } else {
                self.clickLabel.text = "你別按了"
            }
        }
    }
    
    func getBLEPeripherals(peripherals: [CBPeripheral]) {
        self.peripherals = peripherals
        
        DispatchQueue.main.async {
            self.peripheralTableView.reloadData()
        }
    }
}
