$ErrorActionPreference = "Stop"

# 1. Load WHO 3rd edition (2026) Web Annex C
$who3 = Import-Csv (Join-Path (Get-Location) "data\who3_rv0678.csv") |
    Where-Object { $_.drug -eq "Bedaquiline" -and $_.variant -cmatch "^Rv0678_p\.([A-Z][a-z]{2})(\d+)([A-Z][a-z]{2})$" }

# 2. Load tbdb (WHO 2nd edition 2023)
$tbdbMap = @{}
Get-Content (Join-Path (Get-Location) "data\tbdb_rv0678_prot.txt") | ForEach-Object {
    $parts = $_ -split ","
    if ($parts.Count -ge 7 -and $parts[3] -eq "bedaquiline" -and $parts[1] -cmatch "^p\.([A-Z][a-z]{2}\d+[A-Z][a-z]{2})$") {
        $tbdbMap[$matches[1]] = $parts[5]
    }
}

$aaMap = @{
    "Ala"="A"; "Arg"="R"; "Asn"="N"; "Asp"="D"; "Cys"="C";
    "Gln"="Q"; "Glu"="E"; "Gly"="G"; "His"="H"; "Ile"="I";
    "Leu"="L"; "Lys"="K"; "Met"="M"; "Phe"="F"; "Pro"="P";
    "Ser"="S"; "Thr"="T"; "Trp"="W"; "Tyr"="Y"; "Val"="V"
}

# Primary literature records (directly read from papers)
$lit = @{}
function AddLit($short, $mic, $method, $thresh, $n, $country, $src, $note, $litClass) {
    if (-not $lit.ContainsKey($short)) {
        $lit[$short] = @{
            mics = @(); methods = @(); threshs = @(); ns = @(); countries = @(); srcs = @(); notes = @(); classes = @()
        }
    }
    if ($mic) { $lit[$short].mics += $mic }
    if ($method) { $lit[$short].methods += $method }
    if ($thresh) { $lit[$short].threshs += $thresh }
    if ($n) { $lit[$short].ns += $n }
    if ($country) { $lit[$short].countries += $country }
    if ($src) { $lit[$short].srcs += $src }
    if ($note) { $lit[$short].notes += $note }
    if ($litClass) { $lit[$short].classes += $litClass }
}

# Battaglia et al. 2020 (DOI: 10.1128/JCM.01304-20, PMID: 32907992)
AddLit "R96W" "0.25 ug/ml" "REMA" ">0.12 ug/ml" "1" "Bangladesh (BGD)" "DOI:10.1128/JCM.01304-20 Table 1" "Eris ddG=10 kcal/mol" "resistant"
AddLit "M111K" "0.25 ug/ml" "REMA" ">0.12 ug/ml" "1" "Bangladesh (BGD)" "DOI:10.1128/JCM.01304-20 Table 1" "Eris ddG=7.84 kcal/mol" "resistant"
AddLit "M146R" "0.06 ug/ml" "REMA" ">0.12 ug/ml" "1" "not stated in main text" "DOI:10.1128/JCM.01304-20 Results text" "Susceptible (MIC <= 0.12 ug/ml)" "susceptible"

