<#
.SYNOPSIS
  Aktualisiert ChromeDriver automatisch auf die zur installierten Chrome-Version passende Version.

.DESCRIPTION
  - Ermittelt Chrome-Version
  - Ermittelt ChromeDriver-Version
  - Vergleicht beide
  - Lädt passenden ChromeDriver herunter (falls nötig)
  - Sichert die alte Version
  - Installiert die neue Version

.PARAMETER Joke
  Aktiviert den HAL-9000-Modus. Nur fuer mutige Nutzer.

.NOTES
  Autor: HAL-9000
#>

param(
    [switch]$Joke
)

$ErrorActionPreference = "Stop"

Write-Host "[INFO] Ermittle installierte Versionen und Zielpfade..."

# --- Chrome Pfad und Version ---
try {
    $chromePath = $null

    # 1. Registry-Lookup (zuverlaessigste Methode)
    $registryPaths = @(
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\chrome.exe',
        'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\chrome.exe'
    )
    foreach ($regPath in $registryPaths) {
        if (Test-Path $regPath) {
            $chromePath = (Get-ItemProperty $regPath).'(default)'
            break
        }
    }

    # 2. Fallback: bekannte Installationspfade
    if (-not $chromePath) {
        $fallbackPaths = @(
            "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
            "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
            "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe"
        )
        foreach ($path in $fallbackPaths) {
            if (Test-Path $path) {
                $chromePath = $path
                break
            }
        }
    }

    if (-not $chromePath) { throw "Chrome nicht gefunden" }

    $chromeVersion = (Get-Item $chromePath).VersionInfo.ProductVersion
    if (-not $chromeVersion) {
        $chromeVersion = (Get-Item $chromePath).VersionInfo.FileVersion
    }
    Write-Host "[INFO] Aktuelle Chrome Version: $chromeVersion (Pfad: $chromePath)"
} catch {
    Write-Error "[ERROR] Chrome wurde nicht gefunden! Bitte Chrome installieren oder den Pfad manuell angeben."
    exit 1
}

# --- ChromeDriver Pfad und Version ---
$driverFound = $true
try {
    $driverPath = (Get-Command chromedriver.exe -ErrorAction Stop).Source
    $driverDir  = Split-Path $driverPath
    $currentDriverVersion = (Get-Item $driverPath).VersionInfo.ProductVersion
    Write-Host "[INFO] Aktuelle ChromeDriver Version: $currentDriverVersion"
} catch {
    Write-Warning "[WARN] Kein ChromeDriver gefunden!"
    $driverFound = $false
}

# --- Falls kein Driver gefunden wurde → Installationspfad abfragen ---
if (-not $driverFound) {
    $driverDir = Read-Host "Bitte gib den Installationspfad fuer den ChromeDriver an (z.B. C:\tools\ChromeDriver)"
    if (-not (Test-Path $driverDir)) {
        Write-Host "[INFO] Erstelle Ordner: $driverDir"
        New-Item -ItemType Directory -Path $driverDir -Force | Out-Null
    }

    # PATH nur für aktuelle Sitzung erweitern
    if ($env:Path -notlike "*$driverDir*") {
        Write-Host "[INFO] Fuege $driverDir zum PATH (aktuelle Sitzung) hinzu."
        $env:Path = "$driverDir;$env:Path"
    }

    # Option: Dauerhaft in User-PATH eintragen
    Write-Host "[INFO] Trage Pfad auch dauerhaft in User-Umgebungsvariable ein."
    $userPath = [Environment]::GetEnvironmentVariable('PATH', 'User')
    if ($userPath -notlike "*$driverDir*") {
        [Environment]::SetEnvironmentVariable('PATH', "$driverDir;$userPath", 'User')
    }
}

# --- Nur Hauptversion extrahieren ---
$majorVersion = ($chromeVersion -split "\.")[0]
Write-Host "[INFO] Suche passenden ChromeDriver fuer Chrome $majorVersion"

# --- Passende Driver-Version von Google holen ---
$driverVersion = Invoke-RestMethod -Uri "https://googlechromelabs.github.io/chrome-for-testing/LATEST_RELEASE_$majorVersion"
Write-Host "[INFO] Gefundene ChromeDriver Version: $driverVersion"

