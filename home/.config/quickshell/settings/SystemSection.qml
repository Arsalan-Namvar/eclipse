// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   S Y S T E M   S E C T I O N                                            │
// │   system · profiles, machine info and reset                              │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯

import QtQuick
import QtQuick.Layouts
import Quickshell

import "../theme"
import "../services"
import "../components"

// Three parts: the profiles, with Reset under them (it resets only the active
// profile); updates and the files changed since the install; and this
// machine: language, hardware and the colophon.
SettingsSection {
    id: root

    property string tab: "profiles"

    // `git describe`: a tag alone on a release, tag-commits-ghash between
    // releases, -dirty with edits. The release is the figure; the rest is
    // its note.
    function describe(text: string): var {
        const found = /^(v[^-]+)(?:-(\d+)-g([0-9a-f]+))?(-dirty)?$/.exec(text)
        if (!found)
            return { name: text, note: [] }
        const bits = []
        if (found[2])
            bits.push(`+${found[2]} · ${found[3]}`)
        if (found[4])
            bits.push(Tr.t("edited"))
        return { name: found[1], note: bits }
    }

    readonly property var release: {
        if (VersionService.packaged)
            return { name: VersionService.packageVersion,
                     note: VersionService.applyPending ? Tr.t("Desktop changes pending") : Tr.t("Arch package") }
        const found = root.describe(VersionService.version)
        return { name: found.name || "—",
                 note: [VersionService.branch].concat(found.note)
                     .filter(bit => bit !== "").join(" · ") }
    }

    // Where the update would leave that figure, written the same way. The
    // checkout's branch joins it when it is not the one the desk came from,
    // because the offer is then from somewhere else than the line above.
    readonly property string destination: {
        if (VersionService.packaged)
            return `main · ${VersionService.target}`
        const found = root.describe(VersionService.target)
        const bits = [found.name].concat(found.note)
        if (VersionService.checkoutBranch !== "" && VersionService.branch !== ""
                && VersionService.checkoutBranch !== VersionService.branch)
            bits.push(VersionService.checkoutBranch)
        return bits.filter(bit => bit !== "").join(" · ")
    }

    readonly property bool updateSource: VersionService.setup !== ""
        && (VersionService.packaged || !VersionService.answered || VersionService.available)

    readonly property string waiting: {
        if (!root.updateSource)
            return ""
        if (VersionService.checking)
            return Tr.t("Checking…")
        if (VersionService.answered) {
            if (VersionService.packaged && !VersionService.available)
                return Tr.t("Installed package revision not available")
            if (!VersionService.packaged && VersionService.upstream === "")
                return Tr.t("No remote to compare with")
        }
        if (VersionService.checkedAt <= 0)
            return Tr.t("Not checked yet")
        if (VersionService.offline)
            return Tr.t("The remote did not answer")
        if (VersionService.packaged && VersionService.target !== "")
            return Tr.t("Official Eclipse revision differs from this package")
        if (VersionService.behind === 0)
            return `${Tr.t("Up to date")} · ${Tr.t("checked at")} `
                + Tr.date(new Date(VersionService.checkedAt),
                                SettingsService.clockFormat)
        // What it would become is the Update row's, below it.
        return `${VersionService.behind} `
            + Tr.t(VersionService.behind === 1 ? "commit waiting" : "commits waiting")
    }

    // One line on the changed files, or that there are none.
    readonly property string changes: {
        const bits = []
        const edited = VersionService.edited.length
        const deleted = VersionService.deleted.length
        if (edited > 0)
            bits.push(`${edited} ${Tr.t(edited === 1 ? "file edited" : "files edited")}`)
        if (deleted > 0)
            bits.push(`${deleted} ${Tr.t(deleted === 1 ? "file deleted" : "files deleted")}`)
        return bits.length > 0 ? bits.join(" · ") : Tr.t("Every file as installed")
    }

    // The edited files past the first few are behind "Show all".
    readonly property int shownEdits: 6
    property bool everyEdit: false

    // Deleted paths by the folder they were in, `{ folder, paths }`.
    readonly property var folders: {
        const by = {}
        for (const path of VersionService.deleted) {
            const cut = path.lastIndexOf("/")
            const folder = cut < 0 ? "" : path.slice(0, cut)
            if (!by[folder])
                by[folder] = []
            by[folder].push(path)
        }
        return Object.keys(by).sort().map(folder => ({ folder: folder, paths: by[folder] }))
    }

    function spell(seconds: int): string {
        const days = Math.floor(seconds / 86400)
        const hours = Math.floor((seconds % 86400) / 3600)
        const minutes = Math.floor((seconds % 3600) / 60)
        if (days > 0)
            return `${days}d ${hours}h`
        if (hours > 0)
            return `${hours}h ${minutes}m`
        return `${minutes}m`
    }

    // ── PROFILES ────────────────────────────────────────────────────────────

    ColumnLayout {
        Layout.fillWidth: true
        visible: root.tab === "profiles"
        spacing: root.spacing

        ProfilesPart {}

        SettingGroup {
            title: Tr.t("Reset")
            note: Tr.t("Only the profile in use. The others are left as they were.")
            hint: Tr.t("Reset returns every setting in this profile to its default, clears the compositor overrides and reloads Hyprland. Machine settings such as screens, name, picture and language are kept, and there is no undo.")

            SettingRow {
                label: Tr.t("Where the settings live")

                Text {
                    text: "~/.local/state/quickshell"
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeLabel
                    color: Theme.textMuted
                }
            }

            SettingRow {
                label: Tr.t("Reset this profile")
                reading: Tr.t("Back to the defaults")

                PillButton {
                    text: Tr.t("Reset")
                    icon: "󰜉"
                    implicitWidth: 92
                    implicitHeight: 30
                    onClicked: {
                        SettingsService.reset()
                        CompositorService.restoreDefaults()
                    }
                }
            }
        }
    }

    // ── THIS MACHINE ────────────────────────────────────────────────────────

    ColumnLayout {
        Layout.fillWidth: true
        visible: root.tab === "machine"
        spacing: root.spacing

        // Strings missing from `Tr.qml` fall back to English.
        SettingGroup {
            title: Tr.t("Language")
            note: Tr.t("The language of Settings and translated shell controls.")
            hint: Tr.t("Text without a translation appears in English. Application and network names and external diagnostics are kept as supplied. Generated theme files remain in English.")

            SettingRow {
                label: Tr.t("Language")

                SegmentedControl {
                    options: Tr.languages
                    current: SettingsService.language
                    onSelected: id => SettingsService.set("language", id)
                }
            }
        }

        SettingGroup {
            title: Tr.t("This machine")

            SettingBlock {
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 14

                    Figure {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        label: Tr.t("PROCESSOR")
                        value: StatsService.cpuModel || "—"
                        note: `${StatsService.cores.length} ${Tr.t("threads")}`
                    }

                    Figure {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        label: Tr.t("MEMORY")
                        value: StatsService.memoryTotal > 0
                            ? `${(StatsService.memoryTotal / 1024 / 1024 / 1024).toFixed(1)} GiB`
                            : "—"
                        note: `${Math.round(StatsService.memoryFraction * 100)}${Tr.t("% in use")}`
                    }

                    Figure {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        label: Tr.t("UPTIME")
                        value: StatsService.uptime > 0 ? root.spell(StatsService.uptime) : "—"
                        note: Tr.t("since boot")
                    }

                    Figure {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        label: Tr.t("VERSION")
                        value: root.release.name
                        note: root.release.note
                    }
                }
            }
        }

        // Colophon: the palette board over the name in the signature face.
        Item {
            Layout.fillWidth: true
            Layout.topMargin: 12
            Layout.bottomMargin: 8
            implicitHeight: colophon.implicitHeight

            Column {
                id: colophon

                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 2

                PaletteBoard {
                    anchors.horizontalCenter: parent.horizontalCenter
                    size: 76
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    topPadding: 6
                    text: "Eclipse"
                    font.family: Theme.fontSignature
                    font.pixelSize: 30
                    color: Theme.text
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Tr.t("A Hyprland shell, and the desk around it")
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeLabel
                    color: Theme.textMuted
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    topPadding: 4
                    text: "github.com/Arsalan-Namvar/eclipse"
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeLabel
                    color: repoMouse.containsMouse ? Theme.accent : Theme.textMuted
                    opacity: repoMouse.containsMouse ? 1 : 0.6

                    Behavior on color { ColorAnimation { duration: Theme.durationFast } }

                    MouseArea {
                        id: repoMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Qt.openUrlExternally(
                            "https://github.com/Arsalan-Namvar/eclipse")
                    }
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Tr.t("Based on Impasto")
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeLabel
                    color: upstreamMouse.containsMouse ? Theme.accent : Theme.textMuted

                    MouseArea {
                        id: upstreamMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Qt.openUrlExternally("https://github.com/andreumassanet/impasto")
                    }
                }
            }
        }
    }

    // ── UPDATES ─────────────────────────────────────────────────────────────

    ColumnLayout {
        Layout.fillWidth: true
        visible: root.tab === "updates"
        spacing: root.spacing

        // The remote is asked when the page opens, and only when the last
        // answer is old enough to be worth another.
        onVisibleChanged: {
            if (!visible)
                return
            VersionService.checkStale()
            VersionService.listFiles()
        }

        SettingGroup {
            title: Tr.t("Updates")
            note: Tr.t("Eclipse itself, not the packages it runs.")
            hint: VersionService.packaged
                ? Tr.t("Update builds the official Eclipse package and applies its tracked desktop files in a terminal. It does not reboot.")
                : Tr.t("Update pulls the checkout Eclipse was installed from and runs the installer again in a terminal, where its questions and your password stay visible.")

            SettingRow {
                label: Tr.t("Check for updates")
                reading: root.waiting
                alarm: VersionService.offline
                locked: !root.updateSource
                reason: Tr.t("No checkout to update from")

                PillButton {
                    text: VersionService.checking ? Tr.t("Checking…") : Tr.t("Check")
                    icon: "󰑐"
                    enabled: !VersionService.checking
                    implicitWidth: 112
                    implicitHeight: 30
                    onClicked: VersionService.check()
                }
            }

            SettingRow {
                visible: VersionService.packaged
                    ? VersionService.applyPending || (!VersionService.checking && VersionService.target !== "")
                    : VersionService.behind > 0
                label: VersionService.applyPending ? Tr.t("Apply desktop changes") : Tr.t("Update")
                reading: VersionService.applyPending ? VersionService.packageVersion
                    : `${Tr.t("To")} ${root.destination}`
                locked: !VersionService.packaged && VersionService.ahead > 0
                reason: Tr.t("Commits of your own are not on the remote")

                PillButton {
                    text: VersionService.applyPending ? Tr.t("Apply") : Tr.t("Update")
                    icon: "󰚰"
                    active: true
                    implicitWidth: 112
                    implicitHeight: 30
                    onClicked: VersionService.update()
                }
            }

            // The commits the update would bring, newest first.
            SettingBlock {
                visible: VersionService.commits.length > 0

                Text {
                    text: Tr.t("WHAT IS WAITING")
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeLabel
                    font.weight: Font.DemiBold
                    font.letterSpacing: 0.6
                    color: Theme.textMuted
                }

                Repeater {
                    model: VersionService.commits

                    RowLayout {
                        id: entry

                        required property var modelData

                        Layout.fillWidth: true
                        spacing: 10

                        Text {
                            text: entry.modelData.hash
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeSmall
                            color: Theme.accent
                        }

                        Text {
                            Layout.fillWidth: true
                            text: entry.modelData.subject
                            elide: Text.ElideRight
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeSmall
                            color: Theme.text
                        }
                    }
                }

                Text {
                    visible: VersionService.behind > VersionService.commits.length
                    text: `+${VersionService.behind - VersionService.commits.length} `
                        + Tr.t("more")
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall
                    color: Theme.textMuted
                }
            }
        }

        // The installed files changed here, each with its way back. Deleted
        // files are gathered by folder: forty wallpapers are one line.
        SettingGroup {
            title: Tr.t("Changed files")
            note: Tr.t("Eclipse's own files, as you left them.")
            hint: Tr.t("Updates leave a file you deleted deleted, and a file you edited as you edited it, with any newer version beside it as .new. Restore puts Eclipse's version back; yours, if there was one, is kept in ~/.local/state/impasto/backups.")

            SettingRow {
                label: Tr.t("Changed files")
                reading: root.changes
                locked: !root.updateSource
                reason: Tr.t("No checkout to restore from")

                PillButton {
                    visible: VersionService.deleted.length > 1
                    text: Tr.t("Restore all")
                    icon: "󰑓"
                    enabled: !VersionService.changing
                    implicitWidth: 112
                    implicitHeight: 30
                    onClicked: VersionService.changeFiles("restore", VersionService.deleted)
                }
            }

            SettingBlock {
                visible: root.folders.length > 0

                Text {
                    text: Tr.t("DELETED")
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeLabel
                    font.weight: Font.DemiBold
                    font.letterSpacing: 0.6
                    color: Theme.textMuted
                }

                Repeater {
                    model: ScriptModel {
                        values: root.folders
                        objectProp: "folder"
                    }

                    RowLayout {
                        id: folder

                        required property var modelData

                        Layout.fillWidth: true
                        spacing: 10

                        Text {
                            Layout.fillWidth: true
                            text: folder.modelData.paths.length === 1
                                ? `~/${folder.modelData.paths[0]}` : `~/${folder.modelData.folder}/`
                            elide: Text.ElideMiddle
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeSmall
                            color: Theme.text
                        }

                        Text {
                            visible: folder.modelData.paths.length > 1
                            text: `${folder.modelData.paths.length} ${Tr.t("files")}`
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeSmall
                            color: Theme.textMuted
                        }

                        PillButton {
                            text: Tr.t("Restore")
                            enabled: !VersionService.changing
                            implicitHeight: 26
                            onClicked: VersionService.changeFiles("restore", folder.modelData.paths)
                        }
                    }
                }
            }

            SettingBlock {
                visible: VersionService.edited.length > 0

                Text {
                    text: Tr.t("EDITED")
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeLabel
                    font.weight: Font.DemiBold
                    font.letterSpacing: 0.6
                    color: Theme.textMuted
                }

                Repeater {
                    model: ScriptModel {
                        values: root.everyEdit ? VersionService.edited
                            : VersionService.edited.slice(0, root.shownEdits)
                        objectProp: "path"
                    }

                    RowLayout {
                        id: file

                        required property var modelData

                        Layout.fillWidth: true
                        spacing: 10

                        Text {
                            Layout.fillWidth: true
                            text: `~/${file.modelData.path}`
                            elide: Text.ElideMiddle
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeSmall
                            color: Theme.text
                        }

                        Text {
                            visible: file.modelData.waiting
                            text: Tr.t("newer version waiting")
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeSmall
                            color: Theme.accent
                        }

                        PillButton {
                            visible: file.modelData.waiting
                            text: Tr.t("Keep mine")
                            enabled: !VersionService.changing
                            implicitHeight: 26
                            onClicked: VersionService.changeFiles("keep", [file.modelData.path])
                        }

                        PillButton {
                            text: file.modelData.waiting ? Tr.t("Use the new one") : Tr.t("Reset")
                            active: file.modelData.waiting
                            enabled: !VersionService.changing
                            implicitHeight: 26
                            onClicked: VersionService.changeFiles("reset", [file.modelData.path])
                        }
                    }
                }

                Text {
                    visible: VersionService.edited.length > root.shownEdits
                    text: root.everyEdit ? Tr.t("Show fewer")
                        : `${Tr.t("Show all")} ${VersionService.edited.length}`
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall
                    color: more.containsMouse ? Theme.accent : Theme.textMuted

                    MouseArea {
                        id: more
                        anchors.fill: parent
                        anchors.margins: -4
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.everyEdit = !root.everyEdit
                    }
                }
            }
        }
    }
}