# Villellas et al. 2017 (DOI: 10.1093/jac/dkw502, PMID: 28031270, Table S3)
AddLit "A62V" "0.48 mg/L" "7H11 agar (Table S3 header: 7H10)" ">0.24 mg/L" "1" "not stated per isolate" "DOI:10.1093/jac/dkw502 Table S3" "Solo Rv0678 variant; atpE/pepQ wt" "resistant"
AddLit "S52F" "0.48 mg/L" "7H11 agar (Table S3 header: 7H10)" ">0.24 mg/L" "1" "not stated per isolate" "DOI:10.1093/jac/dkw502 Table S3" "Solo Rv0678 variant; atpE/pepQ wt" "resistant"
AddLit "A59V" "0.48 mg/L" "7H11 agar (Table S3 header: 7H10)" ">0.24 mg/L" "1" "not stated per isolate" "DOI:10.1093/jac/dkw502 Table S3" "Solo Rv0678 variant; atpE/pepQ wt" "resistant"
AddLit "D88G" "0.12 mg/L" "7H11 agar (Table S3 header: 7H10)" ">0.24 mg/L" "1" "not stated per isolate" "DOI:10.1093/jac/dkw502 Table S3" "MIC <= 0.24 mg/L (susceptible)" "susceptible"
AddLit "L39S" "0.12 mg/L" "7H11 agar (Table S3 header: 7H10)" ">0.24 mg/L" "1" "not stated per isolate" "DOI:10.1093/jac/dkw502 Table S3" "Mix wt+mutant; MIC <= 0.24 mg/L (susceptible)" "susceptible"
AddLit "W42R" "0.12 mg/L" "7H11 agar (Table S3 header: 7H10)" ">0.24 mg/L" "1" "not stated per isolate" "DOI:10.1093/jac/dkw502 Table S3" "MIC <= 0.24 mg/L (susceptible)" "susceptible"
AddLit "A86T" "0.12 mg/L" "7H11 agar (Table S3 header: 7H10)" ">0.24 mg/L" "1" "not stated per isolate" "DOI:10.1093/jac/dkw502 Table S3" "MIC <= 0.24 mg/L (susceptible)" "susceptible"
AddLit "A101T" "0.06 mg/L" "7H11 agar (Table S3 header: 7H10)" ">0.24 mg/L" "1" "not stated per isolate" "DOI:10.1093/jac/dkw502 Table S3" "Mix wt+mutant; MIC <= 0.24 mg/L (susceptible)" "susceptible"
AddLit "D15G" "0.03 mg/L" "7H11 agar (Table S3 header: 7H10)" ">0.24 mg/L" "1" "not stated per isolate" "DOI:10.1093/jac/dkw502 Table S3" "Mix wt+mutant; MIC <= 0.24 mg/L (susceptible)" "susceptible"

# Hartkoorn et al. 2014 (DOI: 10.1128/AAC.00037-14, PMID: 24590481, Table 1)
AddLit "S63R" "0.5 ug/ml (WT 0.125)" "REMA" "4-fold vs WT" "1 (in vitro)" "in vitro (H37Rv)" "DOI:10.1128/AAC.00037-14 Table 1" "CFZ-R1 mutant; ectopic S63R in H37Rv gave 0.25 ug/ml" "resistant"

# Andries et al. 2014 (DOI: 10.1371/journal.pone.0102135, PMID: 25010492, Tables 1 & 2)
AddLit "E138G" "0.250 ug/ml (4x WT 0.063)" "REMA (7H9)" "4x vs WT" "1 (in vitro)" "in vitro (H37Rv)" "DOI:10.1371/journal.pone.0102135 Table 1" "BCLA 2" "resistant"
AddLit "R94Q" "0.500 ug/ml (8x WT 0.063)" "REMA (7H9)" "8x vs WT" "2 (in vitro)" "in vitro (H37Rv)" "DOI:10.1371/journal.pone.0102135 Table 1" "BCA 4, BCA 8" "resistant"
AddLit "S68G" "0.500 ug/ml (4x WT 0.125)" "REMA (7H9)" "4x vs WT" "1 (in vitro)" "in vitro (EH 3.0)" "DOI:10.1371/journal.pone.0102135 Table 1" "EH 3.2" "resistant"
AddLit "W42R" "0.250 ug/ml (2x baseline 0.125)" "REMA (7H9)" "2x vs baseline" "1 (clinical)" "NCT00540449 trial" "DOI:10.1371/journal.pone.0102135 Table 2" "Patient A post-baseline" "resistant"
AddLit "T33A" "0.500 ug/ml (4x baseline 0.125)" "REMA (7H9)" "4x vs baseline" "1 (clinical)" "NCT00540449 trial" "DOI:10.1371/journal.pone.0102135 Table 2" "Patient B post-baseline" "resistant"
AddLit "A36V" "0.500 ug/ml (8x baseline 0.063)" "REMA (7H9)" "8x vs baseline" "1 (clinical)" "NCT00540449 trial" "DOI:10.1371/journal.pone.0102135 Table 2" "Patient C post-baseline" "resistant"

