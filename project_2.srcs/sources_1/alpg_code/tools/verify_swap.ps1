$ErrorActionPreference = "Stop"

$inputFile = "function_new.pbd"
$outputFile = "function_new_swapped.pbd"

Write-Host "Reading original file: $inputFile"
$originalData = [System.IO.File]::ReadAllBytes($inputFile)

Write-Host "Reading converted file: $outputFile"
$swappedData = [System.IO.File]::ReadAllBytes($outputFile)

Write-Host "`nVerifying endianness swap for first 10 blocks:"
Write-Host "Block | Original (hex)            | Swapped (hex)            | Status"
Write-Host "------|---------------------------|---------------------------|--------"

for ($i = 0; $i -lt [Math]::Min(10, $originalData.Length / 4); $i++) {
    $offset = $i * 4
    
    $origHex = "{0:X2} {1:X2} {2:X2} {3:X2}" -f $originalData[$offset], $originalData[$offset+1], $originalData[$offset+2], $originalData[$offset+3]
    $swapHex = "{0:X2} {1:X2} {2:X2} {3:X2}" -f $swappedData[$offset], $swappedData[$offset+1], $swappedData[$offset+2], $swappedData[$offset+3]
    
    $expectedSwapped = @($originalData[$offset+3], $originalData[$offset+2], $originalData[$offset+1], $originalData[$offset])
    $isCorrect = ($swappedData[$offset] -eq $expectedSwapped[0] -and 
                  $swappedData[$offset+1] -eq $expectedSwapped[1] -and 
                  $swappedData[$offset+2] -eq $expectedSwapped[2] -and 
                  $swappedData[$offset+3] -eq $expectedSwapped[3])
    
    $status = if ($isCorrect) { "OK" } else { "FAIL" }
    
    Write-Host ("{0,5} | {1,-25} | {2,-25} | {3}" -f $i, $origHex, $swapHex, $status)
}

Write-Host "`nVerifying all blocks..."
$numBlocks = $originalData.Length / 4
$allCorrect = $true

for ($i = 0; $i -lt $numBlocks; $i++) {
    $offset = $i * 4
    
    if ($swappedData[$offset] -ne $originalData[$offset+3] -or
        $swappedData[$offset+1] -ne $originalData[$offset+2] -or
        $swappedData[$offset+2] -ne $originalData[$offset+1] -or
        $swappedData[$offset+3] -ne $originalData[$offset]) {
        $allCorrect = $false
        Write-Host "Block $i: Mismatch!"
        break
    }
}

if ($allCorrect) {
    Write-Host "All $numBlocks blocks verified successfully!"
    Write-Host "Endianness conversion is correct."
} else {
    Write-Host "Verification failed!"
}
