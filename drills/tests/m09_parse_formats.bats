#!/usr/bin/env bats

setup() {
    DRILLS_DIR="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
    SCRIPT="${DRILL_SCRIPT:-$DRILLS_DIR/work/m09_parse_formats.sh}"
    DATA="$DRILLS_DIR/data"
}

@test "m09: conta geni GFF3, calcola media esoni 1-based e interseca con BLAST <= 1e-10" {
    run bash "$SCRIPT" "$DATA/annotations.gff3" "$DATA/blast_hits.tsv"
    [ "$status" -eq 0 ]
    [ "${lines[0]}" = "GENI_GFF3: 3" ]
    [ "${lines[1]}" = "MEDIA_ESONI: 400.0" ]
    [ "${lines[2]}" = "BRCA1" ]
    [ "${lines[3]}" = "TP53" ]
    [ "${#lines[@]}" -eq 4 ]
}
