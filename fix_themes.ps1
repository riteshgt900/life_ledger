$file = "C:\Projects\AI_Projects\ExpenseTracker\Project\life_ledger\lib\core\theme\color_tokens.dart"
$bytes = [System.IO.File]::ReadAllBytes($file)
$content = [System.Text.Encoding]::UTF8.GetString($bytes)

# Forest: add textOnAccent=white after expenseDim and fix remaining
$content = $content -replace "(catMiscellaneous = const Color\(0xFFA1887F\);\r\n  \}  // volcanic end placeholder)", '$1'

# For each _apply method, add textOnAccent after expenseDim line
# Forest: dark green bg, green accent luminance ~0.15 -> WHITE text on button
$content = $content -replace `
  "(  static void _applyForest[^{]+\{[^}]+expenseDim\s+=\s+const Color\(0xFFD32F2F\);)", `
  '$1`r`n    textOnAccent        = const Color(0xFFF0F4FF); // white on medium-green button'

# Sunrise: orange accent luminance ~0.23 -> WHITE text; fix expense from ~white to hot pink
$content = $content -replace `
  "expense\s+=\s+const Color\(0xFFF0F4FF\); // White-ish for contrast on Sunrise", `
  'expense             = const Color(0xFFFF4081); // Hot pink - distinct from bg'
$content = $content -replace `
  "expenseDim\s+=\s+const Color\(0xFFB0BEC5\);(\r\n.*?_applySunrise partial)", `
  'expenseDim          = const Color(0xFFD81B60);$1'

Write-Host "Step 1 done, checking..."
Write-Host ($content -match "textOnAccent" | ForEach-Object { "Found textOnAccent: $_" })

$outBytes = [System.Text.Encoding]::UTF8.GetBytes($content)
[System.IO.File]::WriteAllBytes($file, $outBytes)
Write-Host "Saved"
