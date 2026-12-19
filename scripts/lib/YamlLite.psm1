# Pure-PowerShell (5.1 & 7+) zero-dependency YAML subset parser for structured manifests and metrics.
# Supports nested maps, arrays of scalars, arrays of objects, empty collections ([] / {}),
# quoted/unquoted strings, booleans, integers, floats, null, and # comments.

Set-StrictMode -Version Latest

function Convert-YamlScalar {
    param([string]$Raw)
    $t = $Raw.Trim()
    if ($t -eq '' -or $t -eq 'null' -or $t -eq '~') { return $null }
    if ($t -eq '[]') { return @() }
    if ($t -eq '{}') { return [ordered]@{} }
    if ($t -eq 'true') { return $true }
    if ($t -eq 'false') { return $false }
    if ($t.StartsWith('"') -and $t.EndsWith('"') -and $t.Length -ge 2) {
        $inner = $t.Substring(1, $t.Length - 2)
        $inner = $inner.Replace('\"', '"').Replace('\\', '\')
        return $inner
    }
    if ($t.StartsWith("'") -and $t.EndsWith("'") -and $t.Length -ge 2) {
        return $t.Substring(1, $t.Length - 2).Replace("''", "'")
    }
    if ($t -match '^-?[0-9]+$') { return [int64]$t }
    if ($t -match '^-?[0-9]+\.[0-9]+$') { return [double]$t }
    return $t
}

function Strip-YamlComment {
    param([string]$Line)
    $inSingle = $false
    $inDouble = $false
    for ($i = 0; $i -lt $Line.Length; $i++) {
        $ch = $Line[$i]
        if ($ch -eq "'" -and -not $inDouble) { $inSingle = -not $inSingle; continue }
        if ($ch -eq '"' -and -not $inSingle) {
            if ($i -gt 0 -and $Line[$i - 1] -eq '\') { continue }
            $inDouble = -not $inDouble
            continue
        }
        if ($ch -eq '#' -and -not $inSingle -and -not $inDouble) {
            if ($i -eq 0 -or $Line[$i - 1] -eq ' ' -or $Line[$i - 1] -eq "`t") {
                return $Line.Substring(0, $i)
            }
        }
    }
    return $Line
}

function Parse-YamlBlock {
    param(
        [object[]]$Lines,
        [ref]$Index,
        [int]$MinIndent
    )

    if ($Index.Value -ge $Lines.Count) { return [ordered]@{} }
    $first = $Lines[$Index.Value]
    if ($first.Indent -lt $MinIndent) { return $null }

    # Sequence block
    if ($first.Text -match '^-(?:\s+(.*))?$') {
        $list = New-Object System.Collections.Generic.List[object]
        $seqIndent = $first.Indent
        while ($Index.Value -lt $Lines.Count) {
            $cur = $Lines[$Index.Value]
            if ($cur.Indent -lt $seqIndent) { break }
            if ($cur.Indent -ne $seqIndent -or $cur.Text -notmatch '^-(?:\s+(.*))?$') { break }
            $rest = if ($null -ne $Matches[1]) { $Matches[1].Trim() } else { '' }
            $Index.Value++

            if ($rest -eq '') {
                if ($Index.Value -lt $Lines.Count -and $Lines[$Index.Value].Indent -gt $seqIndent) {
                    $item = Parse-YamlBlock -Lines $Lines -Index $Index -MinIndent ($seqIndent + 1)
                    $list.Add($item)
                } else {
                    $list.Add($null)
                }
            } elseif ($rest -match '^([A-Za-z0-9_.\-]+)\s*:\s*(.*)$') {
                $obj = [ordered]@{}
                $k = $Matches[1]
                $vRaw = $Matches[2].Trim()
                $itemIndent = $seqIndent + 2
                if ($vRaw -eq '') {
                    if ($Index.Value -lt $Lines.Count -and $Lines[$Index.Value].Indent -gt $itemIndent) {
                        $obj[$k] = Parse-YamlBlock -Lines $Lines -Index $Index -MinIndent ($itemIndent + 1)
                    } else {
                        $obj[$k] = $null
                    }
                } else {
                    $obj[$k] = Convert-YamlScalar -Raw $vRaw
                }
                while ($Index.Value -lt $Lines.Count -and $Lines[$Index.Value].Indent -ge $itemIndent) {
                    $sub = $Lines[$Index.Value]
                    if ($sub.Indent -eq $seqIndent -and $sub.Text.StartsWith('-')) { break }
                    if ($sub.Text -match '^([A-Za-z0-9_.\-]+)\s*:\s*(.*)$') {
                        $sk = $Matches[1]
                        $svRaw = $Matches[2].Trim()
                        $subIndent = $sub.Indent
                        $Index.Value++
                        if ($svRaw -eq '') {
                            if ($Index.Value -lt $Lines.Count -and $Lines[$Index.Value].Indent -gt $subIndent) {
                                $obj[$sk] = Parse-YamlBlock -Lines $Lines -Index $Index -MinIndent ($subIndent + 1)
                            } else {
                                $obj[$sk] = $null
                            }
                        } else {
                            $obj[$sk] = Convert-YamlScalar -Raw $svRaw
                        }
                    } else {
                        throw "Unexpected YAML line $($sub.LineNumber): $($sub.Text)"
                    }
                }
                $list.Add($obj)
            } else {
                $list.Add((Convert-YamlScalar -Raw $rest))
            }
        }
        return ,$list.ToArray()
    }

    # Mapping block
    $map = [ordered]@{}
    $mapIndent = $first.Indent
    while ($Index.Value -lt $Lines.Count) {
        $cur = $Lines[$Index.Value]
        if ($cur.Indent -lt $mapIndent) { break }
        if ($cur.Indent -gt $mapIndent) {
            throw "Unexpected indentation on YAML line $($cur.LineNumber): $($cur.Text)"
        }
        if ($cur.Text -notmatch '^([A-Za-z0-9_.\-]+)\s*:\s*(.*)$') {
            throw "Invalid YAML mapping on line $($cur.LineNumber): $($cur.Text)"
        }
        $key = $Matches[1]
        $valRaw = $Matches[2].Trim()
        $Index.Value++
        if ($valRaw -eq '') {
            if ($Index.Value -lt $Lines.Count -and $Lines[$Index.Value].Indent -gt $mapIndent) {
                $map[$key] = Parse-YamlBlock -Lines $Lines -Index $Index -MinIndent ($mapIndent + 1)
            } else {
                $map[$key] = $null
            }
        } else {
            $map[$key] = Convert-YamlScalar -Raw $valRaw
        }
    }
    return $map
}

function ConvertFrom-YamlLite {
    param([Parameter(Mandatory = $true)][string]$Content)
    $rawLines = $Content -split '\r?\n'
    $clean = New-Object System.Collections.Generic.List[object]
    for ($i = 0; $i -lt $rawLines.Count; $i++) {
        $noComment = Strip-YamlComment -Line $rawLines[$i]
        if ([string]::IsNullOrWhiteSpace($noComment)) { continue }
        $trimmedStart = $noComment.TrimStart(' ')
        if ($trimmedStart -eq '---' -or $trimmedStart -eq '...') { continue }
        if ($noComment.StartsWith("`t")) {
            throw "Tabs are not allowed for YAML indentation (line $($i + 1))."
        }
        $indent = $noComment.Length - $trimmedStart.Length
        $clean.Add([pscustomobject]@{
            LineNumber = $i + 1
            Indent     = $indent
            Text       = $trimmedStart.TrimEnd()
        })
    }
    if ($clean.Count -eq 0) { return [ordered]@{} }
    $idx = 0
    return Parse-YamlBlock -Lines $clean.ToArray() -Index ([ref]$idx) -MinIndent 0
}

Export-ModuleMember -Function ConvertFrom-YamlLite
