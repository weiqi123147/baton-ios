// 控制台界面：照搬网页版 console.html 的控制能力（SwiftUI 深色主题）
// 蓝牙直连，全程不碰 WiFi —— 打开 App → 选棒子 → 按钮控制
import SwiftUI

struct ControlView: View {
    @StateObject private var ble = BLEManager()

    // 与网页控制台一致的灯效/律动/颜色定义
    private let modes: [(String, String)] = [
        ("BREATHE", "呼吸"), ("IGNITE", "点燃"), ("TRAIL", "拖尾"),
        ("FLASH", "闪光"), ("FLIP", "副模式"), ("BEAT", "鼓点"),
        ("IDLE", "待命"), ("SLEEP", "休眠"), ("LIVE", "现场")
    ]
    private let micFxNames: [(Int, String)] = [
        (0, "智能"), (1, "柱状"), (2, "脉冲"), (3, "流星"),
        (4, "爆闪"), (5, "声波"), (6, "呼吸")
    ]
    private let mainColors = ["FF3B1F", "FF6B35", "FF8A3D", "FFF2D6",
                              "7A2BE2", "9D4EDD", "A8E6FF", "E8F0FF"]
    private let accColors  = ["FF8A3D", "FFF2D6", "FF5C8A", "A8E6FF",
                              "E8F0FF", "7CFCB4", "FFD166", "C77DFF"]
    private let gridCols3 = Array(repeating: GridItem(.flexible(), spacing: 8), count: 3)
    private let gridCols4 = Array(repeating: GridItem(.flexible(), spacing: 8), count: 4)

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 14) {
                    connectCard
                    if ble.connected {
                        themeCard
                        modeCard
                        micCard
                        colorCard
                        sliderCard
                        statusCard
                    }
                    logCard
                }
                .padding(14)
            }
            .background(Color(red: 0.04, green: 0.04, blue: 0.09).ignoresSafeArea())
            .navigationTitle("应援棒")
            .navigationBarTitleDisplayMode(.inline)
        }
        .navigationViewStyle(.stack)
    }

    // MARK: - 连接卡
    private var connectCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Circle().fill(ble.connected ? Color.green : (ble.scanning ? Color.orange : Color.gray))
                    .frame(width: 9, height: 9)
                Text(ble.connected ? ble.deviceName : (ble.scanning ? "扫描中…" : "未连接"))
                    .font(.headline)
                Spacer()
                if ble.connected {
                    Button("断开") { ble.disconnect() }
                        .font(.subheadline)
                        .foregroundColor(.red)
                } else {
                    Button(ble.scanning ? "停止扫描" : "扫描棒子") {
                        if ble.scanning { ble.stopScan() } else { ble.startScan() }
                    }
                    .font(.subheadline)
                    .buttonStyle(.bordered)
                }
            }
            if !ble.powerOn && !ble.connected {
                Text("蓝牙未开启，请到设置打开蓝牙").font(.footnote).foregroundColor(.orange)
            }
            if !ble.connected {
                if ble.foundDevices.isEmpty {
                    Text("棒子上电后会自动广播 BATON-xxxx，点「扫描棒子」就能看到")
                        .font(.footnote).foregroundColor(.secondary)
                } else {
                    ForEach(ble.foundDevices) { d in
                        Button {
                            ble.connect(d)
                        } label: {
                            HStack {
                                Image(systemName: "antenna.radiowaves.left.and.right")
                                Text(d.name)
                                Spacer()
                                Image(systemName: "chevron.right")
                            }
                            .padding(10)
                            .background(Color.white.opacity(0.06))
                            .cornerRadius(10)
                        }
                    }
                }
            }
        }
        .padding(14)
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
    }

    // MARK: - 主题卡
    private var themeCard: some View {
        card {
            Text("演唱会主题").font(.subheadline).foregroundColor(.secondary)
            HStack(spacing: 10) {
                themeButton(title: "Gloria", sub: "邓紫棋 · 星云紫", colors: [Color(hex: 0x7A2BE2), Color(hex: 0xA8E6FF)],
                            active: ble.state.theme == "GLORIA") { ble.send("THEME:GLORIA") }
                themeButton(title: "MARS", sub: "华晨宇 · 红焰", colors: [Color(hex: 0xFF3B1F), Color(hex: 0xFF8A3D)],
                            active: ble.state.theme == "MARS") { ble.send("THEME:MARS") }
            }
        }
    }

    private func themeButton(title: String, sub: String, colors: [Color], active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(title).font(.headline)
                Text(sub).font(.caption2)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing).opacity(active ? 0.9 : 0.35))
            .foregroundColor(.white)
            .cornerRadius(12)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(active ? Color.white : Color.clear, lineWidth: 2))
        }
        .buttonStyle(.plain)
    }

    // MARK: - 灯效模式卡
    private var modeCard: some View {
        card {
            Text("灯效模式").font(.subheadline).foregroundColor(.secondary)
            LazyVGrid(columns: gridCols3, spacing: 8) {
                ForEach(modes, id: \.0) { m in
                    let active = ble.state.modeName == m.0
                    Button { ble.send("MODE:" + m.0) } label: {
                        Text(m.1)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .font(.footnote)
                            .background(active ? Color.purple.opacity(0.55) : Color.white.opacity(0.07))
                            .foregroundColor(active ? .white : .primary)
                            .cornerRadius(9)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - 音乐律动卡
    private var micCard: some View {
        card {
            Text("音乐律动").font(.subheadline).foregroundColor(.secondary)
            LazyVGrid(columns: gridCols4, spacing: 8) {
                ForEach(micFxNames, id: \.0) { f in
                    let active = ble.micFx == f.0
                    Button { ble.send("MIC:FX:" + String(f.0)) } label: {
                        Text(f.1)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 9)
                            .font(.footnote)
                            .background(active ? Color.cyan.opacity(0.5) : Color.white.opacity(0.07))
                            .foregroundColor(active ? .black : .primary)
                            .cornerRadius(9)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - 颜色卡
    private var colorCard: some View {
        card {
            Text("主色调").font(.subheadline).foregroundColor(.secondary)
            LazyVGrid(columns: gridCols4, spacing: 8) {
                ForEach(mainColors, id: \.self) { c in
                    colorButton(hex: c) { ble.send("COLOR:" + c) }
                }
            }
            Text("副色调").font(.subheadline).foregroundColor(.secondary).padding(.top, 10)
            LazyVGrid(columns: gridCols4, spacing: 8) {
                ForEach(accColors, id: \.self) { c in
                    colorButton(hex: c) { ble.send("ACC:" + c) }
                }
            }
        }
    }

    private func colorButton(hex: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            RoundedRectangle(cornerRadius: 9)
                .fill(Color(hexString: hex))
                .frame(height: 36)
                .overlay(RoundedRectangle(cornerRadius: 9).stroke(Color.white.opacity(0.25), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    // MARK: - 亮度/速度滑杆
    private var sliderCard: some View {
        card {
            Text("亮度 \(ble.state.bri)%").font(.subheadline)
            Slider(value: Binding(
                get: { Double(ble.state.bri) },
                set: { v in ble.state.bri = Int(v); ble.send("BRI:" + String(Int(v))) }
            ), in: 10...100)
            Text("速度 \(ble.state.speed)%").font(.subheadline).padding(.top, 6)
            Slider(value: Binding(
                get: { Double(ble.state.speed) },
                set: { v in ble.state.speed = Int(v); ble.send("SPD:" + String(Int(v))) }
            ), in: 50...200)
        }
    }

    // MARK: - 开关与状态
    private var statusCard: some View {
        card {
            Toggle("智能模式（自动感应）", isOn: Binding(
                get: { ble.state.autoSense },
                set: { v in ble.send(v ? "AUTO:ON" : "AUTO:OFF") }
            ))
            .font(.subheadline)
            Toggle("自动跟随歌单", isOn: Binding(
                get: { ble.state.follow },
                set: { v in ble.send(v ? "FOLLOW:ON" : "FOLLOW:OFF") }
            ))
            .font(.subheadline)
            Divider()
            statusRow("主题", ble.state.theme == "MARS" ? "火星 MARS" : "Gloria 紫")
            statusRow("模式", ble.state.modeName)
            statusRow("传感器", ble.state.imu == "IMUOK" ? "已校准" : (ble.state.imu == "IMUNA" ? "未校准" : "无传感器"))
            statusRow("场景数", String(ble.state.shows))
        }
    }

    private func statusRow(_ k: String, _ v: String) -> some View {
        HStack {
            Text(k).font(.footnote).foregroundColor(.secondary)
            Spacer()
            Text(v).font(.footnote)
        }
        .padding(.vertical, 2)
    }

    // MARK: - 日志卡
    private var logCard: some View {
        card {
            Text("棒子回话").font(.subheadline).foregroundColor(.secondary)
            if ble.logLines.isEmpty {
                Text("暂无消息").font(.footnote).foregroundColor(.secondary)
            } else {
                ForEach(Array(ble.logLines.enumerated().suffix(12).reversed()), id: \.offset) { item in
                    Text(item.element)
                        .font(.system(.caption2, design: .monospaced))
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 1)
                }
            }
        }
    }

    private func card<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            content()
        }
        .padding(14)
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
    }
}

// MARK: - 颜色工具
extension Color {
    init(hexString: String) {
        var s = hexString.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.hasPrefix("#") { s.removeFirst() }
        var v: UInt64 = 0
        Scanner(string: s).scanHexInt64(&v)
        self.init(hex: UInt32(v))
    }
    init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255.0,
                  green: Double((hex >> 8) & 0xFF) / 255.0,
                  blue: Double(hex & 0xFF) / 255.0)
    }
}
