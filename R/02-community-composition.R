# Input: Benthos Counts sheet of the private field-course workbook.
# Paths are relative to the repository root. See R/README.md.

# ============================================================
# FIGURE 2
# Contemporary benthic macroinvertebrate taxonomic composition
# Hannah, Ramsey, and Simon lakes | August 2026
# ============================================================

# -----------------------------
# 1. Load packages
# -----------------------------

library(readxl)
library(dplyr)
library(tidyr)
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
# 4. Exclude invalid Hannah profundal replicate 2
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
# 6. Assign lake and habitat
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

    Site_Habitat = paste(
      Lake,
      Habitat
    )
  )

# -----------------------------
# 7. Convert taxon counts to long format
# -----------------------------

benthos_long <- benthos %>%
  select(
    `Site code`,
    Replicate,
    Lake,
    Habitat,
    Site_Habitat,
    all_of(taxa_cols)
  ) %>%
  pivot_longer(
    cols = all_of(taxa_cols),
    names_to = "Taxon",
    values_to = "Count"
  )

# -----------------------------
# 8. Determine common vs rare taxa
# -----------------------------
#
# Taxa contributing >= 1% of all organisms observed
# across the valid 2026 dataset are retained separately.
#
# Taxa below 1% are grouped as "Other".
# -----------------------------

taxon_totals <- benthos_long %>%
  group_by(Taxon) %>%
  summarise(
    Total_count = sum(
      Count,
      na.rm = TRUE
    ),
    .groups = "drop"
  ) %>%
  mutate(
    Overall_percent =
      100 * Total_count /
      sum(Total_count)
  )

print(taxon_totals %>%
        arrange(desc(Overall_percent)))

common_taxa <- taxon_totals %>%
  filter(
    Overall_percent >= 1
  ) %>%
  pull(Taxon)

# -----------------------------
# 9. Group rare taxa into "Other"
# -----------------------------

benthos_long <- benthos_long %>%
  mutate(
    Taxon_plot = ifelse(
      Taxon %in% common_taxa,
      Taxon,
      "Other"
    )
  )

# -----------------------------
# 10. Pool counts within site × habitat
# -----------------------------

composition <- benthos_long %>%
  group_by(
    Site_Habitat,
    Taxon_plot
  ) %>%
  summarise(
    Count = sum(
      Count,
      na.rm = TRUE
    ),
    .groups = "drop"
  )

# -----------------------------
# 11. Calculate relative abundance
# -----------------------------

composition <- composition %>%
  group_by(
    Site_Habitat
  ) %>%
  mutate(

    Site_total = sum(
      Count
    ),

    Relative_abundance = ifelse(
      Site_total > 0,
      100 * Count / Site_total,
      NA_real_
    )

  ) %>%
  ungroup()

# Remove zero-count categories from plotted stacks
composition_plot <- composition %>%
  filter(
    Count > 0,
    !is.na(Relative_abundance)
  )

# -----------------------------
# 12. Set site/habitat order
# -----------------------------

site_levels <- c(
  "Hannah Profundal",
  "Hannah Littoral",
  "Ramsey Profundal",
  "Ramsey Littoral",
  "Simon Profundal"
)

composition_plot <- composition_plot %>%
  mutate(
    Site_Habitat = factor(
      Site_Habitat,
      levels = site_levels
    )
  )

# -----------------------------
# 13. Order taxa for legend
# -----------------------------

taxon_order <- taxon_totals %>%
  filter(
    Taxon %in% common_taxa
  ) %>%
  arrange(
    desc(Total_count)
  ) %>%
  pull(Taxon)

taxon_order <- c(
  taxon_order,
  "Other"
)

composition_plot <- composition_plot %>%
  mutate(
    Taxon_plot = factor(
      Taxon_plot,
      levels = rev(taxon_order)
    )
  )

# -----------------------------
# 14. Create Figure 2
# -----------------------------

figure2 <- ggplot(
  composition_plot,
  aes(
    x = Site_Habitat,
    y = Relative_abundance,
    fill = Taxon_plot
  )
) +

  geom_col(
    width = 0.72
  ) +

  # Force Simon to remain on x-axis even though it has no bar
  scale_x_discrete(
    limits = site_levels,
    drop = FALSE
  ) +

  scale_y_continuous(
    limits = c(0, 100),
    breaks = seq(
      0,
      100,
      20
    ),
    expand = c(0, 0)
  ) +

  labs(
    x = NULL,
    y = "Relative abundance (%)",
    fill = "Taxon"
  ) +

  # Simon annotation
  annotate(
    "text",
    x = 5,
    y = 50,
    label = "No organisms\ndetected",
    size = 4
  ) +

  theme_classic(
    base_size = 12
  ) +

  theme(

    axis.text.x = element_text(
      angle = 35,
      hjust = 1
    ),

    axis.title.y = element_text(
      face = "bold"
    ),

    legend.title = element_text(
      face = "bold"
    ),

    legend.position = "right"
  )

# -----------------------------
# 15. Display figure
# -----------------------------

figure2

# -----------------------------
# 16. Export figure
# -----------------------------

dir.create("outputs", recursive = TRUE, showWarnings = FALSE)

ggsave(
  filename = "outputs/02-community-composition.png",
  plot = figure2,
  width = 9,
  height = 6,
  units = "in",
  dpi = 600
)

ggsave(
  filename = "outputs/02-community-composition.pdf",
  plot = figure2,
  width = 9,
  height = 6,
  units = "in"
)
