# Lake and habitat summaries

[Project overview](README.md) · [Figures](figures/) · [R scripts](R/) · [Sources](REFERENCES.md)

The tables follow the numbering in the field report. We sampled five sites in August 2026 and retained 14 of 15 spatial replicates. We excluded one Hannah deep-water replicate after a subsampling error. Tables 2–4 summarize the field and laboratory records by site.

## Table 1 · Water column profiles

Paired measurements run from the surface to the deepest instrument reading. The last instrument reading and the sediment grab can be at different depths.

| Lake | Profile depth | Temperature (°C) | Oxygen (mg/L) | pH | Specific conductivity (µS/cm) |
| --- | ---: | ---: | ---: | ---: | ---: |
| Hannah | 7 m | 23.0 → 13.0 | 8.37 → 0.68 | 7.73 → 6.85 | 475.7 → 478.8 |
| Ramsey | 20 m | 22.4 → 7.6 | 8.59 → 3.58 | 7.82 → 7.14 | 393.0 → 367.7 |
| Simon | 10 m | 24.0 → 7.5 | 9.73 → 0.00 | 8.76 → 6.99 | 1,212.0 → 1,165.0 |

[Figure 6](figures/06-oxygen-temperature.pdf) shows a dip in Ramsey’s oxygen at 9 m and a rebound at 15 m. In Simon, oxygen reached 0.00 mg/L at both 9 and 10 m.

## Table 2 · Deep-water sampling

We collected three spatial replicates at each site with an Ekman grab and used a 500 µm mesh. We pooled grabs within each replicate.

| Site | Lake | Elevation | Secchi depth | Grab depth | Grabs per replicate | Total grabs |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| HAN001 | Hannah | 270 m | 4.04 m | 7.8–8.1 m | 2 | 6 |
| RAM001 | Ramsey | 250 m | 5.66 m | 20.7–21.8 m | 3 | 9 |
| SIM001 | Simon | 240 m | 5.42 m | 11.1–11.8 m | 4 | 12 |

## Table 3 · Shoreline sampling

We took three kick-and-sweep samples at each accessible shoreline. Extensive algal growth prevented shoreline sampling at Simon. [Sampling map](figures/01-sampling-sites.pdf)

| Site | Lake | Depth (m) | Distance (m) | Temperature (°C) | pH | Oxygen (mg/L) | Conductivity (µS/cm) |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| HAN002 | Hannah | 0.96–1.00 | 9.9–11.9 | 23.6 | 7.46 | 7.25 | 504.0 |
| RAM002 | Ramsey | 0.775–1.00 | 9.95–16.08 | 24.8 | 8.73 | 13.18 | 478.6 |

Gravel dominated Hannah’s shoreline. The dominant substrate varied among silt, gravel and sand at Ramsey.

## Table 4 · Estimated abundance

We estimated the number of organisms in each field sample by scaling the processed portion to the full sample. These site means use the rounded estimates in the report. Sampling effort varied by lake and habitat, so the estimates cannot be interpreted as densities per square metre.

| Site | Lake and habitat | Valid replicates | Mean estimated organisms per field sample |
| --- | --- | ---: | ---: |
| HAN001 | Hannah deep water | 2 | 196 |
| HAN002 | Hannah shoreline | 3 | 780 |
| RAM001 | Ramsey deep water | 3 | 574 |
| RAM002 | Ramsey shoreline | 3 | 3,251 |
| SIM001 | Simon deep water | 3 | 0 |

## Table 5 · Community metrics

Richness is the number of taxa per replicate. Shannon diversity (H′) also reflects how evenly individuals were distributed among taxa. Values show means ± one standard deviation. Dominance uses the pooled community at each site.

| Site | Taxon richness | Shannon H′ | Dominant taxon | Share |
| --- | ---: | ---: | --- | ---: |
| HAN001 | 2.00 ± 0.00 | 0.055 ± 0.001 | *Chaoborus* | 99.02% |
| HAN002 | 9.67 ± 1.53 | 1.82 ± 0.21 | Amphipoda | 26.1% |
| RAM001 | 2.67 ± 1.53 | 0.114 ± 0.122 | Oligochaeta | 97.7% |
| RAM002 | 10.00 ± 1.73 | 1.73 ± 0.13 | Amphipoda | 30.6% |
| SIM001 | 0.00 ± 0.00 | NA | NA | NA |

EPT includes mayflies, stoneflies and caddisflies. We detected EPT taxa only along the shorelines. Percentages below are replicate means, which can differ from pooled shares. NA marks undefined metrics when no organisms were detected.

| Site | EPT richness | EPT | Oligochaeta | Chironomidae | Insecta |
| --- | ---: | ---: | ---: | ---: | ---: |
| HAN001 | 0.00 | 0.00% | 0.00% | 0.50% | 99.5% |
| HAN002 | 1.67 | 4.84% | 12.8% | 24.9% | 45.4% |
| RAM001 | 0.00 | 0.00% | 97.8% | 0.82% | 1.91% |
| RAM002 | 2.00 | 16.0% | 22.3% | 6.25% | 36.5% |
| SIM001 | 0.00 | NA | NA | NA | NA |

[Composition](figures/02-community-composition.pdf) · [Diversity](figures/07-richness-diversity.png) · [Table 5 script](R/table-05-community-metrics.R)

## Table 6 · Historical comparison

We combined taxa into six broad groups to match the 1965 survey by Johnson and Owen (1966). Each row summarizes an entire site and year. Table 5 instead averages richness across individual replicates at finer taxonomic resolution.

| Lake | Year | Sampling units | Groups detected | Broad-group richness |
| --- | ---: | ---: | --- | ---: |
| Hannah | 2026 | 2 | Midges, *Chaoborus*, other | 3 |
| Ramsey | 1965 | 7 | Midges, sludgeworms | 2 |
| Ramsey | 2026 | 3 | Midges, sludgeworms, molluscs, *Chaoborus*, other | 5 |
| Simon | 1965 | 3 | Midges, caddisflies, *Chaoborus* | 3 |
| Simon | 2026 | 3 | None detected | 0 |

Hannah lacked a comparable 1965 survey. Differences in sampling effort, methods and taxonomic resolution limit comparisons between years. [Figure 4](figures/04-historical-comparison.pdf) · [Report bibliography](REFERENCES.md)
