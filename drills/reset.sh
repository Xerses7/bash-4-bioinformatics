#!/usr/bin/env bash
set -euo pipefail

DRILLS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATES_DIR="$DRILLS_DIR/templates"
WORK_DIR="$DRILLS_DIR/work"

list_drills() {
    echo "Drill disponibili:"
    for tpl in "$TEMPLATES_DIR"/*.sh; do
        [ -f "$tpl" ] || continue
        printf "  - %s\n" "$(basename "$tpl" .sh)"
    done
}

usage() {
    cat << 'EOF'
Uso:
  ./drills/reset.sh <nome_drill>   # Ripristina un singolo drill al template vuoto
  ./drills/reset.sh --all          # Ripristina tutti i drill in drills/work/
  ./drills/reset.sh --list         # Elenca i drill disponibili
EOF
}

reset_one() {
    local name="${1%.sh}"
    local src="$TEMPLATES_DIR/${name}.sh"
    local dst="$WORK_DIR/${name}.sh"

    if [ ! -f "$src" ]; then
        echo "Errore: drill '$name' non trovato." >&2
        list_drills >&2
        exit 1
    fi

    mkdir -p "$WORK_DIR"
    cp "$src" "$dst"
    chmod +x "$dst"
    echo "Ripristinato: drills/work/${name}.sh"
}

if [ "$#" -ne 1 ]; then
    usage >&2
    echo "" >&2
    list_drills >&2
    exit 2
fi

case "$1" in
    -h|--help)
        usage
        ;;
    -l|--list)
        list_drills
        ;;
    -a|--all)
        for tpl in "$TEMPLATES_DIR"/*.sh; do
            [ -f "$tpl" ] || continue
            reset_one "$(basename "$tpl" .sh)"
        done
        ;;
    *)
        reset_one "$1"
        ;;
esac
