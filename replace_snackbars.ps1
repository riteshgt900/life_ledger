$libPath = "C:\Projects\AI_Projects\ExpenseTracker\Project\life_ledger\lib"
$importLine = "import 'package:life_ledger/core/utils/app_toast.dart';"

$files = Get-ChildItem -Path $libPath -Recurse -Filter "*.dart" | 
    Where-Object { (Get-Content $_.FullName -Raw -Encoding UTF8) -match "showSnackBar" }

Write-Host "Processing $($files.Count) files..."

foreach ($file in $files) {
    $content = Get-Content $file.FullName -Raw -Encoding UTF8
    $original = $content
    
    # Add import if not already present
    if ($content -notmatch "app_toast.dart") {
        # Insert after first import line
        $content = $content -replace "(import 'package:flutter/material\.dart';)", "`$1`nimport 'package:life_ledger/core/utils/app_toast.dart';"
        # Fallback: insert after first import line of any kind
        if ($content -notmatch "app_toast.dart") {
            $content = $content -replace "(import [^\r\n]+;)", "`$1`nimport 'package:life_ledger/core/utils/app_toast.dart';"
        }
    }

    # Pattern 1: Multi-line SnackBar with content: Text('msg') and backgroundColor and behavior
    # ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('...'), backgroundColor: ..., behavior: ...));
    $content = [regex]::Replace($content, 
        "ScaffoldMessenger\.of\(context\)\.showSnackBar\(\s*SnackBar\(\s*content:\s*Text\('([^']+)'\),\s*backgroundColor:\s*AnalysisColors\.(?:expense|expenseDim)[^)]*(?:behavior:[^)]+)?\s*\)\s*\);",
        "AppToast.show(context, '`$1', type: 'error');",
        [System.Text.RegularExpressions.RegexOptions]::Singleline)

    # Pattern 2: Same but with income/secondary (success) bg color
    $content = [regex]::Replace($content,
        "ScaffoldMessenger\.of\(context\)\.showSnackBar\(\s*SnackBar\(\s*content:\s*Text\('([^']+)'\),\s*backgroundColor:\s*AnalysisColors\.(?:income|accentSecondary)[^)]*(?:behavior:[^)]+)?\s*\)\s*\);",
        "AppToast.show(context, '`$1', type: 'success');",
        [System.Text.RegularExpressions.RegexOptions]::Singleline)

    # Pattern 3: SnackBar with double-quoted strings and expense bg
    $content = [regex]::Replace($content,
        'ScaffoldMessenger\.of\(context\)\.showSnackBar\(\s*SnackBar\(\s*content:\s*Text\("([^"]+)"\),\s*backgroundColor:\s*AnalysisColors\.(?:expense|expenseDim)[^)]*\s*\)\s*\);',
        'AppToast.show(context, "$1", type: ''error'');',
        [System.Text.RegularExpressions.RegexOptions]::Singleline)

    # Pattern 4: Multi-line SnackBar with Text(variable) and expense
    $content = [regex]::Replace($content,
        "ScaffoldMessenger\.of\(context\)\.showSnackBar\(\s*SnackBar\(\s*content:\s*Text\(([a-zA-Z_?!.]+)\),\s*backgroundColor:\s*AnalysisColors\.expense[^)]*\s*\)\s*\);",
        "AppToast.show(context, `$1, type: 'error');",
        [System.Text.RegularExpressions.RegexOptions]::Singleline)

    # Pattern 5: Simple SnackBar with single-quoted string, no bg color
    $content = [regex]::Replace($content,
        "ScaffoldMessenger\.of\(context\)\.showSnackBar\(\s*SnackBar\(\s*content:\s*Text\('([^']+)'\)\s*,?\s*\)\s*\);",
        "AppToast.show(context, '`$1');",
        [System.Text.RegularExpressions.RegexOptions]::Singleline)

    # Pattern 6: Simple SnackBar with const string
    $content = [regex]::Replace($content,
        "ScaffoldMessenger\.of\(context\)\.showSnackBar\(\s*SnackBar\(\s*content:\s*const\s+Text\('([^']+)'\)[^)]*\s*\)\s*\);",
        "AppToast.show(context, '`$1');",
        [System.Text.RegularExpressions.RegexOptions]::Singleline)

    # Pattern 7: Complex multi-line with variables like '$e', 'Data: $name', etc.
    # Catch-all: replace any remaining ScaffoldMessenger block
    $content = [regex]::Replace($content,
        "ScaffoldMessenger\.of\(context\)\.showSnackBar\([^;]{0,500}?\);",
        { param($m)
            $raw = $m.Value
            # Try to extract message
            $msgMatch = [regex]::Match($raw, "content:\s*(?:const\s+)?Text\((.+?)\)", [System.Text.RegularExpressions.RegexOptions]::Singleline)
            if ($msgMatch.Success) {
                $msg = $msgMatch.Groups[1].Value.Trim()
                # Determine type
                if ($raw -match "AnalysisColors\.(?:expense|expenseDim)") {
                    "AppToast.show(context, $msg, type: 'error');"
                } elseif ($raw -match "AnalysisColors\.(?:income|accentSecondary)") {
                    "AppToast.show(context, $msg, type: 'success');"
                } elseif ($raw -match "AnalysisColors\.accentTertiary") {
                    "AppToast.show(context, $msg, type: 'warning');"
                } else {
                    "AppToast.show(context, $msg);"
                }
            } else {
                $raw  # Leave untouched if we can't parse it
            }
        },
        [System.Text.RegularExpressions.RegexOptions]::Singleline)

    if ($content -ne $original) {
        Set-Content -Path $file.FullName -Value $content -Encoding UTF8 -NoNewline
        Write-Host "Updated: $($file.Name)"
    } else {
        Write-Host "No change: $($file.Name)"
    }
}

Write-Host "Done!"
