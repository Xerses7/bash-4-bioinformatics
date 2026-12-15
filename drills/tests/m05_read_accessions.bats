#!/usr/bin/env bats

setup() {
    DRILLS_DIR="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
    SCRIPT="${DRILL_SCRIPT:-$DRILLS_DIR/work/m05_read_accessions.sh}"
    DATA="$DRILLS_DIR/data"
}

@test "m05b: classifica correttamente i prefissi NCBI da accessions.txt" {
    run bash "$SCRIPT" "$DATA/accessions.txt"
    [ "$status" -eq 0 ]
    [ "${lines[0]}" = "$(printf 'NM_007294.4\tmRNA')" ]
    [ "${lines[1]}" = "$(printf 'NP_000537.3\tproteina')" ]
    [ "${lines[2]}" = "$(printf 'NC_000017.11\tcromosoma')" ]
    [ "${lines[3]}" = "$(printf 'XM_005257054.2\taltro')" ]
    [ "${#lines[@]}" -eq 4 ]
}

@test "m05b: ignora righe vuote nel file di input" {
    lista="$BATS_TEST_TMPDIR/lista.txt"
    printf "NM_000001.1\n\nNP_000002.1\n\n" > "$lista"
    run bash "$SCRIPT" "$lista"
    [ "$status" -eq 0 ]
    [ "${lines[0]}" = "$(printf 'NM_000001.1\tmRNA')" ]
    [ "${lines[1]}" = "$(printf 'NP_000002.1\tproteina')" ]
    [ "${#lines[@]}" -eq 2 ]
}
