$raiz = Split-Path $PSScriptRoot
$texto = [System.IO.File]::ReadAllText("$raiz\sql\consultas.sql")
$partes = $texto -split ";\s*\r?\n\s*\r?\n" | Where-Object { $_.Trim() -ne "" }
$destino = "$raiz\sql\otimizacao\baseline"
New-Item -ItemType Directory -Force -Path $destino | Out-Null
for ($i = 0; $i -lt $partes.Count; $i++) {
    if ($i -lt 30) { $id = "I{0:D2}" -f ($i + 1) } else { $id = "A{0:D2}" -f ($i - 29) }
    $corpo = $partes[$i].Trim().TrimEnd(";") + ";"
    [System.IO.File]::WriteAllText("$destino\$id.sql", $corpo + "`n")
}
Write-Output ("{0} consultas" -f $partes.Count)
