# drvr.ps1

🇩🇪 [Deutsch](#deutsch) | 🇬🇧 [English](#english)

---

## Deutsch

### Beschreibung

`drvr.ps1` ist ein PowerShell-Skript, das den ChromeDriver automatisch auf die zur installierten Chrome-Version passende Version aktualisiert.

### Voraussetzungen

- Windows (32-bit oder 64-bit)
- PowerShell 5.1 oder neuer
- Google Chrome ≥ 115 installiert
- Internetverbindung

### Verwendung

```powershell
.\drvr.ps1
```

Mit HAL-9000-Modus:

```powershell
.\drvr.ps1 -Joke
```

> **Hinweis:** Die Ausführung von Skripten muss in PowerShell ggf. erlaubt werden:
> ```powershell
> Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
> ```

### Was das Skript tut

1. **Chrome-Version ermitteln** — über Registry-Lookup, mit Fallback auf bekannte Installationspfade
2. **ChromeDriver-Version prüfen** — sucht `chromedriver.exe` im PATH
3. **Passenden ChromeDriver herunterladen** — von der offiziellen Google-API, passend zur Chrome-Hauptversion und Windows-Architektur (win32/win64)
4. **Alte Version sichern** — Backup als `chromedriver.<version>.bak`
5. **Neuen ChromeDriver installieren** — in das Verzeichnis des bisherigen Drivers
6. **PATH aktualisieren** — falls kein Driver vorhanden war, wird der gewählte Pfad dauerhaft in den User-PATH eingetragen

### Parameter

| Parameter | Typ    | Beschreibung                                      |
|-----------|--------|---------------------------------------------------|
| `-Joke`   | Switch | Aktiviert den HAL-9000-Modus bei ungültiger Eingabe |

---

## English

### Description

`drvr.ps1` is a PowerShell script that automatically updates ChromeDriver to the version matching the installed Chrome version.

### Requirements

- Windows (32-bit or 64-bit)
- PowerShell 5.1 or newer
- Google Chrome ≥ 115 installed
- Internet connection

### Usage

```powershell
.\drvr.ps1
```

With HAL-9000 mode:

```powershell
.\drvr.ps1 -Joke
```

> **Note:** Script execution may need to be enabled in PowerShell first:
> ```powershell
> Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
> ```

### What the script does

1. **Detect Chrome version** — via registry lookup, with fallback to known installation paths
2. **Check ChromeDriver version** — searches for `chromedriver.exe` in PATH
3. **Download matching ChromeDriver** — from the official Google API, matching Chrome's major version and Windows architecture (win32/win64)
4. **Back up old version** — saves backup as `chromedriver.<version>.bak`
5. **Install new ChromeDriver** — into the directory of the existing driver
6. **Update PATH** — if no driver was found, the chosen directory is permanently added to the user PATH

### Parameters

| Parameter | Type   | Description                                        |
|-----------|--------|----------------------------------------------------|
| `-Joke`   | Switch | Enables HAL-9000 mode on unexpected input          |
