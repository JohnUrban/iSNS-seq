for PEAKS in ../*bed ; do BASE=$( basename ${PEAKS} .bed ) ; echo $BASE ; sortBed -i ${PEAKS} > del.bed ; ~/software/pufferfish/pufferfish/originsense.py --knowns ../../../../../origin-locations/ARS_oridb_sacCer3_confirmed.sorted.bed  --peaks del.bed --genome ../../../../../genome/sacCer3-spike.genome > ${BASE}.originsense.txt 2>/dev/null ; done ; rm del.bed

grep SN_Obs_Num_Knowns_Ovlp_Peaks *txt | sort -k3,3nr > SN-rank.txt
grep PPV_Obs_Num_Peaks_Ovlp_Knowns *txt | sort -k3,3nr > PPV-rank.txt

paste <( sort SN-rank.txt | awk '{sub(":","\t"); print}' ) <( sort PPV-rank.txt | awk '{sub(":","\t"); print}' ) | awk '$1==$5 {OFS="\t" ; print $2,$4,$6,$8,$1}' | awk '{OFS="\t" ; gsub(/whitehouse-2013-okseq-wt-yeast-.*very-sensitive-local-|-fragcov-swOEM.ranksorted.2000bpFanks.originsense.txt/,""); print }' | sort -k2,2nr | awk 'OFS="\t" {print $1, $2,$3,$4,$5,"SN:"NR}' | sort -k4,4nr | awk 'OFS="\t" {print $1, $2,$3,$4,$5,$6,"PPV:"NR}' | sort -k2,2nr > final-rank-results.txt

