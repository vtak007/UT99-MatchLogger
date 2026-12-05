# convert-html-utf8.ps1 - Convert pre-Rev 7 match .html files (UTF-16LE) to UTF-8.
#
# MatchLogger before MLFileWriter Rev 7 wrote UTF-16LE without a BOM while declaring
# charset="UTF-8", so browsers showed raw markup. Safe to re-run: UTF-8 files are copied as-is.
# Dropbox folders must be "available offline" first, or online-only files fail to read.
#
# Usage:
#   pwsh ./tools/convert-html-utf8.ps1 -Src <html folder> -Dst <new folder> [-Limit N]
#   -Limit N  converts only the first N files (trial run)
param(
    [Parameter(Mandatory)][string]$Src,
    [Parameter(Mandatory)][string]$Dst,
    [int]$Limit = 0
)
# Copies every *.html from $Src to $Dst. UTF-16LE files (BOM-less "<\0" start, or FF FE BOM)
# are re-encoded as UTF-8 without BOM; anything else is copied byte-for-byte. Originals untouched.
$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Force -Path $Dst | Out-Null
$utf8   = New-Object System.Text.UTF8Encoding($false)
$utf16  = New-Object System.Text.UnicodeEncoding($false, $false, $true)  # throws on invalid data
$files  = Get-ChildItem -LiteralPath $Src -Filter *.html -File | Sort-Object Name
if ($Limit -gt 0) { $files = $files | Select-Object -First $Limit }
$conv = 0; $copied = 0; $failed = @()
foreach ($f in $files) {
    try {
        $b   = [IO.File]::ReadAllBytes($f.FullName)
        $out = Join-Path $Dst $f.Name
        $off = -1
        if ($b.Length -ge 2 -and $b[0] -eq 0xFF -and $b[1] -eq 0xFE) { $off = 2 }
        elseif ($b.Length -ge 2 -and $b[0] -eq 0x3C -and $b[1] -eq 0) { $off = 0 }
        if ($off -ge 0) {
            $text = $utf16.GetString($b, $off, $b.Length - $off)
            [IO.File]::WriteAllText($out, $text, $utf8)
            (Get-Item -LiteralPath $out).LastWriteTime = $f.LastWriteTime
            $conv++
        } else {
            Copy-Item -LiteralPath $f.FullName -Destination $out
            $copied++
        }
    } catch {
        $failed += "$($f.Name): $($_.Exception.Message)"
    }
}
"Processed: $($files.Count)  Converted: $conv  Copied unchanged: $copied  Failed: $($failed.Count)"
$failed | ForEach-Object { "  FAIL $_" }
