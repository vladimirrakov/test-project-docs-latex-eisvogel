# PowerShell Build Script for Professional Documentation
# File: scripts/build-documentation.ps1

Write-Host "=== Professional Documentation Build Script ===" -ForegroundColor Green
Write-Host "Starting documentation generation process..." -ForegroundColor Yellow

# Define input files in correct order
$inputFiles = @(
    "docs/01-introduction.md",
    "docs/02-pandoc-fundamentals.md",
    "docs/03-markdown-best-practices.md",
    "docs/04-template-configuration.md",
    "docs/05-automation-workflow.md",
    "docs/06-bibliography.md"
)

# Generate timestamp for output file
$timestamp = Get-Date -Format "yyyyMMdd-HHmm"
# Use resolved full path for output to avoid issues with relative paths and separators
$outputFileName = "$timestamp-GUIDE-PROF-DOK-EISVOGEL.pdf"
$outputDir = Join-Path (Get-Location) "output"
$outputFile = Join-Path $outputDir $outputFileName

Write-Host "Input files:" -ForegroundColor Cyan
foreach ($file in $inputFiles) {
    if (Test-Path $file) {
        Write-Host "  ✓ $file" -ForegroundColor Green
    } else {
        Write-Host "  ✗ $file (MISSING!)" -ForegroundColor Red
        exit 1
    }
}

Write-Host "`nChecking template..." -ForegroundColor Cyan
if (Test-Path "templates/eisvogel.latex") {
    Write-Host "  ✓ Eisvogel template found" -ForegroundColor Green
} else {
    Write-Host "  ✗ Eisvogel template missing!" -ForegroundColor Red
    exit 1
}

Write-Host "`nCreating output directory..." -ForegroundColor Cyan
if (!(Test-Path "output")) {
    New-Item -ItemType Directory -Path "output" | Out-Null
    Write-Host "  ✓ Output directory created" -ForegroundColor Green
} else {
    Write-Host "  ✓ Output directory exists" -ForegroundColor Green
}

Write-Host "`nGenerating PDF with Pandoc..." -ForegroundColor Cyan
Write-Host "Output file: $outputFile" -ForegroundColor Yellow

try {
    # Build argument list explicitly to avoid PowerShell parsing quirks
    $args = @()
    $args += "--metadata-file=docs/metadata.yaml"
    $args += $inputFiles
    $args += "--citeproc"
    $args += "--template=templates/eisvogel.latex"
    $args += "--pdf-engine=xelatex"
    $args += "--toc"
    $args += "--toc-depth=3"
    $args += "--number-sections"
    $args += "-V"
    $args += "geometry:margin=2.5cm"
    $args += "-V"
    $args += "fontsize=11pt"
    $args += "-o"
    $args += $outputFile

    # Run pandoc and capture output and errors
    $pandocOutput = & pandoc @args 2>&1
    $exitCode = $LASTEXITCODE

    if ($exitCode -eq 0 -and (Test-Path $outputFile)) {
        $fileSize = (Get-Item $outputFile).Length
        $fileSizeKB = [math]::Round($fileSize / 1024, 2)
        
        Write-Host "`n=== BUILD SUCCESSFUL ===" -ForegroundColor Green
        Write-Host "PDF generated: $outputFile" -ForegroundColor Green
        Write-Host "File size: $fileSizeKB KB" -ForegroundColor Green
        Write-Host "`nOpening PDF..." -ForegroundColor Yellow
        
        # Open the PDF file
        Start-Process $outputFile
        
    } else {
        Write-Host "`n=== BUILD FAILED ===" -ForegroundColor Red
        Write-Host "PDF file was not generated!" -ForegroundColor Red
        if ($pandocOutput) {
            Write-Host "Pandoc output:" -ForegroundColor Red
            $pandocOutput | ForEach-Object { Write-Host $_ -ForegroundColor Red }
        }
        Write-Host "Exit code: $exitCode" -ForegroundColor Red
        exit 1
    }

} catch {
    Write-Host "`n=== BUILD ERROR ===" -ForegroundColor Red
    Write-Host "Exception during PDF generation:" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    if ($pandocOutput) {
        Write-Host "Pandoc output:" -ForegroundColor Red
        $pandocOutput | ForEach-Object { Write-Host $_ -ForegroundColor Red }
    }
    exit 1
}

Write-Host "`n=== DOCUMENTATION BUILD COMPLETE ===" -ForegroundColor Green