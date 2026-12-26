# Input: Benthos Counts sheet of the private field-course workbook.
# Paths are relative to the repository root. See R/README.md.

# ============================================================
# FIGURE 7
# Contemporary benthic macroinvertebrate richness and diversity
# Hannah, Ramsey, and Simon lakes | August 2026
# ============================================================

# -----------------------------
# 1. Load packages
# -----------------------------

library(readxl)
library(dplyr)
library(tidyr)
library(vegan)
library(ggplot2)
library(patchwork)

# -----------------------------
# 2. Read benthos data
# -----------------------------

file_path <- "data/OUPFB_Module14_Master_Raw_Data.xlsx"

benthos <- read_excel(
  file_path,
  sheet = "Benthos Counts"
)

# Remove accidental spaces before/after Excel column names
names(benthos) <- trimws(names(benthos))

# Optional check
print(names(benthos))

# -----------------------------
# 3. Define taxa columns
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

benthos <- benthos %>%
  mutate(
    valid_sample = !(
      `Site code` == "HAN001" &
      Replicate == 2
    )
  ) %>%
  filter(valid_sample)

# -----------------------------
# 5. Replace missing taxon counts with zero
# -----------------------------

benthos <- benthos %>%
  mutate(
    across(
      all_of(taxa_cols),
      ~ replace_na(as.numeric(.x), 0)
    )
  )

# -----------------------------
# 6. Calculate replicate-level metrics
# -----------------------------

replicate_metrics <- benthos %>%
  rowwise() %>%
  mutate(

    # Total number of organisms counted
    Total_abundance = sum(
      c_across(all_of(taxa_cols)),
      na.rm = TRUE
    ),

    # Number of taxa represented in replicate
    Taxonomic_richness = sum(
      c_across(all_of(taxa_cols)) > 0,
      na.rm = TRUE
    ),

    # Shannon diversity
    # Undefined when abundance = 0
    Shannon = if (
      Total_abundance > 0
    ) {
      diversity(
        c_across(all_of(taxa_cols)),
        index = "shannon"
      )
    } else {
      NA_real_
    }

  ) %>%
  ungroup()

# -----------------------------
# 7. Assign lake and habitat
# -----------------------------

replicate_metrics <- replicate_metrics %>%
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

    Site_Habitat = factor(
      paste(Lake, Habitat),

      levels = c(
        "Hannah Profundal",
        "Hannah Littoral",
        "Ramsey Profundal",
        "Ramsey Littoral",
        "Simon Profundal"
      )
    )
  )

# -----------------------------
# 8. Check replicate-level output
# -----------------------------

print(
  replicate_metrics %>%
    select(
      `Lake name`,
      `Site code`,
      Replicate,
      Lake,
      Habitat,
      Total_abundance,
      Taxonomic_richness,
      Shannon
    )
)

# -----------------------------
# 9. Summary statistics
# -----------------------------

summary_metrics <- replicate_metrics %>%
  group_by(Site_Habitat) %>%
  summarise(

    richness_mean = mean(
      Taxonomic_richness,
      na.rm = TRUE
    ),

    richness_sd = sd(
      Taxonomic_richness,
      na.rm = TRUE
    ),

    shannon_mean = if (
      all(is.na(Shannon))
    ) {
      NA_real_
    } else {
      mean(
        Shannon,
        na.rm = TRUE
      )
    },

    shannon_sd = if (
      sum(!is.na(Shannon)) > 1
    ) {
      sd(
        Shannon,
        na.rm = TRUE
      )
    } else {
      NA_real_
    },

    .groups = "drop"
  )

print(summary_metrics)

# ============================================================
# PANEL A | TAXONOMIC RICHNESS
# ============================================================

fig7A <- ggplot(
  replicate_metrics,
  aes(
    x = Site_Habitat,
    y = Taxonomic_richness
  )
) +

  # Individual spatial replicates
  geom_jitter(
    width = 0.08,
    height = 0,
    size = 2.8,
    alpha = 0.8
  ) +

  # Mean ± SD
  geom_errorbar(
    data = summary_metrics,
    aes(
      x = Site_Habitat,
      y = richness_mean,
      ymin = richness_mean - richness_sd,
      ymax = richness_mean + richness_sd
    ),
    inherit.aes = FALSE,
    width = 0.12,
    linewidth = 0.6
  ) +

  # Mean shown as diamond
  geom_point(
    data = summary_metrics,
    aes(
      x = Site_Habitat,
      y = richness_mean
    ),
    inherit.aes = FALSE,
    size = 3.5,
    shape = 18
  ) +

  labs(
    x = NULL,
    y = "Taxonomic richness",
    title = "A"
  ) +

  scale_y_continuous(
    limits = c(0, NA),
    expand = expansion(
      mult = c(0, 0.08)
    )
  ) +

  theme_classic(
    base_size = 12
  ) +

  theme(
    axis.text.x = element_text(
      angle = 35,
      hjust = 1
    ),

    plot.title = element_text(
      face = "bold",
      size = 14
    ),

    axis.title.y = element_text(
      face = "bold"
    )
  )

# ============================================================
# PANEL B | SHANNON DIVERSITY
# ============================================================

# Simon has zero organisms, so Shannon diversity is undefined
shannon_data <- replicate_metrics %>%
  filter(
    !is.na(Shannon)
  )

shannon_summary <- summary_metrics %>%
  filter(
    !is.na(shannon_mean)
  )

fig7B <- ggplot(
  shannon_data,
  aes(
    x = Site_Habitat,
    y = Shannon
  )
) +

  # Individual spatial replicates
  geom_jitter(
    width = 0.08,
    height = 0,
    size = 2.8,
    alpha = 0.8
  ) +

  # Mean ± SD
  geom_errorbar(
    data = shannon_summary,
    aes(
      x = Site_Habitat,
      y = shannon_mean,
      ymin = shannon_mean - shannon_sd,
      ymax = shannon_mean + shannon_sd
    ),
    inherit.aes = FALSE,
    width = 0.12,
    linewidth = 0.6
  ) +

  # Mean shown as diamond
  geom_point(
    data = shannon_summary,
    aes(
      x = Site_Habitat,
      y = shannon_mean
    ),
    inherit.aes = FALSE,
    size = 3.5,
    shape = 18
  ) +

  labs(
    x = NULL,
    y = "Shannon diversity (H\u2032)",
    title = "B"
  ) +

  scale_y_continuous(
    limits = c(0, NA),
    expand = expansion(
      mult = c(0, 0.08)
    )
  ) +

  theme_classic(
    base_size = 12
  ) +

  theme(
    axis.text.x = element_text(
      angle = 35,
      hjust = 1
    ),

    plot.title = element_text(
      face = "bold",
      size = 14
    ),

    axis.title.y = element_text(
      face = "bold"
    )
  )

# ============================================================
# 10. Combine panels
# ============================================================

figure7 <- fig7A + fig7B +
  plot_layout(
    widths = c(1, 1)
  )

figure7

# ============================================================
# 11. Export publication-quality figure
# ============================================================

dir.create("outputs", recursive = TRUE, showWarnings = FALSE)

ggsave(
  filename = "outputs/07-richness-diversity.png",
  plot = figure7,
  width = 10,
  height = 5.5,
  units = "in",
  dpi = 600
)

ggsave(
  filename = "outputs/07-richness-diversity.pdf",
  plot = figure7,
  width = 10,
  height = 5.5,
  units = "in"
)
