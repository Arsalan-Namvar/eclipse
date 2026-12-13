// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   A P P E A R A N C E   P A N E L                                        │
// │   animated wallpaper, wallpaper and palette picker                       │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯

import QtQuick
import Quickshell
import QtQuick.Layouts
import Quickshell.Widgets

import "../../theme"
import "../../services"
import "../../components"

// The animated wallpapers, the wallpapers and the palettes, each as a strip
// (`Carousel`): the tile in the middle large, its neighbours stepping away.
// Left and Right slide, Enter applies. Three pages top to bottom: Up and Down
// move between them, the second shortcut opens on the palettes, and the
// chevrons in the footer do it with the pointer. Typing searches names on the
// current wallpaper page; Escape clears the query before the island closes.
//
// The wallpaper directories are rescanned whenever the panel opens, so there
// is no refresh button.
FocusScope {
    id: root

    signal closed()
    signal panelRequested(string panel)

    // `wallpaper` or `palette`: the name the panel was opened under, so the
    // shortcut slides a panel that is already open. `shown` is the page on
    // screen, which can also be `animated`, a page with no name of its own.
    property string page: "wallpaper"
    property string shown: root.page
    onPageChanged: root.shown = root.page
    onShownChanged: {
        search.text = ""
        search.focus = false
        root.forceActiveFocus()
        Qt.callLater(root.settle)
    }

    readonly property var pages: ["animated", "wallpaper", "palette"]
    readonly property int shownIndex: root.pages.indexOf(root.shown)
    readonly property bool onPalette: root.shown === "palette"
    readonly property bool onAnimated: root.shown === "animated"

    readonly property int gap: 12
    readonly property int tileWidth: 160
    readonly property int tileHeight: 100
    readonly property real centreScale: 1.25
    readonly property int daub: 12
    readonly property int loadReach: 8

    readonly property Carousel strip:
        root.onPalette ? palettes : root.onAnimated ? animations : wallpapers

    property string query: ""
    readonly property bool searching: root.query.trim() !== ""
    readonly property bool typing: root.query !== "" && !root.onPalette
    property string folder: ""
    property string animationFolder: ""
    readonly property string currentFolder: root.onAnimated ? root.animationFolder : root.folder
    // Favourites is a flat view across folders, still separated by media
    // page. Turning it off restores the folder rather than resetting it.
    property bool favouritesOnly: false
    readonly property var favouriteWalls: WallpaperService.favourites.filter(entry => !WallpaperService.isMotion(entry.path))
    readonly property var favouriteAnimations: WallpaperService.favourites.filter(entry => WallpaperService.isMotion(entry.path))
    readonly property var wallView: root.favouritesOnly
        ? (root.searching ? root.matching(root.favouriteWalls) : root.favouriteWalls)
        : root.searching && root.shown === "wallpaper"
            ? root.matching(WallpaperService.wallpapers) : root.folderView(WallpaperService.wallpapers, root.folder)
    readonly property var animationView: root.favouritesOnly
        ? (root.searching ? root.matching(root.favouriteAnimations) : root.favouriteAnimations)
        : root.searching && root.onAnimated
            ? root.matching(WallpaperService.animated) : root.folderView(WallpaperService.animated, root.animationFolder)
    readonly property var centredEntry: root.onAnimated ? root.centredAnimation : root.centredWallpaper

    onFavouritesOnlyChanged: Qt.callLater(root.settle)

    function parentFolder(folder: string): string {
        const cut = folder.lastIndexOf("/")
        return cut < 0 ? "" : folder.slice(0, cut)
    }

    function folderView(entries: var, folder: string): var {
        const prefix = folder === "" ? "" : `${folder}/`
        const folders = new Map()
        const files = []
        for (const entry of entries) {
            const own = entry.folder ?? ""
            if (own === folder) {
                files.push(entry)
            } else if (own.startsWith(prefix)) {
                const name = own.slice(prefix.length).split("/")[0]
                if (!folders.has(name))
                    folders.set(name, {kind: "folder", name: name, folder: prefix + name})
            }
        }
        const up = folder === "" ? [] : [{kind: "up", name: "..", folder: root.parentFolder(folder)}]
        return up.concat(Array.from(folders.values()), files)
    }

    function browse(folder: string): void {
        if (root.onAnimated)
            root.animationFolder = folder
        else
            root.folder = folder
        root.strip.goTo(root.strip.count > 1 && folder !== "" ? 1 : 0)
    }

    function enter(entry: var): void {
        if (!entry)
            return
        if (entry.kind)
            root.browse(entry.folder)
        else
            WallpaperService.apply(entry.path)
    }

    readonly property var centredWallpaper: root.wallView[wallpapers.current] ?? null
    readonly property var centredAnimation: root.animationView[animations.current] ?? null
    readonly property var centredPalette: ThemeService.availableThemes[palettes.current] ?? null

    Component.onCompleted: {
        WallpaperService.scan()
        root.forceActiveFocus()
    }

    // Initial values for the strips' `current`, so they open on what is
    // applied instead of sliding there from the first tile. `settle` follows
    // the list when the scan returns a moment after opening.
    readonly property int appliedWallpaper: Math.max(0, root.wallView.findIndex(
        entry => entry.path === WallpaperService.chosen))
    readonly property int appliedAnimation: Math.max(0, root.animationView.findIndex(
        entry => entry.path === WallpaperService.chosen))
    readonly property int activePalette: Math.max(0, ThemeService.availableThemes.findIndex(
        entry => entry.id === ThemeService.activeId))

    function settle(): void {
        wallpapers.goTo(root.appliedWallpaper)
        animations.goTo(root.appliedAnimation)
        palettes.goTo(root.activePalette)
    }

    Connections {
        target: WallpaperService
        // Let the filtered models and their delegate counts catch up first.
        function onWallpapersChanged(): void { Qt.callLater(root.settle) }
        function onAnimatedChanged(): void { Qt.callLater(root.settle) }
        function onChosenChanged(): void { Qt.callLater(root.settle) }
        function onFavouritesChanged(): void { Qt.callLater(root.settle) }
    }

    function apply(): void {
        if (root.onPalette) {
            if (root.centredPalette)
                ThemeService.setTheme(root.centredPalette.id)
        } else if (root.onAnimated) {
            root.enter(root.centredAnimation)
        } else {
            root.enter(root.centredWallpaper)
        }
    }

    // Ordered characters, rewarding adjacent runs and word starts, as in the
    // upstream picker. A negative score means the name does not match.
    function fuzzyScore(name: string, query: string): int {
        const haystack = name.toLowerCase()
        const needle = query.toLowerCase().replace(/\s+/g, "")
        let score = 0
        let from = 0
        let previous = -2
        for (const character of needle) {
            const found = haystack.indexOf(character, from)
            if (found < 0)
                return -1
            score += found === previous + 1 ? 8 : 1
            if (found === 0 || /[\s\-_.]/.test(haystack[found - 1]))
                score += 4
            previous = found
            from = found + 1
        }
        return score * 100 - haystack.indexOf(needle[0] ?? "")
    }

    function matching(entries: var): var {
        return entries
            .map(entry => ({ entry: entry, score: root.fuzzyScore(entry.name, root.query) }))
            .filter(scored => scored.score >= 0)
            .sort((first, second) => second.score - first.score)
            .map(scored => scored.entry)
    }

    // Typing selects the best match but never applies it. Clearing returns to
    // the applied entry after the full models have been restored.
    onQueryChanged: {
        wallpapers.current = 0
        animations.current = 0
        Qt.callLater(() => {
            if (!root.searching)
                root.settle()
        })
    }

    // The page `delta` away, up or down. The two named pages go through the
    // island, so its name follows; the animated one is this panel's own.
    function turn(delta: int): void {
        const index = root.shownIndex + delta
        if (index < 0 || index >= root.pages.length)
            return
        root.shown = root.pages[index]
        if (root.shown !== "animated")
            root.panelRequested(root.shown === "palette" ? "palette" : "appearance")
    }

    // Five daubs, in the board's order: the accent and the four status hues.
    // The adaptive entry shows the current theme until the wallpaper has been
    // read.
    function daubsOf(theme: var): var {
        const colors = theme.adaptive ? ThemeService.dynamicColors : theme.colors
        return colors
            ? [colors.accent, colors.green, colors.yellow, colors.red, colors.blue]
            : [Theme.accent, Theme.green, Theme.yellow, Theme.red, Theme.blue]
    }

    Keys.onLeftPressed: root.strip.step(-1)
    Keys.onRightPressed: root.strip.step(1)
    Keys.onDownPressed: root.turn(1)
    Keys.onUpPressed: root.turn(-1)
    Keys.onReturnPressed: root.apply()
    Keys.onEnterPressed: root.apply()
    Keys.onEscapePressed: event => {
        if (root.typing) {
            search.text = ""
            root.forceActiveFocus()
        } else {
            event.accepted = false
        }
    }
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Home)
            root.strip.goTo(0)
        else if (event.key === Qt.Key_End)
            root.strip.goTo(root.strip.count - 1)
        else if (event.key === Qt.Key_PageUp)
            root.strip.step(-5)
        else if (event.key === Qt.Key_PageDown)
            root.strip.step(5)
        else if (event.key === Qt.Key_Backspace && !root.onPalette && !root.typing
                && !root.favouritesOnly && root.currentFolder !== "")
            root.browse(root.parentFolder(root.currentFolder))
        else if (!root.onPalette && /^[^\x00-\x1f\x7f]+$/.test(event.text)
                && !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))) {
            search.text += event.text
            search.forceActiveFocus()
        } else
            return
        event.accepted = true
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: root.gap

        // ── STRIPS ──────────────────────────────────────────────────────────

        // All three live here, each parked a strip's height per page away
        // from the one shown, so turning the page slides them past each other.
        Item {
            id: pages

            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true

            Carousel {
                id: wallpapers

                width: pages.width
                height: pages.height
                y: (1 - root.shownIndex) * pages.height
                opacity: root.shownIndex === 1 ? 1 : 0
                current: root.appliedWallpaper
                model: root.wallView
                tileWidth: root.tileWidth
                tileHeight: root.tileHeight
                centreScale: root.centreScale
                gap: root.gap
                onActivated: root.apply()

                Behavior on y { NumberAnimation { duration: Theme.durationMorph; easing.type: Theme.easing } }
                Behavior on opacity { NumberAnimation { duration: Theme.durationMorph; easing.type: Theme.easing } }

                delegate: CarouselTile {
                    id: tile

                    readonly property bool applied:
                        !tile.modelData.kind && tile.modelData.path === WallpaperService.chosen

                    ClippingRectangle {
                        anchors.fill: parent
                        contentUnderBorder: true
                        radius: Theme.radiusMedium
                        color: Theme.surfaceIn(QsWindow.window)
                        border.color: tile.centred ? Theme.accent : Theme.borderIn(QsWindow.window)
                        border.width: tile.centred ? 2 : 1

                        Behavior on border.color { ColorAnimation { duration: Theme.durationFast } }

                        // Only tiles near the middle load a picture: decoding
                        // every wallpaper on open leaves the visible ones
                        // black for over a second. Qt caches decoded images,
                        // so stepping back does not read them again.
                        Image {
                            anchors.fill: parent
                            source: !tile.modelData.kind && Math.abs(tile.distance) <= root.loadReach
                                ? `file://${tile.modelData.path}` : ""
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            sourceSize.width: 320
                            sourceSize.height: 200
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: !!tile.modelData.kind
                            text: tile.modelData.kind === "up" ? "←  .." : "▣  " + tile.modelData.name
                            width: parent.width - 16
                            horizontalAlignment: Text.AlignHCenter
                            elide: Text.ElideRight
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeRegular
                            color: Theme.text
                        }

                        AppliedMark { visible: tile.applied }
                        FavouriteMark {
                            visible: !tile.modelData.kind && WallpaperService.isFavourite(tile.modelData.path)
                        }
                    }
                }
            }

            Carousel {
                id: animations

                width: pages.width
                height: pages.height
                y: (0 - root.shownIndex) * pages.height
                opacity: root.onAnimated ? 1 : 0
                current: root.appliedAnimation
                model: root.animationView
                tileWidth: root.tileWidth
                tileHeight: root.tileHeight
                centreScale: root.centreScale
                gap: root.gap
                onActivated: root.apply()

                Behavior on y { NumberAnimation { duration: Theme.durationMorph; easing.type: Theme.easing } }
                Behavior on opacity { NumberAnimation { duration: Theme.durationMorph; easing.type: Theme.easing } }

                // Each tile is the video's poster, the frame it starts from.
                delegate: CarouselTile {
                    id: clip

                    readonly property bool applied:
                        !clip.modelData.kind && clip.modelData.path === WallpaperService.chosen

                    ClippingRectangle {
                        anchors.fill: parent
                        contentUnderBorder: true
                        radius: Theme.radiusMedium
                        color: Theme.surfaceIn(QsWindow.window)
                        border.color: clip.centred ? Theme.accent : Theme.borderIn(QsWindow.window)
                        border.width: clip.centred ? 2 : 1

                        Behavior on border.color { ColorAnimation { duration: Theme.durationFast } }

                        Image {
                            anchors.fill: parent
                            source: !clip.modelData.kind && Math.abs(clip.distance) <= root.loadReach
                                ? `file://${clip.modelData.poster}` : ""
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            sourceSize.width: 320
                            sourceSize.height: 200
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: !!clip.modelData.kind
                            text: clip.modelData.kind === "up" ? "←  .." : "▣  " + clip.modelData.name
                            width: parent.width - 16
                            horizontalAlignment: Text.AlignHCenter
                            elide: Text.ElideRight
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeRegular
                            color: Theme.text
                        }

                        AppliedMark { visible: clip.applied }
                        FavouriteMark {
                            visible: !clip.modelData.kind && WallpaperService.isFavourite(clip.modelData.path)
                        }
                    }
                }
            }

            // With no videos yet, where to put them.
            Text {
                x: (pages.width - width) / 2
                y: animations.y + (pages.height - height) / 2
                width: pages.width - 4 * root.gap
                visible: WallpaperService.animated.length === 0 && !root.typing && !root.favouritesOnly
                opacity: animations.opacity
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                text: Tr.t("No animated wallpapers yet. Videos in ~/.local/share/wallpapers/animated show up here.")
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.textMuted
            }

            Text {
                anchors.centerIn: parent
                visible: !root.onPalette && root.favouritesOnly && root.strip.count === 0
                text: root.searching ? Tr.t("No match") : Tr.t("No favourite wallpapers yet")
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.textMuted
            }

            Carousel {
                id: palettes

                width: pages.width
                height: pages.height
                y: (2 - root.shownIndex) * pages.height
                opacity: root.onPalette ? 1 : 0
                current: root.activePalette
                model: ThemeService.availableThemes
                tileWidth: root.tileWidth
                tileHeight: root.tileHeight
                centreScale: root.centreScale
                gap: root.gap
                onActivated: root.apply()

                Behavior on y { NumberAnimation { duration: Theme.durationMorph; easing.type: Theme.easing } }
                Behavior on opacity { NumberAnimation { duration: Theme.durationMorph; easing.type: Theme.easing } }

                delegate: CarouselTile {
                    id: card

                    readonly property bool applied: card.modelData.id === ThemeService.activeId

                    Rectangle {
                        anchors.fill: parent
                        radius: Theme.radiusMedium
                        color: card.hovered ? Theme.surfaceHoverIn(QsWindow.window) : Theme.surfaceIn(QsWindow.window)
                        border.color: card.centred ? Theme.accent : Theme.borderIn(QsWindow.window)
                        border.width: card.centred ? 2 : 1

                        Behavior on color { ColorAnimation { duration: Theme.durationFast } }
                        Behavior on border.color { ColorAnimation { duration: Theme.durationFast } }

                        Column {
                            anchors.centerIn: parent
                            spacing: 10

                            Row {
                                anchors.horizontalCenter: parent.horizontalCenter
                                spacing: 6

                                Repeater {
                                    model: root.daubsOf(card.modelData)

                                    Rectangle {
                                        required property var modelData

                                        width: root.daub
                                        height: root.daub
                                        radius: width / 2
                                        color: modelData
                                        border.color: Theme.hairline
                                        border.width: 1

                                        Behavior on color { ColorAnimation { duration: Theme.paletteTransition } }
                                    }
                                }
                            }

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: Tr.t(card.modelData.name)
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSizeSmall
                                font.weight: card.centred ? Font.DemiBold : Font.Normal
                                color: card.centred ? Theme.text : Theme.textMuted
                            }
                        }

                        AppliedMark { visible: card.applied }
                    }
                }
            }
        }

        // ── FOOTER ──────────────────────────────────────────────────────────

        RowLayout {
            Layout.fillWidth: true
            spacing: root.gap

            Text {
                Layout.fillWidth: true
                visible: !root.typing
                text: root.onPalette ? Tr.t(root.centredPalette?.badge ?? "")
                    : (root.favouritesOnly || root.currentFolder === "" ? "" : root.currentFolder + " / ")
                        + (root.onAnimated ? (root.centredAnimation?.name ?? "")
                            : (root.centredWallpaper?.name ?? ""))
                elide: Text.ElideRight
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.textMuted
            }

            RowLayout {
                Layout.fillWidth: true
                visible: root.typing
                spacing: 8

                Text {
                    text: "󰍉"
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeSmall
                    color: Theme.accent
                }

                TextInput {
                    id: search

                    Layout.maximumWidth: root.width / 2
                    clip: true
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall
                    font.weight: Font.DemiBold
                    color: Theme.text
                    selectionColor: Theme.accent
                    selectedTextColor: Theme.accentText
                    onTextChanged: {
                        root.query = search.text
                        if (search.text === "") {
                            search.focus = false
                            root.forceActiveFocus()
                        }
                    }
                    Keys.onLeftPressed: root.strip.step(-1)
                    Keys.onRightPressed: root.strip.step(1)
                    Keys.onUpPressed: root.turn(-1)
                    Keys.onDownPressed: root.turn(1)
                    Keys.onReturnPressed: root.apply()
                    Keys.onEnterPressed: root.apply()
                }

                Text {
                    Layout.fillWidth: true
                    text: {
                        const entry = root.onAnimated ? root.centredAnimation : root.centredWallpaper
                        return `·  ${entry ? entry.name : Tr.t("No match")}`
                    }
                    elide: Text.ElideRight
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall
                    color: Theme.textMuted
                }
            }

            Door {
                visible: !root.onPalette && !!root.centredEntry && !root.centredEntry.kind
                glyph: WallpaperService.isFavourite(root.centredEntry?.path ?? "") ? "★" : "☆"
                label: WallpaperService.isFavourite(root.centredEntry?.path ?? "")
                    ? Tr.t("Remove from favourites") : Tr.t("Add to favourites")
                onClicked: WallpaperService.toggleFavourite(root.centredEntry.path)
            }

            Door {
                visible: !root.onPalette
                glyph: root.favouritesOnly ? Tr.t("All wallpapers") : Tr.t("Favourites")
                label: glyph
                onClicked: root.favouritesOnly = !root.favouritesOnly
            }

            // Position in the strip; the tile's mark already shows what is
            // applied.
            Text {
                text: root.strip.count === 0
                    ? (WallpaperService.scanning ? Tr.t("Scanning…") : "")
                    : `${root.strip.current + 1}/${root.strip.count}`
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.textMuted
            }

            // Switch pages with the pointer: up, and down, where there is one.
            Door {
                glyph: "󰅃"
                visible: root.shownIndex > 0
                onClicked: root.turn(-1)
            }

            Door {
                glyph: "󰅀"
                visible: root.shownIndex < root.pages.length - 1
                onClicked: root.turn(1)
            }
        }
    }

    component Door: Text {
        id: door

        property string glyph: ""
        property string label: ""
        signal clicked()
        Accessible.name: door.label
        Accessible.role: Accessible.Button

        text: door.glyph
        font.family: Theme.fontMono
        font.pixelSize: Theme.fontSizeRegular
        color: doorMouse.containsMouse ? Theme.text : Theme.textMuted

        Behavior on color { ColorAnimation { duration: Theme.durationFast } }

        MouseArea {
            id: doorMouse

            anchors.fill: parent
            anchors.margins: -6
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: door.clicked()
        }
    }

    component FavouriteMark: Text {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: 6
        text: "★"
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSizeRegular
        color: Theme.accent
        style: Text.Outline
        styleColor: Theme.surfaceIn(QsWindow.window)
    }

    // The check on what is applied, distinct from the accent ring, which
    // marks the position in the strip.
    component AppliedMark: Rectangle {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 6
        width: 18
        height: 18
        radius: width / 2
        color: Theme.accent

        Text {
            anchors.centerIn: parent
            text: "󰄬"
            font.family: Theme.fontMono
            font.pixelSize: 10
            color: Theme.accentText
        }
    }
}
