# Field study figures

[Project overview](../README.md) · [Summary tables](../TABLES.md) · [R scripts](../R/) · [Sources](../REFERENCES.md)

## 1 · Where we sampled

Red symbols mark shoreline kick-and-sweep sites. Green symbols mark deep-water sediment grabs. Algal growth prevented shoreline sampling at Simon. Base maps come from the City of Greater Sudbury.

[![Sampling locations on bathymetric maps of Hannah, Ramsey and Simon lakes](01-sampling-sites.png)](01-sampling-sites.pdf)

## 2 · Which organisms dominated?

Phantom midge larvae dominated Hannah’s deep site and aquatic worms dominated Ramsey’s. Amphipods were the largest group at both shorelines. Each bar pools the valid samples at a site. The empty space at Simon indicates that we detected no organisms.

[![Stacked bars comparing the relative abundance of invertebrate groups across habitats](02-community-composition.png)](02-community-composition.pdf)

[Composition script](../R/02-community-composition.R) · [Table 5](../TABLES.md)

## 3 · How similar were the communities?

Bray–Curtis dissimilarity ranges from 0 for identical communities to 1 for communities with no shared taxa. The two shorelines were more similar to each other (0.313–0.424) than Hannah’s shoreline was to its own deep site (0.945–0.952). We square-root transformed the counts and excluded the empty Simon samples.

[![Matrix of pairwise Bray–Curtis dissimilarity across Hannah and Ramsey samples](03-bray-curtis.png)](03-bray-curtis.pdf)

[Heatmap script](../R/03-bray-curtis.R)

## 4 · What changed since 1965?

Ramsey went from two broad groups to five. Simon went from three to none detected. The 1965 pH values represent different months, while the 2026 values represent different depths.

[![Paired survey diagrams for Ramsey and Simon, 61 years apart](04-historical-comparison.png)](04-historical-comparison.pdf)

[Historical groups in Table 6](../TABLES.md)

## 5 · Phosphorus and water clarity

Simon’s total phosphorus reached about 96 µg/L in 2007. Greater Secchi depth indicates clearer water. Each point averages available observations for one lake and year. Lines bridge gaps in sampling. We excluded phosphorus observations the Ontario Lake Partner Program flagged as possible outliers.

[![Annual phosphorus and Secchi depth observations for all three lakes](05-water-quality.png)](05-water-quality.png)

## 6 · Oxygen and temperature with depth

Read each panel from the surface down. The blue oxygen curve reaches zero at 9 and 10 m in Simon. In Ramsey, oxygen dips at 9 m, rises again by 15 m and then falls toward the bottom. The three profiles cover different depths.

[![Oxygen in blue and temperature in red by depth in Hannah, Ramsey and Simon](06-oxygen-temperature.png)](06-oxygen-temperature.pdf)

## 7 · Richness and diversity

Both shorelines supported more taxa and higher Shannon diversity than the corresponding deep sites. Circles represent samples, diamonds show site means and bars span one standard deviation. At Simon, richness was zero and Shannon diversity was undefined.

[![Taxon richness and Shannon diversity by site and habitat](07-richness-diversity.png)](07-richness-diversity.png)

[Diversity script](../R/07-richness-diversity.R) · [Community metrics](../R/table-05-community-metrics.R)

## Supplement · Exploratory historical ordination

The arrows connect survey years in a two-dimensional projection. An early version of the group matrix omitted molluscs at Ramsey in 2026 and added a shared constant to handle the empty Simon sample. Use Figure 4 and Table 6 for the final comparison.

[![Exploratory principal coordinates plot for Ramsey and Simon in 1965 and 2026](supplement-historical-pcoa.webp)](supplement-historical-pcoa.webp)

[Exploratory script](../R/supplement-historical-pcoa.R) · [Analysis notes](../R/)
