#!/bin/bash
# exit when any command fails
set -e
#################################################################
module load java/1.8.0_161 

BT2=/mnt/sequence/jurban/software/bowtie2/bowtie2-2.4.4-linux-x86_64/bowtie2
BUILD=/mnt/sequence/jurban/software/bowtie2/bowtie2-2.4.4-linux-x86_64/bowtie2-build
PIC=/mnt/sequence/jurban/software/picard/2.23.4/picard.jar

G=/mnt/sequence/jurban/base/miiko/yeast/genome/sacCer3-spike.genome
BT2IDX=/mnt/sequence/jurban/base/miiko/yeast/genome/sacCer3

PEDIR=pe
PEBAMDIR=${PEDIR}/bam
PECLEANBAMDIR=${PEDIR}/cleanbam
PEBDGDIR=${PEDIR}/bedgraph
PEBWDIR=${PEDIR}/bigwig
PEMERGEDIR=${PEDIR}/mergebam
PECLEANMERGEDIR=${PEDIR}/mergecleanbam
PEMERGEPRE=whitehouse-2013-okseq-wt-yeast-pe
PESWINPUTDIR=${PEDIR}/swinput
PESWOUTPUTDIR=${PEDIR}/swoutput
PEOEMINPUTDIR=${PEDIR}/oeminput
PEOEMOUTPUTDIR=${PEDIR}/oemoutput


SEDIR=se
SEBAMDIR=${SEDIR}/bam
SECLEANBAMDIR=${SEDIR}/cleanbam
SEBDGDIR=${SEDIR}/bedgraph
SEBWDIR=${SEDIR}/bigwig
SEMERGEDIR=${SEDIR}/mergebam
SECLEANMERGEDIR=${SEDIR}/mergecleanbam
SEMERGEPRE=whitehouse-2013-okseq-wt-yeast-se
SESWINPUTDIR=${SEDIR}/swinput
SESWOUTPUTDIR=${SEDIR}/swoutput
SEOEMINPUTDIR=${SEDIR}/oeminput
SEOEMOUTPUTDIR=${SEDIR}/oemoutput

ALLDIRS="PEDIR PEBAMDIR PECLEANBAMDIR PEBDGDIR PEBWDIR PEMERGEDIR PECLEANMERGEDIR PESWINPUTDIR PESWOUTPUTDIR PEOEMINPUTDIR PEOEMOUTPUTDIR SEDIR SEBAMDIR SECLEANBAMDIR SEBDGDIR SEBWDIR SEMERGEDIR SECLEANMERGEDIR SESWINPUTDIR SESWOUTPUTDIR SEOEMINPUTDIR SEOEMOUTPUTDIR"
for DIR in ${ALLDIRS}; do mkdir -p ${!DIR} ; done

P=8


##########################################################################################################
############### FUNCTIONS
##########################################################################################################

function bowitse {
  OUTBASE="${1}"
  PARAMS="${@:2}"
  ERR=${OUTBASE}.err.txt
  BAM=${OUTBASE}-q0.bam
  BAM2=${OUTBASE}-q2.bam
  ${BT2} ${PARAMS} 2> ${ERR} | samtools sort -@ ${P} -T ${OUTBASE} 2>> ${ERR} | samtools view -bh -F 4 2>> ${ERR} > ${BAM}
  samtools view -bh -q 2 ${BAM} > ${BAM2}
}

function bowitpe {
  OUTBASE="${1}"
  PARAMS="${@:2}"
  ERR=${OUTBASE}.err.txt
  BAM=${OUTBASE}-q0.bam
  BAM2=${OUTBASE}-q2.bam
  ${BT2} ${PARAMS} 2> ${ERR} | samtools sort -@ ${P} -T ${OUTBASE} 2>> ${ERR} | samtools view -bh -F 4 -f 3 2>> ${ERR} > ${BAM}
  samtools view -bh -q 2 ${BAM} > ${BAM2}
}

function bamit {
  while read line ; do 
    PRE=$( echo $line | awk '{print $1}' )
    R1=$( echo $line | awk '{print $2}' )
    R2=$( echo $line | awk '{print $3}' )

    bowitpe ${PEBAMDIR}/${PRE}-very-sensitive-local-pe -p ${P} --very-sensitive-local --soft-clipped-unmapped-tlen -x ${BT2IDX} -1 ${R1} -2 ${R2} &
    bowitse ${SEBAMDIR}/${PRE}-very-sensitive-local-se -p ${P} --very-sensitive-local --soft-clipped-unmapped-tlen -x ${BT2IDX} -U ${R1} &
    ##bowitpe ${PEBAMDIR}/${PRE}-very-sensitive-endtoend-pe -p ${P} --very-sensitive -x ${BT2IDX} -1 ${R1} -2 ${R2}
    ##bowitse ${SEBAMDIR}/${PRE}-very-sensitive-endtoend-se -p ${P} --very-sensitive -x ${BT2IDX} -U ${R1}

  done < fastq.fofn
  wait
  
}


