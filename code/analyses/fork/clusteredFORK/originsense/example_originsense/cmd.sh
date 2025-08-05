#conda activate py27


source source.txt

for PEAKS in ../*.bed ${WHOLE} ; do BASE=$( basename ${PEAKS} .bed ) ; echo $BASE ; sortBed -i ${PEAKS} > ${BASE}.sorted.bed ;  ~/searchPaths/github/pufferfish/pufferfish/originsense.py --knowns ${KNOWNS} --peaks ${BASE}.sorted.bed --genome ${G} > ${BASE}.originsense.txt ; done


for PEAKS in ../../../data_yeast-NS-seq/origin-locations/FORKseq.inits.*bed ; do BASE=$( basename ${PEAKS} .bed ) ; echo $BASE ; sortBed -i ${PEAKS} > ${BASE}.sorted.bed ;  ~/searchPaths/github/pufferfish/pufferfish/originsense.py --knowns ${KNOWNS} --peaks ${BASE}.sorted.bed --genome ${G} > ${BASE}.originsense.txt ; done
