This the pipelines we used to compute GC-corrected read depth, which was one of the ways we viewed read depth in IGV.
- One way to normalize read depth in bins is to use the median across all bins.
- To account for GC content, instead for a given bin with a given GC content, we use the median across all bins with the same GC content.
- For this paper, we used "MAD units", which are analogous to robust Z-scores that used the median and MAD instead of the mean and standard deviation, respectively.
	- MAD = median absolute deviation (from the median)
- Rather than computing the median and MAD across all bins, we computed them separately for each group of bins with the same GC content.
- In practice, when GC content does not have a strong bias across the genome, this essentially gives the same results as just using the median and MAD across all bins.
	- When GC content does have a strong bias, it accounts for it and essentially "subtracts it out" to reveal effects not due to GC.


 


