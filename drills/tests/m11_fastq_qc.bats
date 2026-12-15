#!/usr/bin/env bats

setup() {
    DRILLS_DIR="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
    SCRIPT="${DRILL_SCRIPT:-$DRILLS_DIR/work/m11_fastq_qc.sh}"
    DATA="$DRILLS_DIR/data"
}

@test "m11: classifica OK, MISMATCH e TRONCATO senza decomprimere file su disco" {
    ngs_copy="$BATS_TEST_TMPDIR/ngs"
    cp -r "$DATA/ngs" "$ngs_copy"
    report="$BATS_TEST_TMPDIR/ngs_report.tsv"

    run bash "$SCRIPT" "$ngs_copy" "$report"
    [ "$status" -eq 0 ]
    [ -f "$report" ]
    [ "$(head -n 1 "$report")" = "$(printf 'Campione\tReads_R1\tReads_R2\tStato')" ]
    grep -qxF "$(printf 's1\t2\t2\tOK')" "$report"
    grep -qxF "$(printf 's2\t2\t1\tMISMATCH')" "$report"
    grep -qxF "$(printf 's3\t0\t0\tTRONCATO')" "$report"
    [ "$(wc -l < "$report")" -eq 4 ]

    # Verifica che nessun file .fastq decompresso sia rimasto in ngs_copy
    [ -z "$(find "$ngs_copy" -type f -name '*.fastq')" ]
}
