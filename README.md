# RetroA-Classic Emu

Ein moderner, touch- und desktopfreundlicher **Commodore Amiga Emulator** auf Basis von **Godot 4** und dem **libretro-PUAE-Core** für **Linux**, **Windows 11** und **Android**.

> **English:** A modern, touch- and desktop-friendly **Commodore Amiga Emulator** built with **Godot 4** and **libretro-PUAE** for **Android**, **Linux**, and **Windows 11** — featuring a full-screen cover launcher, virtual touch gamepad, 75-key Amiga keyboard, WHDLoad (`.lha`) support, and built-in AROS Kickstart fallback.

---

## Features

- **Vollbild-Cover-Launcher:**
  - Automatischer Start in die Spiele-Bibliothek ab dem zweiten Programmstart
  - Automatische Bündelung von Mehr-Disketten-Spielen (`DF0:` bis `DF3:`)
  - Offline-Cover-Cache, automatischer Online-Abruf sowie **manuelle Auswahl eigener lokaler Cover-Bilder**
  - Individuelle Hardware-Profile pro Spiel: **Auto / A500 / A600 / A1200** sowie **Kickstart 1.3 – 3.1**
- **Touch- & Desktop-Steuerung:**
  - Frei verschiebbares virtuelles Touch-Gamepad (automatisch aktiv unter Android)
  - Vollständige virtuelle 75-Tasten-Amiga-Tastatur
  - Fingerfreundliches Wisch-Scrollen und anpassbares HUD
- **Umfangreiche Hardware-Optionen:**
  - Unterstützung für `.adf`, `.adz`, `.dms`, `.ipf`, `.lha` (WHDLoad) und `.hdf`
  - Konfigurierbarer Chip-RAM (**bis 8 MB**), Slow-, Z2- und Z3-Fast-RAM sowie PAL/NTSC-Umschaltung
  - Eingebauter AROS-Kickstart-Fallback für den sofortigen Start ohne Original-ROMs

---
## Screenshots

| Cover-Launcher | Touch-Gamepad & Gameplay | Einstellungen |
| :---: | :---: | :---: |
| ![Launcher](screenshots/launcher.png) | ![Gameplay](screenshots/gameplay.png) | ![Einstellungen](screenshots/settings.png) |

## Installation & Hinweise je Plattform

- **Android (`.apk`):** In den Android-Einstellungen *„Apps aus unbekannten Quellen installieren“* erlauben, die `.apk` installieren und beim ersten Start den Speicherzugriff für deinen Spiele-Ordner freigeben.
- **Linux (`x86_64`):** Das `.zip`-Archiv entpacken und `RetroA-Classic-Emu.x86_64` ausführen (ggf. vorher `chmod +x RetroA-Classic-Emu.x86_64`).
- **Windows 11 (`x64`):** Da die `.exe` nicht kommerziell digital signiert ist, erscheint beim ersten Start der Windows-SmartScreen-Hinweis (*„Der Computer wurde durch Windows geschützt“*). Klicke dort auf **„Weitere Informationen“ -> „Trotzdem ausführen“** – oder setze vor dem Entpacken unter *Rechtsklick auf die `.zip`-Datei -> Eigenschaften* ganz unten den Haken bei **„Zulassen“**.

---

## Einrichtung (Kickstart-ROMs & Spiele)

Aus urheberrechtlichen Gründen enthält dieses Repository **keine Kickstart-ROMs und keine Spiele**.

1. **AROS-Fallback (Sofort startklar für Disketten):** Ohne eigene Kickstart-Dateien nutzt der Emulator automatisch das freie AROS-ROM – damit starten Disketten-Images (`.adf`, `.adz`, `.dms`) sofort.
2. **Original-Kickstart-ROMs (Erforderlich für WHDLoad `.lha` & maximale Kompatibilität):** Nutze einfach den **ROM-Importer im Einstellungsmenü** – er erkennt deine Kickstart-Dateien automatisch per MD5-Hash, benennt sie passend für PUAE um und übernimmt eine vorhandene `rom.key` direkt mit erworbenen Kickstart-Dateien in das `system/`-Verzeichnis (oder nutze den ROM-Importer im Einstellungsmenü):
   - `kick34005.A500` (Kickstart 1.3 – Amiga 500)
   - `kick37175.A500` (Kickstart 2.04 – Amiga 500+)
   - `kick37350.A600` (Kickstart 2.05 – Amiga 600)
   - `kick39106.A1200` (Kickstart 3.0 – Amiga 1200)
   - `kick40068.A1200` (Kickstart 3.1 – Amiga 1200 / WHDLoad)
3. **Spiele-Ordner wählen:** Wähle im Launcher über **„Ordner wählen...“** dein Verzeichnis mit Amiga-Spielen aus.

---

## Verwendete Open-Source-Projekte & Lizenzen

- **Godot Engine 4** – lizenziert unter der [MIT-Lizenz](https://godotengine.org)
- **libretro-PUAE (UAE / WinUAE)** – lizenziert unter der **GNU General Public License v2 (GPLv2)** ([Quellcode](https://github.com/libretro/libretro-uae))
- **libretro-thumbnails** – Community-Cover-Datenbank ([Repository](https://github.com/libretro-thumbnails))

---

## Rechtlicher Hinweis

Dieses Projekt steht in keiner Verbindung zu Cloanto, Hyperion Entertainment oder den Rechteinhabern der Marke „Amiga“. Alle genannten Marken- und Produktnamen sind Eigentum ihrer jeweiligen Inhaber.

