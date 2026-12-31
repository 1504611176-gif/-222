# TankON iOS port starter (not a finished game)

This is a starter Xcode project scaffold for beginning an iOS port of the supplied Android project.

## Included
- SwiftUI + SpriteKit app shell configured for landscape.
- PNG and audio assets extracted from the supplied Android resource archive.
- `AndroidReference/` contains the three identified Android gameplay source files for porting reference.
- `codemagic.yaml` for a basic unsigned iOS build workflow.

## Important status
This is **not** a completed port and does **not** reproduce gameplay yet. The current scene is only a placeholder. Android Java code that depends on Android Canvas, SurfaceHolder, Activities, Android services, and APIs must be ported/reimplemented in Swift/SpriteKit. The project must be built and tested before claiming a runnable game IPA.

## Build
Open `TankONiOS.xcodeproj` in Xcode, select the `TankONiOS` scheme, set a unique Bundle Identifier, and build for a physical iOS device. For Codemagic, connect this repository and use the included workflow. Signing is intentionally not configured.
