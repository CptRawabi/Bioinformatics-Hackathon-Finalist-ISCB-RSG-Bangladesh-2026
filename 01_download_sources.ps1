$ErrorActionPreference = "Stop"
New-Item -ItemType Directory -Force -Path data | Out-Null

# 1. WHO 3rd Edition (2026) Web Annex C (Simplified Graded Mutation List)
curl.exe -sL "https://iris.who.int/bitstreams/2a68c6ec-3d79-4698-ae19-3b9165d2ef80/download" -o data/who_3rd_annexC.xlsx

# 2. TB-Profiler tbdb (WHO 2nd Edition 2023 cross-check)
curl.exe -sL "https://raw.githubusercontent.com/jodyphelan/tbdb/master/mutations.csv" -o data/tbdb_mutations.csv
Select-String -Path data/tbdb_mutations.csv -Pattern "^Rv0678,p\." |
    Select-Object -ExpandProperty Line |
    Out-File -FilePath data/tbdb_rv0678_prot.txt -Encoding utf8

# 3. Primary Papers (EuropePMC / NCBI PMC)
curl.exe -sL "https://www.ebi.ac.uk/europepmc/webservices/rest/PMC5400087/fullTextXML" -o data/PMC5400087_villellas2017.xml
curl.exe -sL "https://www.ebi.ac.uk/europepmc/webservices/rest/PMC5400087/supplementaryFiles" -o data/villellas_suppl_epmc.zip
curl.exe -sL -A "Mozilla/5.0" "https://pmc.ncbi.nlm.nih.gov/articles/PMC7587096/" -o data/battaglia2020.html
curl.exe -sL -A "Mozilla/5.0" "https://pmc.ncbi.nlm.nih.gov/articles/PMC4092087/" -o data/andries2014.html
curl.exe -sL -A "Mozilla/5.0" "https://pmc.ncbi.nlm.nih.gov/articles/PMC3993252/" -o data/hartkoorn2014.html
curl.exe -sL -A "Mozilla/5.0" "https://pmc.ncbi.nlm.nih.gov/articles/PMC10156607/" -o data/sonnenkalb2023.html

Write-Host "Downloads complete in ./data/"
