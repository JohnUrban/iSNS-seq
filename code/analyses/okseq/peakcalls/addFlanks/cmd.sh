FLANK=500

for BDG in ../*bed ; do 
  BASE=$( basename $BDG .bed ) ;
  echo $BASE ;
  awk -v "FLANK=${FLANK}" 'OFS="\t" {print $1,$2-FLANK,$3+FLANK,$4,$5,$6}' ${BDG} > ${BASE}.${FLANK}bpFanks.bed
done 

