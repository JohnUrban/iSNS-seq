source source.txt 

# Make BED files of each single bp origin estimate +/- 500 bp.
for F in ${MID} ${MEAN} ${MED} ; do BASE=$( basename ${F} .bed ) ; awk 'OFS="\t" { print $1, $2-500, $3+500, $4, $5, $6}' ${F} > ${BASE}.plusminus500bp.bed ; done


# Get overlaps of each BED file (and whole zone BED) with known origin sites.
mkdir results
for BED in *.bed ${WHOLE} ; do BASE=$( basename ${BED} .bed ) ; echo $BASE ; intersectBed -wao -a ${BED} -b ${KNOWNS} > results/${BASE}.overlaps.bed ; done
