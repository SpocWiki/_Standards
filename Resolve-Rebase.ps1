# Claude Code manages the clones under <root>\plugins (marketplaces, and
# installer temp clones under cache\temp_git_*) itself. The sync scripts must
# never stash, pull, commit or push there: on 2026-10-19 a pull stashed a temp
# clone the installer was deleting and re-applied that stash as 15 conflicts.
function Test-ExcludedRepo {
    param ([string]$root, [string]$repoPath)

    $pluginsDir = (Join-Path $root "plugins").TrimEnd('\') + '\'
    return ($repoPath.TrimEnd('\') + '\').StartsWith($pluginsDir, [StringComparison]::OrdinalIgnoreCase)
}

# The git folder of a repository root, or $null when $repoPath is none ('.git' is a file in a worktree or submodule).
function Get-RepoGitDir {
    param ([string]$repoPath)

    $dotGit = Join-Path $repoPath ".git"
    if (Test-Path -LiteralPath $dotGit -PathType Container) { return $dotGit }
    if (Test-Path -LiteralPath $dotGit -PathType Leaf) { return (git -C $repoPath rev-parse --absolute-git-dir) }
    return $null
}

# True when $path was written within the last 24 hours. Every sign of work in progress loses its effect after a day,
# so that a forgotten one cannot switch off the backup for ever.
function Test-WrittenToday {
    param ([string]$path)

    $age = (Get-Date) - (Get-Item -LiteralPath $path -Force).LastWriteTime
    return ($age.Duration() -le [TimeSpan]::FromHours(24))
}

# The marker a session sets with tools/NoAutoCommit.ps1 while it works in a repository: who, since when and why.
function Get-NoAutoCommitMarker {
    param ([string]$gitDir)

    $path = Join-Path $gitDir "no-auto-commit"
    $lines = @()
    $exists = Test-Path -LiteralPath $path -PathType Leaf
    if ($exists) {
        $lines = @([IO.File]::ReadAllText($path) -split "\r?\n" | Where-Object { $_.Trim() })
    }
    $by = "$($lines | Where-Object { $_ -match '^by:' } | Select-Object -First 1)" -replace '^by:\s*', ''
    return [pscustomobject]@{
        Path = $path
        Exists = $exists
        Fresh = $exists -and (Test-WrittenToday $path)
        By = $by.Trim()
        Text = if ($lines.Count -gt 0) { $lines -join '; ' } else { 'no text' }
    }
}

# Why GitSync must leave $repoPath alone in this run, or $null. The pull is skipped too: it stashes and re-applies the
# work tree under the hands of whoever works there (SpocWeb.Maths.Functions, three times on 2026-12-24).
# A merge in progress is no reason: Capture's git-sync resolves merges and counts on the next commit here (I167).
function Get-RepoHold {
    param ([string]$repoPath)

    $gitDir = Get-RepoGitDir $repoPath
    if (-not $gitDir) { return $null }

    $marker = Get-NoAutoCommitMarker $gitDir
    if ($marker.Fresh) { return "marked as work in progress ($($marker.Text))" }
    if ($marker.Exists) {
        Write-Host "WARNING: ignoring $($marker.Path), older than 24 hours ($($marker.Text)); remove it, or set it again with tools/NoAutoCommit.ps1" -ForegroundColor Yellow
    }

    foreach ($name in "rebase-merge", "rebase-apply") {
        $rebase = Join-Path $gitDir $name
        if ((Test-Path -LiteralPath $rebase) -and (Test-WrittenToday $rebase)) {
            return "a rebase started within the last 24 hours is in progress"
        }
    }

    # An editor's 'git status' holds the lock only for a moment, so look twice.
    $lock = Join-Path $gitDir "index.lock"
    if (Test-Path -LiteralPath $lock) { Start-Sleep -Seconds 3 }
    if ((Test-Path -LiteralPath $lock) -and (Test-WrittenToday $lock)) {
        return "another git process is writing ($lock)"
    }
    return $null
}

# True, with the reason on the console, when $step must leave $repoPath alone.
function Test-RepoOnHold {
    param ([string]$repoPath, [string]$step)

    $hold = Get-RepoHold $repoPath
    if (-not $hold) { return $false }
    Write-Host "Skipping the $step of ${repoPath}: $hold" -ForegroundColor Yellow
    return $true
}

# Repositories Invoke-SafePull could not bring up to date cleanly; GitPull.ps1 exits 1 when any is listed
# (2026-10-22: GitSync used to exit 0 whatever happened, so the caller could not tell).
$script:SafePullFailures = @()

function Add-SafePullFailure {
    param ([string]$repoPath, [string]$why)

    Write-Host "$why in $repoPath" -ForegroundColor Red
    $script:SafePullFailures += $repoPath
}

function Test-Upstream {
    param ([string]$repoPath)

    git -C $repoPath rev-parse --abbrev-ref "@{u}" 2>$null | Out-Null
    return ($LASTEXITCODE -eq 0)
}

# Fetches the repository in the current folder; $false when that failed, so a stale '@{u}' is never taken for "Up to date" (G187).
# A dropped connection is tried once more after 5 s, but only until a repository failed twice: without a network about 100 of them would wait.
$script:FetchOutage = $false

function Update-Upstream {
    param ([string]$repoPath)

    git fetch | Out-Host
    if ($LASTEXITCODE -eq 0) { return $true }
    if ($script:FetchOutage) { return $false }
    Start-Sleep -Seconds 5
    Write-Host "Fetching once more in ${repoPath}: the 1st try failed (git names the reason above)" -ForegroundColor Yellow
    git fetch | Out-Host
    $script:FetchOutage = $LASTEXITCODE -ne 0
    return (-not $script:FetchOutage)
}

function Resolve-Rebase {
    param ([string]$repoPath)

    $gitDir = Join-Path $repoPath ".git"

    if ((Test-Path "$gitDir\rebase-merge") -or 
        (Test-Path "$gitDir\rebase-apply")) {
        Write-Host "Rebase detected in $repoPath ...aborting, possibly just remove git subfolders rebase-merge or rebase-apply" -ForegroundColor Red 
        Set-Location $repoPath
        git rebase --abort
    }
}

function Find-StashRefBySha {
    param ([string]$sha)

    foreach ($line in (git stash list --pretty=format:"%gd %H")) {
        $ref, $entrySha = $line -split ' '
        if ($entrySha -eq $sha) { return $ref }
    }
    return $null
}

# Files whose local content exists nowhere in the upstream history: blobs the local commits since the merge base
# wrote (a line-ending-only difference to the upstream tip does not count) and changed or unmerged work-tree files.
# Untracked files count only where the upstream tip has the same path, because only those get overwritten.
function Get-UniqueLocalFiles {
    param ([string]$upstream)

    $known = [System.Collections.Generic.HashSet[string]]::new()
    foreach ($line in (git rev-list --objects $upstream)) { [void]$known.Add($line.Substring(0, 40)) }

    # -z everywhere: without it git quotes non-ASCII paths as octal escapes, Test-Path misses them and a unique
    # file would go unnoticed.
    $previousEncoding = [Console]::OutputEncoding
    [Console]::OutputEncoding = [Text.Encoding]::UTF8
    try {
        return Get-UniqueLocalFilesUtf8 $upstream $known
    } finally {
        [Console]::OutputEncoding = $previousEncoding
    }
}

function Get-UniqueLocalFilesUtf8 {
    param ([string]$upstream, [System.Collections.Generic.HashSet[string]]$known)

    $base = git merge-base HEAD $upstream
    $unique = @()
    $raw = (git diff --raw -z --no-abbrev --no-renames $base HEAD | Out-String) -split "`0"
    for ($i = 0; $i + 1 -lt $raw.Count; $i += 2) {
        $blob = ($raw[$i] -split ' ')[3]
        $path = $raw[$i + 1]
        if ($blob -notmatch '^0+$' -and -not $known.Contains($blob)) {
            $mine = (git cat-file -p "HEAD:$path" | Out-String) -replace "`r", ''
            $theirs = (git cat-file -p "${upstream}:$path" 2>$null | Out-String) -replace "`r", ''
            if ($mine -ne $theirs) { $unique += $path }
        }
    }
    $upstreamPaths = [System.Collections.Generic.HashSet[string]]::new([string[]]@((git ls-tree -r -z --name-only $upstream | Out-String) -split "`0"))
    $entries = (git status --porcelain -z -uall | Out-String) -split "`0"
    for ($i = 0; $i -lt $entries.Count; $i++) {
        $entry = $entries[$i]
        if ($entry.Length -lt 4) { continue }
        $path = $entry.Substring(3)
        if ($entry[0] -eq 'R' -or $entry[0] -eq 'C') { $i++ }  # -z lists a rename's source as an extra entry
        $relevant = -not $entry.StartsWith('??') -or $upstreamPaths.Contains($path)
        # An unmerged file still holding conflict markers is merge output; its local side is HEAD's blob, checked above.
        $unmerged = $entry.Substring(0, 2) -match 'U|AA|DD'
        if ($unmerged -and (Test-Path -LiteralPath $path -PathType Leaf) -and (Select-String -LiteralPath $path -Pattern '^<<<<<<< ' -Quiet)) {
            $relevant = $false
        }
        if ($relevant -and (Test-Path -LiteralPath $path -PathType Leaf) -and -not $known.Contains((git hash-object -- $path))) {
            $unique += $path
        }
    }
    return @($unique | Select-Object -Unique)
}

# Finishes the merge in progress as the upstream tip when the local side adds nothing upstream lacks (2026-10-23:
# 26 _SpocWeb.Root repos sat in a conflicted merge for three weeks, every local blob already upstream). The result is
# one merge commit (parents HEAD and upstream, tree = upstream); the work tree as it was, untracked files included,
# is kept under refs/backup/merge-<date>. Returns $false, touching nothing, when unique local content exists.
function Complete-SupersetMerge {
    param ([string]$repoPath)

    if (-not (Test-Path (Join-Path $repoPath ".git\MERGE_HEAD"))) {
        return $false
    }
    $upstream = git rev-parse "@{u}"
    $unique = Get-UniqueLocalFiles $upstream
    if ($unique.Count -gt 0) {
        Write-Host "Local content missing upstream in $repoPath, merge not finished automatically:" -ForegroundColor Red
        $unique | Select-Object -First 20 | ForEach-Object { Write-Host "  $_" -ForegroundColor Red }
        return $false
    }

    $head = git rev-parse HEAD
    $mergeHead = git rev-parse MERGE_HEAD
    $backupRef = "refs/backup/merge-$(Get-Date -Format 'yyyy-MM-dd')"
    if (git rev-parse --verify --quiet $backupRef) {
        $backupRef += "-$(Get-Date -Format 'HHmmss')"
    }
    $backupIndex = Join-Path $repoPath ".git\backup-index"
    $env:GIT_INDEX_FILE = $backupIndex
    try {
        git read-tree $head
        git add -A .
        $backupTree = git write-tree
    } finally {
        Remove-Item Env:GIT_INDEX_FILE
        Remove-Item -LiteralPath $backupIndex -ErrorAction SilentlyContinue
    }
    $backup = git commit-tree $backupTree -p $head -p $mergeHead -m "Work tree of the unfinished merge in $repoPath before Complete-SupersetMerge"
    git update-ref $backupRef $backup

    git merge --quit
    git read-tree --reset -u $upstream
    $message = "Finish the conflicted merge of the upstream: the local side held no content missing upstream, so the result is the upstream tree; the work tree before is kept in $backupRef"
    $merge = git commit-tree "$upstream^{tree}" -p $head -p $upstream -m $message
    git update-ref -m "Complete-SupersetMerge" HEAD $merge $head
    git reset -q

    if ((git diff --name-only $upstream HEAD) -or (git diff --name-only HEAD) -or (git diff --name-only --diff-filter=U)) {
        Write-Host "Finishing the merge in $repoPath did not leave the upstream tree - check it; the work tree before is in $backupRef" -ForegroundColor Red
        return $false
    }
    Write-Host "Finished the conflicted merge in $repoPath as the upstream (nothing local was missing upstream); work tree before kept in $backupRef" -ForegroundColor Yellow
    return $true
}

# The paths a git command prints with -z; without it git quotes non-ASCII paths as octal escapes. The caller reads
# git's output as UTF-8 (Invoke-SafePull). Throws when git fails, or an unreadable file would look like "no changes";
# a file somebody is writing makes git fail for a moment only ("short read while indexing").
function Get-GitPaths {
    param ([string[]]$gitArguments)

    for ($attempt = 1; $attempt -le 5; $attempt++) {
        $output = (git @gitArguments) -join "`n"
        if ($LASTEXITCODE -eq 0) { return @($output -split "`0" | Where-Object { $_ }) }
        Start-Sleep -Milliseconds 300
    }
    throw "git $($gitArguments -join ' ') failed"
}

# Tracked files with uncommitted changes, deleted and staged ones included.
function Get-ChangedFiles {
    $files = @(Get-GitPaths @('diff', '--name-only', '-z', '--no-renames', '--ignore-submodules=dirty', 'HEAD'))
    $files += @(Get-GitPaths @('diff', '--cached', '--name-only', '-z', '--no-renames', 'HEAD'))
    return @($files | Select-Object -Unique)
}

# True when the uncommitted changes must be stashed before $upstream is merged: it changes one of the same files, or
# git needs a clean index (a merge with staged changes) or a clean work tree (a merge that conflicts and is aborted).
# In every other case git merges beside the changes, and nobody can write a file between a stash push and its apply
# (nightly of 2026-12-28: a running Obsidian did, in a repository where the pull brought nothing at all).
# The files are compared here although git refuses to overwrite a changed file: it brings a deleted one back silently.
function Test-StashNeeded {
    param ([string]$base, [string]$upstream)

    $changed = @(Get-ChangedFiles)
    if ($changed.Count -eq 0) { return $false }
    if (-not $base) { return $true }

    $incoming = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    Get-GitPaths @('diff', '--name-only', '-z', '--no-renames', $base, $upstream) | ForEach-Object { [void]$incoming.Add($_) }
    if (@($changed | Where-Object { $incoming.Contains($_) }).Count -gt 0) { return $true }
    if ((git rev-parse HEAD) -eq $base) { return $false }

    git diff --cached --quiet
    if ($LASTEXITCODE -ne 0) { return $true }
    git merge-tree --write-tree HEAD $upstream 2>$null | Out-Null
    return ($LASTEXITCODE -ne 0)
}

# Fast-forwards or merges the fetched upstream. Returns nothing when that worked, else why not; HEAD and the work tree
# are then as before.
function Merge-Upstream {
    param ([string]$repoPath, [string]$base)

    if ((git rev-parse HEAD) -eq $base) {
        Write-Host "Fast-forwarding"
        git merge --ff-only "@{u}" | Out-Host
        if ($LASTEXITCODE -ne 0) { return "Fast-forward refused (git names the reason above), nothing pulled" }
        return
    }
    Write-Host "Diverged; merging $repoPath" -ForegroundColor Yellow
    git merge "@{u}" --no-edit | Out-Host
    if ($LASTEXITCODE -eq 0 -or (Complete-SupersetMerge $repoPath)) {
        Write-Host "Merged $repoPath"
        return
    }
    if (-not (Test-Path (Join-Path $repoPath ".git\MERGE_HEAD"))) {
        return "Merge refused (git names the reason above), nothing pulled"
    }
    git merge --abort | Out-Host
    return "Merge conflict - merge aborted, resolve manually"
}

# Files of the stash that differ from the current HEAD in the work tree: written again since the stash push. A file the
# stash adds is untracked then, so git diff does not list it.
function Get-FilesWrittenAgain {
    param ([string]$stash, [string[]]$files)

    $changed = [System.Collections.Generic.HashSet[string]]::new([string[]]@(Get-ChangedFiles))
    $added = [System.Collections.Generic.HashSet[string]]::new([string[]]@(
        Get-GitPaths @('diff', '--name-only', '-z', '--no-renames', '--diff-filter=A', 'HEAD', $stash)))
    return @($files | Where-Object {
        $changed.Contains($_) -or ($added.Contains($_) -and (Test-Path -LiteralPath $_ -PathType Leaf))
    })
}

# A copy of the stash commit $stash without its changes to $files, or nothing when git could not make it.
function New-StashWithout {
    param ([string]$repoPath, [string]$stash, [string[]]$files)

    $gitDir = Get-RepoGitDir $repoPath
    $pathFile = Join-Path $gitDir "stash-without-$PID.paths"
    $env:GIT_INDEX_FILE = Join-Path $gitDir "stash-without-$PID.index"
    try {
        [IO.File]::WriteAllText($pathFile, ($files -join "`0"), [Text.UTF8Encoding]::new($false))
        git read-tree $stash
        if ($LASTEXITCODE -ne 0) { return }
        git --literal-pathspecs restore "--source=$stash^1" --staged "--pathspec-from-file=$pathFile" --pathspec-file-nul
        if ($LASTEXITCODE -ne 0) { return }
        $tree = git write-tree
        if ($LASTEXITCODE -ne 0) { return }
        $parents = @('-p', "$stash^1", '-p', "$stash^2")
        if (git rev-parse --verify --quiet "$stash^3") { $parents += @('-p', "$stash^3") }
        return (git commit-tree $tree @parents -m "auto-script-stash without the files written again")
    } finally {
        Remove-Item -LiteralPath $env:GIT_INDEX_FILE, $pathFile -ErrorAction SilentlyContinue
        Remove-Item Env:GIT_INDEX_FILE
    }
}

# The files of the stash whose content is not in the work tree: neither the stashed version nor its merge with HEAD.
# Newer: the work tree holds something else than HEAD, so somebody wrote the file after the stash push.
function Get-StashLeftovers {
    param ([string]$stash, [string[]]$files, [string[]]$untracked)

    # The merge 'git stash apply' makes. A git older than 2.40 cannot: then only the stashed version itself is proof.
    $merged = git merge-tree --write-tree "--merge-base=$stash^1" HEAD $stash 2>$null | Select-Object -First 1
    if (-not $merged) { $merged = $stash }
    $differing = [System.Collections.Generic.HashSet[string]]::new([string[]]@(
        Get-GitPaths @('diff', '--name-only', '-z', '--no-renames', $merged)))

    foreach ($file in $files) {
        $isUntracked = $untracked -ccontains $file
        if (-not $isUntracked -and -not $differing.Contains($file)) { continue }
        $source = if ($isUntracked) { "$stash^3" } else { $stash }
        $stashed = "$(git rev-parse --verify --quiet "${source}:$file")"
        $wanted = if ($isUntracked) { $stashed } else { "$(git rev-parse --verify --quiet "${merged}:$file")" }
        $current = ''
        if (Test-Path -LiteralPath $file -PathType Leaf) {
            $current = "$(git hash-object -- $file)"
            if (-not $current) { $current = 'unreadable' }
        }
        if ($current -eq $stashed -or $current -eq $wanted) { continue }
        [pscustomobject]@{
            Path = $file
            Stashed = $stashed
            Newer = $current -ne "$(git rev-parse --verify --quiet "HEAD:$file")"
        }
    }
}

# Applies the stash commit $stash and drops it only when every file of it is proven to be in the work tree. Files
# written again since the stash push make git refuse the whole apply; they are left out and all others applied by git's
# own merge. Of a file written again the newer content stays: below .obsidian*/ (settings a running Obsidian rewrites)
# that is only logged, elsewhere the stash is kept. A 2nd stash for the newer content, as before 2026-12-28, lost the
# race against a program that keeps writing, and then no file was re-applied.
function Restore-Stash {
    param ([string]$repoPath, [string]$stash)

    try {
        Restore-StashFiles $repoPath $stash
    } catch {
        $names = @(git diff --name-only --no-renames "$stash^1" $stash) -join ', '
        Add-SafePullFailure $repoPath "Could not finish re-applying the stash ($_) - stash kept as $(Find-StashRefBySha $stash) ($stash), compare its files with: git diff $stash -- <file>; files: $names"
    }
}

function Restore-StashFiles {
    param ([string]$repoPath, [string]$stash)

    Write-Host "Re-applying stash in $repoPath" -ForegroundColor Green
    $untracked = @()
    if (git rev-parse --verify --quiet "$stash^3") {
        $untracked = @(Get-GitPaths @('ls-tree', '-r', '-z', '--name-only', "$stash^3"))
    }
    $files = @(Get-GitPaths @('diff', '--name-only', '-z', '--no-renames', "$stash^1", $stash)) + $untracked

    $left = @()
    $conflicts = @()
    $apply = $stash
    for ($attempt = 1; $apply; $attempt++) {
        git stash apply --quiet $apply | Out-Host
        if ($LASTEXITCODE -eq 0) { break }
        $conflicts = @(Get-GitPaths @('diff', '--name-only', '-z', '--diff-filter=U'))
        if ($conflicts.Count -gt 0 -or $attempt -ge 5) { break }

        $again = @(Get-FilesWrittenAgain $stash $files | Where-Object { $left -cnotcontains $_ })
        if ($again.Count -eq 0) {
            Start-Sleep -Seconds 1  # another process holds the index or a file for a moment
            continue
        }
        Write-Host "Changed in $repoPath since the stash push, so git refused the whole stash: $($again -join ', '). Applying its other files" -ForegroundColor Yellow
        $left += $again
        $apply = New-StashWithout $repoPath $stash $left
    }

    $missing = @(Get-StashLeftovers $stash $files $untracked | Where-Object { $conflicts -cnotcontains $_.Path })
    $settings = @($missing | Where-Object { $_.Newer -and $_.Path -match '(^|/)\.obsidian[^/]*/' })
    foreach ($file in $settings) {
        Write-Host "Kept the newer $($file.Path) in $repoPath, written by a running Obsidian during the pull; the version before: git -C `"$repoPath`" cat-file -p $($file.Stashed)" -ForegroundColor Yellow
    }
    $missing = @($missing | Where-Object { $settings -notcontains $_ })

    $dropRef = Find-StashRefBySha $stash
    if ($conflicts.Count -eq 0 -and $missing.Count -eq 0) {
        # 'git stash drop' only accepts a stash@{n} form, not a raw sha.
        if ($dropRef) {
            git stash drop $dropRef | Out-Host
        } else {
            Write-Host "Could not locate stash $stash to drop in $repoPath - leaving it in the stash list" -ForegroundColor Yellow
        }
        return
    }

    foreach ($file in $missing) {
        $state = if ($file.Newer) { "written again during the pull, the work tree keeps the newer content" } else { "NOT re-applied, the edit is only in the stash" }
        Write-Host "  $($file.Path): $state; compare: git -C `"$repoPath`" diff $stash -- `"$($file.Path)`"" -ForegroundColor Red
    }
    if ($missing.Count -gt 0) {
        $kept = "Stash kept as $dropRef ($stash) for $($missing.Count) of its $($files.Count) file(s): $($missing.Path -join ', '); compare them, then run: git stash drop $dropRef"
        # GitPull.ps1 counts a repository per failure, and a conflict below is one already.
        if ($conflicts.Count -gt 0) { Write-Host "$kept in $repoPath" -ForegroundColor Red } else { Add-SafePullFailure $repoPath $kept }
    }
    if ($conflicts.Count -gt 0) {
        # The conflict markers stay in the work tree and GitCommit.ps1 skips this repository until they are resolved.
        Add-SafePullFailure $repoPath "Conflict during stash apply of $($conflicts -join ', ') - stash kept as $dropRef ($stash), resolve manually then run: git stash drop $dropRef"
        Write-Host "Unresolved conflicts remain in $repoPath!" -ForegroundColor Red
    }
}

function Invoke-SafePull {
    param ([string]$repoPath)

    # File names in git's output and in the messages here are UTF-8; Capture reads them so.
    $previousEncoding = [Console]::OutputEncoding
    [Console]::OutputEncoding = [Text.Encoding]::UTF8
    try {
        Invoke-SafePullUtf8 $repoPath
    } catch {
        Add-SafePullFailure $repoPath "Pull stopped ($_)"
    } finally {
        [Console]::OutputEncoding = $previousEncoding
    }
}

function Invoke-SafePullUtf8 {
    param ([string]$repoPath)

    Set-Location $repoPath

    # A container folder that is no repository (e.g. D:\_Obsidian) has nothing to pull; git would print
    # its usage text and "not a git repository" errors (2026-10-19).
    if (-not (Test-Path (Join-Path $repoPath ".git"))) {
        return
    }
    # A local-only repository has no upstream: without this check rev-parse failed three times, the
    # empty results looked diverged, and a pointless merge and merge --abort logged fatal errors.
    if (-not (Test-Upstream $repoPath)) {
        Write-Host "No upstream in $repoPath (local-only); pull skipped" -ForegroundColor Yellow
        return
    }

    $preExistingConflicts = git diff --name-only --diff-filter=U
    if ($preExistingConflicts -or (Test-Path (Join-Path $repoPath ".git\MERGE_HEAD"))) {
        git fetch
        if (Complete-SupersetMerge $repoPath) {
            $preExistingConflicts = $null
        }
    }
    if ($preExistingConflicts) {
        Write-Host "Unresolved merge conflicts already present in $repoPath - skipping pull. Resolve these manually first:" -ForegroundColor Red
        $preExistingConflicts | ForEach-Object { Write-Host "  $_" -ForegroundColor Red }
        Add-SafePullFailure $repoPath "Pull skipped (unresolved conflicts)"
        return
    }
    # A stash push would end the merge and lose its 2nd parent; GitCommit.ps1 commits it (I167).
    if (Test-Path (Join-Path $repoPath ".git\MERGE_HEAD")) {
        Write-Host "A resolved merge waits for its commit in $repoPath; pull skipped" -ForegroundColor Yellow
        return
    }

    if (-not (Update-Upstream $repoPath)) {
        Add-SafePullFailure $repoPath "Fetch failed (git names the reason above), nothing pulled"
        return
    }

    $upstream = git rev-parse "@{u}"
    $base = git merge-base HEAD "@{u}"
    if ((git rev-parse HEAD) -eq $upstream) {
        Write-Host "Up to date"
        return
    }
    if ($upstream -eq $base) {
        Write-Host "Ahead of upstream; nothing to pull"
        return
    }

    if (-not (Test-StashNeeded $base $upstream)) {
        $problem = Merge-Upstream $repoPath $base
        if (-not $problem) { return }
        # Refused although nothing overlapped: a file may have been changed since the comparison.
        if (-not (Test-StashNeeded $base $upstream)) {
            Add-SafePullFailure $repoPath $problem
            return
        }
    }

    # git stash push (without -u) never touches untracked files. The commit this push creates is taken from the stash
    # ref right away and not as 'stash@{0}' later: another process can push or pop stashes in between, which once
    # re-applied an unrelated, stale stash and reported it as a fresh conflict.
    Write-Host "Stashing changes in $repoPath" -ForegroundColor Green
    $topBefore = git rev-parse --verify --quiet refs/stash
    $stashOutput = git stash push -m "auto-script-stash" 2>&1
    $pushFailed = $LASTEXITCODE -ne 0
    $stashOutput | ForEach-Object { Write-Host $_ }
    $stash = git rev-parse --verify --quiet refs/stash
    if ($stash -eq $topBefore) { $stash = $null }

    if ($pushFailed) {
        # git writes the stash before it resets the work tree, so a file it could not reset leaves the others stashed.
        if ($stash) { Restore-Stash $repoPath $stash }
        Add-SafePullFailure $repoPath "Stash push failed, nothing pulled"
        return
    }
    if (-not $stash) {
        # 'git status' lists a moved gitlink (nested repo recorded as mode
        # 160000, e.g. a subfolder that is its own repo with no .gitmodules
        # entry) as modified, but 'git stash' never stashes gitlinks and
        # reports "No local changes to save". Nothing to protect, so the
        # pull can proceed and nothing is re-applied.
        if (($stashOutput -join "`n") -notmatch 'No local changes to save') {
            Add-SafePullFailure $repoPath "Stash push reported success but created no new entry - aborting pull rather than risk re-applying an unrelated stash"
            return
        }
        Write-Host "Only gitlink (nested repo) changes in $repoPath - nothing stashable, continuing pull without a stash" -ForegroundColor Yellow
    }

    $problem = Merge-Upstream $repoPath $base
    if ($problem) { Add-SafePullFailure $repoPath $problem }
    if ($stash) { Restore-Stash $repoPath $stash }
}
