## This file somewhat summarizes the code in new-cmd.sh
##	- multiple approaches to processing OK-seq data were evaluated.
##	- ultimately we stuck with strand-specific fragment coverage from concordantly mapped reads with MAPQ>=2.


1. OEM work was done here: ../data_yeast-NS-seq/origin-locations/OtherDatasets/data/data/okseq/
   --> and results in pe/ therein.

2. bowtie2 etc
  --> PE reads were mapped: bowtie2 -p ${P} --very-sensitive-local --soft-clipped-unmapped-tlen -x ${BT2IDX} -1 ${R1} -2 ${R2}
  --> piped for sorting and initial filterng: 
	- samtools sort -@ ${P} -T ${OUTBASE} 2>> ${ERR} | samtools view -bh -F 4 -f 3
  --> optionally filtered for MAPQ>=2: samtools view -bh -q 2
  --> optionally filtered for redundant reads with picard: 
	java -Djava.io.tmpdir=${PETMPDIR} -jar ${PIC} MarkDuplicates --REMOVE_SEQUENCING_DUPLICATES true --ASSUME_SORTED true -I ${BAM} -O ${OUTBASE}.mkdup.bam -M ${OUTBASE}-metrics.txt 2> ${OUTBASE}.err.txt
  --> 4 total BAMS:
	- No filtering: MAPQ 0, no redundant filt
	- MAPQ filterong: MAPQ>=2, no redundant filt
	- Redundant filtering: MAPQ 0, redumdamt filt
	- MAPQ and Redundant filt: MAPQ>=2, redundant filt
  --> my notes say that MAPQ>=2 did best (w/ and w/o redundant read filtering)

	bowitpe ${PEBAMDIR}/${PRE}-very-sensitive-local-pe -p ${P} --very-sensitive-local --soft-clipped-unmapped-tlen -x ${BT2IDX} -1 ${R1} -2 ${R2}
	${BT2} ${PARAMS} 2> ${ERR} | samtools sort -@ ${P} -T ${OUTBASE} 2>> ${ERR} | samtools view -bh -F 4 -f 3 2>> ${ERR} > ${BAM}
	samtools view -bh -q 2 ${BAM} > ${BAM2}

3. Samtools was used to merge replicates -- optionally use merged BAMs instead of sep replicates.

4. bedtools was used to compute coverage several ways, not all of which are pertinent for the switchblade OEM stuff.
    - plus strand read cov:	bedtools genomecov -bga -strand + -g $G -ibam ${BAM} | sortBed -i - > ${PEBDGDIR}/${PRE}-readcov-plus.bedGraph &
    - plus strand splitcov:	bedtools genomecov -bga -strand + -split -g $G -ibam ${BAM} | sortBed -i - > ${PEBDGDIR}/${PRE}-splitcov-plus.bedGraph &
    - plus strand fragcov:	bedtools genomecov -bga -strand + -pc -g $G -ibam ${BAM} | sortBed -i - > ${PEBDGDIR}/${PRE}-fragcov-plus.bedGraph &

    - neg strand read cov:	bedtools genomecov -bga -strand - -g $G -ibam ${BAM} | sortBed -i - > ${PEBDGDIR}/${PRE}-readcov-minus.bedGraph &
    - neg strand splitcov:	bedtools genomecov -bga -strand - -split -g $G -ibam ${BAM} | sortBed -i - > ${PEBDGDIR}/${PRE}-splitcov-minus.bedGraph &
    - neg strand fragcov:	bedtools genomecov -bga -strand - -pc -g $G -ibam ${BAM} | sortBed -i - > ${PEBDGDIR}/${PRE}-fragcov-minus.bedGraph &

    - plus strand 5' cov:	bedtools genomecov -d -5 -strand + -g $G -ibam ${BAM}  > ${PEBDGDIR}/${PRE}-5pdepth-plus.txt &
    - neg strand 5' cov:	bedtools genomecov -d -5 -strand - -g $G -ibam ${BAM} > ${PEBDGDIR}/${PRE}-5pdepth-minus.txt &

    - plus strand 3' cov:	bedtools genomecov -d -3 -strand + -g $G -ibam ${BAM}  > ${PEBDGDIR}/${PRE}-3pdepth-plus.txt &
    - neg strand 3' cov:	bedtools genomecov -d -3 -strand - -g $G -ibam ${BAM} > ${PEBDGDIR}/${PRE}-3pdepth-minus.txt &

 --> Only plus and neg strand fragcov are relevant -- and these are only concordant frags (I believe <= 600 bp frags)


5.  "negit" stuff is not pertinent here

6. strand-specific depth file:
	- plus and minus strand frag cov BDGs were expanded and combined into a single bp, 1-based read depth file with columns: chr, pos, strand, cov.

	varStepBdgToSingleStepBdg.py $PBDG | awk 'OFS="\t" {print $1,$3,"+",int($4)}' > ${OUTDIR}/${PRE}.tmp
	varStepBdgToSingleStepBdg.py $NBDG | awk 'OFS="\t" {print $1,$3,"-",int($4)}' >> ${OUTDIR}/${PRE}.tmp
	sort -k1,1 -k2,2n -k3,3 ${OUTDIR}/${PRE}.tmp > ${OUTDIR}/${PRE}.tsv
	rm ${OUTDIR}/${PRE}.tmp

7. strandSwitchMetrics.py is then used to compute a variety of strand switch metrics in TSV file, which is then used to create the OEM BDG (or other BDGs).

	strandSwitchMetrics.py -i ${TSV} -f 2 -F 2 -w 10000 --pseudocount 1 > ${OUTDIR}/${PRE}.tsv
	awk 'OFS="\t" {print $1, $2-1, $2,$3}' ${OUTDIR}/${PRE}.tsv > ${OUTDIR}/${PRE}-swOEM.bedGraph

	## or others, eg:
	awk 'OFS="\t" {print $1, $2-1, $2,$7}' ${OUTDIR}/${PRE}.tsv > ${OUTDIR}/${PRE}-swBias.bedGraph


8. SwitchBlade swOEM results were copied here.
- from: ../data_yeast-NS-seq/origin-locations/OtherDatasets/data/data/okseq/pe/swoutput/
- to: PE-approach/
((not the other type of switchblade results))



9. OEM filtering
	- Intiation zones have positive OEM whereas termination zones have negative OEM.  
	- One could simply take all regions with OEM > cutoff.
	- However, this will mainly find the most efficient origins.
	- Instead, I:
		- Took all bp in genome with OEM > 0, clustered contiguous bp remaining, and extracted the OEM summit from each.
			- i.e. this breaks the genome up into intervals that are contiguously positive and assumes these contain the initiation zones for separate replicons.
		- The summits for each replicon are ranked based on their OEM from highest to lowest.
	- This breaks the genome up into regions with the strongest initiation signals by splitting them at regions with the strongest termination signals.
	- It can 		
