param (
    [string]$OutputFolder = "my_videos",
    [string]$TestPath = "integration_test/contraction_tracker_e2e_test.dart"
)

$ErrorActionPreference = "Stop"

# Define ADB path
$AdbPath = "C:\Users\JahnaviD\AppData\Local\Android\Sdk\platform-tools\adb.exe"

# 1. Output folder
if (-not (Test-Path $OutputFolder)) {
    New-Item -ItemType Directory -Path $OutputFolder | Out-Null
}

# 2. Video file
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$VideoPath = Join-Path $OutputFolder "$timestamp.mp4"
$DeviceVideoPath = "/sdcard/temp_recording.mp4"

# 3. Build app
Write-Host "Building app for Android..."
flutter build apk --debug --target="$TestPath"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

# 4. Start flutter drive
Write-Host "Launching app and waiting for test to start..."
$TempLogOut = [System.IO.Path]::GetTempFileName()
$TempLogError = [System.IO.Path]::GetTempFileName()

# Start flutter drive in background
$DriveProcess = Start-Process -FilePath "flutter" -ArgumentList "drive", "--driver=integration_test_driver/integration_test.dart", "--target=$TestPath", "--no-build" -RedirectStandardOutput $TempLogOut -RedirectStandardError $TempLogError -PassThru -NoNewWindow

# 5. Monitor log
Write-Host "Monitoring for test start..."
$RecordingStarted = $false

while (-not $DriveProcess.HasExited) {
    # Read the log file
    try {
        # Read only the last 10 lines to avoid reading the whole file every time
        $content = Get-Content $TempLogOut -Tail 10 -ErrorAction Stop
    }
    catch {
        Start-Sleep -Milliseconds 500
        continue
    }

    # Check for the timer start or just the test running
    # Relaxed regex to match "00:00 +0" which is typical flutter test output
    if ($content -match "00:00 \+0") {
        Write-Host "Test started! Beginning screen recording..."
        # Start recording on device in background
        Start-Process -FilePath $AdbPath -ArgumentList "shell", "screenrecord", "$DeviceVideoPath" -NoNewWindow
        $RecordingStarted = $true
        break
    }
    Start-Sleep -Milliseconds 500
}

# 6. Wait for test to complete
$DriveProcess.WaitForExit()

# 7. Stop recording
if ($RecordingStarted) {
    Write-Host "Stopping Android screen recording..."
    # Send SIGINT (2) to screenrecord process on the device
    & $AdbPath shell "pkill -2 screenrecord"
    
    # Wait for video to finalize on device
    Start-Sleep -Seconds 3
    
    # Pull the video
    Write-Host "Pulling video from device..."
    & $AdbPath pull "$DeviceVideoPath" "$VideoPath"
    
    # Clean up on device
    & $AdbPath shell rm "$DeviceVideoPath"
    
    Write-Host "Video saved to $VideoPath"
}
else {
    Write-Warning "Test start was NOT detected. No video recorded."
    Write-Host "Dumping flutter drive log for debugging:"
    if (Test-Path $TempLogOut) { Get-Content $TempLogOut }
    if (Test-Path $TempLogError) { Get-Content $TempLogError }
}

# Clean up local logs
Remove-Item $TempLogOut -ErrorAction SilentlyContinue
Remove-Item $TempLogError -ErrorAction SilentlyContinue
