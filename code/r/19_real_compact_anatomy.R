# ==============================================================================
# 19_real_compact_anatomy.R
# Slide P10: Real /compact Anatomy — Micro Token Breakdown (#8) + Full Session Sawtooth
# Data source: Real transcript telemetry from building this exact slide deck
# ==============================================================================

source("code/r/00_theme_pub.R")

suppressPackageStartupMessages({
  library(dplyr)
  library(patchwork)
  library(scales)
})

# ---- Read real session telemetry CSV ----
root <- get_project_root()
csv_path <- file.path(root, "data", "real_compact_telemetry.csv")
df <- read.csv(csv_path, stringsAsFactors = FALSE) %>%
  mutate(k_tokens = total_tokens / 1000)

# ==============================================================================
# PANEL A: Exact Micro Breakdown of Latest /compact (#8: 42,375 -> 16,032)
# ==============================================================================
bar_df <- data.frame(
  state = factor(
    c("before", "before", "before", "before", "after", "after"),
    levels = c("before", "after")
  ),
  x_pos = c(1.0, 1.0, 1.0, 1.0, 2.42, 2.42),
  ymin  = c(0,     12.370, 17.615, 34.499,  0,      12.370),
  ymax  = c(12.370, 17.615, 34.499, 42.375, 12.370, 16.032),
  seg   = factor(
    c("base", "old_sum", "read_code", "img_log", "base", "new_sum"),
    levels = c("base", "old_sum", "read_code", "img_log", "new_sum")
  ),
  lbl   = c(
    "固定底座（系统+工具）\n12.4K (29%)",
    "旧摘要 5.2K",
    "原始源码读取 ×5\n16.9K (40%) · 最大膨胀源",
    "2张截图 + 编辑报错\n7.9K (19%)",
    "固定底座（原封不动）\n12.4K (77%)",
    ""
  ),
  lbl_y = c(6.18, 15.0, 26.06, 38.44, 6.18, 14.20),
  lbl_size = c(3.05, 3.0, 3.05, 2.95, 3.05, 2.95),
  stringsAsFactors = FALSE
)

seg_fills <- c(
  base      = "#475569",
  old_sum   = "#D97706",
  read_code = "#C2412D",
  img_log   = "#E27D60",
  new_sum   = "#1B5E55"
)

