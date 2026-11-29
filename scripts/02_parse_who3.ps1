Add-Type -AssemblyName System.IO.Compression.FileSystem
$zipPath = Join-Path (Get-Location) "data\who_3rd_annexC.xlsx"
$outCsv  = Join-Path (Get-Location) "data\who3_rv0678.csv"

$zip = [System.IO.Compression.ZipFile]::OpenRead($zipPath)

# 1. Load sharedStrings
$ssEntry = $zip.GetEntry("xl/sharedStrings.xml")
$ssStream = $ssEntry.Open()
$ssReader = [System.Xml.XmlReader]::Create($ssStream)
$strings = New-Object System.Collections.Generic.List[string]
$inSi = $false
$sb = New-Object System.Text.StringBuilder
while ($ssReader.Read()) {
    if ($ssReader.NodeType -eq [System.Xml.XmlNodeType]::Element -and $ssReader.Name -eq "si") {
        $inSi = $true
        $sb.Clear() | Out-Null
        if ($ssReader.IsEmptyElement) { $strings.Add(""); $inSi = $false }
    } elseif ($inSi -and $ssReader.NodeType -eq [System.Xml.XmlNodeType]::Text) {
        $sb.Append($ssReader.Value) | Out-Null
    } elseif ($ssReader.NodeType -eq [System.Xml.XmlNodeType]::EndElement -and $ssReader.Name -eq "si") {
        $strings.Add($sb.ToString())
        $inSi = $false
    }
}
$ssReader.Close()
$ssStream.Close()
Write-Host "Loaded $($strings.Count) shared strings."

# 2. Stream sheet4.xml (Simplified_Graded_Mutation_List)
$sEntry = $zip.GetEntry("xl/worksheets/sheet4.xml")
$sStream = $sEntry.Open()
$reader = [System.Xml.XmlReader]::Create($sStream)
$sw = New-Object System.IO.StreamWriter($outCsv, $false, [System.Text.Encoding]::UTF8)

function Get-ColIndex($cellRef) {
    $letters = $cellRef -replace '[0-9]', ''
    $idx = 0
    foreach ($ch in $letters.ToCharArray()) {
        $idx = $idx * 26 + ([int]$ch - [int][char]'A' + 1)
    }
    return $idx - 1
}

$rowVals = @{}
$maxCol = 0
$curRef = ""
$curType = ""
$inV = $false
$valBuf = New-Object System.Text.StringBuilder
$rowCount = 0
$matchCount = 0

while ($reader.Read()) {
    if ($reader.NodeType -eq [System.Xml.XmlNodeType]::Element) {
        if ($reader.Name -eq "row") {
            $rowVals.Clear()
            $maxCol = 0
        } elseif ($reader.Name -eq "c") {
            $curRef = $reader.GetAttribute("r")
            $curType = $reader.GetAttribute("t")
        } elseif ($reader.Name -eq "v" -or $reader.Name -eq "t") {
            $inV = $true
            $valBuf.Clear() | Out-Null
        }
    } elseif ($inV -and ($reader.NodeType -eq [System.Xml.XmlNodeType]::Text -or $reader.NodeType -eq [System.Xml.XmlNodeType]::SignificantWhitespace)) {
        $valBuf.Append($reader.Value) | Out-Null
    } elseif ($reader.NodeType -eq [System.Xml.XmlNodeType]::EndElement) {
        if ($reader.Name -eq "v" -or $reader.Name -eq "t") {
            $inV = $false
            $raw = $valBuf.ToString()
            if ($curType -eq "s" -and $raw -match '^\d+$') {
                $val = $strings[[int]$raw]
            } else {
                $val = $raw
            }
            $cIdx = Get-ColIndex $curRef
            $rowVals[$cIdx] = $val
            if ($cIdx -gt $maxCol) { $maxCol = $cIdx }
        } elseif ($reader.Name -eq "row") {
            $rowCount++
            $lineArr = for ($i = 0; $i -le $maxCol; $i++) {
                if ($rowVals.ContainsKey($i)) { $rowVals[$i] } else { "" }
            }
            $joined = $lineArr -join "`t"
            if ($rowCount -le 3 -or ($joined -match "Rv0678" -and $joined -match "Bedaquiline|bedaquiline|BDQ")) {
                $escaped = $lineArr | ForEach-Object { '"' + ($_ -replace '"', '""') + '"' }
                $sw.WriteLine(($escaped -join ","))
                if ($rowCount -gt 3) { $matchCount++ }
            }
        }
    }
}
$sw.Close()
$reader.Close()
$sStream.Close()
$zip.Dispose()
Write-Host "Scanned $rowCount rows, wrote $matchCount Rv0678+BDQ rows."
