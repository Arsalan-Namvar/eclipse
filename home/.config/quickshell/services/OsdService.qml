// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   O S D   S E R V I C E                                                  │
// │   turns system changes into one transient island event                   │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯

pragma Singleton

import QtQuick
import Quickshell
import "../theme"

// Every ephemeral system change arrives at the island through one signal.
//
// Volume, brightness and battery all render in the same layer, so adding an
// event later means emitting `requested`, not writing another layer. A bar is
// drawn when `progress` is 0 or more; pass -1 for a message with no level.
Singleton {
    id: root

    signal requested(string icon, string label, real progress)

    readonly property string style: SettingsService.osdStyle

    function showsOnIsland(progress: real): bool {
        return root.style === "island" || (root.style === "notification" && progress >= 0)
    }

    onRequested: (icon, label, progress) => {
        if (root.style === "notification" && progress < 0)
            Quickshell.execDetached(["notify-send", "--app-name=Eclipse",
                "--expire-time=2500", "--hint=boolean:transient:true", "--", label])
    }

    function announce(icon: string, label: string): void {
        if (root.armed && root.style !== "off")
            root.requested(icon, label, -1)
    }

    // Bindings fire once as they initialise. Emitting then would pop an OSD
    // every time the shell starts, so nothing is emitted until this is armed.
    property bool armed: false

    // One frame. Holding a volume key fires dozens of changes and the island
    // would stutter through every one of them.
    readonly property int debounce: 16

    // A device connecting reports its own volume, which is not the user asking
    // to see the volume. Ignore it for as long as the switch takes.
    property bool audioSuppressed: false
    readonly property int suppression: 2000

    readonly property Timer armTimer: Timer {
        interval: 600
        running: true
        onTriggered: {
            root.wasWifi = NetworkService.wifiEnabled
            root.wasBluetooth = BluetoothService.enabled
            root.micSource = AudioService.source
            root.micMuted = AudioService.sourceMuted
            root.armed = true
        }
    }

    readonly property Timer suppressionTimer: Timer {
        interval: root.suppression
        onTriggered: root.audioSuppressed = false
    }

    readonly property Timer volumeTimer: Timer {
        interval: root.debounce
        // Muted keeps the real level, so raising the volume while muted still
        // shows the new value. Skipped while the volume detail is open: its
        // slider already shows it, and the OSD would cover it.
        onTriggered: {
            if (ModuleService.openId === "volume")
                return
            root.requested(AudioService.icon,
                           `${AudioService.volume}%`,
                           AudioService.volume / 100)
        }
    }

    // The screen whose level changed, which is not always the focused one:
    // the backlight also moves on its own.
    property var brightnessDisplay: null

    readonly property Timer brightnessTimer: Timer {
        interval: root.debounce
        // Skipped while the brightness detail is open.
        onTriggered: {
            const display = root.brightnessDisplay
            if (!display || ModuleService.openId === "brightness")
                return
            root.requested(display.icon, `${display.percent}%`, display.percent / 100)
        }
    }

    readonly property Connections audio: Connections {
        target: AudioService
        enabled: root.armed && !root.audioSuppressed
        function onVolumeChanged(): void { root.volumeTimer.restart() }
        function onMutedChanged(): void { root.volumeTimer.restart() }
    }

    // Not on the reading: that also changes when the focus moves to another
    // screen, which is not the user asking to see it.
    readonly property Connections brightness: Connections {
        target: BrightnessService
        enabled: root.armed
        function onAdjusted(display): void {
            root.brightnessDisplay = display
            root.brightnessTimer.restart()
        }
    }

    // Not debounced: plugging in cannot repeat fast enough to need it.
    readonly property Connections battery: Connections {
        target: BatteryService
        enabled: root.armed
        function onChargingChanged(): void {
            root.requested(BatteryService.icon,
                           BatteryService.charging ? Tr.t("Charging") : Tr.t("On battery"),
                           BatteryService.percent / 100)
        }
    }

    // Sample source identity and mute together after bindings settle. A new
    // source's own mute state is not the user muting the previous device.
    property var micSource: null
    property bool micMuted: false
    readonly property Timer microphoneTimer: Timer {
        interval: root.debounce
        onTriggered: {
            if (root.micSource === AudioService.source && AudioService.sourceReady
                && root.micMuted !== AudioService.sourceMuted && !root.audioSuppressed)
                root.announce(AudioService.sourceIcon,
                    AudioService.sourceMuted ? Tr.t("Microphone muted") : Tr.t("Microphone live"))
            root.micSource = AudioService.source
            root.micMuted = AudioService.sourceMuted
        }
    }

    readonly property Connections microphone: Connections {
        target: AudioService
        enabled: root.armed
        function onSourceMutedChanged(): void { root.microphoneTimer.restart() }
        function onSourceChanged(): void {
            root.microphoneTimer.restart()
            if (!AudioService.source || root.audioSuppressed) return
            root.deviceIcon = "󰍬"
            root.deviceLabel = AudioService.source.description || AudioService.source.name
            root.deviceTimer.restart()
        }
        function onSinkChanged(): void {
            if (!AudioService.sink || root.audioSuppressed) return
            root.deviceIcon = "󰓃"
            root.deviceLabel = AudioService.sink.description || AudioService.sink.name
            root.deviceTimer.restart()
        }
    }

    property string deviceIcon: ""
    property string deviceLabel: ""
    readonly property Timer deviceTimer: Timer {
        interval: 300
        onTriggered: root.announce(root.deviceIcon, root.deviceLabel)
    }

    // Coalesce the two radio replies from airplane mode without switching
    // either radio here. External Wi-Fi changes appear on the next NM read.
    property bool wasWifi: false
    property bool wasBluetooth: false
    readonly property Timer radiosTimer: Timer {
        interval: 1000
        onTriggered: {
            const wifi = NetworkService.wifiEnabled
            const bluetooth = BluetoothService.enabled
            const wifiMoved = wifi !== root.wasWifi
            const bluetoothMoved = bluetooth !== root.wasBluetooth
            if (wifiMoved && bluetoothMoved && wifi === bluetooth)
                root.announce(wifi ? "󰀞" : "󰀝", wifi ? Tr.t("Airplane mode off") : Tr.t("Airplane mode on"))
            else {
                if (wifiMoved)
                    root.announce(wifi ? "󰖩" : "󰖪", wifi ? Tr.t("Wi-Fi on") : Tr.t("Wi-Fi off"))
                if (bluetoothMoved)
                    root.announce(bluetooth ? "󰂯" : "󰂲", bluetooth ? Tr.t("Bluetooth on") : Tr.t("Bluetooth off"))
            }
            root.wasWifi = wifi
            root.wasBluetooth = bluetooth
        }
    }
    readonly property Connections radios: Connections {
        target: NetworkService
        enabled: root.armed
        function onWifiEnabledChanged(): void { root.radiosTimer.restart() }
    }
    readonly property Connections bluetooth: Connections {
        target: BluetoothService
        enabled: root.armed
        function onEnabledChanged(): void { root.radiosTimer.restart() }
    }
    readonly property Connections idle: Connections {
        target: IdleService
        function onKeepAwakeChanged(): void {
            root.announce(IdleService.keepAwake ? "󰅶" : "󰾪",
                IdleService.keepAwake ? Tr.t("Keep awake on") : Tr.t("Keep awake off"))
        }
    }
    readonly property Connections focus: Connections {
        target: NotificationService
        function onDoNotDisturbChanged(): void {
            root.announce(NotificationService.doNotDisturb ? "󰂛" : "󰂚",
                NotificationService.doNotDisturb ? Tr.t("Do not disturb on") : Tr.t("Do not disturb off"))
        }
    }
    readonly property Connections nightLight: Connections {
        target: SettingsService
        function onNightLightChanged(): void {
            root.announce(SunsetService.icon,
                SettingsService.nightLight ? Tr.t("Night light on") : Tr.t("Night light off"))
        }
    }
    readonly property Connections keyboard: Connections {
        target: KeyboardService
        function onCapsToggled(enabled: bool): void {
            if (!LockService.locked)
                root.announce(enabled ? "󰪛" : "󰬶", enabled ? Tr.t("Caps Lock is on") : Tr.t("Caps Lock is off"))
        }
    }

    function suppressAudio(): void {
        root.audioSuppressed = true
        root.suppressionTimer.restart()
    }
}
