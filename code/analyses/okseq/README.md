# Published datasets used
|method|SRA|
|---|---|
|OK-seq|SRR364781|
|OK-seq|SRR364782|


# Summary
OK-seq peaks were called by computing the origin efficiency metric (OEM) and finding positive value OEM peaks.
- we evaluated a few different ways of processing the ok-seq datasets (see codebase for all code)
- we found that light MAPQ filtering (with or without redundant read filtering) worked best (by comparing results to known origins).


# other notes
- strand-specific fragment coverage from

1. bowtie2 was used to map paired-end reads.
  --> PE reads were mapped: 
	```bowtie2 -p ${P} --very-sensitive-local --soft-clipped-unmapped-tlen -x ${BT2IDX} -1 ${R1} -2 ${R2}```

2. bowtie2 output was piped for sorting and initial filterng to retain ONLY concordantly-mapped reads with MAPQ>=2: 
	```samtools sort -@ ${P} -T ${OUTBASE} 2>> ${ERR} | samtools view -bh -q 2 -F 4 -f 3```

3. Optional step: Samtools was used to merge replicates -- optionally use merged BAM instead of separate replicates.

4. bedtools was used to compute strand-specific coverage 
    - plus strand fragcov:	
	```bedtools genomecov -bga -strand + -pc -g $G -ibam ${BAM} | sortBed -i - > ${PEBDGDIR}/${PRE}-fragcov-plus.bedGraph &```
    - neg strand fragcov:	
	```bedtools genomecov -bga -strand - -pc -g $G -ibam ${BAM} | sortBed -i - > ${PEBDGDIR}/${PRE}-fragcov-minus.bedGraph &```

5. strand-specific depth file:
	- plus and minus strand frag cov BDGs were expanded and combined into a single bp, 1-based read depth file with columns: chr, pos, strand, cov.
        
	```varStepBdgToSingleStepBdg.py $PBDG | awk 'OFS="\t" {print $1,$3,"+",int($4)}' > ${OUTDIR}/${PRE}.tmp```

	```varStepBdgToSingleStepBdg.py $NBDG | awk 'OFS="\t" {print $1,$3,"-",int($4)}' >> ${OUTDIR}/${PRE}.tmp```

	```sort -k1,1 -k2,2n -k3,3 ${OUTDIR}/${PRE}.tmp > ${OUTDIR}/${PRE}.tsv```

	```rm ${OUTDIR}/${PRE}.tmp```

6. strandSwitchMetrics.py is then used to compute a variety of strand switch metrics in TSV file, which is then used to create the OEM BDG (or other BDGs).

        ```strandSwitchMetrics.py -i ${TSV} -f 2 -F 2 -w 10000 --pseudocount 1 > ${OUTDIR}/${PRE}.tsv```

	```awk 'OFS="\t" {print $1, $2-1, $2,$3}' ${OUTDIR}/${PRE}.tsv > ${OUTDIR}/${PRE}-swOEM.bedGraph```

7. OEM filtering
	- Intiation zones have positive OEM whereas termination zones have negative OEM.  
	- One could simply take all regions with OEM > cutoff (e.g. >0.5).
	- However, this will mainly find the most efficient origins.
	- Instead, we:
		- Took all bp in genome with OEM > 0, clustered remaining positive OEM bp into contiguous groups, and extracted the OEM summit from each (each positive zone assumed to have one main origin).
		- This breaks the genome up into regions with the strongest initiation signals by splitting them at regions with the strongest termination signals.
			- i.e. this removes negative regions and thereby breaks the genome up into intervals that are contiguously positive 
				- and assumes each contiguous positive zone contains the initiation zone for a given replicon near its OEM peak, each zone with one main origin location (the bp of highest OEM).
	- Ranking:
		- The summits for each replicon were ranked based on their OEM from highest to lowest.
