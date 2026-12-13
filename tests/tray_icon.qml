import QtQuick
import Quickshell
import "components"

ShellRoot {
    TrayIcon {
        id: icon
        width: 24
        height: 24
    }
    Timer {
        interval: 30
        repeat: true
        running: true
        property int step: 0
        property int waits: 0
        readonly property var icons: [
            Qt.resolvedUrl("tray-fixture.svg").toString(),
            "image://icon/folder?first",
            "image://icon/audio-volume-high",
            "image://icon/folder?second",
            "image://icon/eclipse-deliberately-missing-icon",
            "image://icon/folder?third",
            "image://icon/audio-volume-high",
            "image://icon/folder?fourth"
        ]
        function images(item) {
            let found = []
            for (const child of item.children) {
                if (child.source !== undefined && child.status !== undefined)
                    found.push(child)
                found = found.concat(images(child))
            }
            return found
        }
        onTriggered: {
            if (waits === 0) {
                icon.icon = icons[step]
                waits++
                return
            }
            const pictures = images(icon)
            if (step !== 4 && !pictures.some(image => image.status === Image.Ready)) {
                if (++waits < 30) return
                console.error("Tray icon failed to recover for", icons[step])
                Qt.exit(1)
                return
            }
            if (++step === icons.length) {
                console.log("TRAY_ICON_PASSED")
                Qt.quit()
            }
            waits = 0
        }
    }
}
