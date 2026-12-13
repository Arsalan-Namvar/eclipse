import QtQuick
import Quickshell
import "services"
import "bar/modules"
import "settings"

ShellRoot {
    id: root

    property int phase: 0
    property int ticks: 0
    property int initialRight: 0

    Window {
        visible: true
        width: 1000
        height: 900

        Module {
            id: detail
            moduleId: "netspeed"
            width: ModuleService.entry("netspeed").width
            height: ModuleService.entry("netspeed").height
        }
        StatsModule { id: oldDetail; x: 450; width: 400; height: 250 }
        LayoutEditor { id: editor; y: 400; width: 1000 }
    }

    function expect(condition, message) {
        if (!condition)
            throw new Error(message)
    }

    function texts(item) {
        let result = typeof item.text === "string" ? [item.text] : []
        for (const child of item.children ?? [])
            result = result.concat(texts(child))
        return result
    }

    function descendants(item) {
        let result = [item]
        for (const child of item.children ?? [])
            result = result.concat(descendants(child))
        return result
    }

    function ingest(network) {
        StatsService.ingest(JSON.stringify({
            cpu: { total: 25, cores: [25], model: "Fixture", load: [1, 2, 3] },
            memory: { total: 4096, used: 1024, swapUsed: 0, swapTotal: 0 },
            disks: [], network: network, temperature: null, uptime: 120
        }))
    }

    Timer {
        interval: 20
        repeat: true
        running: true
        onTriggered: {
            try {
                if (++root.ticks > 300)
                    throw new Error(`Network speed timed out in phase ${root.phase}`)
                if (!StatsService.ready || !SettingsService.arrived)
                    return
                const rendered = texts(detail)
                if (root.phase === 0) {
                    expect(StatsService.networkReceived === 8192 && StatsService.networkSent === 4096,
                           "Sampler stream lost network counters")
                    expect(StatsService.networkInterface === "eth0" && StatsService.networkAddress === "192.0.2.7",
                           "Sampler stream lost route metadata")
                    expect(rendered.includes("↓ 2 KiB/s   ↑ 1 KiB/s"), "Rate did not render")
                    expect(rendered.includes("↓ 8.0 KiB   ↑ 4.0 KiB"), "Current totals did not render")
                    expect(rendered.includes("Since interfaces up") && !rendered.includes("Since boot"), "Misleading total label")
                    expect(rendered.some(text => text.startsWith("All non-loopback interfaces")), "Aggregate scope missing")
                    expect(rendered.includes("eth0") && rendered.includes("192.0.2.7"), "Route did not render")
                    expect(texts(oldDetail).includes("25%"), "Existing stats consumer lost its reading")
                    expect(StatsService.downHistory[0] === 2048 && StatsService.upHistory[0] === 1024,
                           "Network history lost its rates")
                    const graphs = descendants(detail).filter(item => item.values !== undefined && item.maximum !== undefined)
                    expect(graphs.length === 2 && graphs.every(item => item.maximum === 2048), "Rate histories do not share a scale")
                    expect(ModuleService.valueOf("netspeed") === "↓ 2 KiB/s  ↑ 1 KiB/s", "Bar figure lost rates")
                    expect(ModuleService.has("netspeed") && editor.catalogueIds.includes("netspeed"), "Layout editor cannot offer module")
                    expect(!editor.leftItems.concat(editor.rightItems).some(item => item.id === "netspeed"), "Module enabled by default")
                    root.initialRight = editor.rightItems.length
                    editor.heldFrom = "tray"
                    editor.heldItem = { id: "netspeed", shape: "", figure: "", when: "" }
                    editor.overSide = "right"
                    editor.overIndex = root.initialRight
                    editor.commit()
                    ingest({ down: 0, up: 0, received: 10, sent: 20, interface: "eth0", address: "" })
                    root.phase = 1
                } else if (root.phase === 1) {
                    expect(editor.rightItems[root.initialRight].id === "netspeed", "Layout editor dropped placement")
                    expect(rendered.includes("eth0") && rendered.includes("Unavailable"), "Missing IPv4 address misreported")
                    expect(!rendered.includes("Offline"), "Missing IPv4 address claimed offline")
                    expect(rendered.includes("↓ 10 B   ↑ 20 B"), "Reset counters did not render")
                    ingest({ down: 0, up: 0, received: 0, sent: 0, interface: "", address: "" })
                    root.phase = 2
                } else if (root.phase === 2) {
                    expect(rendered.includes("No IPv4 default route") && rendered.includes("Unavailable"), "No IPv4 route misreported")
                    expect(ModuleService.has("netspeed"), "Offline module disappeared")
                    // A reading from the old sampler contract must clear new
                    // metadata without breaking the existing rates or graphs.
                    ingest({ down: 512, up: 256 })
                    root.phase = 3
                } else {
                    expect(StatsService.networkReceived === 0 && StatsService.networkSent === 0
                           && StatsService.networkInterface === "" && StatsService.networkAddress === "",
                           "Old sampler retained stale new metadata")
                    expect(rendered.includes("↓ 512 B/s   ↑ 256 B/s"), "Old sampler rates no longer render")
                    expect(StatsService.downHistory[StatsService.downHistory.length - 1] === 512,
                           "Old sampler lost rate history")
                    console.log("NETWORK_SPEED_PASSED")
                    Qt.quit()
                }
            } catch (error) {
                console.error(error)
                Qt.exit(1)
            }
        }
    }
}
