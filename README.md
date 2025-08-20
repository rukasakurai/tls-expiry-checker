# TLS Expiry Checker

PowerShell utility to check TLS/SSL certificate expiration dates for a list of domains using .NET APIs (works in PowerShell 7+).

## What it does
Reads `domains.txt` (one domain per line) and prints each domain with the certificate expiration date (NotAfter) in GMT. This uses a native PowerShell implementation (`check_ssl_expiry.ps1`) so OpenSSL is not required.

## Requirements
- PowerShell 7+ (pwsh) is recommended. The script uses .NET's SslStream to fetch the remote certificate.

## Files
- `check_ssl_expiry.ps1` — PowerShell script that performs the checks using SslStream.
- `domains.txt` — newline-separated domains to check.
- `domains.txt.sample` — example domains file you can copy to `domains.txt`.
- `.gitignore` — ignores `domains.txt` so you don't accidentally commit private/production hosts.

## Usage
From PowerShell 7 (recommended):

```powershell
# Run the PowerShell script from the repository directory
pwsh -NoProfile -File .\check_ssl_expiry.ps1
```

Or in the current pwsh session:

```powershell
.\check_ssl_expiry.ps1
```

## `domains.txt` format
One domain per line, e.g.:

```
example.com
api.example.com
```

Do not include protocol (https://) or port. The script connects to port 443 by default.

## Create your own `domains.txt`
Copy the sample file to create your own local list (this file is gitignored):

```powershell
# From the repository root
Copy-Item -Path domains.txt.sample -Destination domains.txt
```

Edit `domains.txt` and replace the sample entries with your domains. `domains.txt` is listed in `.gitignore` to avoid committing sensitive host lists.

## Example output
```
Domain                         Expiration Date
example.com    Mar 01 12:00:00 2026 GMT
api.example.com    Mar 02 12:00:00 2026 GMT
```