param (
    [Parameter(Mandatory=$true)]
    [string]$RepoName
)

# Run the cloud integration tests, which need a resource key. The cloud tests
# fall back to a mocked HTTP client when no key is supplied, so this simply
# surfaces the key (if present) via the resource_key environment variable the
# tests read. common-ci puts the organization secret into the environment
# under its own name, _51DEGREES_RESOURCE_KEY_BESPOKE, before this runs.

if ($env:_51DEGREES_RESOURCE_KEY_BESPOKE) {
    $env:resource_key = $env:_51DEGREES_RESOURCE_KEY_BESPOKE
}

./php/run-integration-tests.ps1 -RepoName $RepoName

exit $LASTEXITCODE