function cleanit {
  PETMPDIR=${PECLEANBAMDIR}/tmp
  SETMPDIR=${SECLEANBAMDIR}/tmp
  mkdir -p ${PETMPDIR}
  mkdir -p ${SETMPDIR}

  ## PE
  for BAM in ${PEBAMDIR}/*.bam ; do 
    PRE=$( basename $BAM .bam ) 
    OUTBASE=${PECLEANBAMDIR}/${PRE}
    java -Djava.io.tmpdir=${PETMPDIR} -jar ${PIC} MarkDuplicates --REMOVE_SEQUENCING_DUPLICATES true --ASSUME_SORTED true -I ${BAM} -O ${OUTBASE}.mkdup.bam -M ${OUTBASE}-metrics.txt 2> ${OUTBASE}.err.txt &
  done

  ## SE
  for BAM in ${SEBAMDIR}/*.bam ; do 
    PRE=$( basename $BAM .bam ) 
    OUTBASE=${SECLEANBAMDIR}/${PRE}
    java -Djava.io.tmpdir=${SETMPDIR} -jar ${PIC} MarkDuplicates --REMOVE_SEQUENCING_DUPLICATES true --ASSUME_SORTED true -I ${BAM} -O ${OUTBASE}.mkdup.bam -M ${OUTBASE}-metrics.txt 2> ${OUTBASE}.err.txt &
  done
  wait
}

function mergeit {
  for PARAMS in very-sensitive-local very-sensitive-endtoend ; do
     for Q in q0 q2 ; do

      ## PE raw
      echo ${PEBAMDIR}/*${PARAMS}*${Q}.bam ${PEMERGEDIR}/${PEMERGEPRE}-${PARAMS}-${Q}-mergedreps.bam >> info.txt ##debugline - erase if want.
      samtools merge ${PEMERGEDIR}/${PEMERGEPRE}-${PARAMS}-${Q}-mergedreps.bam ${PEBAMDIR}/*${PARAMS}*${Q}.bam 2> ${PEMERGEDIR}/${PEMERGEPRE}-${PARAMS}-${Q}-mergedreps.err.txt &

      ## PE clean
      echo ${PECLEANBAMDIR}/*${PARAMS}*${Q}.bam ${PECLEANMERGEDIR}/${PEMERGEPRE}-${PARAMS}-${Q}-mergedreps.mkdup.bam >> info.txt ##debugline - erase if want.
      samtools merge ${PECLEANMERGEDIR}/${PEMERGEPRE}-${PARAMS}-${Q}-mergedreps.mkdup.bam ${PECLEANBAMDIR}/*${PARAMS}*${Q}.bam 2> ${PECLEANMERGEDIR}/${PEMERGEPRE}-${PARAMS}-${Q}-mergedreps.mkdup.err.txt &

      ## SE raw
      echo ${SEBAMDIR}/*${PARAMS}*${Q}.bam ${SEMERGEDIR}/${SEMERGEPRE}-${PARAMS}-${Q}-mergedreps.bam >> info.txt ##debugline - erase if want.
      samtools merge ${SEMERGEDIR}/${SEMERGEPRE}-${PARAMS}-${Q}-mergedreps.bam ${SEBAMDIR}/*${PARAMS}*${Q}.bam 2> ${SEMERGEDIR}/${SEMERGEPRE}-${PARAMS}-${Q}-mergedreps.err.txt &

      ## SE clean
      echo ${SECLEANBAMDIR}/*${PARAMS}*${Q}.bam ${SECLEANMERGEDIR}/${SEMERGEPRE}-${PARAMS}-${Q}-mergedreps.mkdup.bam >> info.txt ##debugline - erase if want.
      samtools merge ${SECLEANMERGEDIR}/${SEMERGEPRE}-${PARAMS}-${Q}-mergedreps.mkdup.bam ${SECLEANBAMDIR}/*${PARAMS}*${Q}.bam 2> ${SECLEANMERGEDIR}/${SEMERGEPRE}-${PARAMS}-${Q}-mergedreps.mkdup.err.txt &

    done
  done
  wait
}


function bedit {
  ## PE -- only 2 extra things...
  for BAM in ${PEDIR}/*/*.bam ; do
    PRE=$( basename $BAM .bam )
    bedtools genomecov -bga -strand + -g $G -ibam ${BAM} | sortBed -i - > ${PEBDGDIR}/${PRE}-readcov-plus.bedGraph &
    bedtools genomecov -bga -strand + -split -g $G -ibam ${BAM} | sortBed -i - > ${PEBDGDIR}/${PRE}-splitcov-plus.bedGraph &
    bedtools genomecov -bga -strand + -pc -g $G -ibam ${BAM} | sortBed -i - > ${PEBDGDIR}/${PRE}-fragcov-plus.bedGraph &

    bedtools genomecov -bga -strand - -g $G -ibam ${BAM} | sortBed -i - > ${PEBDGDIR}/${PRE}-readcov-minus.bedGraph &
    bedtools genomecov -bga -strand - -split -g $G -ibam ${BAM} | sortBed -i - > ${PEBDGDIR}/${PRE}-splitcov-minus.bedGraph &
    bedtools genomecov -bga -strand - -pc -g $G -ibam ${BAM} | sortBed -i - > ${PEBDGDIR}/${PRE}-fragcov-minus.bedGraph &

    bedtools genomecov -d -5 -strand + -g $G -ibam ${BAM}  > ${PEBDGDIR}/${PRE}-5pdepth-plus.txt &
    bedtools genomecov -d -5 -strand - -g $G -ibam ${BAM} > ${PEBDGDIR}/${PRE}-5pdepth-minus.txt &

    bedtools genomecov -d -3 -strand + -g $G -ibam ${BAM}  > ${PEBDGDIR}/${PRE}-3pdepth-plus.txt &
    bedtools genomecov -d -3 -strand - -g $G -ibam ${BAM} > ${PEBDGDIR}/${PRE}-3pdepth-minus.txt &
  done

  ## SE
  for BAM in ${SEDIR}/*/*.bam ; do
    PRE=$( basename $BAM .bam )
    bedtools genomecov -bga -strand + -g $G -ibam ${BAM} | sortBed -i - > ${SEBDGDIR}/${PRE}-readcov-plus.bedGraph &
    bedtools genomecov -bga -strand - -g $G -ibam ${BAM} | sortBed -i - > ${SEBDGDIR}/${PRE}-readcov-minus.bedGraph &

    bedtools genomecov -d -5 -strand + -g $G -ibam ${BAM} > ${SEBDGDIR}/${PRE}-5pdepth-plus.txt &
    bedtools genomecov -d -5 -strand - -g $G -ibam ${BAM} > ${SEBDGDIR}/${PRE}-5pdepth-minus.txt &

    bedtools genomecov -d -3 -strand + -g $G -ibam ${BAM} > ${SEBDGDIR}/${PRE}-3pdepth-plus.txt &
    bedtools genomecov -d -3 -strand - -g $G -ibam ${BAM} > ${SEBDGDIR}/${PRE}-3pdepth-minus.txt &
  done
  wait
}


function negit {
  ## PE
  for BDG in ${PEBDGDIR}/*minus.bedGraph ; do
    PRE=$( basename $BDG .bedGraph )
    NEWBDG=${PEBDGDIR}/${PRE}-negcov.bedGraph
    awk 'OFS="\t" {print $1,$2,$3,-1*$4}' ${BDG} > ${NEWBDG} &
  done

  ##SE
  for BDG in ${SEBDGDIR}/*minus.bedGraph ; do
    PRE=$( basename $BDG .bedGraph )
    NEWBDG=${SEBDGDIR}/${PRE}-negcov.bedGraph
    awk 'OFS="\t" {print $1,$2,$3,-1*$4}' ${BDG} > ${NEWBDG} &
  done
  wait
}




function swinputhelperfxn {
  PBDG=$1
  OUTDIR=$2
  PRE=$( basename $PBDG -plus.bedGraph )
  DNAME=$( dirname $PBDG )
  NBDG=${DNAME}/${PRE}-minus.bedGraph
  varStepBdgToSingleStepBdg.py $PBDG | awk 'OFS="\t" {print $1,$3,"+",int($4)}' > ${OUTDIR}/${PRE}.tmp
  varStepBdgToSingleStepBdg.py $NBDG | awk 'OFS="\t" {print $1,$3,"-",int($4)}' >> ${OUTDIR}/${PRE}.tmp
  sort -k1,1 -k2,2n -k3,3 ${OUTDIR}/${PRE}.tmp > ${OUTDIR}/${PRE}.tsv
  rm ${OUTDIR}/${PRE}.tmp
}

function swinput {
  ## PE
  for PBDG in ${PEBDGDIR}/*fragcov*plus.bedGraph ; do
    swinputhelperfxn ${PBDG} ${PESWINPUTDIR} &
  done
  ## SE
  for PBDG in ${SEBDGDIR}/*readcov*plus.bedGraph ; do
    swinputhelperfxn ${PBDG} ${SESWINPUTDIR} &
  done
  wait
}

function getOEMinput {
  ## PE
  for TSV in ${PESWINPUTDIR}/*tsv ; do
    PRE=$( basename $TSV .tsv )
    ~/software/pufferfish/pufferfish/pufferfish/switchblade/strandSwitchMetrics.py -i ${TSV} -f 2 -F 1 -w 10000 > ${PEOEMINPUTDIR}/${PRE}-oemInput.csv &
  done

  ## SE
  for TSV in ${SESWINPUTDIR}/*tsv ; do
    PRE=$( basename $TSV .tsv )
    ~/software/pufferfish/pufferfish/pufferfish/switchblade/strandSwitchMetrics.py -i ${TSV} -f 2 -F 1 -w 10000 > ${SEOEMINPUTDIR}/${PRE}-oemInput.csv &
  done
  wait
}

function swoutputhelperfxn {
  TSV=$1
  OUTDIR=$2
  PRE=$( basename $TSV .tsv )
  ~/software/pufferfish/pufferfish/pufferfish/switchblade/strandSwitchMetrics.py -i ${TSV} -f 2 -F 2 -w 10000 --pseudocount 1 > ${OUTDIR}/${PRE}.tsv
  awk 'OFS="\t" {print $1, $2-1, $2,$3}' ${OUTDIR}/${PRE}.tsv > ${OUTDIR}/${PRE}-swOEM.bedGraph
  awk 'OFS="\t" {print $1, $2-1, $2,$7}' ${OUTDIR}/${PRE}.tsv > ${OUTDIR}/${PRE}-swBias.bedGraph
}

function getSwitchOutput {
  ## PE
  for TSV in ${PESWINPUTDIR}/*tsv ; do
    swoutputhelperfxn $TSV ${PESWOUTPUTDIR} &
  done

  ## SE
  for TSV in ${SESWINPUTDIR}/*tsv ; do
    swoutputhelperfxn $TSV ${SESWOUTPUTDIR} &
  done
  wait
}

function getOemOutput {
  ## PE
  for CSV in ${PEOEMINPUTDIR}/*csv ; do
    PRE=$( basename $CSV -oemInput.csv )
    ~/software/pufferfish/pufferfish/pufferfish/switchblade/OEM.py -i ${CSV} -w 10000 --pseudocount 1 | sortBed -i - > ${PEOEMOUTPUTDIR}/${PRE}-OEM.bedGraph &
  done

  ## SE
  for CSV in ${SEOEMINPUTDIR}/*csv ; do
    PRE=$( basename $CSV -oemInput.csv )
    ~/software/pufferfish/pufferfish/pufferfish/switchblade/OEM.py -i ${CSV} -w 10000 --pseudocount 1 | sortBed -i - > ${SEOEMOUTPUTDIR}/${PRE}-OEM.bedGraph &
  done
  wait
}


function kentit {
  ## PE
  for BDG in ${PEBDGDIR}/*.bedGraph ${PEOEMOUTPUTDIR}/*.bedGraph ${PESWOUTPUTDIR}/*.bedGraph   ; do
    PRE=$( basename $BDG .bedGraph )
    BW=${PEBWDIR}/${PRE}.bw
    bedGraphToBigWig ${BDG} ${G} ${BW} &
  done

  ##SE
  for BDG in ${SEBDGDIR}/*.bedGraph ${SEOEMOUTPUTDIR}/*.bedGraph ${SESWOUTPUTDIR}/*.bedGraph ; do
    PRE=$( basename $BDG .bedGraph )
    BW=${SEBWDIR}/${PRE}.bw
    bedGraphToBigWig ${BDG} ${G} ${BW} &
  done
  wait
}

##########################################################################################################
############### EXECUTE
##########################################################################################################


echo Mapping > info.txt
#bamit

echo cleaning >> info.txt
#cleanit

echo Merging >> info.txt
#mergeit

echo coverage >> info.txt
echo bedtools >> info.txt
#bedit

echo negit >> info.txt
#negit

echo "switchblade input" >> info.txt
#swinput

echo "oem input" >> info.txt
#getOEMinput

echo "switchblade output"
echo "switchblade output" >> info.txt
getSwitchOutput

echo "oem output" >> info.txt
#getOemOutput

echo kenttools
echo kenttools >> info.txt
kentit

echo DONE!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!! >> info.txt

