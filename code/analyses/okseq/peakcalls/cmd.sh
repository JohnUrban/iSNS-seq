## one needs to perform the steps as described in above directory to produce OEM bedGraphs.
## Then this can be run.

for BDG in ../files/01-OEM-signal/*-swOEM.bedGraph.gz ; do 
  BASE=$( basename $BDG .bedGraph.gz ) ;
  echo $BASE ;
  gunzip -c ${BDG} | awk '$4>0 {OFS="\t" ; print $1,$2,$3,sprintf("%.13f", $4)}' | bedtools cluster -i - | awk '{OFS="\t" ; print $1,$2,$3,sprintf("%.13f", $4), $5}' | tableFilter.py -n 5 -s 4 | sort -k4,4nr | awk 'OFS="\t" {print $1, $2, $3, NR, sprintf("%.13f", $4), "+"}' > ${BASE}.ranksorted.bed ; 
done 



 #for BED in awk 'OFS="\t" {print $1,$2,$3,$4,sprintf("%.10f", $5),$6}' whitehouse-2013-okseq-wt-yeast-pe-very-sensitive-local-q0-mergedreps-fragcov-swOEM.ranksorted.bed | sort -k5,5nr | awk 'OFS="\t" {print $1,$2,$3,NR,$5,$6}'
