# PowerShell script to help install Python and set up the project

Write-Host "=== Python Installation Guide ===" -ForegroundColor Green
Write-Host ""

Write-Host "Python is not installed or not in PATH." -ForegroundColor Yellow
Write-Host ""
Write-Host "Please choose one of the following options:" -ForegroundColor Cyan
Write-Host ""
Write-Host "Option 1: Install from Microsoft Store (Easiest)" -ForegroundColor White
Write-Host "  1. Open Microsoft Store" -ForegroundColor Gray
Write-Host "  2. Search for 'Python 3.12'" -ForegroundColor Gray
Write-Host "  3. Click 'Install'" -ForegroundColor Gray
Write-Host "  4. Wait for installation to complete" -ForegroundColor Gray
Write-Host "  5. Restart PowerShell" -ForegroundColor Gray
Write-Host "  6. Run: python --version" -ForegroundColor Gray
Write-Host ""
Write-Host "Option 2: Install from python.org (Recommended)" -ForegroundColor White
Write-Host "  1. Download from: https://www.python.org/downloads/" -ForegroundColor Gray
Write-Host "  2. Run the installer" -ForegroundColor Gray
Write-Host "  3. ⚠️ IMPORTANT: Check 'Add Python to PATH'" -ForegroundColor Yellow
Write-Host "  4. Click 'Install Now'" -ForegroundColor Gray
Write-Host "  5. Restart PowerShell" -ForegroundColor Gray
Write-Host "  6. Run: python --version" -ForegroundColor Gray
Write-Host ""
Write-Host "Option 3: Check if Python is already installed elsewhere" -ForegroundColor White
Write-Host "  Checking common Python installation paths..." -ForegroundColor Gray
Write-Host ""

# Check common Python installation paths
$pythonPaths = @(
    "C:\Python312\python.exe",
    "C:\Python311\python.exe",
    "C:\Python310\python.exe",
    "C:\Program Files\Python312\python.exe",
    "C:\Program Files\Python311\python.exe",
    "C:\Program Files\Python310\python.exe",
    "$env:LOCALAPPDATA\Programs\Python\Python312\python.exe",
    "$env:LOCALAPPDATA\Programs\Python\Python311\python.exe",
    "$env:LOCALAPPDATA\Programs\Python\Python310\python.exe"
)

$foundPython = $false
foreach ($path in $pythonPaths) {
    if (Test-Path $path) {
        Write-Host "  ✓ Found Python at: $path" -ForegroundColor Green
        Write-Host "  You can use this Python by running:" -ForegroundColor Cyan
        Write-Host "  & '$path' -m pip install -r requirements.txt" -ForegroundColor White
        $foundPython = $true
    }
}

if (-not $foundPython) {
    Write-Host "  ✗ Python not found in common installation paths" -ForegroundColor Red
}

Write-Host ""
Write-Host "After installing Python, run these commands:" -ForegroundColor Yellow
Write-Host "  python -m pip install -r requirements.txt" -ForegroundColor Cyan
Write-Host "  uvicorn app.main:app --reload" -ForegroundColor Cyan
Write-Host ""

# Try to open Python download page in browser
$response = Read-Host "Would you like to open Python download page in browser? (Y/N)"
if ($response -eq "Y" -or $response -eq "y") {
    Start-Process "https://www.python.org/downloads/"
}