p_micro <- ggplot(bar_df) +
  # Immutable floor reference line
  annotate(
    "segment", x = 0.52, xend = 2.92, y = 12.370, yend = 12.370,
    linetype = "dashed", color = "#64748B", linewidth = 0.55
  ) +
  # Stacked bar rectangles
  geom_rect(
    aes(xmin = x_pos - 0.45, xmax = x_pos + 0.45, ymin = ymin, ymax = ymax, fill = seg),
    color = "#FFFFFF", linewidth = 0.9
  ) +
  # Direct labels inside bars
  geom_text(
    data = filter(bar_df, lbl != ""),
    aes(x = x_pos, y = lbl_y, label = lbl),
    family = PUB_FONT, fontface = "bold", color = "#FFFFFF",
    size = filter(bar_df, lbl != "")$lbl_size, lineheight = 1.12
  ) +
  # New summary label inside pine segment
  annotate(
    "text", x = 2.42, y = 14.20,
    label = "新 7 段摘要 3.7K",
    family = PUB_FONT, fontface = "bold", color = "#FFFFFF", size = 2.95
  ) +
  # Totals above each bar
  annotate(
    "text", x = 1.0, y = 44.6,
    label = "42,375 Tokens",
    family = PUB_FONT, fontface = "bold", color = "#C2412D", size = 4.35
  ) +
  annotate(
    "text", x = 2.42, y = 18.4,
    label = "16,032 Tokens",
    family = PUB_FONT, fontface = "bold", color = "#1B5E55", size = 4.35
  ) +
  # Curved downward reduction arrow (kept cleanly below the green box!)
  annotate(
    "curve", x = 1.48, y = 36.5, xend = 2.08, yend = 20.6,
    curvature = 0.18, color = "#1B5E55", linewidth = 1.25,
    arrow = arrow(length = unit(0.22, "cm"), type = "closed")
  ) +
  # Impact callout box cleanly above arrow
  annotate(
    "label", x = 2.38, y = 36.8,
    label = "执行 /compact 净削减\n−26,343 Tokens\n总窗口 −62.2%\n对话历史 −87.8% (8.2×)",
    family = PUB_FONT, fontface = "bold", size = 3.2, lineheight = 1.22,
    fill = "#ECFDF5", color = "#14532D", linewidth = 0.55,
    label.padding = unit(0.42, "lines"), label.r = unit(0.28, "lines")
  ) +
  # Immutable floor micro-note
  annotate(
    "text", x = 1.71, y = 10.9,
    label = "底座不可压缩线",
    family = PUB_FONT, fontface = "bold", size = 2.75, color = "#475569"
  ) +
  scale_fill_manual(values = seg_fills, guide = "none") +
  scale_x_continuous(
    limits = c(0.46, 3.02),
    breaks = c(1.0, 2.42),
    labels = c("压缩前（Step 810）\n仅改1句+截图质检", "压缩后（Step 812）\n冷存过程·轻装上阵")
  ) +
  scale_y_continuous(
    limits = c(0, 48.5),
    breaks = seq(0, 45, by = 10),
    labels = function(x) paste0(x, "K"),
    expand = expansion(mult = c(0, 0.02))
  ) +
  labs(
    title = "a  本次 /compact 精确解剖（实测 Token 构成）",
    subtitle = "改 1 句话后台就膨胀 +24.8K 过程噪声；压缩后历史浓缩 8.2 倍",
    x = NULL,
    y = "上下文窗口占用（Tokens）"
  ) +
  theme_cns(base_size = 11.5) +
  theme(
    plot.title = element_text(size = 13.5),
    plot.subtitle = element_text(size = 10.2),
    axis.text.x = element_text(face = "bold", color = "#1A2530", size = 10.2, lineheight = 1.15),
    panel.grid.major.x = element_blank()
  )

# ==============================================================================
# PANEL B: Full-Session Real Token Sawtooth Curve (Steps 1 -> 812, 8 Compacts)
# ==============================================================================
ckpts <- df %>% filter(is_ckpt == 1) %>% mutate(cid = paste0("#", row_number()))

reset_idx <- which(df$is_ckpt == 1) + 1
reset_idx <- reset_idx[reset_idx <= nrow(df)]
resets <- df[reset_idx, ]

