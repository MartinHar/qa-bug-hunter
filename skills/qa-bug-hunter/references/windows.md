# Windows without Bash: the PowerShell commands

Use this page only when the session has **no Bash tool**, which happens on Windows without Git for Windows. If there is a
Bash tool, use the commands in SKILL.md, even on Windows. Never mix the two in one hunt.

Each block below replaces the one with the same purpose in SKILL.md. The rules are the same: change only the first
line or two, don't rewrite the rest, and read what it prints. They work in Windows PowerShell 5.1 and PowerShell 7.

**Good to know**
- Python may be called `python` or `py` instead of `python3`. Try `python --version`, then `py --version`.
- PowerShell 5.1 has no `&&`. Put commands on separate lines.
- Save test output with `| Out-File -Encoding utf8 <file>`, because `>` can write a format other tools can't read.
- A saved path such as `/c/Users/me/models` came from Git Bash. It means `C:\Users\me\models`.
- `references/regression-origin.md` needs Bash. Write *Broken since: not traced (needs Bash)*.
- Tell every subagent that there is no Bash tool, and give it the full path of this page.

## Setup 1: the run folder

```powershell
$S = "C:\path\where\the\session\started"
$S = (Resolve-Path -LiteralPath $S).ProviderPath; $Root = $S
$p = $S; while ($p -and -not (Test-Path -LiteralPath (Join-Path $p '.git'))) { $p = Split-Path -Parent $p }
if ($p) { $Root = $p }
if ($Root -eq $HOME) { $Root = $S }
$Docs = Join-Path $HOME 'Documents'
# Not a usable root: the home folder itself, a drive's top folder, a temp folder, or one that can't be written to.
$Temp = (Get-Item -LiteralPath ([IO.Path]::GetTempPath())).FullName.TrimEnd('\', '/')
if ($Root -eq $HOME -or $Root -eq [IO.Path]::GetPathRoot($Root) -or $Root -like "$Temp*") { $Root = $Docs }
$H = Join-Path $Root 'qa-bug-hunt'
try { New-Item -ItemType Directory -Force -Path $H -ErrorAction Stop | Out-Null }
catch { $H = Join-Path $Docs 'qa-bug-hunt'; New-Item -ItemType Directory -Force -Path $H | Out-Null }
$I = Join-Path $H '.gitignore'; if (-not (Test-Path -LiteralPath $I)) { [IO.File]::WriteAllText($I, "*`n") }
"== Run folder: $H"
```

## Setup 2: what the user already told you

```powershell
$V = if ($env:QA_KNOWLEDGE_DIR) { $env:QA_KNOWLEDGE_DIR } else { Join-Path (Join-Path $HOME '.qa-bug-hunter') 'knowledge' }
"== Memory folder: $V"; $R = Join-Path $V 'resources.md'
if (Test-Path -LiteralPath $R) {
  $rows = @(Get-Content -LiteralPath $R -Encoding UTF8); $rows
  $rows | Select-Object -Skip 2 | ForEach-Object {
    $p = "$(($_ -split '\|')[3])".Trim(); $q = $p -replace '^/([a-zA-Z])/', '$1:\'
    if ($p -and -not (Test-Path -LiteralPath $p) -and -not (Test-Path -LiteralPath $q)) { "MISSING: $p" }
  }
}
"== Saved tickets:"; Get-ChildItem -LiteralPath (Join-Path $V 'tickets') -Name -ErrorAction SilentlyContinue
"== Credentials: only from a credentials-file above; else ask the user"
```

## Setup 3: tickets named in the code, and the size

```powershell
$T = "C:\path\to\the\file\or\folder\being\hunted"
$V = if ($env:QA_KNOWLEDGE_DIR) { $env:QA_KNOWLEDGE_DIR } else { Join-Path (Join-Path $HOME '.qa-bug-hunter') 'knowledge' }
$Skip = '.git', 'node_modules', '.venv', 'venv', 'vendor', 'dist', 'build', 'qa-bug-hunt'
$Code = '.py', '.js', '.ts', '.jsx', '.tsx', '.vue', '.go', '.rb', '.php', '.java', '.kt', '.cs', '.rs', '.swift', '.dart', '.cpp'
$Text = $Code + '.md', '.txt', '.sql', '.html', '.css', '.yml', '.yaml'
function Files($d) {
  Get-ChildItem -LiteralPath $d -Force -ErrorAction SilentlyContinue | ForEach-Object {
    if (-not $_.PSIsContainer) { $_ } elseif ($Skip -notcontains $_.Name -and -not $_.LinkType) { Files $_.FullName }
  }
}
$all = @(Files $T | Where-Object { $_.Name -notlike '.*' -and $_.Length -lt 1MB }); $N = 0
$all | Where-Object { $Code -contains $_.Extension } | ForEach-Object { $N += [IO.File]::ReadAllLines($_.FullName).Length }
$key = '\b[A-Z][A-Z0-9]{1,9}-[0-9]+\b'; $keys = @()
$keys += $all | Where-Object { $Text -contains $_.Extension } | Select-String -CaseSensitive -AllMatches -Pattern $key |
  ForEach-Object { $_.Matches } | ForEach-Object { $_.Value }
