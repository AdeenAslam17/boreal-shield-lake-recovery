# Exploratory PCoA of broad-group presence by lake and year.
# This early coding omits modern Ramsey molluscs. See Table 6 for the final comparison.
# Dummy_Species is a constant shared feature included for the empty Simon sample.
library(vegan)
library(ggplot2)
sudbury_community <- data.frame(
  Chironomidae = c(1, 1, 1, 0),
  Oligochaeta  = c(1, 0, 1, 0),
  Trichoptera  = c(0, 1, 0, 0),
  Mollusca     = c(0, 0, 0, 0),
  Chaoborus    = c(0, 1, 1, 0),
  Other_Groups = c(0, 0, 1, 0),
  row.names = c("Ramsey_1965", "Simon_1965", "Ramsey_Current", "Simon_Current")
)
sudbury_community$Dummy_Species <- 1
bray_dist <- vegdist(sudbury_community, method = "bray")
print(bray_dist)
pcoa_results <- cmdscale(bray_dist, k = 2, eig = TRUE)
print(pcoa_results$points)
plot_data <- data.frame(
    PCoA1 = pcoa_results$points[, 1],
    PCoA2 = pcoa_results$points[, 2],
    Lake = c("Ramsey", "Simon", "Ramsey", "Simon"),
    Era = c("1965", "1965", "Current", "Current"),
    Label = c("Ramsey 1965", "Simon 1965",
              "Ramsey Current", "Simon Current")
)
ramsey_distance <- sqrt(
  (plot_data$PCoA1[3] - plot_data$PCoA1[1])^2 +
  (plot_data$PCoA2[3] - plot_data$PCoA2[1])^2
)
simon_distance <- sqrt(
  (plot_data$PCoA1[4] - plot_data$PCoA1[2])^2 +
  (plot_data$PCoA2[4] - plot_data$PCoA2[2])^2
)
cat("Ramsey community shift:", ramsey_distance, "\n")
cat("Simon community shift:", simon_distance, "\n")
p <- ggplot(plot_data, aes(x = PCoA1, y = PCoA2, color = Lake)) +

  geom_point(
    aes(shape = Era),
    size = 6
  ) +

  geom_path(
    aes(group = Lake),
    arrow = arrow(length = unit(0.3, "cm")),
    linewidth = 1,
    alpha = 0.7
  ) +

  geom_text(
    aes(label = Label),
    vjust = -1.5,
    size = 3.5,
    fontface = "bold"
  ) +

  theme_bw() +

  labs(
    title = "Bray-Curtis Ordination: Sudbury Lakes Ecological Shift",
    subtitle = "Arrows trace community changes from 1965 to Present Day",
    x = "PCoA Axis 1",
    y = "PCoA Axis 2"
  ) +

  xlim(
    min(plot_data$PCoA1) - 0.2,
    max(plot_data$PCoA1) + 0.2
  ) +

  ylim(
    min(plot_data$PCoA2) - 0.2,
    max(plot_data$PCoA2) + 0.2
  )
dir.create("outputs", recursive = TRUE, showWarnings = FALSE)
ggsave(
  filename = "outputs/supplement-historical-pcoa.png",
  plot = p,
  width = 8,
  height = 6,
  dpi = 300
)
print(p)
