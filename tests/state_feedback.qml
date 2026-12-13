import QtQuick
import Quickshell
import "services"
import "bar/island"

ShellRoot {
    id: root
    property var notices: []
    property var caps: []
    IslandState { id: island }
    QtObject { id: micA; property string description: "Microphone A"; property string name: "mic-a" }
    QtObject { id: micB; property string description: "Microphone B"; property string name: "mic-b" }
    QtObject { id: sinkB; property string description: "Output B"; property string name: "out-b" }
    Connections {
        target: OsdService
        function onRequested(icon, label, progress) { root.notices = root.notices.concat([{label:label, progress:progress}]) }
    }
    Connections {
        target: KeyboardService
        function onCapsToggled(enabled) { root.caps = root.caps.concat([enabled]) }
    }
    function expect(ok, message) { if (!ok) throw new Error(message) }
    function last(label) { expect(root.notices[root.notices.length - 1]?.label === label, "Expected " + label + ": " + JSON.stringify(root.notices)) }
    function keyboard(value) {
        KeyboardService.ingest(JSON.stringify({keyboards:[{main:true,name:"fixture",layout:"us",variant:"",active_keymap:"English (US)",capsLock:value}]}))
    }
    Timer {
        interval: 30
        repeat: true
        running: true
        property int ticks: 0
        property int phase: 0
        property int since: 0
        property int count: 0
        function next() { phase++; since = ticks }
        onTriggered: {
            try {
                if (++ticks > 400) throw new Error("State feedback timed out at " + phase)
                if (!SettingsService.arrived || !OsdService.armed || !KeyboardService.available) return
                if (phase === 0) {
                    expect(root.notices.length === 0, "Startup emitted notices")
                    AudioService.source = micA
                    next()
                } else if (phase === 1 && ticks-since > 12) {
                    last("Microphone A")
                    count = root.notices.length
                    AudioService.sourceMuted = true
                    next()
                } else if (phase === 2 && ticks-since > 2) {
                    last("Microphone muted")
                    expect(root.notices.length === count+1, "Mute repeated")
                    count = root.notices.length
                    AudioService.source = micB
                    AudioService.sourceMuted = false
                    next()
                } else if (phase === 3 && ticks-since > 12) {
                    last("Microphone B")
                    expect(root.notices.length === count+1, "Device switch announced a mute transition")
                    AudioService.sink = sinkB
                    next()
                } else if (phase === 4 && ticks-since > 12) {
                    last("Output B")
                    count = root.notices.length
                    NetworkService.wifiEnabled = false
                    BluetoothService.enabled = false
                    next()
                } else if (phase === 5 && ticks-since > 36) {
                    last("Airplane mode on")
                    expect(root.notices.length === count+1, "Airplane mode duplicated radio notices")
                    NetworkService.wifiEnabled = true
                    next()
                } else if (phase === 6 && ticks-since > 36) {
                    last("Wi-Fi on")
                    BluetoothService.enabled = true
                    next()
                } else if (phase === 7 && ticks-since > 36) {
                    last("Bluetooth on")
                    IdleService.keepAwake = true
                    next()
                } else if (phase === 8) {
                    last("Keep awake on")
                    SettingsService.set("nightLight", true)
                    next()
                } else if (phase === 9) {
                    last("Night light on")
                    SettingsService.set("doNotDisturb", true)
                    next()
                } else if (phase === 10) {
                    last("Do not disturb on")
                    count = root.notices.length
                    KeyboardService.capsRequested = true
                    root.keyboard(false)
                    next()
                } else if (phase === 11) {
                    last("Caps Lock is off")
                    expect(root.caps[root.caps.length - 1] === false, "Caps off state lost")
                    LockService.locked = true
                    KeyboardService.capsRequested = true
                    root.keyboard(true)
                    expect(root.notices.length === count+1, "Caps notice escaped lock")
                    LockService.locked = false
                    count = root.notices.length
                    KeyboardService.capsRequested = true
                    root.keyboard(true)
                    expect(root.notices.length === count, "Unchanged Caps state announced")
                    root.keyboard(false)
                    expect(root.notices.length === count, "Refresh announced Caps without a key release")
                    KeyboardService.capsReleased()
                    next()
                } else if (phase === 12 && ticks-since > 8) {
                    last("Caps Lock is on")
                    expect(KeyboardService.capsLock, "Released Caps did not refresh main keyboard")
                    SettingsService.set("osdStyle", "off")
                    island.transientActive = false
                    count = root.notices.length
                    IdleService.keepAwake = false
                    OsdService.requested("", "Hidden volume", 0.4)
                    expect(!island.transientActive, "Off mode showed a level")
                    expect(root.notices.length === count+1, "Off mode emitted state notice")
                    SettingsService.set("osdStyle", "notification")
                    SettingsService.set("doNotDisturb", false)
                    next()
                } else if (phase === 13 && ticks-since > 5) {
                    NotificationService.dismiss()
                    OsdService.announce("", "Transient state check")
                    next()
                } else if (phase === 14 && NotificationService.current?.summary === "Transient state check") {
                    expect(!NotificationService.history.some(entry => entry.summary === "Transient state check"), "State notification entered history")
                    expect(!island.transientActive, "Notification mode also showed OSD")
                    NotificationService.dismiss()
                    OsdService.requested("", "Volume remains on island", 0.4)
                    expect(island.transientActive, "Notification mode hid a level")
                    island.transientActive = false
                    SettingsService.set("doNotDisturb", true)
                    OsdService.announce("", "DND state check")
                    next()
                } else if (phase === 15 && ticks-since > 8) {
                    expect(!NotificationService.active, "DND did not silence state notification")
                    expect(NotificationService.history.length === 0, "State notices left history")
                    SettingsService.set("osdStyle", "island")
                    island.open("controls")
                    OsdService.announce("", "Panel should win")
                    expect(!island.transientActive, "Notice covered open panel")
                    island.close()
                    OsdService.announce("", "Island state check")
                    expect(island.transientActive && island.transientLabel === "Island state check", "Island mode lost notice")
                    console.log("STATE_FEEDBACK_PASSED")
                    Qt.quit()
                }
            } catch (error) { console.error(error); Qt.exit(1) }
        }
    }
}