# Sonnenkalb et al. 2023 (DOI: 10.1016/S2666-5247(23)00002-2, PMID: 37003285, Table 1)
$sonnen = @(
    @("G24V","2 mg/L (4-8x WT 0.25-0.50)","3 (in vitro)"),
    @("G25S","2 mg/L (4-8x WT 0.25-0.50)","1 (in vitro)"),
    @("R38P","1 mg/L (2-4x WT 0.25-0.50)","1 (in vitro)"),
    @("L40S","1 mg/L (2-4x WT 0.25-0.50)","1 (in vitro)"),
    @("L43P","1-2 mg/L (2-8x WT 0.25-0.50)","5 (in vitro)"),
    @("L43R","1 mg/L (2-4x WT 0.25-0.50)","1 (in vitro)"),
    @("L44P","1 mg/L (2-4x WT 0.25-0.50)","4 (in vitro)"),
    @("R50W","1 mg/L (2-4x WT 0.25-0.50)","16 (in vitro)"),
    @("Q51R","2 mg/L (4-8x WT 0.25-0.50)","2 (in vitro)"),
    @("A57E","2 mg/L (4-8x WT 0.25-0.50)","1 (in vitro)"),
    @("A62D","2 mg/L (4-8x WT 0.25-0.50)","1 (in vitro)"),
    @("S63G","2 mg/L (4-8x WT 0.25-0.50)","3 (in vitro)"),
    @("G66E","2 mg/L (4-8x WT 0.25-0.50)","1 (in vitro)"),
    @("S68G","1-2 mg/L (2-8x WT 0.25-0.50)","9 (in vitro)"),
    @("R72W","1-2 mg/L (2-8x WT 0.25-0.50)","2 (in vitro)"),
    @("R72L","2-4 mg/L (4-16x WT 0.25-0.50)","3 (in vitro)"),
    @("L74P","1-2 mg/L (2-8x WT 0.25-0.50)","8 (in vitro)"),
    @("F79V","1 mg/L (2-4x WT 0.25-0.50)","1 (in vitro)"),
    @("F79C","1 mg/L (2-4x WT 0.25-0.50)","2 (in vitro)"),
    @("A84V","1-2 mg/L (2-8x WT 0.25-0.50)","2 (in vitro)"),
    @("A99V","1-2 mg/L (2-8x WT 0.25-0.50)","17 (in vitro)"),
    @("A102T","1-4 mg/L (2-16x WT 0.25-0.50)","4 (in vitro)"),
    @("G103R","1 mg/L (2-4x WT 0.25-0.50)","1 (in vitro)"),
    @("L114P","2 mg/L (4-8x WT 0.25-0.50)","1 (in vitro)"),
    @("A118D","1 mg/L (2-4x WT 0.25-0.50)","1 (in vitro)"),
    @("G121E","2 mg/L (4-8x WT 0.25-0.50)","3 (in vitro)"),
    @("L122P","2 mg/L (4-8x WT 0.25-0.50)","1 (in vitro)"),
    @("L125P","2 mg/L (4-8x WT 0.25-0.50)","1 (in vitro)"),
    @("R132P","2 mg/L (4-8x WT 0.25-0.50)","1 (in vitro)"),
    @("R135W","2 mg/L (4-8x WT 0.25-0.50)","1 (in vitro)"),
    @("L136P","2 mg/L (4-8x WT 0.25-0.50)","2 (in vitro)"),
    @("S151P","2 mg/L (4-8x WT 0.25-0.50)","1 (in vitro)"),
    @("L154P","2 mg/L (4-8x WT 0.25-0.50)","2 (in vitro)")
)
foreach ($s in $sonnen) {
    AddLit $s[0] $s[1] "REMA (and MGIT subset)" ">=2x vs WT" $s[2] "in vitro (H37Rv)" "DOI:10.1016/S2666-5247(23)00002-2 Table 1" "In vitro selected mutant" "resistant"
}

$records = New-Object System.Collections.Generic.List[object]
$seen = @{}

