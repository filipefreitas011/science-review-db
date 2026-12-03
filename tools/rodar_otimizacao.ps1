param(
    [int]$Repeticoes = 20,
    [int]$Porta = 5433,
    [string]$Banco = "sr_test"
)
$raiz = Split-Path $PSScriptRoot
$psql = "C:\Program Files\PostgreSQL\18\bin\psql.exe"
$ids = @("I05","I11","I12","I17","I18","I22","I23","I24","I25","I29","A01","A02","A03","A06","A07","A11","A13","A15","A16","A19")
$resultados = "$raiz\docs\resultados"
New-Item -ItemType Directory -Force -Path $resultados | Out-Null
$base = "$raiz\sql\otimizacao\baseline"
$alg = "$raiz\sql\otimizacao\algebra"

& $psql -h localhost -p $Porta -U postgres -d $Banco -X -q -f "$raiz\sql\otimizacao\indices_remover.sql" 2>$null
& "$PSScriptRoot\medir.ps1" -Pasta $base -Ids $ids -Repeticoes $Repeticoes -Porta $Porta -Banco $Banco -Saida "$resultados\p0_baseline.csv"
& "$PSScriptRoot\medir.ps1" -Pasta $alg -Ids $ids -Repeticoes $Repeticoes -Porta $Porta -Banco $Banco -Saida "$resultados\p1_algebra.csv"

& $psql -h localhost -p $Porta -U postgres -d $Banco -X -q -f "$raiz\sql\otimizacao\indices_criar.sql"
& $psql -h localhost -p $Porta -U postgres -d $Banco -X -q -c "ANALYZE"
& "$PSScriptRoot\medir.ps1" -Pasta $base -Ids $ids -Repeticoes $Repeticoes -Porta $Porta -Banco $Banco -Saida "$resultados\p2_indices.csv"
& "$PSScriptRoot\medir.ps1" -Pasta $alg -Ids $ids -Repeticoes $Repeticoes -Porta $Porta -Banco $Banco -Saida "$resultados\p3_algebra_indices.csv"
& $psql -h localhost -p $Porta -U postgres -d $Banco -X -q -f "$raiz\sql\otimizacao\indices_remover.sql"

$planos = @("p1_algebra", "p2_indices", "p3_algebra_indices")
$b = Import-Csv "$resultados\p0_baseline.csv"
$linhas = @()
foreach ($id in $ids) {
    $bi = $b | Where-Object { $_.Id -eq $id }
    $mb = ($bi | ForEach-Object { [double]$_.Ms } | Measure-Object -Average).Average
    $linha = [ordered]@{ Id = $id; BaseMs = [math]::Round($mb, 3) }
    foreach ($p in $planos) {
        $pi = Import-Csv "$resultados\$p.csv" | Where-Object { $_.Id -eq $id }
        $razoes = @()
        for ($k = 0; $k -lt $bi.Count; $k++) { $razoes += [double]$bi[$k].Ms / [double]$pi[$k].Ms }
        $m = ($razoes | Measure-Object -Average).Average
        $s = 0
        foreach ($r in $razoes) { $s += ($r - $m) * ($r - $m) }
        $dp = [math]::Sqrt($s / ($razoes.Count - 1))
        $mp = ($pi | ForEach-Object { [double]$_.Ms } | Measure-Object -Average).Average
        $linha["${p}_Ms"] = [math]::Round($mp, 3)
        $linha["${p}_Speedup"] = [math]::Round($m, 2)
        $linha["${p}_DP"] = [math]::Round($dp, 2)
    }
    $linhas += [pscustomobject]$linha
}
$linhas | Export-Csv -Path "$resultados\resumo.csv" -NoTypeInformation -Encoding UTF8
$linhas | Format-Table -AutoSize | Out-String -Width 250
