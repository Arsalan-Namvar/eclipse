import QtQuick
import QtTest
import Quickshell
import Quickshell.Services.UPower
import "services"
import "bar/modules"
import "bar/widgets"
import "settings"
import "theme"

ShellRoot {
    id: root
    property string activated: ""
    Connections {
        target: ModuleService
        function onActivationRequested(id) { root.activated = id }
    }
    FloatingWindow {
        id: window
        visible: true
        implicitWidth: 1050
        implicitHeight: 700
        BarZone {
            id: zone
            x: 30; y: 30
            entries: [{id: "devices", shape: "ring", figure: "on", when: ""}]
        }
        Module {
            id: detail
            y: 100
            moduleId: "devices"
            width: ModuleService.openSize("devices").width
            height: ModuleService.openSize("devices").height
        }
        LayoutEditor { id: editor; y: 450; width: 1000 }
    }
    Timer {
        interval: 120
        running: true
        onTriggered: {
            try {
                test.run()
            } catch (error) {
                console.error(String(error) + "\n" + error.stack)
                Qt.exit(1)
            }
        }
    }
    TestCase {
        id: test
        when: false
        function check(condition, message) { if (!condition) throw new Error(message) }
        function descendants(item) {
            let result = [item]
            for (const child of item.children ?? []) result = result.concat(descendants(child))
            return result
        }
        function bt(changes) {
            return Object.assign({connected: true, batteryAvailable: true, battery: 0,
                name: "Same Mouse", icon: "input-mouse", address: "AA:BB:CC:DD:EE:01"}, changes ?? {})
        }
        function power(changes) {
            return Object.assign({ready: true, isPresent: true, isLaptopBattery: false, powerSupply: false,
                type: UPowerDeviceType.Mouse, state: UPowerDeviceState.Discharging,
                model: "Same Mouse", iconName: "input-mouse", percentage: 0,
                nativePath: "/org/bluez/hci0/dev_AA_BB_CC_DD_EE_02"}, changes ?? {})
        }
        function run() {
            if (Quickshell.env("ECLIPSE_BATTERY_TEST") === "collect") {
                const result = DeviceService.collect([bt(), bt({address: "AA:BB:CC:DD:EE:03", battery: .75})], [
                    power(), power({nativePath: "aa:bb:cc:dd:ee:01"}),
                    power({nativePath: "/receiver/keyboard", model: "Keyboard", state: UPowerDeviceState.Charging, percentage: .4}),
                    power({isLaptopBattery: true}), power({powerSupply: true}), power({ready: false}),
                    power({isPresent: false}), power({type: UPowerDeviceType.Battery}),
                    power({type: UPowerDeviceType.LinePower}), power({state: UPowerDeviceState.Unknown})
                ])
                check(result.length === 4, "Identity deduplication dropped distinct namesakes or retained unavailable devices")
                check(result[0].level === 0 && result[2].level === 0, "Real empty battery disappeared")
                check(result[3].charging && result[3].level === .4, "Charging state lost")
                check(DeviceService.collect([bt({connected: false}), bt({batteryAvailable: false})], []).length === 0,
                    "Disconnected/unreported Bluetooth battery shown")
                check(DeviceService.collect([], [power({state: UPowerDeviceState.Unknown, percentage: .3})]).length === 1,
                    "Available percentage requires a charging state")
                check(DeviceService.collect([bt()], [power({nativePath: "receiver", model: "Same Mouse"})]).length === 2,
                    "Name-only deduplication hides a distinct device")
            } else {
                check(zone.width === 0 && !ModuleService.has("devices"), "Empty capsule visible")
                check(editor.catalogueIds.includes("devices"), "Cannot place battery module")
                check(!editor.leftItems.concat(editor.rightItems).some(item => item.id === "devices"), "Default layout changed")
                DeviceService.devices = [
                    {name: "Mouse", glyph: "M", level: 0, charging: false},
                    {name: "Keyboard", glyph: "K", level: .4, charging: true}
                ]
                wait(60)
                const faces = descendants(zone).filter(item => item.device !== undefined && item.value !== undefined)
                check(faces.length === 2 && faces[0].value === "Mouse 0%", "Device chips lost zero reading")
                check(faces[0].tint === Theme.indicatorBad && faces[0].ring, "Empty battery warning/ring missing")
                mouseClick(faces[0].parent, faces[0].parent.width / 2, faces[0].parent.height / 2)
                check(root.activated === "devices", "Chip does not open shared device detail")
                check(descendants(detail).some(item => item.text === "Charging"), "Charging label absent")
                check(descendants(detail).some(item => item.text === "0%"), "Detail lost empty reading")
                DeviceService.devices = Array.from({length: 9}, (_, index) => ({name: "Device " + index, glyph: "D", level: index / 10, charging: false}))
                wait(50)
                check(detail.height === Theme.cardHeight(6, 0), "Detail height unbounded")
                const scroll = descendants(detail).find(item => item.contentHeight !== undefined && item.contentY !== undefined)
                check(scroll.contentHeight > scroll.height, "Extra devices cannot scroll")
                scroll.contentY = scroll.contentHeight - scroll.height
                wait(25)
                const last = descendants(detail).find(item => item.name === "D  Device 8")
                const position = last.mapToItem(scroll, 0, 0)
                check(position.y >= 0 && position.y + last.height <= scroll.height + 1, "Last device unreachable")
                ModuleService.openId = "devices"
                DeviceService.devices = []
                wait(40)
                check(zone.width === 0 && ModuleService.openId === "", "Last device removal left stale capsule/panel")
            }
            console.log("DEVICE_BATTERIES_PASSED")
            Qt.quit()
        }
    }
}
