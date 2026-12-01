$ErrorActionPreference = 'Stop'

# PreBuild is a job from the nightly-publish-main workflow
if ($env:GITHUB_JOB -eq "PreBuild") {
    Write-Host "Skipping assets fetching"
    exit 0
}

# The Enterprise data file needs the data license key, which common-ci puts
# into the environment as _51DEGREES_LICENSE_KEY before this runs. Without it,
# as in a build with no secrets, only the free file is fetched.
$assets = @('51Degrees-LiteIpiV41.ipi')
if ($env:_51DEGREES_LICENSE_KEY) {
    $assets += '51Degrees-EnterpriseIpiV41.ipi'
} else {
    Write-Output "::warning file=$($MyInvocation.ScriptName),line=$($MyInvocation.ScriptLineNumber),title=No Data License::_51DEGREES_LICENSE_KEY is not set, so the Enterprise data file was not fetched."
}

./steps/fetch-assets.ps1 -Assets $assets

# The tests look for the data file under the repository, but the shared step
# fetches into ./assets at the workspace root. Link rather than copy - the
# Enterprise file is several GB.
$repoAssets = New-Item -ItemType Directory -Force -Path "$PSScriptRoot/../assets"
foreach ($asset in $assets) {
    $fetched = Join-Path $PWD "assets/$asset"
    if (Test-Path $fetched) {
        New-Item -ItemType SymbolicLink -Force -Target $fetched -Path (Join-Path $repoAssets $asset) | Out-Null
        Write-Host "Linked '$asset' into $repoAssets"
    } else {
        Write-Warning "Asset '$asset' was not fetched into $fetched"
    }
}
