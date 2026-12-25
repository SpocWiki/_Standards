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

# Re-applies the stash $stashRef after 'git stash apply' refused it because files it changes were written again
# between the stash push and the apply (2026-12-11: Claude Code rewrote skills/synced/*/.last-complete-round during
# the fetch, the whole apply aborted and three edited docs stayed in the stash). The newer work-tree content of those
# files wins; the stash's other files go through git's own merge. Returns the files whose stashed content differs
# from the newer one (empty: the stash holds nothing the work tree lacks and may be dropped), or $null when the stash
# could not be applied this way; then the work tree is as before, or holds conflict markers that git reported.
function Restore-StashAroundNewerFiles {
    param ([string]$repoPath, [string]$stashRef)

    $previousEncoding = [Console]::OutputEncoding
    [Console]::OutputEncoding = [Text.Encoding]::UTF8
    try {
        # -z: without it git quotes non-ASCII paths as octal escapes (see Get-UniqueLocalFiles).
        # Out-String ends with a line break; trimmed, or it becomes a last "path" both lists share.
        $stashed = @((git diff --name-only -z "$stashRef^1" $stashRef | Out-String).TrimEnd("`r", "`n") -split "`0" | Where-Object { $_ })
        $changed = @((git diff --name-only -z HEAD | Out-String).TrimEnd("`r", "`n") -split "`0" | Where-Object { $_ })
    } finally {
        [Console]::OutputEncoding = $previousEncoding
    }
    $newer = @($stashed | Where-Object { $changed -ccontains $_ })
    if ($newer.Count -eq 0 -or (git diff --name-only --diff-filter=U)) {
        return $null
    }
    $pathspecs = @($newer | ForEach-Object { ":(literal)$_" })

    Write-Host "Stash apply in $repoPath refused: $($newer -join ', ') changed again after the stash push. Setting that newer content aside as a second stash and applying the stash again" -ForegroundColor Yellow
    $countBefore = (git stash list).Count
    git stash push --quiet -m "auto-script-stash-newer" -- @pathspecs
    if ($LASTEXITCODE -ne 0 -or (git stash list).Count -le $countBefore) {
        Write-Host "Could not set the newer content aside in $repoPath; the work tree is unchanged" -ForegroundColor Red
        return $null
    }
    $newerRef = git rev-parse "stash@{0}"

    git stash apply --quiet $stashRef
    if ($LASTEXITCODE -ne 0) {
        if (git diff --name-only --diff-filter=U) {
            Write-Host "Stash apply in $repoPath still conflicts; the newer content of $($newer -join ', ') is kept as $(Find-StashRefBySha $newerRef) ($newerRef)" -ForegroundColor Red
        } else {
            git stash pop --quiet (Find-StashRefBySha $newerRef)
            if ($LASTEXITCODE -ne 0) {
                Write-Host "Stash apply in $repoPath refused again and the newer content could not be put back; it is kept as $(Find-StashRefBySha $newerRef) ($newerRef)" -ForegroundColor Red
            }
        }
        return $null
    }

    # The second stash was taken against the current HEAD, so its tree holds exactly the newer work-tree content.
    git restore --source=$newerRef --worktree -- @pathspecs
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Could not restore the newer content of $($newer -join ', ') in $repoPath; it is kept as $(Find-StashRefBySha $newerRef) ($newerRef)" -ForegroundColor Red
        return $null
    }
    git stash drop --quiet (Find-StashRefBySha $newerRef)

    $differing = @($newer | Where-Object {
        $stashedBlob = git rev-parse --verify --quiet "${stashRef}:$_"
        $currentBlob = if (Test-Path -LiteralPath $_ -PathType Leaf) { git hash-object -- $_ } else { $null }
        $stashedBlob -ne $currentBlob
    })
    Write-Host "Stash re-applied in $repoPath; kept the newer content of $($newer -join ', ')" -ForegroundColor Yellow
    return ,[string[]]$differing
}

