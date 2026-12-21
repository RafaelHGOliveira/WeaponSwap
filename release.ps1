# Releases WeaponSwap: test, bump the .toc, commit, tag, push, zip, upload to CurseForge,
# copy into the game. Usage: pwsh -File release.ps1 1.3.2 path\to\changelog.md
param(
  [Parameter(Mandatory)][ValidatePattern('^\d+\.\d+\.\d+$')][string]$Version,
  [Parameter(Mandatory)][string]$Changelog,
  [switch]$DryRun
)
$ErrorActionPreference = 'Stop'

$ProjectId = 1809071
$GameVersion = 17053 # WoW Forever 1.60.1 on CurseForge
$TokenFile = "$HOME\.config\curseforge\api-token"
$AddOns = 'C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns\WeaponSwap'

function Assert-Ok($what) { if ($LASTEXITCODE -ne 0) { throw "$what failed (exit $LASTEXITCODE)" } }

if (-not [IO.Path]::IsPathRooted($Changelog)) { $Changelog = Join-Path $PSScriptRoot $Changelog }
$notes = Get-Content -Raw -LiteralPath $Changelog
$tag = "v$Version"
$zip = Join-Path ([IO.Path]::GetTempPath()) "WeaponSwap-$Version.zip"
$metadata = @{
  changelog     = $notes
  changelogType = 'markdown'
  displayName   = "WeaponSwap $Version"
  gameVersions  = @($GameVersion)
  releaseType   = 'release'
}
$ghArgs = @('release', 'create', $tag, $zip, '--title', $metadata.displayName, '--notes-file', $Changelog)
if ($DryRun) {
  [ordered]@{
    curseForgeProject = $ProjectId
    curseForgeMetadata = $metadata
    githubArguments = $ghArgs
  } | ConvertTo-Json -Depth 4
  return
}

Set-Location $PSScriptRoot
if (git status --porcelain) { throw 'working tree is not clean: commit or stash first' }
if ((git branch --show-current) -ne 'main') { throw 'not on main' }
if (git tag --list $tag) { throw "tag $tag already exists" }

& "$PSScriptRoot/tests/test_release.ps1"
gh auth status --active --hostname github.com *> $null; Assert-Ok 'GitHub authentication'
$token = (Get-Content -Raw $TokenFile).Trim()
if (-not $token) { throw 'CurseForge token is empty' }

uv run -q tests/test_locales.py; Assert-Ok 'tests' # runs test_macros.py first
uv run -q tests/test_description.py; Assert-Ok 'description'
$previous = git describe --tags --abbrev=0 2>$null

$toc = Get-Content -Raw WeaponSwap.toc
$bumped = $toc -replace '(?m)^## Version: .*$', "## Version: $Version"
if ($bumped -ceq $toc) { throw "WeaponSwap.toc already says $Version" }
Set-Content WeaponSwap.toc $bumped -NoNewline
git commit -q -am "Release $Version"; Assert-Ok 'commit'
git archive --format=zip --prefix=WeaponSwap/ -o $zip HEAD; Assert-Ok 'archive'
git tag $tag; Assert-Ok 'tag'
git push -q --atomic origin main "refs/tags/$tag"; Assert-Ok 'push'

$headers = @{ 'X-Api-Token' = $token }
$upload = Invoke-RestMethod -Method Post -Headers $headers `
  -Uri "https://wow.curseforge.com/api/projects/$ProjectId/upload-file" `
  -Form @{ metadata = ($metadata | ConvertTo-Json -Compress); file = Get-Item $zip }
"CurseForge file $($upload.id)"

# Wago pulls releases from GitHub (project aNergB62); the WowUp Hub installs the zip attached to it.
gh @ghArgs; Assert-Ok "GitHub release after CurseForge file $($upload.id)"

Copy-Item WeaponSwap.lua, WeaponSwap.toc, Locales $AddOns -Recurse -Force
"v$Version released and copied to $AddOns"
# The upload API does not touch the project page: AGENTS.md says how its description is updated.
if ($previous -and (git diff --name-only $previous HEAD -- docs/curseforge.md)) {
  "docs/curseforge.md changed since ${previous}: update the CurseForge project page (AGENTS.md, CurseForge description)."
}
