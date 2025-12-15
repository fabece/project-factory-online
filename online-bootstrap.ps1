<#
    Project Factory - Online Bootstrap Script

    Intended usage (PowerShell):

    iwr -UseBasicParsing -Headers @{ 'User-Agent' = 'Mozilla/5.0' } `
        'https://your-host/online-bootstrap.ps1' | iex

    This script:
    - Downloads the Project Factory distribution (zip) to a temp folder
    - Unpacks it
    - Runs the Node.js CLI (`src/index.js`)
    - Leaves the generated project in the directory where you ran the command

    IMPORTANT:
    - Always host this script and the zip on a trusted server you control.
    - Review the script before executing it via `| iex`.
#>

param (
    # Optional: where to create the temporary working directory
    [string]$TempRoot = $env:TEMP
)

$ErrorActionPreference = "Stop"

Write-Host ""
Write-Host "========================================"
Write-Host "   PROJECT FACTORY - Online Bootstrap"
Write-Host "========================================"
Write-Host ""

if (-not $TempRoot) {
    $TempRoot = $env:TEMP
}

# Remember the original working directory (where the user ran the command)
$originalLocation = Get-Location

# Git repository URL for Project Factory on GitHub
$repoGitUrl = "https://github.com/fabece/project-factory.git"

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Error "[FATAL] Git is not available in PATH. Please install Git or use a ZIP-based bootstrap."
    return
}

# Create temporary working directory
$workDirName = "project-factory-" + [Guid]::NewGuid().ToString("N")
$workDir = Join-Path $TempRoot $workDirName

New-Item -ItemType Directory -Path $workDir -Force | Out-Null

Write-Host "[INFO] Using temp directory:" $workDir

Write-Host "[INFO] Cloning Project Factory from GitHub..."
git clone --depth 1 $repoGitUrl $workDir | Out-Null

$projectFactoryRoot = $workDir
Write-Host "[INFO] Project Factory root:" $projectFactoryRoot

try {
    # If your distribution needs dependencies, you can uncomment this:
    # if (Test-Path (Join-Path $projectFactoryRoot "package.json")) {
    #     Write-Host "[INFO] Installing dependencies (npm install)..."
    #     Push-Location $projectFactoryRoot
    #     try {
    #         npm install --omit=dev | Out-Null
    #     } finally {
    #         Pop-Location
    #     }
    # }

    if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
        Write-Error "[FATAL] Node.js is not available in PATH. Please install Node.js and try again."
        return
    }

    Write-Host ""
    Write-Host "[INFO] Starting Project Factory wizard..."
    Write-Host ""

    # Run Node in the ORIGINAL directory so the project is created there,
    # but point it to the config.json inside the cloned Project Factory repo.
    $entry = Join-Path $projectFactoryRoot "src\index.js"
    $configPath = Join-Path $projectFactoryRoot "config.json"

    Push-Location $originalLocation
    try {
        & node $entry --config $configPath
    } finally {
        Pop-Location
    }
}
finally {
    Write-Host ""
    Write-Host "[INFO] Cleaning up temporary Project Factory directory..."
    try {
        Remove-Item -Recurse -Force $workDir -ErrorAction SilentlyContinue
    } catch {
        Write-Host "[WARN] Failed to remove temp directory:" $workDir
    }
}

