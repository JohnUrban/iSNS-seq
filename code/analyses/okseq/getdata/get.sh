module load sratoolkit/2.8.0 

fastq-dump --accession SRR364781 --split-files --gzip &
fastq-dump --accession SRR364782 --split-files --gzip &

wait
