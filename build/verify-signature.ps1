# Fails unless the file has a valid Authenticode signature from the expected signer.
param(
    [Parameter(Mandatory)]
    [string]$Path,

    [Parameter(Mandatory)]
    [string]$Signer
)

$ErrorActionPreference = 'Stop'

$signature = Get-AuthenticodeSignature -LiteralPath $Path
if ($signature.Status -ne 'Valid') {
    throw "Signature check failed for ${Path}: $($signature.Status). $($signature.StatusMessage)"
}

$actual = $signature.SignerCertificate.GetNameInfo('SimpleName', $false)
if ($actual -cne $Signer) {
    throw "Unexpected signer of ${Path}: '$actual', expected '$Signer'."
}
Write-Host "Valid signature by $actual"
