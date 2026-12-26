# Input: Benthos Counts sheet of the private field-course workbook.
# Paths are relative to the repository root. See R/README.md.

# ============================================================
# OUPFB MODULE 14 | 2026 BENTHIC COMMUNITY ANALYSIS
# Hannah, Ramsey, and Simon Lakes
# ============================================================
library(readxl)
library(dplyr)
library(tidyr)
library(vegan)
# ------------------------------------------------------------
# 1. IMPORT DATA
# ------------------------------------------------------------
benthos <- read_excel(
  "data/OUPFB_Module14_Master_Raw_Data.xlsx",
  sheet = "Benthos Counts"
)
names(benthos)
# ------------------------------------------------------------
# 2. DEFINE TAXON COLUMNS
# ------------------------------------------------------------
taxa <- c(
  "Hydras",
  "Flatworms",
  "Nematoda",
  "Oligochaeta",
  "Hirudinea",
  "Isopoda",
  "Bivalvia",
  "Amphipoda",
  "Decapoda",
  "Hydrachnida",
  "Ephemeroptera",
  "Anisoptera",
  "Zygoptera",
  "Plecoptera",
  "Hemiptera",
  "Megaloptera",
  "Trichoptera",
  "Lepidoptera",
  "Coleoptera",
  "Gastropoda",
  "Chironomidae",
  "Tabanidae",
  "Culicidae",
  "Ceratopogonidae",
  "Tipulidae",
  "Simuliidae",
  "Misc Diptera",
  "Chaoborus"
)
# Insect taxa for % Insecta
insect_taxa <- c(
  "Ephemeroptera",
  "Anisoptera",
  "Zygoptera",
  "Plecoptera",
  "Hemiptera",
  "Megaloptera",
  "Trichoptera",
  "Lepidoptera",
  "Coleoptera",
  "Chironomidae",
  "Tabanidae",
  "Culicidae",
  "Ceratopogonidae",
  "Tipulidae",
  "Simuliidae",
  "Misc Diptera",
  "Chaoborus"
)
# EPT taxa
ept_taxa <- c(
  "Ephemeroptera",
  "Plecoptera",
  "Trichoptera"
)
# ------------------------------------------------------------
# 3. BASIC CLEANING
# ------------------------------------------------------------
benthos <- benthos %>%
  mutate(
    across(all_of(taxa), ~replace_na(as.numeric(.), 0)),
    Habitat = case_when(
      grepl("001$", `Site code`) ~ "Profundal",
      grepl("002$", `Site code`) ~ "Littoral",
      TRUE ~ NA_character_
    ),
    # Exclude Hannah profundal Replicate 2 because of
    # documented subsampling error.
    Valid_sample = !(
      `Site code` == "HAN001" &
      Replicate == 2
    )
  )
# Keep the raw row in the dataset, but exclude it from analysis.
benthos_valid <- benthos %>%
  filter(Valid_sample)
# ------------------------------------------------------------
# 4. CALCULATE REPLICATE-LEVEL METRICS
# ------------------------------------------------------------
taxa_matrix <- benthos_valid %>%
  select(all_of(taxa)) %>%
  as.data.frame()
total_abundance <- rowSums(taxa_matrix)
taxon_richness <- rowSums(taxa_matrix > 0)
# Shannon-Wiener diversity
shannon <- apply(
  taxa_matrix,
  1,
  function(x) {
    if(sum(x) == 0) {
      NA_real_
    } else {
      vegan::diversity(x, index = "shannon")
    }
  }
)
# Simpson diversity (calculated for exploration)
simpson <- apply(
  taxa_matrix,
  1,
  function(x) {
    if(sum(x) == 0) {
      NA_real_
    } else {
      vegan::diversity(x, index = "simpson")
    }
  }
)
# EPT abundance
ept_abundance <- rowSums(
  benthos_valid %>%
    select(all_of(ept_taxa))
)
# EPT richness
ept_richness <- rowSums(
  benthos_valid %>%
    select(all_of(ept_taxa)) > 0
)
# Total insects
insect_abundance <- rowSums(
  benthos_valid %>%
    select(all_of(insect_taxa))
)
# Dominant taxon
dominant_taxon <- apply(
  taxa_matrix,
  1,
  function(x) {
    if(sum(x) == 0) {
      NA_character_
    } else {
      names(x)[which.max(x)]
    }
  }
)
# Dominant abundance
dominant_abundance <- apply(
  taxa_matrix,
  1,
  function(x) {
    if(sum(x) == 0) {
      NA_real_
    } else {
      max(x)
    }
  }
)
# ------------------------------------------------------------
# 5. ADD METRICS TO DATAFRAME
# ------------------------------------------------------------
metrics_rep <- benthos_valid %>%
  mutate(
    Total_abundance = total_abundance,
    Taxon_richness = taxon_richness,
    EPT_abundance = ept_abundance,
    EPT_richness = ept_richness,
    Percent_EPT = ifelse(
      Total_abundance > 0,
      (EPT_abundance / Total_abundance) * 100,
      NA
    ),
    Percent_Oligochaeta = ifelse(
      Total_abundance > 0,
      (Oligochaeta / Total_abundance) * 100,
      NA
    ),
    Percent_Chironomidae = ifelse(
      Total_abundance > 0,
      (Chironomidae / Total_abundance) * 100,
      NA
    ),
    Percent_Insecta = ifelse(
      Total_abundance > 0,
      (insect_abundance / Total_abundance) * 100,
      NA
    ),
    Shannon_H = shannon,
    Simpson_1D = simpson,
    Dominant_taxon = dominant_taxon,
    Percent_dominant = ifelse(
      Total_abundance > 0,
      (dominant_abundance / Total_abundance) * 100,
      NA
    )
  )
