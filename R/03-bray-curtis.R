# Input: Benthos Counts sheet of the private field-course workbook.
# Paths are relative to the repository root. See R/README.md.

# ============================================================
# FIGURE 3
# Bray-Curtis dissimilarity heatmap
# Contemporary benthic macroinvertebrate communities
# Hannah and Ramsey lakes | August 2026
# ============================================================

# -----------------------------
# 1. Load packages
# -----------------------------

library(readxl)
library(dplyr)
library(tidyr)
library(vegan)
library(ggplot2)

# -----------------------------
# 2. Read benthos data
# -----------------------------

file_path <- "data/OUPFB_Module14_Master_Raw_Data.xlsx"

benthos <- read_excel(
  file_path,
  sheet = "Benthos Counts"
)

# Remove accidental spaces from Excel column names
names(benthos) <- trimws(names(benthos))

# -----------------------------
# 3. Define taxonomic columns
# -----------------------------

taxa_cols <- c(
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

# -----------------------------
# 4. Exclude invalid HAN001 replicate 2
# -----------------------------
#
# HAN001 replicate 2 is retained in the raw dataset but
# excluded from quantitative community analyses because
# of the documented subsampling error.
# -----------------------------

benthos <- benthos %>%
  filter(
    !(`Site code` == "HAN001" & Replicate == 2)
  )

# -----------------------------
# 5. Replace blank taxon cells with zero
# -----------------------------

benthos <- benthos %>%
  mutate(
    across(
      all_of(taxa_cols),
      ~ replace_na(as.numeric(.x), 0)
    )
  )

# -----------------------------
# 6. Assign lake, habitat, and sample ID
# -----------------------------

benthos <- benthos %>%
  mutate(

    Lake = case_when(
      grepl("^HAN", `Site code`) ~ "Hannah",
      grepl("^RAM", `Site code`) ~ "Ramsey",
      grepl("^SIM", `Site code`) ~ "Simon",
      TRUE ~ NA_character_
    ),

    Habitat = case_when(
      grepl("001$", `Site code`) ~ "Profundal",
      grepl("002$", `Site code`) ~ "Littoral",
      TRUE ~ NA_character_
    ),

    Sample_ID = paste0(
      `Site code`,
      "_R",
      Replicate
    )
  )

# -----------------------------
# 7. Calculate total abundance
# -----------------------------

benthos <- benthos %>%
  rowwise() %>%
  mutate(
    Total_abundance = sum(
      c_across(all_of(taxa_cols)),
      na.rm = TRUE
    )
  ) %>%
  ungroup()

# -----------------------------
# 8. Remove zero-abundance samples
# -----------------------------
#
# Simon profundal samples contained no organisms.
# All-zero samples cannot meaningfully contribute to
# Bray-Curtis community-composition comparisons and
# are therefore reported separately.
# -----------------------------

bray_data <- benthos %>%
  filter(
    Total_abundance > 0
  )

# Check samples included in analysis
print(
  bray_data %>%
    select(
      Sample_ID,
      Lake,
      Habitat,
      Total_abundance
    )
)

# -----------------------------
# 9. Build community matrix
# -----------------------------

community_matrix <- bray_data %>%
  select(
    all_of(taxa_cols)
  ) %>%
  as.data.frame()

rownames(community_matrix) <- bray_data$Sample_ID

# -----------------------------
# 10. Remove taxa absent from all retained samples
# -----------------------------

community_matrix <- community_matrix[
  ,
  colSums(community_matrix) > 0,
  drop = FALSE
]

# Check original community matrix
print(community_matrix)

# -----------------------------
# 11. Square-root transform abundance data
# -----------------------------
#
# Square-root transformation reduces the influence of
# highly abundant taxa while retaining abundance information.
# -----------------------------

community_sqrt <- sqrt(
  community_matrix
)

# Check transformed matrix
print(community_sqrt)

# -----------------------------
# 12. Calculate Bray-Curtis dissimilarity
# -----------------------------

bray_dist <- vegdist(
  community_sqrt,
  method = "bray"
)

bray_matrix <- as.matrix(
  bray_dist
)

# Print matrix rounded to three decimal places
print(
  round(
    bray_matrix,
    3
  )
)

# -----------------------------
# 13. Convert Bray-Curtis matrix to long format
# -----------------------------

heatmap_data <- as.data.frame(
  bray_matrix
) %>%

  mutate(
    Sample_1 = rownames(.)
  ) %>%

  pivot_longer(
    cols = -Sample_1,
    names_to = "Sample_2",
    values_to = "Bray_Curtis"
  )

# -----------------------------
# 14. Set sample order
# -----------------------------
#
# Samples are grouped by lake and habitat:
#
# HAN001 = Hannah profundal
# HAN002 = Hannah littoral
# RAM001 = Ramsey profundal
# RAM002 = Ramsey littoral
# -----------------------------

sample_order <- c(
  "HAN001_R1",
  "HAN001_R3",

  "HAN002_R1",
  "HAN002_R2",
  "HAN002_R3",

  "RAM001_R1",
  "RAM001_R2",
  "RAM001_R3",

  "RAM002_R1",
  "RAM002_R2",
  "RAM002_R3"
)

heatmap_data <- heatmap_data %>%
  mutate(

    Sample_1 = factor(
      Sample_1,
      levels = rev(sample_order)
    ),

    Sample_2 = factor(
      Sample_2,
      levels = sample_order
    )
  )

# -----------------------------
# 15. Create Figure 3
# -----------------------------

figure3 <- ggplot(
  heatmap_data,
  aes(
    x = Sample_2,
    y = Sample_1,
    fill = Bray_Curtis
  )
) +

  # Heatmap cells
  geom_tile(
    colour = "white",
    linewidth = 0.5
  ) +

  # Exact Bray-Curtis values
  # White text is used on dark cells and
  # black text on light cells.
  geom_text(
    aes(
      label = sprintf(
        "%.2f",
        Bray_Curtis
      ),
      colour = Bray_Curtis > 0.60
    ),
    size = 3,
    show.legend = FALSE
  ) +

  scale_colour_manual(
    values = c(
      "FALSE" = "black",
      "TRUE" = "white"
    )
  ) +

  # Dissimilarity scale
  scale_fill_gradient(
    low = "white",
    high = "black",
    limits = c(0, 1),
    breaks = c(
      0,
      0.25,
      0.50,
      0.75,
      1.00
    ),
    name = "Bray-Curtis\ndissimilarity"
  ) +

  # Thick vertical boundaries between:
  # HAN001 | HAN002 | RAM001 | RAM002
  geom_vline(
    xintercept = c(
      2.5,
      5.5,
      8.5
    ),
    linewidth = 1
  ) +

  # Thick horizontal boundaries between:
  # HAN001 | HAN002 | RAM001 | RAM002
  geom_hline(
    yintercept = c(
      3.5,
      6.5,
      9.5
    ),
    linewidth = 1
  ) +

  labs(
    x = NULL,
    y = NULL
  ) +

  coord_fixed() +

  theme_minimal(
    base_size = 11
  ) +

  theme(

    panel.grid = element_blank(),

    axis.text.x = element_text(
      angle = 45,
      hjust = 1
    ),

    axis.text.y = element_text(
      hjust = 1
    ),

    legend.title = element_text(
      face = "bold"
    ),

    legend.position = "right"
  )

# -----------------------------
# 16. Display Figure 3
# -----------------------------

figure3

# -----------------------------
# 17. Export Figure 3
# -----------------------------

dir.create("outputs", recursive = TRUE, showWarnings = FALSE)

ggsave(
  filename = "outputs/03-bray-curtis.png",
  plot = figure3,
  width = 9,
  height = 7.5,
  units = "in",
  dpi = 600
)

ggsave(
  filename = "outputs/03-bray-curtis.pdf",
  plot = figure3,
  width = 9,
  height = 7.5,
  units = "in"
)
