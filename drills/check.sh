#!/usr/bin/env bash
set -euo pipefail

DRILLS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORK_DIR="$DRILLS_DIR/work"
TESTS_DIR="$DRILLS_DIR/tests"

usage() {
    cat << 'EOF'
Uso:
  ./drills/check.sh <nome_drill>   # Esegue shellcheck + bats per un singolo drill
  ./drills/check.sh --all          # Esegue shellcheck + bats per tutti i drill
EOF
}

check_one() {
    local name="${1%.sh}"
    local script="$WORK_DIR/${name}.sh"
    local test_file="$TESTS_DIR/${name}.bats"

    if [ ! -f "$test_file" ]; then
        echo "Errore: test per il drill '$name' non trovato ($test_file)." >&2
        exit 1
    fi

    if [ ! -f "$script" ]; then
        echo "Errore: file di lavoro mancante ($script). Esegui prima: ./drills/reset.sh $name" >&2
        exit 1
    fi

    echo "=== [$name] shellcheck ==="
    if command -v shellcheck >/dev/null 2>&1; then
        shellcheck "$script"
        echo "shellcheck: OK"
    else
        echo "WARN: shellcheck non installato (salto il linting)" >&2
    fi

    echo "=== [$name] bats ==="
    bats "$test_file"
}

if [ "$#" -ne 1 ]; then
    usage >&2
    exit 2
fi

case "$1" in
    -h|--help)
        usage
        ;;
    -a|--all)
        failed=0
        for test_file in "$TESTS_DIR"/*.bats; do
            [ -f "$test_file" ] || continue
            name="$(basename "$test_file" .bats)"
            if ! check_one "$name"; then
                failed=$(( failed + 1 ))
            fi
            echo ""
        done
        if [ "$failed" -gt 0 ]; then
            echo "Riepilogo: $failed drill non superati." >&2
            exit 1
        fi
        echo "Riepilogo: tutti i drill superati!"
        ;;
    *)
        check_one "$1"
        ;;
esac
