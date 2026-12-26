# R analysis

[Project overview](../README.md) · [Figure guide](../figures/) · [Summary tables](../TABLES.md)

| Analysis | Script | Result |
| --- | --- | --- |
| Pooled relative abundance by habitat | [Composition](02-community-composition.R) | [Figure 2](../figures/02-community-composition.pdf) |
| Bray–Curtis dissimilarity between nonempty samples | [Heatmap](03-bray-curtis.R) | [Figure 3](../figures/03-bray-curtis.pdf) |
| Richness and Shannon diversity | [Diversity](07-richness-diversity.R) | [Figure 7](../figures/07-richness-diversity.png) |
| Site means, EPT and dominant taxa | [Metrics](table-05-community-metrics.R) | [Table 5](../TABLES.md) |
| Historical principal coordinates analysis | [Exploratory PCoA](supplement-historical-pcoa.R) | [Supplement](../figures/supplement-historical-pcoa.webp) |

## Inputs and environment

The first four scripts read the `Benthos Counts` sheet in `data/OUPFB_Module14_Master_Raw_Data.xlsx`. The workbook and individual counts are private. The summaries in this repository cannot replace those inputs.

The report used R 4.5.2. To install the packages used across the scripts, run this once in R.

```r
install.packages(c("readxl", "dplyr", "tidyr", "vegan", "ggplot2", "patchwork"))
```

Use the repository root as the working directory. Each script stands alone. Plot exports go to `outputs/` so the original figures remain intact. The Table 5 script prints its summaries to the console.

## Historical supplement

The exploratory script contains its own presence and absence matrix. It adds a constant feature to all four rows to accommodate the empty Simon sample. Its early coding omits molluscs in Ramsey in 2026, so it represents four groups there. The final report records five. Use [Figure 4](../figures/04-historical-comparison.pdf) and [Table 6](../TABLES.md) for the historical comparison.
