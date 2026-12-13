$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $PSScriptRoot
$failures = New-Object System.Collections.Generic.List[string]

# 1. Verify expected BeeKeeper skills and reject accidental third-party skill copies
$allowedSkills = @("deliver", "project-bootstrap")
$skillsDir = Join-Path $repoRoot "skills"
$foundSkills = Get-ChildItem $skillsDir -Directory | Select-Object -ExpandProperty Name

foreach ($s in $allowedSkills) {
  $skillFile = Join-Path $skillsDir "$s\SKILL.md"
  if (-not (Test-Path $skillFile)) {
    $failures.Add("Missing required skill file: $skillFile")
    continue
  }
  $raw = Get-Content -Raw -Encoding UTF8 $skillFile
  if ($raw -notmatch "(?s)^---\r?\nname:\s*$s\r?\ndescription:") {
    $failures.Add("Invalid YAML frontmatter in $skillFile")
  }
}

foreach ($s in $foundSkills) {
  if ($allowedSkills -notcontains $s) {
    $failures.Add("Unexpected skill directory in skills/: '$s' (do not commit third-party upstream skills without explicit approval)")
  }
}

# 2. Scan tracked text files for personal paths, secret markers, or optional local blocklist entries
$forbiddenPatterns = New-Object System.Collections.Generic.List[hashtable]
@(
  @{ Label = "Hardcoded Windows user path"; Regex = "C:[/\\]Users[/\\][^/\s]+" },
  @{ Label = "Hardcoded macOS user path"; Regex = "/Users/[^/\s]+" },
  @{ Label = "Hardcoded Linux home path"; Regex = "/home/[^/\s]+" },
  @{ Label = "GitHub token marker"; Regex = "\b(ghp|gho|ghu|ghs|ghr)_[A-Za-z0-9]{20,}\b|\bgithub_pat_[A-Za-z0-9_]{20,}\b" },
  @{ Label = "AWS access key marker"; Regex = "\bAKIA[0-9A-Z]{16}\b" },
  @{ Label = "Private key header"; Regex = "-----BEGIN [A-Z ]*PRIVATE KEY-----" }
) | ForEach-Object { $forbiddenPatterns.Add($_) }

$localPatternsFile = Join-Path $repoRoot ".verify-local-patterns.txt"
if (Test-Path $localPatternsFile) {
  Get-Content -Encoding UTF8 $localPatternsFile | Where-Object { $_ -and -not $_.TrimStart().StartsWith("#") } | ForEach-Object {
    $forbiddenPatterns.Add(@{ Label = "Local blocklist match"; Regex = $_.Trim() })
  }
}

$textFiles = Get-ChildItem $repoRoot -Recurse -Force -File | Where-Object {
  $_.FullName -notmatch "[\\/]\.git[\\/]" -and
  $_.FullName -notmatch "[\\/]\.scratch[\\/]" -and
  $_.Name -ne "verify.ps1" -and
  $_.Name -ne ".verify-local-patterns.txt" -and
  $_.Extension -in @(".md", ".ps1", ".sh", ".json", ".yml", ".yaml", ".txt")
}

foreach ($file in $textFiles) {
  $content = Get-Content -Raw -Encoding UTF8 $file.FullName
  foreach ($pat in $forbiddenPatterns) {
    if ($content -match $pat.Regex) {
      $failures.Add("$($pat.Label) found in $($file.FullName)")
    }
  }
}

# 3. Validate PowerShell script syntax using native PS parser
foreach ($psFile in (Get-ChildItem (Join-Path $repoRoot "scripts") -Filter "*.ps1")) {
  $tokens = $null
  $parseErrors = $null
  [System.Management.Automation.Language.Parser]::ParseFile($psFile.FullName, [ref]$tokens, [ref]$parseErrors) | Out-Null
  if ($parseErrors -and $parseErrors.Count -gt 0) {
    foreach ($err in $parseErrors) {
      $failures.Add("PowerShell syntax error in $($psFile.Name): $($err.Message)")
    }
  }
}

# 4. Smoke-test installer in dry-run mode
$dryRunOutput = (& (Join-Path $repoRoot "scripts\install.ps1") -DryRun 2>&1) -join "`n"
if (-not $?) {
  $failures.Add("install.ps1 -DryRun failed")
} elseif ($dryRunOutput -notmatch "Would install 'deliver'" -or $dryRunOutput -notmatch "Would install 'project-bootstrap'") {
  $failures.Add("install.ps1 -DryRun did not report expected skills")
}

if ($failures.Count -gt 0) {
  Write-Output "VERIFY FAILED ($($failures.Count) issue(s)):"
  foreach ($f in $failures) {
    Write-Output "  - $f"
  }
  exit 1
}

Write-Output "[ok] BeeKeeper verification passed: $($allowedSkills.Count) skills, $($textFiles.Count) text files scanned, 0 leaks, PowerShell syntax clean, installer dry-run ok."
