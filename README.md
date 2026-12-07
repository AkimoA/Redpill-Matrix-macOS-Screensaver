# Redpill 2027 V1

A 3D "Matrix" digital rain screensaver for macOS, rendered with Metal.

[![RedPill-2026-Metal Demo Video](https://img.youtube.com/vi/dM-aSSvJqhg/maxresdefault.jpg)](https://www.youtube.com/watch?v=dM-aSSvJqhg)

![Matrix Digital Rain](https://img.shields.io/badge/Matrix-Digital%20Rain-green?style=for-the-badge)
![macOS](https://img.shields.io/badge/macOS-13.5%2B-blue?style=for-the-badge)
![Architecture](https://img.shields.io/badge/Architecture-arm64%20%7C%20x86__64-orange?style=for-the-badge)

Redpill 2027 V1 continues [AkimoA/redpill-2026-metal](https://github.com/AkimoA/redpill-2026-metal), the Metal port of [AkimoA/RedPill-2025](https://github.com/AkimoA/RedPill-2025), which is a fork of [Jason Short's RedPill2](https://github.com/jasonshortphd/RedPill2). This release adds a color control, fixes crashes and settings problems seen on macOS 27, and builds and releases itself on GitHub.

## What is new since the 2026 Metal release

### Color

- The code color is now changeable. The old **Fog** slider is the **Color** slider (0 to 360 degrees of hue). The default is 120, the classic green, and looks the same as before.
- The old **Enable spoon** checkbox is now **Enable fog** (default on). The fog is linear, so its old slider only ever switched it on or off.
- The "There is no spoon" alert and the About jump on OK are gone.
- Color is applied per cell: brightness is multiplied by the hue's RGB tint, and the whitened leading edge follows the tint.
- New preference keys: `hue` (default 120) and `fogEnabled` (default true). The old `fog` and `spoon` values are ignored.
- The nib is unchanged. The slider range, tooltip and labels, and the checkbox title, are set at runtime in `MatrixPrefsWindow.swift`.

### Fixes

- **Crash after the first frame:** the Metal completion handler was inferred as main actor isolated under Swift 6 and ran on a background thread, which trapped. It is now `@Sendable`.
- **Black screen and no preview:** the Metal layer is now the view's backing layer (layer-backed) instead of a hand-hosted layer, so AppKit keeps its size in sync.
- **Options only opened once:** OK and Cancel now always end the sheet, with a fallback when macOS reports no parent window. `stopAnimation` no longer blocks the main thread waiting for the GPU.

### Name and version

- Bundle name and display name: **Redpill 2027 V1** (`CFBundleName`, `CFBundleDisplayName`).
- Version: `2027 V1` (`MARKETING_VERSION`, `CURRENT_PROJECT_VERSION`), shown in the preferences sheet.
- The build product is still `RedPill.saver`.
- The About button opens https://github.com/AkimoA/Redpill-2027.

## Requirements

- macOS 13.5 or later (project deployment target); tested on macOS 27 on an Apple M2
- Apple Silicon or Intel Mac with Metal support
- Xcode, to build from source

## What changed from the OpenGL version

| OpenGL | Metal |
|--------|-------|
| `NSOpenGLView` (`MatrixOpenGLView`) | `CAMetalLayer` view (`MatrixMetalView`) |
| `glVertexPointer` / `glColorPointer` / `glTexCoordPointer` + `glDrawArrays(GL_QUADS)` | One shared vertex buffer per frame, one draw call (`MatrixStrip.writeQuads`) |
| `glTexImage2D` from `Glyphs.png` | `MTLTexture` (`rgba8Unorm`) |
| `GLKMatrix4MakePerspective` | Perspective matrix in `MatrixRenderer` (45 degree FOV, near 40, far 300) |
| `glBlendFunc(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA)` | Blend state in the render pipeline |
| `GL_MODULATE` texture env | Texture times vertex color in the fragment shader |
| `GL_FOG` (linear, black) | Linear fog in the fragment shader, off when the fog checkbox is cleared |
| OpenGL.framework + bridging header | Metal.framework, no bridging header |

Behavior kept as is:

- Strip spawning, cursor state machine, color cycling and glow
- Cursor motion trails
- Preferences: strips, velocity, depth, cycling, falling, cursor, top start, main screen only (the fog slider and spoon checkbox are now the color slider and fog checkbox, see above)
- Rendering at 30 FPS (`animationTimeInterval`)

Differences:

- Renders at native Retina resolution
- `MatrixView` draws from `animateOneFrame` instead of `draw(_:)`

## Installation

1. Download `Redpill-2027.saver.zip` from [Releases](https://github.com/AkimoA/Redpill-2027/releases) or build it (see below)
2. Unzip it and remove the quarantine flag, because the build is not notarized:

```
xattr -cr RedPill.saver
```

3. Double-click `RedPill.saver` to install, or copy it to:

```
~/Library/Screen Savers/          # current user
/Library/Screen Savers/           # all users
```

4. Open System Settings > Wallpaper > Screen Saver
5. Select **Redpill 2027 V1**

If the old name still shows, run `killall WallpaperAgent` and reopen the pane.

### "Can't be opened" warning

The bundle is only ad-hoc signed. If macOS still blocks it:

1. System Settings > Privacy & Security
2. Scroll to Security and click **Allow Anyway** next to RedPill.saver
3. Select the saver again and click **Open Anyway**

## Building from source

```
git clone https://github.com/AkimoA/Redpill-2027.git
cd Redpill-2027
open RedPill.xcodeproj
```

Or from the terminal:

```
xcodebuild -project RedPill.xcodeproj -scheme RedPill -configuration Release \
  -derivedDataPath build CODE_SIGNING_ALLOWED=NO CODE_SIGN_IDENTITY="" DEVELOPMENT_TEAM="" build
codesign --force --deep --sign - build/Build/Products/Release/RedPill.saver
cp -R build/Build/Products/Release/RedPill.saver ~/Library/Screen\ Savers/
```

Apple Silicon refuses unsigned code, so the `codesign` step is needed when signing is turned off.

If Xcode 26 reports a missing Metal Toolchain, run once:

```
xcodebuild -downloadComponent MetalToolchain
```


## Project layout

| File | Purpose |
|------|---------|
| `MatrixView.swift` | `ScreenSaverView` entry point, preferences, strip spawning, frame loop |
| `MatrixStrip.swift` | One strip of glyphs: animation state, color tint and vertex output |
| `MatrixStripParams.swift` | Animation parameters and the hue to RGB helper |
| `MatrixRenderer.swift` | Metal device state, pipeline, vertex buffers, projection |
| `MatrixShaders.metal` | Vertex and fragment shaders (texture modulate, linear fog) |
| `MatrixMetalView.swift` | Layer-backed `CAMetalLayer` view |
| `MatrixTexture.swift` | Loads `Glyphs.png` into an `MTLTexture` |
| `MatrixPrefsWindow.swift` | Preferences sheet (`Matrix.nib`), runtime relabeling of the color and fog controls |
| `MatrixMacros.swift` | Shared constants |
| `MatrixUtils.swift` | Error logging and the debug trace file |


## Troubleshooting

### Black screen

- Check Privacy & Security for the blocked-screensaver prompt
- Check Console.app for lines starting with `RedPill Error` or `[MATRIX]`
- Read the trace file. Start the saver, then run:

```
find ~/Library/Containers /var/folders -name redpill-debug.log 2>/dev/null -exec tail -30 {} \;
```

- `frame N: ... quads 0` means no strips were drawn; `texture false` means `Glyphs.png` did not load
- Errors such as "Failed to load Metal shader library" mean `MatrixShaders.metal` was not compiled into the bundle; confirm it is in the target's Compile Sources and that `default.metallib` is in `Contents/Resources`

### Loading the saver outside the screensaver engine

A small test program that loads the bundle, creates `MatrixView` and runs a few frames prints errors straight to the terminal and shows a crash with `lldb`. This is how the Swift 6 completion handler crash was found.

### legacyScreenSaver process stays running

`MatrixView` handles `com.apple.screensaver.willstop` with a version-specific exit:

- macOS 14 and later: exit after a 2 second delay
- Older macOS: `stopAnimation()` then `exit(0)`

## License and credits

Free software under the GNU General Public License v3.0 or later. See `LICENSE.html`.

- 2002, 2003 mathew (meta@pobox.com) - original creator
- 2016 px3 (rr@rdsroot.net) - first modernization
- Jason Short - macOS 10.15 compatibility ([RedPill2](https://github.com/jasonshortphd/RedPill2))
- 2025 AkimoA - macOS 26 compatibility and legacyScreenSaver workaround from the Aerial project ([RedPill-2025](https://github.com/AkimoA/RedPill-2025))
- 2026 AkimoA & Claude - macOS 27 compatibility Metal port of the renderer ([RedPill-2026](https://github.com/AkimoA/RedPill-2026-metal))
- 2027 AkimoA & Claude - color (hue) control, fog checkbox, macOS 27 crash and settings fixes
## Links

- This repo: https://github.com/AkimoA/Redpill-2027
- Metal 2026 release: https://github.com/AkimoA/redpill-2026-metal
- OpenGL version: https://github.com/AkimoA/RedPill-2025
- Previous fork: https://github.com/jasonshortphd/RedPill2
- Issues: https://github.com/AkimoA/Redpill-2027/issues