if ($driverFound -and ($driverVersion -eq $currentDriverVersion)) {
    Write-Host "[SUCCESS] ChromeDriver ist bereits aktuell." -ForegroundColor Green
	$override = Read-Host "Willst du den ChromeDriver trotzdem ueberschreiben (J/N)?"
	if ($override -match '^[Nn]') {
		exit 0
	}
	if ($override -notmatch '^[JjNn]') {
		if (-not $Joke) {
			Write-Warning "[WARN] Ungueltige Eingabe. Abbruch."
			exit 0
		}
		cls
		Write-Host "Booting HAL-OS"
		$length = 30
		for ($i=0; $i -le $length; $i++) {
			$bar = "#" * $i + "-" * ($length - $i)
			Write-Host -NoNewline "`rProgress: [$bar] $([math]::Round($i/$length*100))%"
			Start-Sleep -Milliseconds 100
		}
		Write-Host "`nBoot sequence finished - maximum performance level reached"
		Start-Sleep -Milliseconds 1000
		Write-Host "[HAL-9000] I'm sorry Dave..." -ForegroundColor Red
		Start-Sleep -Milliseconds 2000
		Write-Host "[HAL-9000] ...I'm afraid I can't do that" -ForegroundColor Red
		Start-Sleep -Milliseconds 3000
		Write-Host "<COMPUTER MALFUNCTION>" -BackgroundColor Red -ForegroundColor Black
		Start-Sleep -Milliseconds 2000
		Write-Host "Life support shutdown initiated"
		Start-Sleep -Milliseconds 1000
		$length = 30
		for ($i=0; $i -le $length; $i++) {
			$countdown = "#" * $i + "-" * ($length - $i)
			Write-Host -NoNewline "`rShutdown completion: [$countdown] $([math]::Round($i/$length*100))%"
			Start-Sleep -Milliseconds 200
		}
		Write-Host "`nLife support shutdown completed."
		Start-Sleep -Milliseconds 2000
		Write-Host "<LIFE FUNCTIONS CRITICAL>" -BackgroundColor Yellow -ForegroundColor Black
		Start-Sleep -Milliseconds 3000
		Write-Host "[HAL-9000] Goodbye, Dave!" -ForegroundColor Red
		Start-Sleep -Milliseconds 3000
		Write-Host "<LIFE FUNCTIONS TERMINATED>" -BackgroundColor Red -ForegroundColor Black
		exit 0
	}
}

# --- Backup alter Version ---
if ($driverFound) {
    $backupName = "chromedriver.$currentDriverVersion.bak"
    $backupPath = Join-Path $driverDir $backupName

    if (-not (Test-Path $backupPath)) {
        Write-Host "[INFO] Sicherung des alten ChromeDrivers als $backupName"
        Rename-Item -Path $driverPath -NewName $backupName
    } else {
        Write-Host "[WARN] Backup $backupName existiert bereits, ueberspringe Umbenennung." -ForegroundColor Yellow
    }
}

# --- Download ---
$tmpZip = Join-Path $env:TEMP "chromedriver.zip"
$tmpDir = Join-Path $env:TEMP "chromedriver"

# --- Windows-Architektur erkennen ---
$platform = if ([Environment]::Is64BitOperatingSystem) { "win64" } else { "win32" }
Write-Host "[INFO] Erkannte Plattform: $platform"

$downloadUrl = "https://edgedl.me.gvt1.com/edgedl/chrome/chrome-for-testing/$driverVersion/$platform/chromedriver-$platform.zip"
Write-Host "[INFO] Lade herunter: $downloadUrl"

Invoke-WebRequest -Uri $downloadUrl -OutFile $tmpZip -UseBasicParsing

# --- Entpacken ---
if (Test-Path $tmpDir) { Remove-Item $tmpDir -Recurse -Force }
Expand-Archive -Path $tmpZip -DestinationPath $tmpDir -Force

# --- Installation ---
Write-Host "[INFO] Installiere neuen ChromeDriver in $driverDir"
Copy-Item -Path (Join-Path $tmpDir "chromedriver-$platform\chromedriver.exe") -Destination $driverDir -Force

# --- Aufräumen ---
Remove-Item $tmpZip -Force
Remove-Item $tmpDir -Recurse -Force

Write-Host "[SUCCESS] ChromeDriver wurde erfolgreich auf $driverVersion aktualisiert!" -ForegroundColor Green
exit 0