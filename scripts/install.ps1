param(
  [string]$TargetDir = (Join-Path $HOME ".gemini\config\skills"),
  [switch]$DryRun,
  [switch]$InstallBase
)

$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $PSScriptRoot
$sourceSkillsDir = Join-Path $repoRoot "skills"
$beekeeperSkills = @("deliver", "project-bootstrap")
$requiredBaseSkills = @(
  "grilling",
  "grill-with-docs",
  "domain-modeling",
  "to-spec",
  "to-tickets",
  "implement",
  "tdd",
  "code-review",
  "setup-matt-pocock-skills"
)

if (-not $DryRun) {
  New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null
}

foreach ($skill in $beekeeperSkills) {
  $src = Join-Path $sourceSkillsDir $skill
  $dst = Join-Path $TargetDir $skill
  if (-not (Test-Path (Join-Path $src "SKILL.md"))) {
    throw "Missing source skill: $src"
  }
  if ($DryRun) {
    Write-Output "[dry-run] Would install '$skill' -> $dst"
  } else {
    New-Item -ItemType Directory -Force -Path $dst | Out-Null
    Copy-Item -Recurse -Force (Join-Path $src "*") $dst
    Write-Output "[installed] $skill -> $dst"
  }
}

$missingBase = @()
foreach ($base in $requiredBaseSkills) {
  if (-not (Test-Path (Join-Path $TargetDir "$base\SKILL.md"))) {
    $missingBase += $base
  }
}

if ($missingBase.Count -eq 0) {
  Write-Output "[ok] All 9 Matt Pocock base skills found in $TargetDir"
} else {
  Write-Output "[warn] Missing Matt Pocock base skills ($($missingBase.Count)): $($missingBase -join ', ')"
  if ($InstallBase -and -not $DryRun) {
    Write-Output "[info] Attempting upstream install via npx skills add mattpocock/skills ..."
    npx --yes skills add mattpocock/skills
  } else {
    Write-Output "[hint] Install the Matt Pocock base skills from their official upstream source (e.g. 'npx skills add mattpocock/skills'), or run /project-bootstrap inside Antigravity."
  }
}
