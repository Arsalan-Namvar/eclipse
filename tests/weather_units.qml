import QtQuick
import Quickshell
import Quickshell.Io
import "services"
import "bar/island/controls"
import "components"
import "bar/modules"

ShellRoot {
    id: root

    property int phase: 0
    property int ticks: 0
    property int heldId: 0
    property bool rejectHotFahrenheit: false
    property bool rejectHotCelsius: false

    Item {
        width: 420
        height: 280
        WeatherCard { id: card; anchors.fill: parent; rows: 3 }
        WeatherModule { id: detail; x: 430; width: 420; height: 280 }
        ChipFace { id: chip; y: 290; moduleId: "weather" }
        Text {
            id: fallback
            font.pixelSize: 24
            text: WeatherService.glyph
            color: missing.shown ? "transparent" : "white"
            WeatherArt { id: missing; name: "deliberately-missing" }
        }
    }

    FileView {
        id: events
        path: Quickshell.shellPath("weather-events.jsonl")
        blockLoading: true
        blockAllReads: true
    }
    FileView {
        id: release
        path: Quickshell.shellPath("weather-release")
        blockLoading: true
    }

    function expect(condition, message) {
        if (!condition)
            throw new Error(message)
    }

    function started() {
        return events.text().trim().split("\n")
            .filter(line => line !== "")
            .map(line => JSON.parse(line))
            .filter(event => event.status === "started")
    }

    function quiet() {
        return !WeatherService.query.running && WeatherService.unsettled === 0 && !WeatherService.again
    }

    function texts(item) {
        let values = typeof item.text === "string" ? [item.text] : []
        for (const child of item.children ?? [])
            values = values.concat(texts(child))
        return values
    }

    function reading(temperature, feels, low, high, wind) {
        expect(WeatherService.available, "Reading became unavailable")
        expect(WeatherService.temperature === temperature, "Wrong current temperature")
        expect(WeatherService.feelsLike === feels, "Wrong feels-like temperature")
        expect(WeatherService.low === low && WeatherService.high === high, "Wrong low/high temperatures")
        expect(WeatherService.wind === wind, "Wrong wind units")
        expect(WeatherService.hourly[0].temperature === low && WeatherService.hourly[1].temperature === high,
               "Wrong hourly temperatures")
        expect(WeatherService.glyph === "󰖔" && WeatherService.hourly[1].glyph === "󰖨", "Night/day glyph changed")
        expect(WeatherService.icon === "clear-night" && WeatherService.hourly[1].icon === "clear", "Weather image names lost")
        const rendered = texts(card)
        for (const text of [`${temperature}°`, `Clear  ·  feels ${feels}°`, `${high}° / ${low}°`, `${low}°`, `${high}°`])
            expect(rendered.includes(text), `Weather card lost ${text}`)
    }

    function images(item) {
        let result = typeof item.shown === "boolean" && typeof item.name === "string" ? [item] : []
        for (const child of item.children ?? []) result = result.concat(images(child))
        return result
    }

    Connections {
        target: WeatherService
        function onTemperatureChanged() {
            if ((root.rejectHotFahrenheit && WeatherService.temperature === 86)
                    || (root.rejectHotCelsius && WeatherService.temperature === 30)) {
                console.error("Superseded in-flight units were briefly committed")
                Qt.exit(1)
            }
        }
    }

    Timer {
        interval: 20
        repeat: true
        running: true
        onTriggered: {
            try {
                if (++root.ticks > 450)
                    throw new Error(`Weather refresh timed out in phase ${root.phase}`)
                if (!SettingsService.arrived)
                    return
                events.reload()
                const requests = root.started()
                const last = requests[requests.length - 1]
                if (root.phase === 0) {
                    if (!last || !root.quiet()) return
                    root.expect(!WeatherService.available, "First failed query fabricated a reading")
                    root.expect(SettingsService.weatherUnits === "m", "Missing unit preference must be Celsius")
                    // A unit change must refresh even with no visible subscribers.
                    WeatherService.release()
                    WeatherService.release()
                    root.expect(WeatherService.watchers === 0, "Unexpected fixture subscriber")
                    SettingsService.set("weatherPlace", "Fixture City")
                } else if (root.phase === 1) {
                    if (!root.quiet() || WeatherService.place !== "Fixture City") return
                    root.reading(12, 10, 8, 18, 5)
                    SettingsService.set("weatherUnits", "u")
                } else if (root.phase === 2) {
                    if (!root.quiet() || WeatherService.temperature !== 54) return
                    root.reading(54, 50, 46, 64, 3)
                    root.expect(last.units === "u", "Idle refresh omitted Fahrenheit environment")
                    SettingsService.set("weatherPlace", "Held City")
                } else if (root.phase === 3) {
                    if (!last || last.place !== "Held City" || !WeatherService.query.running) return
                    root.expect(last.units === "u", "Held query started with wrong units")
                    root.heldId = last.id
                    root.rejectHotFahrenheit = true
                    // Several edits coalesce to exactly one newest-unit query.
                    SettingsService.set("weatherUnits", "m")
                    SettingsService.set("weatherUnits", "u")
                    SettingsService.set("weatherUnits", "m")
                    release.setText(String(root.heldId))
                } else if (root.phase === 4) {
                    if (!last || last.id <= root.heldId) return
                    root.expect(last.id === root.heldId + 1 && last.units === "m", "Busy edits lost or duplicated latest Celsius query")
                    root.expect(WeatherService.temperature === 54, "Obsolete Fahrenheit response replaced the last reading")
                    root.rejectHotFahrenheit = false
                    root.heldId = last.id
                    root.rejectHotCelsius = true
                    SettingsService.set("weatherUnits", "u")
                    SettingsService.set("weatherUnits", "m")
                    SettingsService.set("weatherUnits", "u")
                    release.setText(String(root.heldId))
                } else if (root.phase === 5) {
                    if (!last || last.id <= root.heldId) return
                    root.expect(last.id === root.heldId + 1 && last.units === "u", "Busy edits lost or duplicated latest Fahrenheit query")
                    root.expect(WeatherService.temperature === 54, "Obsolete Celsius response replaced the last reading")
                    root.rejectHotCelsius = false
                    release.setText(String(last.id))
                } else if (root.phase === 6) {
                    if (!root.quiet() || WeatherService.temperature !== 86) return
                    root.reading(86, 84, 68, 93, 3)
                    SettingsService.set("weatherPlace", "Offline City")
                } else if (root.phase === 7) {
                    if (!root.quiet() || !last || last.place !== "Offline City") return
                    root.reading(86, 84, 68, 93, 3)
                    root.expect(!WeatherService.placeUnknown, "Network failure became unknown place")
                    SettingsService.set("weatherUnits", "m")
                } else if (root.phase === 8) {
                    if (!root.quiet() || last.units !== "m") return
                    root.reading(86, 84, 68, 93, 3)
                    SettingsService.set("weatherPlace", "Unknown City")
                } else if (root.phase === 9) {
                    if (!root.quiet() || !WeatherService.placeUnknown) return
                    root.reading(86, 84, 68, 93, 3)
                    SettingsService.set("weatherPlace", "Fixture City")
                } else if (root.phase === 10) {
                    if (!root.quiet() || WeatherService.temperature !== 12) return
                    root.reading(12, 10, 8, 18, 5)
                    root.expect(!WeatherService.placeUnknown, "Successful refresh retained unknown-place error")
                    root.expect(root.images(card).every(image => !image.shown && String(image.source) === ""), "Glyph mode loaded pictures")
                    SettingsService.set("weatherIcons", "colour")
                } else if (root.phase === 11) {
                    const art = root.images(card).filter(image => image.name !== "")
                    const detailArt = root.images(detail).filter(image => image.name !== "")
                    const chipArt = root.images(chip).filter(image => image.name !== "")
                    if (!art.every(image => image.shown) || !detailArt.every(image => image.shown)
                            || !chipArt.every(image => image.shown) || missing.status !== Image.Error) return
                    root.expect(art.some(image => image.name === "clear-night") && art.some(image => image.name === "clear"), "Current/forecast artwork missing")
                    root.expect(detailArt.some(image => image.name === "clear-night") && chipArt.some(image => image.name === "clear-night"), "Weather detail/chip artwork missing")
                    root.expect(!missing.shown && fallback.color.a === 1, "Missing icon hid fallback glyph")
                    WeatherService.askedUnits = SettingsService.weatherUnits
                    WeatherService.take(JSON.stringify({available: true, place: "Legacy", region: "Fixture",
                        temperature: 12, feelsLike: 10, description: "Clear", glyph: "X", humidity: 40,
                        wind: 5, low: 8, high: 18, hourly: []}))
                } else if (root.phase === 12) {
                    root.expect(WeatherService.icon === "" && root.images(card).every(image => !image.shown), "Legacy report retained stale artwork")
                    SettingsService.set("weatherIcons", "glyph")
                } else if (root.phase === 13) {
                    root.expect(!missing.shown && String(missing.source) === "", "Disabled artwork kept loading")
                    console.log("WEATHER_UNITS_PASSED")
                    Qt.quit()
                }
                root.phase++
            } catch (error) {
                console.error(error)
                Qt.exit(1)
            }
        }
    }
}
