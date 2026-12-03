param(
    [string[]]$Ids,
    [int]$Porta = 5433,
    [string]$Banco = "sr_test"
)
$raiz = Split-Path $PSScriptRoot
$psql = "C:\Program Files\PostgreSQL\18\bin\psql.exe"
foreach ($id in $Ids) {
    $a = & $psql -h localhost -p $Porta -U postgres -d $Banco -X -q -A -t -f "$raiz\sql\otimizacao\baseline\$id.sql" 2>&1 | Sort-Object
    $b = & $psql -h localhost -p $Porta -U postgres -d $Banco -X -q -A -t -f "$raiz\sql\otimizacao\algebra\$id.sql" 2>&1 | Sort-Object
    $iguais = (@($a) -join "`n") -ceq (@($b) -join "`n")
    "{0} linhas={1}/{2} iguais={3}" -f $id, @($a).Count, @($b).Count, $iguais
}
