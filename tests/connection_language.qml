import QtQuick
import QtTest
import Quickshell
import Quickshell.Bluetooth
import "bar/island"
import "bar/modules"
import "lock"
import "services"
import "theme"
import "capture"
import "components"

import "settings"
ShellRoot {
    FloatingWindow {
        visible: true
        implicitWidth: 1400
        implicitHeight: 850
        NetworkDetail { id: network; x: 10; y: 10; width: 440; height: 800 }
        BluetoothDetail { id: bluetooth; x: 470; y: 10; width: 440; height: 800 }
        SoundDetail { id: sound; x: 930; y: 10; width: 440; height: 800 }
    }
    SystemSection { id: system; tab: "machine"; visible: false; width: 600 }
    TimerModule { id: countdown; visible: false; width: 400; height: 500 }
    LockClock { id: lockClock; visible: false; at: new Date(2026, 0, 7, 12, 34) }
    LockAccount { id: lockAccount; visible: false }
    CaptureBar { id: captureBar; visible: false }
    OmpPanel { id: omp; visible: false; width: 480 }
    SessionPanel { id: sessionPanel; visible: false; width: 600; height: 200 }
    DayPicker { id: dayPicker; visible: false; selected: "2026-01-07" }
    // Edge decks render the same Sticky atom as their peek and drag surfaces.
    Sticky { id: edgeNote; visible: false; width: 300; height: 200; note: ({title: "", text: "", edited: 0}) }
    Sticky { id: userNote; visible: false; width: 300; height: 200; note: ({title: "Start", text: "User text", edited: 0}) }
    readonly property string captureResult: CaptureService.said({to: "text", characters: 12, copied: true})
    readonly property string contextualStart: Tr.tIn("timer", "Start")
    readonly property string missingTranslation: Tr.tIn("missing", "Untranslated phrase")
    TestCase {
        id: test
        when: false
        function find(item, text) {
            if (item.text === text || item.note === text) return item
            for (const child of item.children ?? []) {
                const result = find(child, text)
                if (result) return result
            }
            return null
        }
        function expectText(item, text) {
            verify(find(item, text) !== null, "Missing rendered text: " + text)
        }
        function run() {
            TimerService.cancel()
            LockService.message = "Wrong password"
            expectText(lockAccount, "Wrong password")
            expectText(omp, "No connected sessions")
            expectText(omp, "Launch")
            expectText(captureBar, "Region")
            expectText(captureBar, "Save")
            expectText(dayPicker, "January")
            expectText(edgeNote, "Untitled")
            expectText(userNote, "Start")
            compare(captureResult, "12 characters copied")
            expectText(countdown, "Start")
            expectText(lockClock, "Wednesday, 7 January")
            SettingsService.set("language", "es")
            wait(40)
            expectText(countdown, "Iniciar")
            expectText(lockAccount, "Contraseña incorrecta")
            expectText(omp, "No hay sesiones conectadas")
            expectText(omp, "Abrir")
            expectText(captureBar, "Región")
            expectText(captureBar, "Guardar")
            expectText(dayPicker, "enero")
            expectText(dayPicker, "X")
            expectText(edgeNote, "Sin título")
            expectText(userNote, "Start")
            expectText(userNote, "User text")
            expectText(sessionPanel, "Tab / Mayús+Tab · mover     1–5 · seleccionar     Intro · confirmar")
            compare(captureResult, "12 caracteres copiados")
            compare(CaptureService.said({to: "file", path: "/tmp/Start.png"}), "Start.png")
            compare(OmpService.count(null), "No disponible")
            compare(ControlsService.door("omp").detail, "Sesiones y estado de Oh My Pi")
            compare(Tr.tIn("omp", "disconnected"), "desconectada")
            expectText(countdown, "Pon una cuenta atrás")
            expectText(lockClock, "miércoles, 7 enero")
            compare(contextualStart, "Iniciar")
            compare(Tr.t("Start"), "Principio")
            compare(Tr.tIn("missing", "Start"), "Principio")
            compare(missingTranslation, "Untranslated phrase")
            compare(Tr.initial(new Date(2026, 0, 7)), "X")
            expectText(network, "Red")
            expectText(network, "Actualizar")
            expectText(network, "Activa el Wi-Fi para ver las redes cercanas")
            expectText(network, "1–9 · conectar o desconectar una red Wi-Fi")
            expectText(bluetooth, "Gestionar Bluetooth")
            expectText(bluetooth, "Bluetooth está apagado")
            expectText(bluetooth, "1–9 · conectar o desconectar un dispositivo de la lista")
            expectText(sound, "Sonido")
            expectText(sound, "1–9 · elegir una salida")
            compare(NetworkService.stateLine, "Radio Wi-Fi apagada")
            compare(BluetoothService.summary, Tr.t("Unavailable"))
            compare(BluetoothService.deviceStatus({state: BluetoothDeviceState.Connecting}), "Conectando…")
            compare(BluetoothService.deviceStatus({state: BluetoothDeviceState.Disconnecting}), "Desconectando…")
            compare(BluetoothService.deviceStatus({state: -1, connected: false}), "Emparejado · desconectado")
            compare(BluetoothService.deviceStatus({state: -1, connected: true}), "Conectado")
            expectText(system, "El idioma de Ajustes y de los controles traducidos del shell.")
            SettingsService.set("language", "en")
            wait(40)
            expectText(lockAccount, "Wrong password")
            expectText(omp, "No connected sessions")
            expectText(dayPicker, "January")
            expectText(edgeNote, "Untitled")
            expectText(userNote, "Start")
            compare(captureResult, "12 characters copied")
            compare(OmpService.count(null), "Unavailable")
            expectText(captureBar, "Region")
            expectText(captureBar, "Save")
            compare(ControlsService.door("omp").detail, "Oh My Pi sessions and status")
            LockService.message = ""
            expectText(countdown, "Start")
            expectText(countdown, "Set a countdown")
            expectText(lockClock, "Wednesday, 7 January")
            compare(contextualStart, "Start")
            compare(Tr.initial(new Date(2026, 0, 7)), "W")
            compare(missingTranslation, "Untranslated phrase")
            expectText(network, "Network")
            expectText(network, "Refresh")
            expectText(bluetooth, "Manage Bluetooth")
            expectText(sound, "1–9 · choose an output")
            verify(find(network, "Red") === null, "Network label did not update live")
            compare(NetworkService.stateLine, "Wi-Fi radio off")
            compare(BluetoothService.deviceStatus({state: -1, connected: false}), "Paired · disconnected")
            console.log("CONNECTION_LANGUAGE_PASSED")
            Qt.quit()
        }
    }
    Timer {
        interval: 30; repeat: true; running: true
        onTriggered: {
            if (!SettingsService.arrived) return
            stop()
            try { test.run() }
            catch (error) { console.error(String(error) + "\n" + error.stack); Qt.exit(1) }
        }
    }
}
