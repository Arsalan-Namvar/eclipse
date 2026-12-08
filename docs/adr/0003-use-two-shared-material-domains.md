# Use two shared material domains

Separate per-application material controls were rejected in favour of exactly two domains: application windows and Quickshell surfaces, each offering Classic, Glass, and Liquid. Application windows use a shared compositor-controlled whole-window treatment instead of application-specific background transparency, accepting that their text, images, and video share the window's fading; shell surfaces retain native opaque content over their material.

Fixed media and true-fullscreen exceptions preserve accurate viewing without adding material selectors. Content embedded in an ordinary application window is not independently protected unless the client identifies the entire surface as photo/video; protecting arbitrary embedded regions would require revisiting the whole-window approach.

Notes retain their paper design and authentication/lock surfaces remain opaque. These are intentional exceptions, not additional selectable material domains.

Sources: [two unified material domains](../DESIGN.md#ap-05-two-unified-material-domains--2026-11-02) and [media accuracy exception](../DESIGN.md#media-accuracy-exception--2026-11-02).
