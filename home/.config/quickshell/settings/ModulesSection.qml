// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   M O D U L E S   S E C T I O N                                          │
// │   modules · what they know, wherever they are shown                      │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯

import QtQuick
import QtQuick.Layouts

import "../theme"
import "../services"
import "../components"

// The modules' own settings are shared by bar chips and panels.
SettingsSection {
    id: root

    // Unused: this page has no parts, but `SettingsPanel` sets it on all pages.
    property string tab: ""

    SettingGroup {
        title: Tr.t("Weather")
        note: Tr.t("A city, a postcode or an airport code.")
        hint: Tr.t("Left empty, wttr.in guesses from your connection's IP address, which can be far off. A city, postcode or airport code is more reliable, and the bar uses the same place.")

        // wttr.in answers an unknown place with prose and the widget
        // keeps its last reading, so the error is shown here.
        SettingField {
            label: Tr.t("Location")
            reading: WeatherService.placeUnknown
                ? Tr.t("No such place — the last reading is still showing") : ""
            alarm: WeatherService.placeUnknown
            placeholder: Tr.t("Wherever the request comes from")
            value: SettingsService.weatherPlace
            onEdited: value => SettingsService.set("weatherPlace", value.trim())
        }

        SettingRow {
            label: Tr.t("Units")

            SegmentedControl {
                options: [
                    { id: "m", label: "°C" },
                    { id: "u", label: "°F" }
                ]
                current: SettingsService.weatherUnits
                onSelected: id => SettingsService.set("weatherUnits", id)
            }
        }

        SettingRow {
            visible: breezeProbe.status === Image.Ready
            label: Tr.t("Icons")
            reading: SettingsService.weatherIcons === "colour"
                ? Tr.t("Full-colour pictures of the sky, the same in every palette")
                : Tr.t("Glyphs in the palette's colours")

            SegmentedControl {
                options: [
                    { id: "glyph", label: Tr.t("The theme's") },
                    { id: "colour", label: Tr.t("In colour") }
                ]
                current: SettingsService.weatherIcons
                onSelected: id => SettingsService.set("weatherIcons", id)
            }

            Image {
                id: breezeProbe
                width: 0
                height: 0
                visible: false
                source: `file://${WeatherService.breezeIcons}/weather-clear.svg`
                sourceSize: Qt.size(16, 16)
            }
        }
    }

    SettingGroup {
        title: Tr.t("Media cover")
        note: Tr.t("The picture of what is playing, in the control centre, the island, the media card and the lyrics.")

        SettingRow {
            label: Tr.t("Shape")
            reading: SettingsService.mediaCover === "circle"
                ? Tr.t("A round cover") : Tr.t("A rounded rectangle")

            SegmentedControl {
                options: [
                    { id: "rectangle", label: Tr.t("Rectangle") },
                    { id: "circle", label: Tr.t("Circle") }
                ]
                current: SettingsService.mediaCover
                onSelected: id => SettingsService.set("mediaCover", id)
            }
        }
    }

    SettingGroup {
        title: Tr.t("Media player")
        note: Tr.t("What opens from the media piece, from its chip, the island and the control centre.")
        SettingRow {
            label: Tr.t("Design")
            reading: SettingsService.mediaDesign === "panel"
                ? Tr.t("A wide panel: the cover, the controls and the lyrics side by side")
                : Tr.t("A card under the piece, with the lyrics opening out beside it")
            SegmentedControl {
                options: [
                    { id: "card", label: Tr.t("Card") },
                    { id: "panel", label: Tr.t("Panel") }
                ]
                current: SettingsService.mediaDesign
                onSelected: id => SettingsService.set("mediaDesign", id)
            }
        }
    }

    SettingGroup {
        title: Tr.t("Lyrics")
        note: Tr.t("The words of whatever is playing, wherever they are shown.")
        hint: Tr.t("Looked up on lrclib.net by title and artist, which needs no account. They show in the island's glance and its media card, and on the lock screen when it is set to show them.")

        SettingRow {
            label: Tr.t("Look them up")
            reading: SettingsService.lyrics
                ? Tr.t("The playing track's lyrics are looked up on lrclib.net")
                : Tr.t("No lyrics, and nothing is looked up")

            ToggleSwitch {
                checked: SettingsService.lyrics
                onToggled: checked => SettingsService.set("lyrics", checked)
            }
        }
    }

    SettingGroup {
        title: Tr.t("Captures")
        note: Tr.t("The screenshots, recordings and camera photos the shell saves, named by the time they were taken.")

        SettingRow {
            label: Tr.t("File names")
            reading: SettingsService.captureNames === "time"
                ? "2026-11-08-125800.png" : "2026-11-08-125800_impasto.png"

            SegmentedControl {
                options: [
                    { id: "impasto", label: Tr.t("Time and impasto") },
                    { id: "time", label: Tr.t("Time alone") }
                ]
                current: SettingsService.captureNames
                onSelected: id => SettingsService.set("captureNames", id)
            }
        }
    }

    SettingGroup {
        title: Tr.t("Notes")
        note: Tr.t("A note on the wallpaper is written the same way as one in the panel.")

        SettingRow {
            label: Tr.t("Handwriting")
            reading: SettingsService.notesHandwriting
                ? Tr.t("The signature's script") : Tr.t("The interface face")

            ToggleSwitch {
                checked: SettingsService.notesHandwriting
                onToggled: checked => SettingsService.set("notesHandwriting", checked)
            }
        }
    }
}
