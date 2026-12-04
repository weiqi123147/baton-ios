// 蓝牙核心：CoreBluetooth 连棒子（Nordic UART Service），协议与网页控制台完全一致
// 协议：文本命令 + \n；RX 特征(6E400002)=发命令，TX 特征(6E400003)=订阅收回应/菜单
import Foundation
import CoreBluetooth

let NUS_SVC = CBUUID(string: "6E400001-B5A3-F393-E0A9-E50E24DCCA9E")
let NUS_RX  = CBUUID(string: "6E400002-B5A3-F393-E0A9-E50E24DCCA9E")
let NUS_TX  = CBUUID(string: "6E400003-B5A3-F393-E0A9-E50E24DCCA9E")

// 棒子状态（解析 STAT: 行）
struct BatonState {
    var theme    = "GLORIA"
    var autoSense = true
    var modeName = "BREATHE"
    var imu      = "NOIMU"
    var bri      = 50
    var speed    = 150
    var tail     = 10
    var shows    = 0
    var playing  = false
    var follow   = false
}

// 扫描到的棒子（列表展示，以后两根棒也能选）
struct FoundDevice: Identifiable {
    let id: UUID
    let name: String
    let peripheral: CBPeripheral
}

final class BLEManager: NSObject, ObservableObject,
                         CBCentralManagerDelegate, CBPeripheralDelegate {
    @Published var powerOn     = false
    @Published var scanning    = false
    @Published var connected   = false
    @Published var deviceName  = ""
    @Published var foundDevices: [FoundDevice] = []
    @Published var state  = BatonState()
    @Published var micFx  = 0
    @Published var logLines: [String] = []

    private var central: CBCentralManager!
    private var peripheral: CBPeripheral?
    private var rxChar: CBCharacteristic?
    private var txChar: CBCharacteristic?
    private var lineBuf = ""

    override init() {
        super.init()
        central = CBCentralManager(delegate: self, queue: nil)
    }

    // MARK: - 中央状态
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        powerOn = central.state == .poweredOn
        if powerOn { startScan() }
    }

    // MARK: - 扫描
    func startScan() {
        guard central.state == .poweredOn else { return }
        foundDevices = []
        scanning = true
        central.scanForPeripherals(withServices: nil,
                                   options: [CBCentralManagerScanOptionAllowDuplicatesKey: false])
    }

    func stopScan() {
        central.stopScan()
        scanning = false
    }

    func centralManager(_ central: CBCentralManager,
                        didDiscover peripheral: CBPeripheral,
                        advertisementData: [String: Any], rssi RSSI: NSNumber) {
        guard let name = peripheral.name, name.hasPrefix("BATON") else { return }
        if !foundDevices.contains(where: { $0.id == peripheral.identifier }) {
            foundDevices.append(FoundDevice(id: peripheral.identifier,
                                            name: name, peripheral: peripheral))
        }
    }

    // MARK: - 连接
    func connect(_ device: FoundDevice) {
        stopScan()
        peripheral = device.peripheral
        peripheral?.delegate = self
        central.connect(device.peripheral, options: nil)
    }

    func disconnect() {
        if let p = peripheral { central.cancelPeripheralConnection(p) }
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        connected = true
        deviceName = peripheral.name ?? "BATON"
        log("[已连接] " + deviceName)
        peripheral.discoverServices([NUS_SVC])
    }

    func centralManager(_ central: CBCentralManager,
                        didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        connected = false
        rxChar = nil
        txChar = nil
        log("[已断开] " + deviceName)
        startScan()   // 断线自动重新扫描
    }

    // MARK: - 服务与特征
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        guard let svc = peripheral.services?.first(where: { $0.uuid == NUS_SVC }) else { return }
        peripheral.discoverCharacteristics([NUS_RX, NUS_TX], for: svc)
    }

    func peripheral(_ peripheral: CBPeripheral,
                    didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        guard let chars = service.characteristics else { return }
        for ch in chars {
            if ch.uuid == NUS_RX { rxChar = ch }
            if ch.uuid == NUS_TX {
                txChar = ch
                peripheral.setNotifyValue(true, for: ch)   // 订阅：棒子会推命令菜单
            }
        }
        if rxChar != nil { send("STAT:?") }   // 连上先拉一次状态
    }

    // MARK: - 接收（TX 通知）
    func peripheral(_ peripheral: CBPeripheral,
                    didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        guard let data = characteristic.value, characteristic.uuid == NUS_TX else { return }
        lineBuf += String(data: data, encoding: .utf8) ?? ""
        while let idx = lineBuf.firstIndex(of: "\n") {
            let line = String(lineBuf[..<idx])
            lineBuf = String(lineBuf[lineBuf.index(after: idx)...])
            handleLine(line.trimmingCharacters(in: .whitespacesAndNewlines))
        }
    }

    private func handleLine(_ line: String) {
        guard !line.isEmpty else { return }
        logLines.append(line)
        if logLines.count > 60 { logLines.removeFirst() }
        if line.hasPrefix("STAT:") { parseStat(line) }
        else if line.hasPrefix("MIC:") { parseMic(line) }
    }

    // STAT:THEME:AUTO|MANUAL:modeName:imu:bri:speed:tail:shows:PLAY|STOP:ON|OFF
    private func parseStat(_ line: String) {
        let parts = line.components(separatedBy: ":")
        guard parts.count >= 11 else { return }
        state.theme     = parts[1]
        state.autoSense = parts[2] == "AUTO"
        state.modeName  = parts[3]
        state.imu       = parts[4]
        state.bri       = Int(parts[5]) ?? 50
        state.speed     = Int(parts[6]) ?? 150
        state.tail      = Int(parts[7]) ?? 10
        state.shows     = Int(parts[8]) ?? 0
        state.playing   = parts[9] == "PLAY"
        state.follow    = parts[10] == "ON"
    }

    // MIC:OK|NA:level:fx
    private func parseMic(_ line: String) {
        let parts = line.components(separatedBy: ":")
        guard parts.count >= 4, let fx = Int(parts[3]) else { return }
        micFx = fx
    }

    // MARK: - 发送命令（与网页控制台同一套协议）
    func send(_ cmd: String) {
        guard let rx = rxChar, let p = peripheral else { return }
        guard let data = (cmd + "\n").data(using: .utf8) else { return }
        p.writeValue(data, for: rx, type: .withResponse)
    }

    private func log(_ s: String) {
        logLines.append(s)
        if logLines.count > 60 { logLines.removeFirst() }
    }
}
