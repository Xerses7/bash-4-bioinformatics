#!/usr/bin/env bats

setup() {
    DRILLS_DIR="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
    SCRIPT="${DRILL_SCRIPT:-$DRILLS_DIR/work/m05_batch_loop.sh}"
    DATA="$DRILLS_DIR/data"
}

@test "m05a: processa la cartella batch, genera il report TSV e stampa il riepilogo" {
    report="$BATS_TEST_TMPDIR/report.tsv"
    run bash "$SCRIPT" "$DATA/batch" "$report"
    [ "$status" -eq 0 ]
    [ "$output" = "VALIDI: 2 FALLITI: 2" ]
    [ -f "$report" ]
    [ "$(head -n 1 "$report")" = "$(printf 'File\tSequenze\tStato')" ]
    grep -qxF "$(printf 'sample_a.fasta\t2\tOK')" "$report"
    grep -qxF "$(printf 'sample_b.fasta\t1\tOK')" "$report"
    grep -qxF "$(printf 'empty.fasta\t0\tVUOTO')" "$report"
    grep -qxF "$(printf 'broken.fasta\t0\tINVALIDO')" "$report"
    [ "$(wc -l < "$report")" -eq 5 ]
}
