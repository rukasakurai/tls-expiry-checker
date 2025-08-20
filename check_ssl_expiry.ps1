<#
PowerShell-native TLS expiry checker.
Uses .NET TcpClient and SslStream to retrieve the server certificate and print its NotAfter date.

This avoids calling openssl and works reliably under PowerShell 7.
#>

$input = 'domains.txt'
if (-not (Test-Path $input)) {
    Write-Error "Missing $input"
    exit 1
}

function Get-TlsExpiry {
    param(
        [string]$HostName,
        [int]$Port = 443,
        [int]$TimeoutMs = 10000
    )
    try {
        $client = New-Object System.Net.Sockets.TcpClient
        $iar = $client.BeginConnect($HostName, $Port, $null, $null)
        if (-not $iar.AsyncWaitHandle.WaitOne($TimeoutMs)) {
            $client.Close()
            return @{ Host=$HostName; Error='CONNECT_TIMEOUT' }
        }
        $client.EndConnect($iar)
        $stream = $client.GetStream()
        $ssl = New-Object System.Net.Security.SslStream($stream, $false, ({$true}))
        $ssl.AuthenticateAsClient($HostName)
        $cert = $ssl.RemoteCertificate
        if (-not $cert) {
            $ssl.Close()
            $client.Close()
            return @{ Host=$HostName; Error='NO_CERT' }
        }
        $x509 = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2 $cert
        $notAfter = $x509.NotAfter.ToUniversalTime().ToString('MMM dd HH:mm:ss yyyy') + ' GMT'
        $ssl.Close()
        $client.Close()
        return @{ Host=$HostName; Expiry=$notAfter }
    } catch {
        if ($client) { try { $client.Close() } catch {} }
        return @{ Host=$HostName; Error = $_.Exception.GetType().Name }
    }
}

Write-Output "Domain                         Expiration Date"

# Read file as raw text and split on newlines so the final line is included even if there's no trailing newline
$raw = Get-Content -Path $input -Raw -ErrorAction Stop
$lines = $raw -split "\r?\n"
foreach ($line in $lines) {
    $d = $line.Trim()
    if ([string]::IsNullOrWhiteSpace($d)) { continue }
    $res = Get-TlsExpiry -HostName $d -Port 443 -TimeoutMs 10000
    if ($res.Expiry) {
        Write-Output ("{0}    {1}" -f $res.Host, $res.Expiry)
    } else {
        Write-Output ("{0}    ERROR ({1})" -f $res.Host, $res.Error)
    }
}
