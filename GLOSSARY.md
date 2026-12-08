# Eclipse

Eclipse is the owner's personal Impasto-based desktop, inspired by selected Omarchy ideas. This glossary defines the desktop's shared language; feature decisions and acceptance criteria remain in `docs/DESIGN.md`.

## Language

### Desktop surfaces

**Island**:
The desktop's central, expanding interaction surface for glances, the control centre, notifications, and tool panels.

**Bar**:
The desktop strip containing workspace indicators and configured status modules, arranged around or together with the island.

**Glance**:
The island's hover-opened preview, distinct from its click-opened control centre.

**Control centre**:
The island panel providing access to desktop controls and tools.

### Notes and tasks

**Note**:
A saved piece of personal text available through the island's notes tool, distinct from an application window in the scratchpad.

**Task**:
A personal work item on the desktop task board, with a To do, Doing, or Done state and an optional due date; distinct from a repository issue.

**Task board**:
The island tool organizing personal tasks into To do, Doing, and Done lanes.

**Screen-edge note deck**:
A collection of note tabs along a screen edge that expand on hover, distinct from the removed general desktop widget grid.

**Edge audio spectrum**:
An audio-reactive visualization placed along a screen edge, distinct from the removed grid-based spectrum widget.

### Appearance

**Palette**:
The desktop's set of theme colors, separate from its wallpaper and material treatment.

**Wallpaper-derived palette**:
A palette whose colors come from the selected wallpaper.

**Fixed palette**:
A palette selected independently of the wallpaper and unchanged by wallpaper changes.

**Material**:
A visual surface treatment selected as Classic, Glass, or Liquid, separate from the palette's colors.

**Application-window material**:
The shared material treatment for application windows, distinct from the shell's material treatment.

**Quickshell material**:
The material treatment for desktop shell surfaces such as the bar, island, Settings, and shared panels, distinct from application-window material.

### Window organization

**Scratchpad**:
A shared, hideable space for application windows, available from either monitor; distinct from the notes tool and numbered workspaces.
_Avoid_: Scratchpad note, scratchpad editor

**Monitor workspace set**:
A monitor's independent set of numbered workspaces, distinct from the shared scratchpad.
