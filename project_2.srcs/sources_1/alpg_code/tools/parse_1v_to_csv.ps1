# Parse 1.v for "address = 0x..., val = ..." pairs in order and write CSV
$src = 'e:\code\alpg_code\1.v'
$out = 'e:\code\alpg_code\sim\cfg_regs.csv'
$bak = "$out.bak"

if (-Not (Test-Path $src)) {
    Write-Error "Source file not found: $src"
    exit 1
}

# Backup existing CSV
if (Test-Path $out) {
    Copy-Item -Path $out -Destination $bak -Force
    Write-Output "Backed up existing $out to $bak"
}

$lines = Get-Content -Path $src -Encoding UTF8
$result = @()

foreach ($line in $lines) {
    if ($line -match 'address\s*=\s*0x([0-9a-fA-F]+)\s*,\s*val\s*=\s*(0x[0-9a-fA-F]+|\d+)') {
        $addrHex = $matches[1]
        $valStr = $matches[2]
        try {
            if ($valStr -match '^0x') { $val = [Convert]::ToUInt64($valStr,16) }
            else { $val = [UInt64]$valStr }
            $addr = [Convert]::ToUInt64($addrHex,16)
            $formatted = ('0x{0:X8},0x{1:X8}' -f $addr, $val)
            $result += $formatted
        } catch {
            Write-Warning "Failed to parse line: $line"
        }
    }
}

# Write output CSV with header
"addr,data" | Out-File -FilePath $out -Encoding UTF8
if ($result.Count -gt 0) {
    $result | Out-File -FilePath $out -Encoding UTF8 -Append
    Write-Output "Wrote $($result.Count) entries to $out"
} else {
    Write-Output "No address/val pairs found in $src; wrote header only to $out"
}