p_wave <- ggplot(df, aes(x = step, y = k_tokens)) +
  # Healthy baseline green band
  annotate("rect", xmin = 0, xmax = 835, ymin = 0, ymax = 24,
           fill = "#D1FAE5", alpha = 0.56) +
  # Label placed in wide-open green corridor between Step 90 and Step 330
  annotate("text", x = 212, y = 11.5, hjust = 0.5,
           label = "健康基线区（14K–18K）",
           family = PUB_FONT, fontface = "bold", size = 2.9, color = "#14532D") +
  # Vertical dashed lines at all 8 /compact events
  geom_vline(data = ckpts, aes(xintercept = step),
             linetype = "dashed", color = "#C2412D", alpha = 0.40, linewidth = 0.48) +
  # Area & trajectory line
  geom_area(fill = "#1F4E79", alpha = 0.12) +
  geom_line(color = "#1F4E79", linewidth = 0.95) +
  # Checkpoint peak points & reset baseline points
  geom_point(data = ckpts, color = "#C2412D", size = 2.8) +
  geom_point(data = resets, color = "#1B5E55", size = 2.4) +
  # Highlight #8 specifically with gold halo
  geom_point(data = filter(ckpts, step == 810),
             color = "#D97706", fill = "#C2412D", shape = 21, size = 4.6, stroke = 1.5) +
  # Compact index labels on smaller peaks
  geom_text(
    data = filter(ckpts, !(step %in% c(339, 778, 810))),
    aes(label = cid),
    vjust = -0.85, hjust = 0.5,
    family = PUB_FONT, fontface = "bold", size = 2.85, color = "#991B1B"
  ) +
  # Callout 1: Peak #2 (394K -> 15.8K, -96.0%)
  annotate(
    "label", x = 538, y = 374,
    label = "#2 最高峰：394.3K → 15.8K\n单次压降 −96.0%（消除衰减）",
    family = PUB_FONT, fontface = "bold", size = 3.15, lineheight = 1.18,
    fill = "#FEF2F2", color = "#991B1B", linewidth = 0.5,
    label.padding = unit(0.36, "lines"), label.r = unit(0.25, "lines")
  ) +
  annotate(
    "curve", x = 415, y = 384, xend = 351, yend = 394,
    curvature = 0.14, color = "#C2412D", linewidth = 0.9,
    arrow = arrow(length = unit(0.18, "cm"), type = "closed")
  ) +
  # Callout 2: #7 (210K -> 17.6K) in clear upper-right space
  annotate(
    "text", x = 752, y = 278,
    label = "#7 重构期\n210K → 17.6K (−91.6%)",
    family = PUB_FONT, fontface = "bold", size = 3.0, lineheight = 1.15, color = "#7C2D12"
  ) +
  annotate(
    "curve", x = 758, y = 256, xend = 775, yend = 218,
    curvature = -0.15, color = "#C2412D", linewidth = 0.8,
    arrow = arrow(length = unit(0.15, "cm"), type = "closed")
  ) +
  # Callout 3: Latest #8 placed cleanly to the upper-right with zero line crossing
  annotate(
    "label", x = 868, y = 138,
    label = "本次演示 #8\n42.4K → 16.0K\n(−62.2%)",
    family = PUB_FONT, fontface = "bold", size = 3.05, lineheight = 1.18,
    fill = "#FFFBEB", color = "#92400E", linewidth = 0.55,
    label.padding = unit(0.34, "lines"), label.r = unit(0.25, "lines")
  ) +
  annotate(
    "curve", x = 858, y = 100, xend = 818, yend = 50,
    curvature = -0.16, color = "#B45309", linewidth = 1.0,
    arrow = arrow(length = unit(0.18, "cm"), type = "closed")
  ) +
  scale_x_continuous(
    limits = c(0, 955),
    breaks = c(0, 200, 400, 600, 810),
    labels = c("0", "200", "400", "600", "810"),
    expand = expansion(mult = c(0.01, 0.01))
  ) +
  scale_y_continuous(
    limits = c(0, 430),
    breaks = seq(0, 400, by = 100),
    labels = function(x) paste0(x, "K"),
    expand = expansion(mult = c(0, 0.02))
  ) +
  labs(
    title = "b  制作本套课件全程 8 次 /compact 真实锯齿波（Step 1–812）",
    subtitle = "红点 = 执行 /compact 峰值 · 绿点 = 压缩后回落至 ~15K 健康基线",
    x = "本场课件开发真实执行步骤（Step）",
    y = "实时上下文总量（Tokens）"
  ) +
  theme_cns(base_size = 11.5) +
  theme(
    plot.title = element_text(size = 13.5),
    plot.subtitle = element_text(size = 10.2)
  )

# ---- Combine Panels ----
final_plot <- (p_micro | p_wave) +
  plot_layout(widths = c(1.04, 1.34)) +
  plot_annotation(
    caption = "真实遥测源：制作本套幻灯片会话日志（transcript_full.jsonl，2026-12-03，累计 8 次 /compact）| R 源码：code/r/19_real_compact_anatomy.R",
    theme = theme(
      plot.caption = element_text(family = PUB_FONT, size = 9.2, color = "#6B7280", hjust = 0, margin = margin(t = 4))
    )
  )

save_pub_figure(final_plot, "19_real_compact_anatomy", width = 13.6, height = 4.95, dpi = 300)
