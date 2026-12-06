# ---------------------------
# Description : re-usable functions
# Author : Serge Zaugg
# ---------------------------

generate_hierarchical_data <- function(par) {
  n <- (par$n_be_a + par$n_be_b) * par$n_wi
  n_clu <- (par$n_be_a + par$n_be_b)
  # group indicator
  group <- c(rep(c("A"), each = par$n_be_a * par$n_wi), rep(c("B"), each = par$n_be_b * par$n_wi))
  # per-group mean
  mu <- c(rep(par$mu_a, each = par$n_be_a * par$n_wi), rep(par$mu_b, each = par$n_be_b * par$n_wi))
  # cluster/patient id
  cluster <- rep(rep(seq_len(n_clu), each = par$n_wi), times = 1)
  # per-cluser 'random' mean
  error_between <- rep(rnorm(n_clu, 0, par$sd_be), each = par$n_wi)
  # measurement error
  error_within <- rnorm(n, 0, par$sd_wi)
  # put together
  data.frame(
    group,
    cluster,
    mu,
    error_between,
    error_within,
    y = mu + error_between + error_within
  )
}


fit_random_effects_model <- function(df) {
  mod <- lmer(y ~ group + (1 | cluster), data = df)
  mod_null <- lmer(y ~ 1 + (1 | cluster), data = df)

  ci <- confint(mod, parm = "beta_", method = "profile")

  df_random <- as.data.frame(VarCorr(mod)) |>
    select(groups = grp, std_dev = sdcor)

  df_fixed <- as.data.frame(coef(summary(mod))) |>
    rownames_to_column("Term") |>
    mutate(
      ci_lower = ci[Term, 1],
      ci_upper = ci[Term, 2]
    )

  df_lrt <- as.data.frame(anova(mod_null, mod))
  p_value <- df_lrt$`Pr(>Chisq)`[2]

  list(
    mod = mod,
    df_random = df_random,
    df_fixed = df_fixed,
    p_value = p_value,
    singular = isSingular(mod)
  )
}


fit_simple_linear_model <- function(df) {
  mod <- lm(y ~ group, data = df)

  ci <- confint(mod, method = "profile")

  df_random <- data.frame(
    groups = c("cluster", "Residual"),
    std_dev = c(NA, sigma(mod))
  )

  df_fixed <- as.data.frame(coef(summary(mod))) |>
    rownames_to_column("Term") |>
    mutate(
      ci_lower = ci[Term, 1],
      ci_upper = ci[Term, 2]
    )

  p_value <- df_fixed[2, "Pr(>|t|)"]

  list(
    mod = mod,
    df_random = df_random,
    df_fixed = df_fixed,
    p_value = p_value,
    singular = NA
  )
}


plot_hierarchical_data <- function(dat, dark_mode = FALSE) {
  dat <- dat |>
    dplyr::group_by(group) |>
    dplyr::mutate(x_pos = as.numeric(factor(cluster))) |>
    dplyr::ungroup()

  bg <- if (dark_mode) "#000000" else "white"
  # fg <- if (dark_mode) "#E0E0E0" else "#000000"
  fg <- if (dark_mode) "#c0ad8d" else "#302d27" # axis labels
  border <- if (dark_mode) "#c0ad8d" else "#302d27" # plot borders
  point_col <- if (dark_mode) "#E0E0E0" else "#000000"
  clust_col <- if (dark_mode) "#FFB000" else "#E65D00"
  grp_mean_col <- if (dark_mode) "#c0ad8d" else "#302d27"

  ggplot(dat, aes(x = factor(cluster), y = y)) +
    geom_jitter(width = 0.1, height = 0, colour = point_col) +
    geom_hline(
      aes(yintercept = mu),
      colour = grp_mean_col,
      linewidth = 0.8,
      linetype = "dashed"
    ) +
    
    # Annotation above each group mean line
    geom_text(
      aes(
        x = -Inf,
        y = mu,
        label = "True Mean"
      ),
      hjust = -0.1,
      vjust = -0.6,
      colour = grp_mean_col,
      size = 5
    ) +
    
    geom_segment(
      aes(
        x = x_pos - 0.2,
        xend = x_pos + 0.2,
        y = mu + error_between,
        yend = mu + error_between
      ),
      colour = clust_col,
      linewidth = 1
    ) +
    facet_wrap(~group, scales = "free_x") +
    labs(x = "Cluster", y = "Outcome", title = NULL) +
    theme_classic() +
    theme(
      plot.margin = margin(20, 20, 20, 20),
      text = element_text(colour = fg),
      axis.text = element_text(colour = fg, size = 16),
      axis.title = element_text(colour = fg, size = 16),
      panel.background = element_rect(fill = bg),
      plot.background = element_rect(fill = bg),
      panel.border = element_rect(colour = border, fill = NA),
      strip.background = element_rect(fill = bg, colour = border),
      strip.text = element_text(colour = fg, size = 16, face = "bold"),
      # Fix for the black borders/ticks from theme_classic()
      axis.line = element_line(colour = border), 
      axis.ticks = element_line(colour = border),
    )
}


make_forest_plot <- function(lm_obj, lme_obj, true_effect, dark_mode = FALSE) {
  plot_df <- bind_rows(
    lm_obj$df_fixed %>% mutate(Model = "1_LM"),
    lme_obj$df_fixed %>% mutate(Model = "0_LME")
  ) %>%
    filter(Term == "groupB")

  bg <- if (dark_mode) "#000000" else "white"
  # fg <- if (dark_mode) "#E0E0E0" else "#000000"
  fg <- if (dark_mode) "#c0ad8d" else "#302d27"
  border <- if (dark_mode) "#c0ad8d" else "#302d27"
  line_col <- if (dark_mode) "#FFB000" else "#E65D00"
  clust_col <- if (dark_mode) "#FFB000" else "#E65D00"

  ggplot(plot_df, aes(x = Model, y = Estimate)) +
    geom_hline(yintercept = 0.0, linetype = "dashed", color = "#777777") +
    annotate("text", x = -Inf, y = 0.0, label = "H0",
             vjust = -0.6, hjust = -0.1, size = 5, color = "#777777"
    ) +
    geom_hline(yintercept = true_effect(), linetype = "dashed", color = line_col) +
    annotate("text", x = -Inf, y = true_effect(), label = "True effect",
      vjust = -0.6, hjust = -0.3, size = 5, color = line_col
    ) +
    geom_errorbar(
      aes(ymin = ci_lower, ymax = ci_upper),
      width = 0.15,
      linewidth = 0.8,
      colour = line_col
    ) +
    geom_point(size = 3, colour = line_col) +
    labs(
      y = "Estimated effect (95% CI)",
      x = NULL,
      title = NULL,
    ) +
    theme(legend.position = "none") +
    scale_x_discrete(
      labels = c(
        "0_LME" = "LMM",
        "1_LM"  = "SLM"
      )
    ) +
    theme_classic() +
    theme(
      plot.margin = margin(20, 20, 20, 20),
      text = element_text(colour = fg),
      axis.text = element_text(colour = fg, size = 16),
      axis.title = element_text(colour = fg, size = 16),
      panel.background = element_rect(fill = bg),
      plot.background = element_rect(fill = bg),
      panel.border = element_rect(colour = border, fill = NA, linewidth = 1.0),
      strip.background = element_rect(fill = bg, colour = border),
      strip.text = element_text(colour = fg, face = "bold", size = 16),
      # Fix for the black borders/ticks from theme_classic()
      axis.line = element_line(colour = border), 
      axis.ticks = element_line(colour = border),
    )
}
