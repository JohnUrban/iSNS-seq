awk 'OFS="\t" {print $1, $2-500, $3+500}' FORKseq.inits.midpoints.roman.sorted.bed > FORKseq.inits.midpoints.plusminus500bp.roman.sorted.bed
