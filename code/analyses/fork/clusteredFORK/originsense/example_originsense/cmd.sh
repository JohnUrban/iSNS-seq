#conda activate py27


source source.txt

ORISENSE=../../../../../scripts/originsense/originsense.py

for PEAKS in ../*.bed ${WHOLE} ; do BASE=$( basename ${PEAKS} .bed ) ; echo $BASE ; sortBed -i ${PEAKS} > ${BASE}.sorted.bed ;  ${ORISENSE} --knowns ${KNOWNS} --peaks ${BASE}.sorted.bed --genome ${G} > ${BASE}.originsense.txt ; done


for PEAKS in ../../../data_yeast-NS-seq/origin-locations/FORKseq.inits.*bed ; do BASE=$( basename ${PEAKS} .bed ) ; echo $BASE ; sortBed -i ${PEAKS} > ${BASE}.sorted.bed ;  ${ORISENSE} --knowns ${KNOWNS} --peaks ${BASE}.sorted.bed --genome ${G} > ${BASE}.originsense.txt ; done
