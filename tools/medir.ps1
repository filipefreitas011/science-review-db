param(
    [string]$Pasta,
    [string[]]$Ids,
    [int]$Repeticoes = 20,
    [int]$Porta = 5433,
    [string]$Banco = "sr_test",
    [string]$Saida = ""
)
$psql = "C:\Program Files\PostgreSQL\18\bin\psql.exe"
$tmp = Join-Path $env:TEMP "medir_tmp.sql"
$brutos = @()
foreach ($id in $Ids) {
    $arquivo = Join-Path $Pasta "$id.sql"
    $consulta = [System.IO.File]::ReadAllText($arquivo).Trim().TrimEnd(";")
    $linhas = New-Object System.Collections.Generic.List[string]
    $linhas.Add("\timing on")
    $linhas.Add("\o nul")
    for ($k = 0; $k -lt ($Repeticoes + 1); $k++) {
        $linhas.Add($consulta)
        $linhas.Add("\g")
    }
    [System.IO.File]::WriteAllLines($tmp, $linhas)
    $retorno = & $psql -h localhost -p $Porta -U postgres -d $Banco -X -q -f $tmp 2>&1
    $tempos = @()
    foreach ($l in $retorno) {
        if ("$l" -match "^Time: ([0-9.,]+) ms") { $tempos += [double]($Matches[1] -replace ",", ".") }
    }
    $tempos = $tempos | Select-Object -Skip 1
    for ($k = 0; $k -lt $tempos.Count; $k++) {
        $brutos += [pscustomobject]@{ Id = $id; Execucao = $k + 1; Ms = $tempos[$k] }
    }
}
if ($Saida -ne "") { $brutos | Export-Csv -Path $Saida -NoTypeInformation -Encoding UTF8 }
else { $brutos }
