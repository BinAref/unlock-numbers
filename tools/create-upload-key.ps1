param([string]$Keytool = "keytool")
$ErrorActionPreference = 'Stop'
$androidDir = Join-Path $PSScriptRoot '..\android'
$keyFile = Join-Path $androidDir 'unlock-upload.jks'
$configFile = Join-Path $androidDir 'key.properties'
if ((Test-Path $keyFile) -or (Test-Path $configFile)) { throw 'An upload key or signing configuration already exists.' }
$bytes = New-Object byte[] 32
$rng = [Security.Cryptography.RandomNumberGenerator]::Create()
$rng.GetBytes($bytes)
$rng.Dispose()
$env:UNLOCK_KEY_PASSWORD = [Convert]::ToBase64String($bytes)
try {
    & $Keytool -genkeypair -keystore $keyFile -storetype PKCS12 -alias upload -keyalg RSA -keysize 3072 -validity 10000 -storepass:env UNLOCK_KEY_PASSWORD -keypass:env UNLOCK_KEY_PASSWORD -dname 'CN=Unlock Numbers Upload, O=BinAref'
    if ($LASTEXITCODE -ne 0) { throw 'Key generation failed.' }
    [IO.File]::WriteAllLines($configFile, @('storeFile=unlock-upload.jks','keyAlias=upload',"storePassword=$env:UNLOCK_KEY_PASSWORD","keyPassword=$env:UNLOCK_KEY_PASSWORD"))
} finally { Remove-Item Env:UNLOCK_KEY_PASSWORD }