# View replicate-level metrics
metrics_rep %>%
  select(
    `Lake name`,
    `Site code`,
    Habitat,
    Replicate,
    Total_abundance,
    Taxon_richness,
    EPT_abundance,
    EPT_richness,
    Percent_EPT,
    Percent_Oligochaeta,
    Percent_Chironomidae,
    Percent_Insecta,
    Shannon_H,
    Simpson_1D,
    Dominant_taxon,
    Percent_dominant
  )
# ------------------------------------------------------------
# 6. SITE-LEVEL SUMMARY FOR TABLE 5
# ------------------------------------------------------------
table5_summary <- metrics_rep %>%
  group_by(`Lake name`, `Site code`, Habitat) %>%
  summarise(
    n = n(),
    Mean_abundance = mean(Total_abundance, na.rm = TRUE),
    Mean_richness = mean(Taxon_richness, na.rm = TRUE),
    SD_richness = sd(Taxon_richness, na.rm = TRUE),
    Mean_EPT_richness = mean(EPT_richness, na.rm = TRUE),
    Mean_percent_EPT = mean(Percent_EPT, na.rm = TRUE),
    Mean_percent_Oligochaeta =
      mean(Percent_Oligochaeta, na.rm = TRUE),
    Mean_percent_Chironomidae =
      mean(Percent_Chironomidae, na.rm = TRUE),
    Mean_percent_Insecta =
      mean(Percent_Insecta, na.rm = TRUE),
    Mean_Shannon =
      mean(Shannon_H, na.rm = TRUE),
    SD_Shannon =
      sd(Shannon_H, na.rm = TRUE),
    Mean_Simpson =
      mean(Simpson_1D, na.rm = TRUE),
    Mean_percent_dominant =
      mean(Percent_dominant, na.rm = TRUE),
    .groups = "drop"
  )
table5_summary
# ------------------------------------------------------------
# 7. SITE-LEVEL DOMINANT TAXON
# ------------------------------------------------------------
site_taxa <- benthos_valid %>%
  group_by(`Lake name`, `Site code`, Habitat) %>%
  summarise(
    across(all_of(taxa), sum),
    .groups = "drop"
  )
site_dominance <- site_taxa %>%
  rowwise() %>%
  mutate(
    Site_total = sum(c_across(all_of(taxa))),
    Dominant_taxon = if(
      Site_total == 0
    ) {
      NA_character_
    } else {
      taxa[
        which.max(c_across(all_of(taxa)))
      ]
    },
    Dominant_count = if(
      Site_total == 0
    ) {
      NA_real_
    } else {
      max(c_across(all_of(taxa)))
    },
    Percent_dominant = if(
      Site_total == 0
    ) {
      NA_real_
    } else {
      Dominant_count / Site_total * 100
    }
  ) %>%
  ungroup()
site_dominance %>%
  select(
    `Lake name`,
    `Site code`,
    Habitat,
    Dominant_taxon,
    Percent_dominant
  )
  print(table5_summary)
print(
  site_dominance %>%
    select(
      `Lake name`,
      `Site code`,
      Habitat,
      Dominant_taxon,
      Percent_dominant
    )
)
print(table5_summary, width = Inf)
