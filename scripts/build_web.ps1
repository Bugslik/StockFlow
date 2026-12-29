# Rebuilds the ready-to-open web version in docs/ (what the README runs).
# Usage, from the project folder:  powershell -File scripts/build_web.ps1

$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')

# The build cache can keep an old list of plugins: a package added since then
# would be missing from the web version. Flutter creates the folder again.
# Files removed from the project would also stay in build/web.
Remove-Item .dart_tool/flutter_build, build/web -Recurse -Force -ErrorAction SilentlyContinue

# --no-web-resources-cdn: CanvasKit (Flutter's renderer) is bundled instead of
# downloaded from Google's CDN, so the app opens fast and works offline.
flutter build web --release --no-web-resources-cdn

if (Test-Path docs) { Remove-Item docs -Recurse -Force }
Copy-Item build/web docs -Recurse

# Not needed to run the app: debug symbols and renderers used only by
# WebAssembly builds or experimental modes.
Get-ChildItem docs -Recurse -Filter *.symbols | Remove-Item
Remove-Item docs/.last_build_id -ErrorAction SilentlyContinue
Get-ChildItem docs/canvaskit -File |
    Where-Object { $_.Name -notlike 'canvaskit.*' } |
    Remove-Item
Remove-Item docs/canvaskit/webparagraph -Recurse -ErrorAction SilentlyContinue

# Relative base, so docs/ works from any folder or sub-path.
(Get-Content docs/index.html -Raw) -replace '<base href="/">', '<base href="./">' |
    Set-Content docs/index.html -NoNewline

Write-Host 'docs/ is ready.'
