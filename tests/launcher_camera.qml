import QtQuick
import QtQuick.Window
import Quickshell
import "services"
import "bar/island"

ShellRoot {
    property var panel: null
    Window {
        id: stage
        visible: true
        width: LauncherService.panelWidth
        height: LauncherService.panelHeight
    }
    Timer {
        interval: 100
        repeat: true
        running: true
        function expect(condition, message) {
            if (!condition) throw new Error(message)
        }
        onTriggered: {
            if (!SettingsService.arrived || LauncherService.applications.length === 0)
                return
            stop()
            try {
                expect(SettingsService.cameraEnabled === (Quickshell.env("EXPECTED_CAMERA") === "true"), "Camera preference/default changed incorrectly")
                SettingsService.set("launcherResults", 3)
                SettingsService.set("launcherFits", true)
                // This regression isolates application scrolling and empty sizing.
                SettingsService.set("launcherFallbacks", false)
                LauncherService.query = "eclipse scroll fixture"
                expect(LauncherService.results.length === 12, "Matching applications were truncated")
                expect(LauncherService.rows === 3, "Panel grew beyond its row limit")
                const component = Qt.createComponent("bar/island/LauncherPanel.qml")
                expect(component.status === Component.Ready, component.errorString())
                panel = component.createObject(stage.contentItem, {width: stage.width, height: stage.height})
                expect(panel !== null, "Launcher panel could not be created")
                verify.restart()
            } catch (error) {
                console.error(error)
                Qt.exit(1)
            }
        }
    }
    Timer {
        id: verify
        interval: 200
        function expect(condition, message) {
            if (!condition) throw new Error(message)
        }
        onTriggered: {
            try {
                for (let i = 0; i < 11; ++i) panel.move(1)
                expect(panel.view.currentIndex === 11, "Keyboard cannot reach final match")
                expect(panel.results[11].name === "Eclipse Scroll Fixture 11", "Final match is wrong")
                expect(panel.view.contentY > 0, "List did not scroll to final match")
                panel.move(1)
                expect(panel.view.currentIndex === 0, "Keyboard did not wrap after final match")
                panel.move(-1)
                expect(panel.view.currentIndex === 11, "Keyboard did not wrap to final match")
                LauncherService.query = "eclipse scroll fixture 11"
                expect(LauncherService.results.length === 1 && LauncherService.rows === 1, "Single match sizing changed")
                LauncherService.query = "no such eclipse application"
                expect(LauncherService.results.length === 0 && LauncherService.rows === 1, "Empty search sizing changed")
                console.log("LAUNCHER_CAMERA_PASSED")
                Qt.quit()
            } catch (error) {
                console.error(error)
                Qt.exit(1)
            }
        }
    }
}
