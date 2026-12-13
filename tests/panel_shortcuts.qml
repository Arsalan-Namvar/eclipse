import QtQuick
import QtTest
import Quickshell
import "bar/island"
import "services"

ShellRoot {
    FloatingWindow {
        id: window
        implicitWidth: 800
        implicitHeight: 700
        visible: true
        Loader { id: page; anchors.fill: parent }
        Component { id: wifi; NetworkDetail {} }
        Component { id: sound; SoundDetail {} }
        Component { id: bluetooth; BluetoothDetail {} }
        Component { id: session; SessionPanel {} }
        TestCase {
            id: pointer
            when: false
            function open(component) {
                page.sourceComponent = component
                wait(40)
                page.item.forceActiveFocus()
            }
            function findInput(item) {
                if (typeof item.echoMode !== "undefined" && item.visible) return item
                for (const child of item.children ?? []) {
                    const found = findInput(child)
                    if (found) return found
                }
                return null
            }
            function test_keys() {
                const speaker = {name: "Speaker"}, usb = {name: "USB"}
                AudioService.outputs = [speaker, usb]
                AudioService.inputs = [{name: "Mic"}]
                const mic = AudioService.inputs[0]
                AudioService.source = mic
                open(sound)
                keyClick(Qt.Key_2)
                compare(AudioService.sink, usb)
                compare(AudioService.source, mic)
                compare(AudioService.volume, 42)
                compare(AudioService.muted, false)
                keyClick(Qt.Key_1, Qt.ControlModifier)
                compare(AudioService.sink, usb)
                keyClick(Qt.Key_9)
                compare(AudioService.sink, usb)
                AudioService.outputs = [usb, speaker]
                keyClick(Qt.Key_1)
                compare(AudioService.sink, usb)
                AudioService.outputs = []
                keyClick(Qt.Key_1)
                compare(AudioService.sink, usb)

                BluetoothService.listedDevices = [{name: "A"}, {name: "B"}]
                open(bluetooth)
                keyClick(Qt.Key_2)
                compare(BluetoothService.calls.join(","), "B")
                keyClick(Qt.Key_9)
                keyClick(Qt.Key_1, Qt.ControlModifier)
                BluetoothService.busy = true
                keyClick(Qt.Key_1)
                BluetoothService.busy = false
                BluetoothService.enabled = false
                keyClick(Qt.Key_1)
                BluetoothService.enabled = true
                BluetoothService.listedDevices = []
                keyClick(Qt.Key_1)
                compare(BluetoothService.calls.join(","), "B")

                NetworkService.networks = [
                    {ssid: "Active", active: true, known: true, secure: true, signal: 80},
                    {ssid: "Saved", active: false, known: true, secure: true, signal: 70},
                    {ssid: "Open", active: false, known: false, secure: false, signal: 60},
                    {ssid: "New", active: false, known: false, secure: true, signal: 50}]
                open(wifi)
                keyClick(Qt.Key_1)
                compare(NetworkService.calls[0][0], "disconnect")
                compare(NetworkService.calls[0][1], "Active")
                keyClick(Qt.Key_2)
                compare(NetworkService.calls[1][1], "Saved")
                keyClick(Qt.Key_3)
                compare(NetworkService.calls[2][1], "Open")
                NetworkService.busySsid = "Saved"
                keyClick(Qt.Key_1)
                NetworkService.busySsid = ""
                NetworkService.radioOn = false
                keyClick(Qt.Key_1)
                NetworkService.radioOn = true
                keyClick(Qt.Key_9)
                keyClick(Qt.Key_1, Qt.ControlModifier)
                compare(NetworkService.calls.length, 3)
                keyClick(Qt.Key_4)
                compare(page.item.expanded, "New")
                wait(40)
                const password = findInput(page.item)
                verify(password !== null)
                verify(password.activeFocus)
                keyClick(Qt.Key_1)
                keyClick(Qt.Key_2)
                compare(password.text, "12")
                compare(NetworkService.calls.length, 3)
                keyClick(Qt.Key_Return)
                compare(NetworkService.calls[3][1], "New")
                compare(NetworkService.calls[3][2], "12")
                compare(page.item.expanded, "")
                compare(password.text, "")
                keyClick(Qt.Key_4)
                wait(40)
                keyClick(Qt.Key_3)
                keyClick(Qt.Key_Escape)
                compare(page.item.expanded, "")
                compare(password.text, "")
                keyClick(Qt.Key_2)
                compare(NetworkService.calls[4][1], "Saved")
                NetworkService.networks = []
                keyClick(Qt.Key_1)
                compare(NetworkService.calls.length, 5)

                open(session)
                compare(page.item.selected, 0)
                keyClick(Qt.Key_Tab)
                compare(page.item.selected, 1)
                keyClick(Qt.Key_Backtab)
                compare(page.item.selected, 0)
                keyClick(Qt.Key_Left)
                compare(page.item.selected, 4)
                keyClick(Qt.Key_Right)
                compare(page.item.selected, 0)
                keyClick(Qt.Key_3)
                compare(page.item.armed, "logout")
                compare(SessionService.calls.length, 0)
                keyClick(Qt.Key_4)
                compare(page.item.armed, "reboot")
                compare(SessionService.calls.length, 0)
                keyClick(Qt.Key_Tab)
                compare(page.item.armed, "")
                keyClick(Qt.Key_5)
                compare(page.item.armed, "shutdown")
                keyClick(Qt.Key_Return)
                compare(SessionService.calls.join(","), "shutdown")
                keyClick(Qt.Key_3)
                keyClick(Qt.Key_3)
                compare(SessionService.calls.join(","), "shutdown,logout")
                keyClick(Qt.Key_4)
                wait(3100)
                compare(page.item.armed, "")
                keyClick(Qt.Key_1)
                keyClick(Qt.Key_2)
                compare(SessionService.calls.join(","), "shutdown,logout,lock,suspend")
                keyClick(Qt.Key_9)
                keyClick(Qt.Key_3, Qt.ControlModifier)
                compare(page.item.armed, "")
                console.log("PANEL_SHORTCUTS_PASSED")
            }
            function cleanupTestCase() {}
        }
        Timer {
            interval: 60
            running: true
            onTriggered: {
                try { pointer.test_keys(); Qt.quit() }
                catch (error) { console.error(error, error.stack); Qt.exit(1) }
            }
        }
    }
}
