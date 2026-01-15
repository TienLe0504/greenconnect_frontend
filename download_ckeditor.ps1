# Download CKEditor 5 Classic Build files
$outputDir = "d:\Study\DACNTT\ProjectGreenConnect\green_connect - Copy\web\ckeditor5"
$version = "41.4.2"
$baseUrl = "https://cdn.jsdelivr.net/npm/@ckeditor/ckeditor5-build-classic@${version}/build"

# Create output directory if not exists
if (!(Test-Path $outputDir)) {
    New-Item -ItemType Directory -Force -Path $outputDir
}

Write-Host "Downloading CKEditor 5 Classic Build v$version..."
Write-Host "Destination: $outputDir"

# Files to download
$files = @(
    "ckeditor.js",
    "ckeditor.css"
)

foreach ($file in $files) {
    $url = "$baseUrl/$file"
    $outPath = Join-Path $outputDir $file
    
    Write-Host "Downloading: $file"
    try {
        $ProgressPreference = 'SilentlyContinue'
        Invoke-WebRequest -Uri $url -OutFile $outPath -ErrorAction Stop
        $fileSize = (Get-Item $outPath).Length / 1024
        Write-Host "Downloaded: $file ($fileSize KB)"
    } catch {
        Write-Host "Failed to download $file - $_"
    }
}

Write-Host ""
Write-Host "Download complete!"
Write-Host "Files in directory:"
Get-ChildItem -Path $outputDir | Format-Table -AutoSize
