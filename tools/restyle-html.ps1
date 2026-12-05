# restyle-html.ps1 - Apply the current MatchLogger theme to existing match .html files.
#
# Replaces the contents of each file's <style> block with tools/starship.css (the same CSS
# that MatchLogger.uc's WriteHTMLHeader writes). Markup is untouched. Writes copies to -Dst;
# originals are left alone. UTF-16LE inputs (pre-Rev 7) are converted to UTF-8 on the way.
# Files without a <style> block are copied unchanged and listed. Safe to re-run.
#
# Usage:
#   pwsh ./tools/restyle-html.ps1 -Src <html folder> -Dst <new folder> [-Css <file>] [-Limit N]
param(
    [Parameter(Mandatory)][string]$Src,
    [Parameter(Mandatory)][string]$Dst,
    [string]$Css = (Join-Path $PSScriptRoot 'starship.css'),
    [int]$Limit = 0
)
$ErrorActionPreference = 'Stop'
if ((Resolve-Path -LiteralPath $Src).Path -eq [IO.Path]::GetFullPath($Dst)) { throw "-Dst must differ from -Src." }
$cssText = ([IO.File]::ReadAllText($Css)).TrimEnd()
New-Item -ItemType Directory -Force -Path $Dst | Out-Null
$utf8  = New-Object System.Text.UTF8Encoding($false)
$utf8s = New-Object System.Text.UTF8Encoding($false, $true)          # strict decode
$utf16 = New-Object System.Text.UnicodeEncoding($false, $false, $true)
$rx    = [regex]'(?s)(<style>\r?\n).*?(\r?\n[ \t]*</style>)'
$files = Get-ChildItem -LiteralPath $Src -Filter *.html -File | Sort-Object Name
if ($Limit -gt 0) { $files = $files | Select-Object -First $Limit }
$styled = 0; $nostyle = @(); $failed = @()
foreach ($f in $files) {
    try {
        $b   = [IO.File]::ReadAllBytes($f.FullName)
        $out = Join-Path $Dst $f.Name
        if     ($b.Length -ge 2 -and $b[0] -eq 0xFF -and $b[1] -eq 0xFE) { $text = $utf16.GetString($b, 2, $b.Length - 2) }
        elseif ($b.Length -ge 2 -and $b[0] -eq 0x3C -and $b[1] -eq 0)    { $text = $utf16.GetString($b) }
        elseif ($b.Length -ge 3 -and $b[0] -eq 0xEF -and $b[1] -eq 0xBB -and $b[2] -eq 0xBF) { $text = $utf8s.GetString($b, 3, $b.Length - 3) }
        else   { $text = $utf8s.GetString($b) }
        if ($rx.Matches($text).Count -ne 1) {
            Copy-Item -LiteralPath $f.FullName -Destination $out
            $nostyle += $f.Name
        } else {
            $new = $rx.Replace($text, { param($m) $m.Groups[1].Value + $cssText + $m.Groups[2].Value }, 1)
            [IO.File]::WriteAllText($out, $new, $utf8)
            $styled++
        }
        (Get-Item -LiteralPath $out).LastWriteTime = $f.LastWriteTime
    } catch {
        $failed += "$($f.Name): $($_.Exception.Message)"
    }
}
"Processed: $($files.Count)  Restyled: $styled  No single <style> block (copied unchanged): $($nostyle.Count)  Failed: $($failed.Count)"
$nostyle | ForEach-Object { "  NOSTYLE $_" }
$failed  | ForEach-Object { "  FAIL $_" }
