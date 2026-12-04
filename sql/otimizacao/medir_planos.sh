#!/usr/bin/env bash
# Mede as 20 consultas escolhidas no baseline (sem índices secundários),
# nos três planos de indexação e na reescrita por álgebra relacional.
#
# Pré-requisito: banco criado só com sql/DDL_schema.sql (que não cria
# índices secundários) e populado com sql/populate_*.sql.
#
# Uso (psql local):
#   PSQL="psql -U postgres -d sciencereview" sql/otimizacao/medir_planos.sh
# Uso (PostgreSQL em contêiner):
#   PSQL="docker exec -i <contêiner> psql -U postgres -d sciencereview" sql/otimizacao/medir_planos.sh
#
# Cada consulta roda N+1 vezes seguidas por plano; a primeira é aquecimento
# e é descartada. O tempo é o de \timing do psql, com a saída descartada.
# Gera docs/resultados/<plano>.csv no formato "Id","Execucao","Ms".
set -euo pipefail
cd "$(dirname "$0")"

PSQL=${PSQL:-psql}
N=${N:-20}
SAIDA=${SAIDA:-../../docs/resultados}
CONSULTAS="I05 I11 I12 I17 I18 I22 I23 I24 I25 I29 A01 A02 A03 A06 A07 A11 A13 A15 A16 A19"
PLANOS="p0_baseline p1_indices_fk p2_indices_compostos p3_indices_cobertura pa_algebra"

sql() { $PSQL -q -v ON_ERROR_STOP=1 "$@"; }

medir() { # $1 = plano, $2 = pasta das consultas
  local script
  script=$(mktemp)
  {
    echo '\o /dev/null'
    echo '\timing on'
    for q in $CONSULTAS; do
      echo "\\echo @@$q"
      for _ in $(seq 0 "$N"); do cat "$2/$q.sql"; echo; done
    done
  } > "$script"
  sql < "$script" | awk -v plano="$1" '
    BEGIN { print "\"Id\",\"Execucao\",\"Ms\"" }
    /^@@/ { id = substr($0, 3); k = -1; next }
    /^Time: / { k++; if (k > 0) printf "\"%s\",\"%d\",\"%s\"\n", id, k, $2 }
  ' > "$SAIDA/$1.csv"
  rm -f "$script"
  echo "$1: $(($(wc -l < "$SAIDA/$1.csv") - 1)) medições"
}

mkdir -p "$SAIDA"
for p in $PLANOS; do
  case $p in
    p1_*) sql < plano1_criar.sql ;;
    p2_*) sql < plano2_criar.sql ;;
    p3_*) sql < plano3_criar.sql ;;
  esac
  echo 'VACUUM ANALYZE;' | sql
  if [ "$p" = pa_algebra ]; then medir "$p" algebra; else medir "$p" baseline; fi
  case $p in
    p1_*) sql < plano1_remover.sql ;;
    p2_*) sql < plano2_remover.sql ;;
    p3_*) sql < plano3_remover.sql ;;
  esac
done