if (Get-Command git -ErrorAction SilentlyContinue) {
  $D = if (Test-Path -LiteralPath $T -PathType Container) { $T } else { Split-Path -Parent $T }
  $log = @(git -C $D branch --show-current 2>$null) + @(git -C $D log -20 --format=%s -- $T 2>$null)
  $keys += $log | Select-String -CaseSensitive -AllMatches -Pattern "$key|#[0-9]+\b" | ForEach-Object { $_.Matches } | ForEach-Object { $_.Value }
}
$keys | Where-Object { $_ -and $_ -cnotmatch '^(UTF|SHA|ISO|CVE|CWE|RFC|MD|AES|RSA|BASE|GB|HTTP|TLS|X)-' } |
  Group-Object | Sort-Object Count -Descending | Select-Object -First 5 | ForEach-Object {
    $f = Join-Path (Join-Path $V 'tickets') "$($_.Name).md"
    if (Test-Path -LiteralPath $f) { "== TICKET $($_.Name): SAVED, read $f" } else { "== TICKET $($_.Name): read it NOW with a tracker tool" }
  }
if ($N -gt 3000) { "== LARGE: $N lines. Split it between scanners, and write coverage.md first" }
```

## Save a path or a ticket the user gives you

```powershell
$Row = '| datamodels | data-models | C:\path\datamodels | YYYY-MM-DD | shared models |'
$V = if ($env:QA_KNOWLEDGE_DIR) { $env:QA_KNOWLEDGE_DIR } else { Join-Path (Join-Path $HOME '.qa-bug-hunter') 'knowledge' }
New-Item -ItemType Directory -Force -Path $V | Out-Null; $R = Join-Path $V 'resources.md'
if (-not (Test-Path -LiteralPath $R)) { [IO.File]::WriteAllText($R, "| name | kind | path | last-verified | notes |`n|---|---|---|---|---|`n") }
[IO.File]::AppendAllText($R, "$Row`n"); Get-Content -LiteralPath $R -Encoding UTF8
```

For a ticket, write `tickets\SHOP-142.md` in the same memory folder with the Write tool, in the format from SKILL.md.

## Names in a `.env` file, never the values

```powershell
Select-String -LiteralPath 'C:\path\.env' -CaseSensitive -Pattern '^\s*(?:export\s+)?([A-Z][A-Z0-9_]*)\s*=' | ForEach-Object { $_.Matches[0].Groups[1].Value }
```

Never open the file with `Get-Content` or `type`: both copy the secrets into the conversation.

## Starting state, and the read-only check

Run it with `$W = 'before'` in phase 0, once per repo, and with `$W = 'after'` before the report. It doesn't need git. It
skips dependency, build, and cache folders by name.

```powershell
$W = 'before'; $Repo = "C:\path\repo"; $B = "C:\path\qa-bug-hunt\signals"
New-Item -ItemType Directory -Force -Path $B | Out-Null
$Repo = (Resolve-Path -LiteralPath $Repo).ProviderPath; $Name = Split-Path -Leaf $Repo
$Skip = '.git', 'qa-bug-hunt', 'node_modules', '.venv', 'venv', '__pycache__', '.pytest_cache', '.mypy_cache', '.ruff_cache',
  '.gradle', '.next', '.nuxt', 'target', 'build', 'dist', 'bin', 'obj', 'coverage', '.vs'
function Files($d) {
  Get-ChildItem -LiteralPath $d -Force -ErrorAction SilentlyContinue | ForEach-Object {
    if (-not $_.PSIsContainer) { $_ } elseif ($Skip -notcontains $_.Name -and -not $_.LinkType) { Files $_.FullName }
  }
}
$lines = @(Files $Repo | Where-Object { $_.Extension -ne '.pyc' -and $_.Name -ne '.coverage' } | ForEach-Object {
  "$((Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash)  $($_.FullName.Substring($Repo.Length))" } | Sort-Object)
$Out = Join-Path $B "$W-$Name.txt"; [IO.File]::WriteAllLines($Out, [string[]]$lines)
if (-not $lines) { "FAILED: no files found, check `$Repo" }
elseif ($W -eq 'after') {
  $d = Compare-Object @(Get-Content -LiteralPath (Join-Path $B "before-$Name.txt") -Encoding UTF8) @(Get-Content -LiteralPath $Out -Encoding UTF8)
  if ($d) { $d | ForEach-Object { "$($_.SideIndicator) $($_.InputObject)" } } else { 'UNCHANGED' }
} else { "$($lines.Count) files recorded in $Out" }
```

## Report name and report check

`(Get-Date).ToUniversalTime().ToString('yyyyMMdd-HHmmss')` gives the time for the file name. Then check the report. All
four numbers must equal the number of findings:

```powershell
$F = "C:\path\bug-report.md"
foreach ($k in 'In short', 'Status', 'Expected because', 'Control') { "${k}: $(@(Select-String -LiteralPath $F -CaseSensitive -Pattern "^- \**$k").Count)" }
```
