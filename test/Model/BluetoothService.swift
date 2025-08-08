//
//  BluetoothService.swift
//  test
//
//  Created by kokome maxkit on 2025/8/6.
//

import Foundation
import CoreBluetooth

class BluetoothService: NSObject {
    
    static let shared = BluetoothService()
    
    var central: CBCentralManager!
    var peripheral: CBPeripheralManager!
    
    var connectedPeripheral: CBPeripheral?
    
    weak var delegate: BluetoothServiceDelegate?
    
    private var blePeripherals: [CBPeripheral] = []
    
    private override init() {
        super.init()
        
        let queue = DispatchQueue.global()
        central = CBCentralManager(delegate: self, queue: queue)
    }
    
    func startScan() {
        central.scanForPeripherals(withServices: nil, options: nil)
    }
    
    func connectPeripheral(peripheral: CBPeripheral) {
        self.connectedPeripheral = peripheral
        
        central.connect(peripheral, options: nil)
    }
}

extension BluetoothService: CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        switch central.state {
            case .unknown:
                print("unknown")
            case .resetting:
                print("resetting")
            case .unsupported:
                print("unsupported")
            case .unauthorized:
                print("unauthorized")
            case .poweredOff:
                print("poweredOff")
            case .poweredOn:
                print("poweredOn")
            @unknown default:
                print("藍芽裝置未知狀態")
        }
                
        startScan()
    }
    
    func centralManager(_ central: CBCentralManager,
                        didDiscover peripheral: CBPeripheral,
                        advertisementData: [String : Any],
                        rssi RSSI: NSNumber) {
        for newPeripheral in blePeripherals {
            if peripheral.name == newPeripheral.name {
                return
            }
        }
        
        if let name = peripheral.name {
            blePeripherals.append(peripheral)
            
            print("发现设备: \(name)")
        }
        
        if peripheral.name == "m1 9C024802" {
            self.connectPeripheral(peripheral: peripheral)
            print("自動連線成功")
        }
        
        delegate?.getBLEPeripherals(peripherals: blePeripherals)
    }
    
    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        peripheral.delegate = self
        peripheral.discoverServices(nil)
    }
}

extension BluetoothService: CBPeripheralDelegate {
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: (any Error)?) {
        if let services = peripheral.services {
            for service in services {
                peripheral.discoverCharacteristics(nil, for: service)
            }
        }
    }
    
    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        if let characteristics = service.characteristics {
            for characteristic in characteristics {
                print(characteristic)
                if characteristic.uuid.isEqual(CBUUID(string: "00001524-1212-EFDE-1523-785FEABCD123")) {
                    peripheral.readValue(for: characteristic)
                    peripheral.setNotifyValue(true, for: characteristic)
                }
            }
        }
    }
    
    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: (any Error)?) {
        let value = characteristic.value?.base64EncodedString() ?? "?"
        
        print(characteristic)
        print(value)
        
        delegate?.characteristicValueUpdated(value: value)
    }
}

protocol BluetoothServiceDelegate: NSObjectProtocol {
    func getBLEPeripherals(peripherals: [CBPeripheral])
    
    func characteristicValueUpdated(value: String)
}
