$ErrorActionPreference = "Stop"

$inputFile = "function_new.pbd"
$outputFile = "function_new_swapped.pbd"

Write-Host "Reading input file: $inputFile"
$data = [System.IO.File]::ReadAllBytes($inputFile)
$fileSize = $data.Length

Write-Host "File size: $fileSize bytes"

if ($fileSize % 4 -ne 0) {
    Write-Host "Warning: File size is not a multiple of 4, last $($fileSize % 4) bytes will not be converted"
}

$num4bBlocks = $fileSize / 4
Write-Host "4-byte blocks: $num4bBlocks"

$swappedData = New-Object byte[] $fileSize

for ($i = 0; $i -lt $num4bBlocks; $i++) {
    $offset = $i * 4
    
    $swappedData[$offset] = $data[$offset + 3]
    $swappedData[$offset + 1] = $data[$offset + 2]
    $swappedData[$offset + 2] = $data[$offset + 1]
    $swappedData[$offset + 3] = $data[$offset]
}

Write-Host "Writing output file: $outputFile"
[System.IO.File]::WriteAllBytes($outputFile, $swappedData)

Write-Host "Conversion completed!"
Write-Host "Original file: $inputFile ($fileSize bytes)"
Write-Host "Converted file: $outputFile ($fileSize bytes)"
