#!/usr/bin/env bats

setup() {
    DRILLS_DIR="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
    SCRIPT="${DRILL_SCRIPT:-$DRILLS_DIR/work/m08_seq_analysis.sh}"
}

@test "m08: calcola lunghezza, GC% e reverse complement su sequenza standard" {
    run bash "$SCRIPT" "ATGCTAGC"
    [ "$status" -eq 0 ]
    [ "${lines[0]}" = "LUNGHEZZA: 8" ]
    [ "${lines[1]}" = "GC_PCT: 50.0" ]
    [ "${lines[2]}" = "REVCOMP: GCTAGCAT" ]
    [ "${#lines[@]}" -eq 3 ]
}

@test "m08: normalizza minuscole e rimuove gap '-'" {
    run bash "$SCRIPT" "atg--cgc--atg"
    [ "$status" -eq 0 ]
    [ "${lines[0]}" = "LUNGHEZZA: 9" ]
    [ "${lines[1]}" = "GC_PCT: 55.6" ]
    [ "${lines[2]}" = "REVCOMP: CATGCGCAT" ]
    [ "${#lines[@]}" -eq 3 ]
}

@test "m08: gestisce sequenza con 0% GC (AAATTT)" {
    run bash "$SCRIPT" "AAATTT"
    [ "$status" -eq 0 ]
    [ "${lines[0]}" = "LUNGHEZZA: 6" ]
    [ "${lines[1]}" = "GC_PCT: 0.0" ]
    [ "${lines[2]}" = "REVCOMP: AAATTT" ]
    [ "${#lines[@]}" -eq 3 ]
}
