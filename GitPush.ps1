# Set the path to the directory containing the files
param (
    [string]$parent_directory
)
if (-not $parent_directory) {
	$parent_directory = Split-Path -Path $MyInvocation.MyCommand.Path -Parent # or $PWD
}

. .\Resolve-Rebase.ps1

# Repositories whose push failed; the script exits 1 when any is listed (2026-10-22).
$failed = @()

# True when the current branch has no commit its upstream lacks. Such a repository is not pushed at all: a push with
# nothing to send still needs write access, and GitHub refuses it for an archived repository with 403
# (SpocWiki/America-Serranilla_Bank, three failures every night until 2026-10-22).
function Test-NothingToPush {
    $ahead = git rev-list --count '@{u}..HEAD' 2>$null
    return ($LASTEXITCODE -eq 0 -and $ahead -eq '0')
}

# Capture's git-sync names in GITSYNC_REMOTE_LOCK the lock file of the root repository's remote branch (I599): clones of
# one remote pull and push there one after another and do everything else at the same time. Returns the held lock, or
# $null without the variable (a run by hand). Windows frees it when the process ends, however it ends.
# Capture looks for the variable's name in this script; it holds the lock itself around a copy that lacks it.
function Enter-RemoteLock {
    param ([string]$repoPath)

    $path = $env:GITSYNC_REMOTE_LOCK
    if (-not $path) { return $null }
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($path))
    $started = Get-Date
    $nextLog = $started
    while ($true) {
        try {
            $lock = [IO.FileStream]::new($path, [IO.FileMode]::OpenOrCreate, [IO.FileAccess]::Write, [IO.FileShare]::Read, 1, [IO.FileOptions]::DeleteOnClose)
            if ($nextLog -gt $started) {
                Write-Host "The remote of $repoPath is free after $([int]((Get-Date) - $started).TotalSeconds) s; pulling and pushing now"
            }
            return $lock
        } catch [IO.IOException], [UnauthorizedAccessException] {
            if ((Get-Date) -ge $nextLog) {
                Write-Host "The push of $repoPath waits ($([int]((Get-Date) - $started).TotalSeconds) s so far): another folder holding a clone of the same remote is pushing, and 2 pushes at once would refuse each other; it goes on by itself (lock $path)" -ForegroundColor Yellow
                $nextLog = (Get-Date).AddMinutes(1)
            }
            Start-Sleep -Seconds 1
        }
    }
}

# Runs the canonical pull; $false when it could not bring the repository up to date.
function Invoke-PullAgain {
    param ([string]$repoPath)

    $failures = $script:SafePullFailures.Count
    Invoke-SafePull $repoPath | Out-Host
    return ($script:SafePullFailures.Count -eq $failures)
}

# Brings the repository in the current folder up to date before its push. Called under the lock, so no other clone on
# this machine can push between this pull and the push.
function Invoke-PullIfBehind {
    param ([string]$repoPath)

    git fetch --quiet 2>&1 | ForEach-Object { Write-Host "$_" }
    if ((git rev-list --count 'HEAD..@{u}') -eq '0') { return $true }
    Write-Host "Another clone pushed since the pull of $repoPath; pulling again before the push" -ForegroundColor Yellow
    return (Invoke-PullAgain $repoPath)
}

# Pushes the repository in the current folder. A push refused because the remote moved on (another clone of it pushed
# first) is followed once by the canonical pull and a 2nd push (I596). Never forced; a conflict stays for the resolver.
function Invoke-PushWithRetry {
    param ([string]$repoPath)

    $output = @(git push --porcelain 2>&1 | ForEach-Object { "$_" })
    $pushed = $LASTEXITCODE -eq 0
    $output | ForEach-Object { Write-Host $_ }
    if ($pushed -or -not ($output -match '\[rejected\] \((fetch first|non-fast-forward)\)')) { return $pushed }

    Write-Host "The remote of $repoPath moved on; pulling and pushing once more" -ForegroundColor Yellow
    if (-not (Invoke-PullAgain $repoPath)) { return $false }
    git push --porcelain 2>&1 | ForEach-Object { Write-Host "$_" }
    return ($LASTEXITCODE -eq 0)
}

Set-Location -Path $parent_directory
# A container folder that is no repository has nothing to push; a local-only repository has no target.
if ((Test-Path "$parent_directory\.git") -and -not (Test-RepoOnHold $parent_directory "push")) {
    if (Test-Upstream $parent_directory) {
      if (Test-NothingToPush) {
        Write-Host "Nothing to push in $parent_directory"
      } else {
        $lock = Enter-RemoteLock $parent_directory
        try {
            if (($lock -and -not (Invoke-PullIfBehind $parent_directory)) -or -not (Invoke-PushWithRetry $parent_directory)) {
                Write-Host "Push failed in $parent_directory - run GitPull.ps1 and retry" -ForegroundColor Red
                $failed += $parent_directory
            }
        } finally {
            if ($lock) { $lock.Dispose() }
        }
      }
    } else {
        Write-Host "No upstream in $parent_directory (local-only); push skipped" -ForegroundColor Yellow
    }
}

Get-ChildItem -Path $parent_directory -Recurse -Directory | ForEach-Object {
    $directory = $_.FullName
    if ((Test-Path "$directory\.git") -and -not (Test-ExcludedRepo $parent_directory $directory)) {
        Write-Host "Updating repository in $directory"
        if (Test-RepoOnHold $directory "push") { return }
        Set-Location -Path $directory
        Resolve-Rebase $directory
        if (-not (Test-Upstream $directory)) {
            Write-Host "No upstream in $directory (local-only); push skipped" -ForegroundColor Yellow
            return
        }
        if (Test-NothingToPush) {
            Write-Host "Nothing to push in $directory"
            return
        }
        if (-not (Invoke-PushWithRetry $directory)) {
            Write-Host "Push failed in $directory - run GitPull.ps1 and retry" -ForegroundColor Red
            $script:failed += $directory
        }
    }
}

Set-Location -Path $parent_directory
if ($failed.Count -gt 0) {
    Write-Host "Push failed in: $($failed -join ', ')" -ForegroundColor Red
    exit 1
}
exit 0