foreach ($row in $who3) {
    $null = $row.variant -cmatch "^Rv0678_p\.([A-Z][a-z]{2})(\d+)([A-Z][a-z]{2})$"
    $wt3 = $matches[1]; $pos = [int]$matches[2]; $mut3 = $matches[3]
    $wt1 = $aaMap[$wt3]; $mut1 = $aaMap[$mut3]
    $short = "$wt1$pos$mut1"
    $seen[$short] = $true

    $gradeRaw = $row.'FINAL CONFIDENCE GRADING'
    $gradeNum = if ($gradeRaw -match "^(\d)\)") { $matches[1] } else { "not found" }
    $whoLabel = switch ($gradeNum) {
        "1" { "resistant" }
        "2" { "resistant" }
        "3" { "VUS" }
        "4" { "susceptible" }
        "5" { "susceptible" }
        default { "VUS" }
    }

    $rCnt = [int]$row.'MUT present_pheno R'
    $sCnt = [int]$row.'MUT present_pheno S'
    $totWho = $rCnt + $sCnt
    $whoSrc = "WHO Catalogue 3rd ed (2026) Web Annex C (9789240124653)"
    $v2Grade = if ($tbdbMap.ContainsKey("p.$wt3$pos$mut3")) { "WHO v2: $($tbdbMap["p.$wt3$pos$mut3"])" } else { "not in tbdb v2" }

    $label = $whoLabel
    $basis = "WHO catalogue grade"
    $micVal = "not found"
    $micMeth = "not found"
    $micThresh = "not found"
    $nIso = "$totWho (R:$rCnt, S:$sCnt)"
    $country = "multi-country (WHO dataset)"
    $src = $whoSrc
    $notesList = @("$gradeRaw; $v2Grade")

    if ($lit.ContainsKey($short)) {
        $l = $lit[$short]
        $micVal = ($l.mics -join "; ")
        $micMeth = (($l.methods | Select-Object -Unique) -join "; ")
        $micThresh = (($l.threshs | Select-Object -Unique) -join "; ")
        $nIso += "; lit: " + ($l.ns -join "; ")
        $country += "; lit: " + (($l.countries | Select-Object -Unique) -join "; ")
        $src += "; " + (($l.srcs | Select-Object -Unique) -join "; ")
        $notesList += $l.notes
        $basis = "both"

        $uniqClasses = @($l.classes | Select-Object -Unique)
        if ($uniqClasses.Count -gt 1) {
            $notesList += "CONFLICT between MIC studies ($($uniqClasses -join ' vs '))"
        }
        if ($whoLabel -eq "VUS" -and $uniqClasses.Count -eq 1) {
            if ($uniqClasses[0] -eq "susceptible" -and $rCnt -eq 0) {
                $label = "susceptible"
                $basis = "MIC-based"
                $notesList += "WHO 3rd ed grades Group 3 (VUS) with 0 R / $sCnt S; labelled susceptible by primary MIC"
            } elseif ($uniqClasses[0] -eq "resistant") {
                $notesList += "CONFLICT: WHO 3rd ed is Group 3 (VUS) [R:$rCnt, S:$sCnt] while primary MIC is resistant"
            }
        } elseif ($whoLabel -eq "resistant" -and ($uniqClasses -contains "susceptible")) {
            $notesList += "CONFLICT: WHO 3rd ed is resistant ($gradeRaw) while primary MIC is susceptible"
        }
    }

    $records.Add([PSCustomObject]@{
        variant = $short
        residue_number = $pos
        wt_aa = $wt1
        mut_aa = $mut1
        label = $label
        label_basis = $basis
        WHO_grade = $gradeNum
        BDQ_MIC_value = $micVal
        MIC_method = $micMeth
        MIC_threshold_used = $micThresh
        n_isolates = $nIso
        country_of_isolates = $country
        source = $src
        verified = "yes"
        notes = ($notesList -join " | ")
    })
}

foreach ($short in ($lit.Keys | Sort-Object)) {
    if ($seen.ContainsKey($short)) { continue }
    $null = $short -cmatch "^([A-Z])(\d+)([A-Z])$"
    $wt1 = $matches[1]; $pos = [int]$matches[2]; $mut1 = $matches[3]
    $l = $lit[$short]
    $uniqClasses = @($l.classes | Select-Object -Unique)
    $label = if ($uniqClasses.Count -eq 1) { $uniqClasses[0] } else { "VUS" }
    $notesList = $l.notes
    if ($uniqClasses.Count -gt 1) { $notesList += "CONFLICT between MIC studies" }

    $records.Add([PSCustomObject]@{
        variant = $short
        residue_number = $pos
        wt_aa = $wt1
        mut_aa = $mut1
        label = $label
        label_basis = "MIC-based"
        WHO_grade = "not listed"
        BDQ_MIC_value = ($l.mics -join "; ")
        MIC_method = (($l.methods | Select-Object -Unique) -join "; ")
        MIC_threshold_used = (($l.threshs | Select-Object -Unique) -join "; ")
        n_isolates = ($l.ns -join "; ")
        country_of_isolates = (($l.countries | Select-Object -Unique) -join "; ")
        source = (($l.srcs | Select-Object -Unique) -join "; ")
        verified = "yes"
        notes = ($notesList -join " | ")
    })
}

$outPath = Join-Path (Get-Location) "variant_table.csv"
$records | Sort-Object residue_number, variant | Export-Csv -Path $outPath -NoTypeInformation -Encoding UTF8

"Total rows written: $($records.Count)"
$records | Group-Object label | Select-Object Name,Count | Format-Table -AutoSize
$records | Group-Object label_basis | Select-Object Name,Count | Format-Table -AutoSize
