$libPath = "C:\Projects\AI_Projects\ExpenseTracker\Project\life_ledger\lib"

# Dictionary of mojibake replacements -> correct text
$replacements = @{
    # Em dash mojibake (most common)
    'â€"'  = [char]0x2014   # —
    'â€™'  = [char]0x2019   # '
    'â€œ'  = [char]0x201C   # "
    'â€\u009D' = [char]0x201D  # "
    # Copyright mojibake
    'Â©'   = [char]0x00A9   # ©
    # Other common
    'â€¦'  = [char]0x2026   # …
    'â€¢'  = [char]0x2022   # •
    'Ã©'   = [char]0x00E9   # é
    'â€˜'  = [char]0x2018   # '
}

$files = Get-ChildItem -Path $libPath -Recurse -Filter "*.dart"
$changed = 0

foreach ($file in $files) {
    # Read as raw bytes and re-interpret as UTF8
    $bytes = [System.IO.File]::ReadAllBytes($file.FullName)
    $content = [System.Text.Encoding]::UTF8.GetString($bytes)
    $original = $content
    
    foreach ($bad in $replacements.Keys) {
        $good = $replacements[$bad]
        $content = $content.Replace($bad, $good)
    }
    
    if ($content -ne $original) {
        $outBytes = [System.Text.Encoding]::UTF8.GetBytes($content)
        [System.IO.File]::WriteAllBytes($file.FullName, $outBytes)
        Write-Host "Fixed: $($file.Name)"
        $changed++
    }
}

Write-Host "Done. Fixed $changed files."
