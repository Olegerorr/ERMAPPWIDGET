# Erm Ztudio Widget App

A SwiftUI + WidgetKit starter project for designing home-screen widgets and sharing designs by code.

## Features
- Visual editor for widget title, text, colors, background style, font size, and widget size.
- Photo backgrounds selected from Photos.
- Clock, date, custom text, calendar-style date, and weather widget content.
- Share/import a portable configuration code (`ERMZ1-...`).
- WidgetKit extension reads the same configuration from an App Group container.
- Weather is fetched from Open-Meteo (no API key required); the sample uses a configurable city name and geocoding lookup.

## Important iOS limitation
iOS does not let an app silently install another user's widget or run arbitrary code inside a widget. The code shares a safe JSON design configuration. After importing it, the user can add the app's widget through the normal iOS Home Screen widget gallery. Widget refresh timing is controlled by iOS.

## Open in Xcode
1. Unzip this archive on a Mac with Xcode installed.
2. Open `ErmZtudioWidgetApp.xcodeproj`.
3. Select the `ErmZtudioWidgetApp` scheme and a signing team under **Signing & Capabilities**.
4. Ensure both targets use the same App Group identifier: `group.com.ermztudio.widget`. If you change it, update `Shared/WidgetConfigStore.swift` and the App Group capability for both targets.
5. Build and run on an iPhone simulator or device.
6. To add the widget: long-press the Home Screen → `+` → search **Erm Ztudio Widget** → choose a size → Add Widget.

## Photo backgrounds
The app stores a selected photo as a JPEG in the shared App Group container so the widget extension can access it. The widget uses a placeholder when no photo has been selected.

## Weather
Weather lookup uses Open-Meteo's public geocoding and forecast endpoints. Internet access is required. The current implementation uses the configured city (default: Chișinău) and does not request precise location permission.

## Sharing
- Tap **Export code** to create a shareable code.
- Send the code to another user.
- They open the app, paste it into **Import code**, and tap **Import**.
- The imported design is saved locally; it does not install a widget automatically.

## Project layout
- `App/` — app entry point and editor UI.
- `Shared/` — shared model, persistence, photo storage, and weather client.
- `WidgetExtension/` — WidgetKit timeline provider and widget view.
- `ErmZtudioWidgetApp.xcodeproj/` — Xcode project.

This is a source project, not a prebuilt IPA. An Apple signing team and Xcode on macOS are required to install it on a real iPhone.

## Build check on Codemagic from Windows
The archive includes `codemagic.yaml` for an unsigned iOS Simulator compile check. Upload the **contents** of this project to the root of your GitHub repository (so `codemagic.yaml` and `ErmZtudioWidgetApp.xcodeproj` are at the repository root), commit and push, then click **Check for configuration files** in Codemagic. Choose `ios-unsigned-check` and start a build. This verifies compilation but does not produce an installable iPhone IPA. Creating a signed IPA requires Apple signing credentials and a separate signed workflow.


## Create an unsigned device IPA for KSign

The `ios-unsigned-ipa` Codemagic workflow archives for `generic/platform=iOS` (a physical iPhone/iPad target), not the iOS Simulator, then packages the app and its WidgetKit extension into `ErmZtudioWidgetApp-unsigned.ipa`. Download that artifact from a successful Codemagic build and import it into KSign for signing.

This workflow intentionally disables Apple code signing; it does not include a provisioning profile or signed entitlements. When signing in KSign, ensure the App Group entitlement `group.com.ermztudio.widget` is enabled and available to the signing identity/profile for both the app and widget extension, otherwise sharing widget configuration/photos may not work. The bundle IDs are `com.ermztudio.widgetapp` and `com.ermztudio.widgetapp.widget`. The workflow has been configured here but must run on Codemagic's macOS/Xcode worker to compile the actual device IPA.
