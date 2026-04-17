<#
.SYNOPSIS
    Perry background scheduler. One loop, many checks, config-driven.

.DESCRIPTION
    Reads state/scheduler.json for registered checks. Runs each check script
    on its configured interval. Check scripts return notifications as JSON,
    which the scheduler displays as WPF toast popups.

.PARAMETER RepoRoot
    Path to the Perry repository root.
#>

param(
    [Parameter(Mandatory)]
    [string]$RepoRoot
)

$ErrorActionPreference = "Continue"

# --- Toast notification function ---
Add-Type -AssemblyName PresentationFramework

function Show-PerryToast {
    param(
        [string]$Title,
        [string]$Message,
        [int]$DurationSeconds = 8
    )

    $escapedTitle = [System.Security.SecurityElement]::Escape($Title)
    $escapedMessage = [System.Security.SecurityElement]::Escape($Message)

    $xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
    Title="Perry" Width="380" Height="110"
    WindowStyle="None" AllowsTransparency="True" Background="Transparent"
    Topmost="True" ShowInTaskbar="False"
    WindowStartupLocation="Manual">
    <Border CornerRadius="8" Background="#FF2D2D30" Padding="15" BorderBrush="#FF007ACC" BorderThickness="1">
        <StackPanel>
            <TextBlock Text="$escapedTitle" FontWeight="Bold" Foreground="White" FontSize="14"/>
            <TextBlock Text="$escapedMessage" Foreground="#FFCCCCCC" FontSize="12" Margin="0,4,0,0" TextWrapping="Wrap"/>
        </StackPanel>
    </Border>
</Window>
"@

    try {
        $reader = [System.Xml.XmlReader]::Create([System.IO.StringReader]::new($xaml))
        $window = [System.Windows.Markup.XamlReader]::Load($reader)

        $screen = [System.Windows.SystemParameters]::WorkArea
        $window.Left = $screen.Right - $window.Width - 10
        $window.Top = $screen.Bottom - $window.Height - 10

        $timer = New-Object System.Windows.Threading.DispatcherTimer
        $timer.Interval = [TimeSpan]::FromSeconds($DurationSeconds)
        $timer.Add_Tick({ $window.Close(); $timer.Stop() })
        $timer.Start()

        $window.Show()
        # Process WPF events for the duration
        $end = (Get-Date).AddSeconds($DurationSeconds + 1)
        while ((Get-Date) -lt $end -and $window.IsVisible) {
            [System.Windows.Threading.Dispatcher]::CurrentDispatcher.Invoke(
                [System.Windows.Threading.DispatcherPriority]::Background,
                [Action]{ }
            )
            Start-Sleep -Milliseconds 100
        }
    } catch {
        Write-Host "[scheduler] Toast error: $_"
    }
}

# --- Main scheduler loop ---
$configPath = Join-Path $RepoRoot "state\scheduler.json"
$checksDir = Join-Path $RepoRoot ".github\scripts\checks"
$lastRun = @{}

Write-Host "[scheduler] Started. Config: $configPath"
Write-Host "[scheduler] Checks dir: $checksDir"

while ($true) {
    try {
        # Reload config each iteration (allows hot-reload)
        if (-not (Test-Path $configPath)) {
            Write-Host "[scheduler] No config found, sleeping 60s..."
            Start-Sleep -Seconds 60
            continue
        }

        $config = Get-Content $configPath -Raw | ConvertFrom-Json
        $now = Get-Date

        foreach ($check in $config.checks) {
            if (-not $check.enabled) { continue }

            $name = $check.name
            $interval = $check.intervalMinutes
            $scriptFile = Join-Path $checksDir $check.script

            if (-not (Test-Path $scriptFile)) {
                Write-Host "[scheduler] Script not found: $scriptFile"
                continue
            }

            # Check if due
            $last = $lastRun[$name]
            if ($last -and ($now - $last).TotalMinutes -lt $interval) {
                continue
            }

            # Run the check
            Write-Host "[scheduler] Running check: $name"
            try {
                $output = & $scriptFile -RepoRoot $RepoRoot 2>&1 | Out-String
                Write-Host $output

                # Check for notification files (check scripts write these)
                $notifyPath = Join-Path $RepoRoot "state\scheduler-notify-$name.json"
                if (Test-Path $notifyPath) {
                    $notifications = Get-Content $notifyPath -Raw | ConvertFrom-Json
                    foreach ($n in $notifications) {
                        Write-Host "[scheduler] Toast: $($n.title) — $($n.message)"
                        Show-PerryToast -Title $n.title -Message $n.message -DurationSeconds 10
                    }
                    Remove-Item $notifyPath -Force
                }
            } catch {
                Write-Host "[scheduler] Error in $name`: $_"
            }

            $lastRun[$name] = $now
        }
    } catch {
        Write-Host "[scheduler] Loop error: $_"
    }

    # Sleep 30 seconds between iterations (calendar checks every 5 min = checked ~10 times per interval)
    Start-Sleep -Seconds 30
}
