// Peripheral battery aggregation adapted from Impasto 1ba7c03 (Oussama).
// github.com/andreumassanet/impasto
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.UPower

Singleton {
    id: root

    function glyphFor(kind: string): string {
        if (/mouse/i.test(kind)) return "󰍽"
        if (/keyboard/i.test(kind)) return "󰌌"
        if (/head|ear|audio|buds/i.test(kind)) return "󰋋"
        if (/phone/i.test(kind)) return "󰄜"
        if (/gaming|joystick|controller/i.test(kind)) return "󰊴"
        if (/pen|tablet/i.test(kind)) return "󰏪"
        return "󰂯"
    }

    function addressOf(path: string): string {
        const match = path.match(/(?:^|[^0-9a-f])([0-9a-f]{2}(?:[:_][0-9a-f]{2}){5})(?:$|[^0-9a-f])/i)
        return match ? match[1].replace(/_/g, ":").toLowerCase() : ""
    }

    function collect(bluetooth: var, power: var): var {
        const devices = []
        const addresses = new Set()
        for (const device of bluetooth) {
            if (!device.connected || !device.batteryAvailable)
                continue
            const address = root.addressOf(device.address ?? "")
            if (address) addresses.add(address)
            devices.push({name: device.name || device.address,
                glyph: root.glyphFor((device.icon ?? "") + " " + device.name),
                level: device.battery, charging: false})
        }
        for (const device of power) {
            if (!device.ready || !device.isPresent || device.isLaptopBattery || device.powerSupply
                    || device.type === UPowerDeviceType.LinePower || device.type === UPowerDeviceType.Battery
                    || device.type === UPowerDeviceType.Unknown
                    || (device.state === UPowerDeviceState.Unknown && device.percentage === 0))
                continue
            const address = root.addressOf(device.nativePath)
            if (address && addresses.has(address))
                continue
            devices.push({name: device.model || "Device",
                glyph: root.glyphFor((device.iconName ?? "") + " " + device.model),
                level: device.percentage, charging: device.state === UPowerDeviceState.Charging})
        }
        return devices
    }

    readonly property var devices: root.collect(BluetoothService.connectedDevices, UPower.devices.values)
}