function Invoke-SafePull {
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

    # git stash push (without -u) never touches untracked files, so an
    # untracked-only tree (e.g. this repo's deliberately-uncommitted
    # skills/synced scratch items) must not count as "has changes to stash" -
    # otherwise the push below is a silent no-op ("No local changes to
    # save", exit 0) and $stashRef ends up pointing at whatever unrelated
    # stash already happened to be on top of the stack.
    $trackedChanges = git status --porcelain | Where-Object { $_ -notmatch '^\?\? ' }
    $stashRef = $null

    if ($trackedChanges) {
        $stashCountBefore = (git stash list).Count

        Write-Host "Stashing changes in $repoPath" -ForegroundColor Green
        $stashOutput = git stash push -m "auto-script-stash" 2>&1
        $stashOutput | ForEach-Object { Write-Host $_ }
        if ($LASTEXITCODE -ne 0) {
            Add-SafePullFailure $repoPath "Stash push failed - aborting pull rather than risk operating on the wrong stash"
            return
        }

        $stashCountAfter = (git stash list).Count
        if ($stashCountAfter -le $stashCountBefore) {
            # 'git status' lists a moved gitlink (nested repo recorded as mode
            # 160000, e.g. a subfolder that is its own repo with no .gitmodules
            # entry) as modified, but 'git stash' never stashes gitlinks and
            # reports "No local changes to save". Nothing to protect, so the
            # pull can proceed; $stashRef stays $null so nothing is re-applied.
            if (($stashOutput -join "`n") -match 'No local changes to save') {
                Write-Host "Only gitlink (nested repo) changes in $repoPath - nothing stashable, continuing pull without a stash" -ForegroundColor Yellow
            }
            else {
                Add-SafePullFailure $repoPath "Stash push reported success but created no new entry - aborting pull rather than risk re-applying an unrelated stash"
                return
            }
        }
        else {
            # Capture the exact commit this push created, rather than relying on
            # bare 'stash@{0}' later - another process (or a concurrent skill run)
            # can push/pop stashes on this repo in between, which previously
            # caused an unrelated, stale stash to be re-applied and misreported
            # as a fresh conflict.
            $stashRef = git rev-parse "stash@{0}"
        }
    }

    git fetch

    $local  = git rev-parse HEAD
	$remote = git rev-parse "@{u}"
	$base   = git merge-base HEAD "@{u}"

    if ($local -eq $remote) {
        Write-Host "Up to date"
    }
    elseif ($local -eq $base) {
        Write-Host "Fast-forwarding"
        git merge --ff-only "@{u}"
    }
    elseif ($remote -eq $base) {
        Write-Host "Ahead of upstream; nothing to pull"
    }
    else {
        Write-Host "Diverged; merging $repoPath" -ForegroundColor Yellow
        git merge "@{u}" --no-edit
        if ($LASTEXITCODE -ne 0 -and -not (Complete-SupersetMerge $repoPath)) {
            Add-SafePullFailure $repoPath "Merge conflict - aborting merge, resolve manually"
            git merge --abort
        } else {
            Write-Host "Merged $repoPath"
        }
    }

    if ($stashRef) {
        Write-Host "Re-applying stash in $repoPath" -ForegroundColor Green

        git stash apply --quiet $stashRef
        $applyFailed = $LASTEXITCODE -ne 0
        $differing = $null
        if ($applyFailed) {
            $differing = Restore-StashAroundNewerFiles $repoPath $stashRef
        }

        if ($applyFailed -and $null -eq $differing) {
            $dropRef = Find-StashRefBySha $stashRef
            # Conflict markers, if any, stay in the work tree and GitCommit.ps1 skips this repository until they are
            # resolved; an apply git refused before merging ("would be overwritten") changed nothing.
            Add-SafePullFailure $repoPath "Conflict during stash apply - stash kept as $dropRef ($stashRef), resolve manually then run: git stash drop $dropRef"
        } elseif ($differing.Count -gt 0) {
            $dropRef = Find-StashRefBySha $stashRef
            Add-SafePullFailure $repoPath "Stash re-applied except $($differing -join ', '), written again during the pull: the work tree keeps that newer content, the stashed version stays in $dropRef ($stashRef); compare them, then run: git stash drop $dropRef"
        } else {
            # 'git stash drop' only accepts a stash@{n} form, not a raw sha,
            # so resolve the commit we captured back to its current position.
            $dropRef = Find-StashRefBySha $stashRef
            if ($dropRef) {
                git stash drop $dropRef
            } else {
                Write-Host "Could not locate stash $stashRef to drop in $repoPath - leaving it in the stash list" -ForegroundColor Yellow
            }
        }

        if (git diff --name-only --diff-filter=U) {
            Write-Host "Unresolved conflicts remain in $repoPath!" -ForegroundColor Red
        }
    }
}
