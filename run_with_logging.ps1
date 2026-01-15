# Script để chạy app và log các lỗi
# Chạy: .\run_with_logging.ps1

Write-Host "🚀 Starting Green Connect with Error Logging..." -ForegroundColor Green
Write-Host ""

# Tạo thư mục logs nếu chưa có
$logsDir = "logs"
if (-not (Test-Path $logsDir)) {
    New-Item -ItemType Directory -Path $logsDir | Out-Null
    Write-Host "📁 Created logs directory" -ForegroundColor Yellow
}

# Tạo file log với timestamp
$timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
$logFile = "$logsDir\app_log_$timestamp.txt"

Write-Host "📝 Log file: $logFile" -ForegroundColor Cyan
Write-Host ""

# Chạy flutter và ghi log
Write-Host "▶️  Running flutter..." -ForegroundColor Green
flutter run 2>&1 | Tee-Object -FilePath $logFile

Write-Host ""
Write-Host "✅ App stopped. Analyzing errors..." -ForegroundColor Yellow
Write-Host ""

# Phân tích lỗi từ log file
Write-Host "📊 ERROR ANALYSIS" -ForegroundColor Cyan
Write-Host "=" * 60

# Đếm các loại lỗi
$content = Get-Content $logFile -Raw

$textLayoutErrors = ([regex]::Matches($content, "Text layout not available")).Count
$mouseTrackerErrors = ([regex]::Matches($content, "mouse_tracker\.dart")).Count
$objectErrors = ([regex]::Matches($content, "object\.dart:2518")).Count
$leadingWidgetErrors = ([regex]::Matches($content, "Leading widget consumes")).Count
$boxErrors = ([regex]::Matches($content, "box\.dart:2251")).Count
$sliverErrors = ([regex]::Matches($content, "sliver_multi_box_adaptor")).Count
$nullErrors = ([regex]::Matches($content, "Unexpected null value")).Count
$providerErrors = ([regex]::Matches($content, "ProviderNotFoundException")).Count

# Tạo báo cáo
$report = @"

ERROR SUMMARY
Generated: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")
Log File: $logFile
================================================================

| Error Type                          | Count |
|-------------------------------------|-------|
| Text layout not available           | $textLayoutErrors     |
| Mouse tracker assertion             | $mouseTrackerErrors     |
| Object rendering assertion          | $objectErrors      |
| Leading widget consumes width       | $leadingWidgetErrors      |
| Box rendering assertion             | $boxErrors      |
| Sliver adaptor assertion            | $sliverErrors      |
| Unexpected null value               | $nullErrors      |
| Provider not found                  | $providerErrors      |
================================================================

RECOMMENDATIONS:
"@

Write-Host $report

# Đưa ra khuyến nghị
if ($leadingWidgetErrors -gt 0) {
    Write-Host "⚠️  PRIORITY 1: Fix ListTile leading widget size in sidebar_desktop.dart" -ForegroundColor Red
}

if ($textLayoutErrors -gt 0) {
    Write-Host "⚠️  PRIORITY 2: Fix text layout constraints ($textLayoutErrors occurrences)" -ForegroundColor Yellow
}

if ($mouseTrackerErrors -gt 0) {
    Write-Host "⚠️  PRIORITY 3: Fix mouse tracker issues ($mouseTrackerErrors occurrences)" -ForegroundColor Yellow
}

if ($providerErrors -gt 0) {
    Write-Host "⚠️  PRIORITY 4: Fix provider issues ($providerErrors occurrences)" -ForegroundColor Yellow
}

# Lưu báo cáo
$reportFile = "$logsDir\error_report_$timestamp.md"
$report | Out-File -FilePath $reportFile -Encoding UTF8

Write-Host ""
Write-Host "📄 Full report saved to: $reportFile" -ForegroundColor Green
Write-Host ""

# Mở log file
$openLog = Read-Host "Open log file? (y/n)"
if ($openLog -eq "y") {
    notepad $logFile
}
