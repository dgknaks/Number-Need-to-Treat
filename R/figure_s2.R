# Figure S2: digitized versus reported landmark estimates (automated and manual digitization).
# Run from the repository root: Rscript R/figure_s2.R  -> Figures/FigureS2.pdf and .png
library(ggplot2)
library(grid)
auto <- read.csv("data/digitization_reported_vs_digitized.csv", stringsAsFactors = FALSE)
man <- read.csv("data/digitization_manual_himalaya.csv", stringsAsFactors = FALSE)
BLUE <- "#257de0"; ORANGE <- "#f47230"; INK <- "#191919"; MUTED <- "#666666"; GRID <- "#e6e6e6"
order <- c("TOPAZ-1", "KEYNOTE-966", "CheckMate 9DW", "CheckMate 8HW", "HIMALAYA")
labs_x <- c("TOPAZ-1", "KEYNOTE-\n966", "CheckMate\n9DW", "CheckMate\n8HW", "HIMALAYA")
th <- theme_minimal(base_size = 8) +
  theme(panel.grid.minor = element_blank(), panel.grid.major = element_line(colour = GRID, linewidth = 0.25),
        axis.line = element_line(colour = MUTED, linewidth = 0.3), axis.ticks = element_line(colour = MUTED, linewidth = 0.3),
        axis.text = element_text(colour = MUTED), axis.title = element_text(colour = INK),
        plot.tag = element_text(face = "bold", size = 10, colour = INK), legend.position = c(0.02, 0.98),
        legend.justification = c(0, 1), legend.title = element_blank(),
        legend.text = element_text(size = 7), legend.key.height = unit(9, "pt"))
src <- c("Automated (27 values, 5 trials)", "Manual, 2 investigators (HIMALAYA)")
pts <- rbind(data.frame(rep = auto$reported_pct, dig = auto$digitized_pct, src = src[1]),
             data.frame(rep = man$reported_pct, dig = man$digitized_pct, src = src[2]))
pts$src <- factor(pts$src, levels = src)
pA <- ggplot(pts, aes(rep, dig)) +
  geom_abline(slope = 1, intercept = 0, colour = MUTED, linewidth = 0.4, linetype = "dashed") +
  geom_point(aes(shape = src, fill = src), size = 2, colour = "white", stroke = 0.4) +
  scale_shape_manual(values = c(21, 23)) + scale_fill_manual(values = c(BLUE, ORANGE)) +
  coord_equal(xlim = c(0, 80), ylim = c(0, 80), expand = FALSE) +
  labs(x = "Reported landmark estimate, %", y = "Digitized landmark estimate, %", tag = "A") + th
jit <- c(-0.16, -0.05, 0.06, 0.17, -0.1, 0.11, 0.0, -0.16, 0.17)
auto$x <- match(auto$trial, order) - 0.12 + ave(seq_along(auto$trial), auto$trial, FUN = function(k) jit[seq_along(k)])
man$x <- match("HIMALAYA", order) + 0.18 + c(-0.05, 0.05, -0.05, 0.05)
dB <- rbind(data.frame(x = auto$x, d = auto$digitized_pct - auto$reported_pct, src = src[1]),
            data.frame(x = man$x, d = man$digitized_pct - man$reported_pct, src = src[2]))
dB$src <- factor(dB$src, levels = src)
pB <- ggplot(dB, aes(x, d)) +
  geom_hline(yintercept = 0, colour = MUTED, linewidth = 0.4, linetype = "dashed") +
  geom_point(aes(shape = src, fill = src), size = 2, colour = "white", stroke = 0.4, show.legend = FALSE) +
  scale_shape_manual(values = c(21, 23)) + scale_fill_manual(values = c(BLUE, ORANGE)) +
  scale_x_continuous(breaks = seq_along(order), labels = labs_x, limits = c(0.5, length(order) + 0.5), expand = c(0, 0)) +
  scale_y_continuous(limits = c(-1.6, 1.6)) +
  labs(x = NULL, y = "Digitized − reported, percentage points", tag = "B") + th +
  theme(panel.grid.major.x = element_blank(), axis.ticks.x = element_blank())
draw <- function() {
  grid.newpage()
  pushViewport(viewport(layout = grid.layout(1, 2, widths = unit(c(1, 1.25), "null"))))
  print(pA, vp = viewport(layout.pos.row = 1, layout.pos.col = 1))
  print(pB, vp = viewport(layout.pos.row = 1, layout.pos.col = 2))
}
dir.create("Figures", showWarnings = FALSE)
pdf("Figures/FigureS2.pdf", width = 7.6, height = 3.4, useDingbats = FALSE); draw(); invisible(dev.off())
png("Figures/FigureS2.png", width = 7.6, height = 3.4, units = "in", res = 600); draw(); invisible(dev.off())
