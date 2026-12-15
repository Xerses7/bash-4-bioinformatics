#!/usr/bin/env bats

setup() {
    DRILLS_DIR="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
    SCRIPT="${DRILL_SCRIPT:-$DRILLS_DIR/work/m10_safe_pipeline.sh}"
    DATA="$DRILLS_DIR/data"
}

@test "m10: argomenti obbligatori mancanti escono con 2" {
    run bash "$SCRIPT"
    [ "$status" -eq 2 ]

    run bash "$SCRIPT" -i "$DATA/sequences.fasta"
    [ "$status" -eq 2 ]
}

@test "m10: file inesistente o senza header FASTA esce con 1" {
    out="$BATS_TEST_TMPDIR/out_err"
    run bash "$SCRIPT" -i "$DATA/inesistente.fasta" -o "$out"
    [ "$status" -eq 1 ]

    run bash "$SCRIPT" -i "$DATA/corrupted.fasta" -o "$out"
    [ "$status" -eq 1 ]
}

@test "m10: esegue pipeline completa, genera filtered.fasta, stats.tsv e pipeline.log" {
    out="$BATS_TEST_TMPDIR/out_ok"
    run bash "$SCRIPT" -i "$DATA/sequences.fasta" -o "$out" -m 80
    [ "$status" -eq 0 ]
    [ -f "$out/filtered.fasta" ]
    [ -f "$out/stats.tsv" ]
    [ -f "$out/pipeline.log" ]
    [ "$(grep -c '^>' "$out/filtered.fasta")" -eq 1 ]
    grep -qxF "$(printf 'Metrica\tValore')" "$out/stats.tsv"
    grep -qxF "$(printf 'Sequenze_input\t5')" "$out/stats.tsv"
    grep -qxF "$(printf 'Sequenze_output\t1')" "$out/stats.tsv"
    grep -q "\[INFO \]" "$out/pipeline.log"
}
