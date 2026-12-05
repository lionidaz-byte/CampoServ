# Genera scaffolding Android, aplica permisos + minSdk=29 y conserva lib/.
# Uso: desde mobile/  →  .\setup_android.ps1

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
	Write-Error "Flutter no está instalado o no está en PATH. Instálalo desde https://docs.flutter.dev/get-started/install/windows"
}

Write-Host "==> flutter create (android)..."
flutter create . --platforms=android --org com.camposerv --project-name campo_serv

Write-Host "==> flutter pub get..."
flutter pub get

# --- AndroidManifest: permisos ---
$manifestPath = Join-Path $PSScriptRoot "android\app\src\main\AndroidManifest.xml"
if (Test-Path $manifestPath) {
	$manifest = Get-Content $manifestPath -Raw
	$perms = @(
		'android.permission.INTERNET',
		'android.permission.ACCESS_FINE_LOCATION',
		'android.permission.ACCESS_COARSE_LOCATION',
		'android.permission.CAMERA'
	)
	foreach ($p in $perms) {
		$needle = "android:name=`"$p`""
		if ($manifest -notmatch [regex]::Escape($needle)) {
			$insert = "    <uses-permission android:name=`"$p`"/>`r`n"
			$manifest = $manifest -replace '(<manifest[^>]*>)', "`$1`r`n$insert"
			Write-Host "  + permiso $p"
		}
	}
	Set-Content -Path $manifestPath -Value $manifest -NoNewline
} else {
	Write-Warning "No se encontró AndroidManifest.xml"
}

# --- minSdk = 29 ---
$gradleKts = Join-Path $PSScriptRoot "android\app\build.gradle.kts"
$gradleGroovy = Join-Path $PSScriptRoot "android\app\build.gradle"
$gradleFile = if (Test-Path $gradleKts) { $gradleKts } elseif (Test-Path $gradleGroovy) { $gradleGroovy } else { $null }

if ($gradleFile) {
	$g = Get-Content $gradleFile -Raw
	if ($g -match 'minSdk\s*=') {
		$g = $g -replace 'minSdk\s*=\s*\d+', 'minSdk = 29'
	} elseif ($g -match 'minSdkVersion') {
		$g = $g -replace 'minSdkVersion\s+\d+', 'minSdkVersion 29'
	} elseif ($g -match 'defaultConfig\s*\{') {
		$g = $g -replace '(defaultConfig\s*\{)', "`$1`r`n        minSdk = 29"
	}
	Set-Content -Path $gradleFile -Value $g -NoNewline
	Write-Host "  + minSdk = 29 en $(Split-Path $gradleFile -Leaf)"
} else {
	Write-Warning "No se encontró build.gradle(.kts); configura minSdk=29 a mano."
}

Write-Host ""
Write-Host "Listo. Build de release:"
Write-Host '  flutter build apk --release --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...'
Write-Host ""
Write-Host "Debug:"
Write-Host '  flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...'
