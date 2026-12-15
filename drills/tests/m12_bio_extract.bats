#!/usr/bin/env bats

setup() {
    DRILLS_DIR="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
    SCRIPT="${DRILL_SCRIPT:-$DRILLS_DIR/work/m12_bio_extract.sh}"
    DATA="$DRILLS_DIR/data"
}

@test "m12: indicizza con samtools, estrae con bedtools e filtra/calcola metriche con seqkit" {
    genome="$BATS_TEST_TMPDIR/mini_genome.fasta"
    out="$BATS_TEST_TMPDIR/out"
    cp "$DATA/mini_genome.fasta" "$genome"

    run bash "$SCRIPT" "$genome" "$DATA/regions.bed" 30 "$out"
    [ "$status" -eq 0 ]
    [ -f "${genome}.fai" ]
    [ -f "$out/extracted.fasta" ]
    [ -f "$out/metrics.tsv" ]

    [ "$(grep -c '^>' "$out/extracted.fasta")" -eq 2 ]
    grep -q "BRCA1_target" "$out/extracted.fasta"
    grep -q "EGFR_target" "$out/extracted.fasta"
    ! grep -q "SHORT_region" "$out/extracted.fasta"

    [ "$(wc -l < "$out/metrics.tsv")" -eq 2 ]
    grep -qE $'BRCA1_target.*\t60\t' "$out/metrics.tsv"
    grep -qE $'EGFR_target.*\t70\t' "$out/metrics.tsv"
}
