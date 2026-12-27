# ECON 312 Project 9: Are natural resources a blessing or a curse?
# Reproduces every table and figure in the paper using Project9_Resource_Curse_Data.xlsx directly.

# install.packages(c("tidyverse", "readxl", "sandwich", "lmtest", "car", "modelsummary", "patchwork"))  # run once
library(tidyverse)
library(readxl)      # read Excel sheets directly
library(sandwich)      # robust variance
library(lmtest)        # coeftest, bptest
library(car)           # linearHypothesis, vif
library(modelsummary)  # regression tables
library(patchwork)     # side-by-side panels

dir.create("output", showWarnings = FALSE)

# ---------------------------------------------------------------
# 1. LOAD AND RENAME PANEL DATA DIRECTLY FROM EXCEL
# ---------------------------------------------------------------
panel <- read_excel("Project9_Resource_Curse_Data.xlsx", sheet = "Panel") %>%
  rename(
    year         = Year,
    country      = Country,
    rents        = `Resource rents (% GDP)`,
    growth       = `GDP pc growth (annual %)`,
    gdppc        = `GDP pc (constant 2015 US$)`,
    school       = `Secondary enrolment, total (% gross)`,
    school_f     = `Secondary enrolment, female (% gross)`,
    school_m     = `Secondary enrolment, male (% gross)`,
    invest       = `Gross capital formation (% GDP)`,
    cc           = `Control of Corruption (WGI)`,
    rl           = `Rule of Law (WGI)`,
    ge           = `Government Effectiveness (WGI)`,
    country_code = `Country code (ISO3)`
  ) %>%
  mutate(year = as.integer(year))

# Check: Denmark's Control of Corruption should be about 2.2-2.4 in every WGI year (2001 is NA)
panel %>% filter(country == "Denmark") %>% select(year, cc) %>% print(n = 25)

# ---------------------------------------------------------------
# 2. COUNTRY-LEVEL DATA (one row per economy)
# ---------------------------------------------------------------
mean_na <- function(x) if (all(is.na(x))) NA_real_ else mean(x, na.rm = TRUE)

# build(): averages over y0-y1 and initial income in year `yinit`
build <- function(y0, y1, yinit) {
  panel %>%
    filter(year >= y0, year <= y1) %>%
    group_by(country) %>%
    summarise(growth = mean_na(growth), rents = mean_na(rents), school = mean_na(school),
              invest = mean_na(invest), cc = mean_na(cc), rl = mean_na(rl),
              ge = mean_na(ge), .groups = "drop") %>%
    left_join(panel %>% filter(year == yinit) %>%
                transmute(country, ln_init = log(gdppc)), by = "country")
}

cs <- build(2000, 2020, 2000)
cs_reg <- cs %>% filter(!is.na(growth), !is.na(rents), !is.na(ln_init), !is.na(school))
nrow(cs_reg)   # 193

# Table 1: summary statistics
cs_reg %>%
  select(growth, rents, ln_init, school, invest, cc, rl, ge) %>%
  pivot_longer(everything()) %>%
  group_by(name) %>%
  summarise(N = sum(!is.na(value)), Mean = mean(value, na.rm = TRUE), SD = sd(value, na.rm = TRUE),
            Min = min(value, na.rm = TRUE), Max = max(value, na.rm = TRUE), .groups = "drop") %>%
  mutate(across(where(is.numeric), ~ round(.x, 2))) %>%
  write_csv("output/table1_summary.csv")

# ---------------------------------------------------------------
# 3. FIGURE 1: growth vs rents, unconditional and net of controls
# ---------------------------------------------------------------
case <- c("Norway", "Botswana", "Venezuela, RB")
codes <- panel %>% filter(!is.na(country_code)) %>% distinct(country, country_code)
lab_iso <- c("NOR","BWA","VEN","NGA","IRQ","LBY","GNQ","CHN","SAU","TKM","CAN","KWT")

y_res <- resid(lm(growth ~ ln_init + school, data = cs_reg)) + mean(cs_reg$growth)
x_res <- resid(lm(rents  ~ ln_init + school, data = cs_reg)) + mean(cs_reg$rents)
fig_data <- cs_reg %>%
  mutate(y_res = y_res, x_res = x_res, is_case = country %in% case) %>%
  left_join(codes, by = "country")

panel_plot <- function(x, y, xl, yl, ttl) {
  ggplot(fig_data, aes({{ x }}, {{ y }})) +
    geom_point(aes(colour = is_case, size = is_case), alpha = 0.7) +
    scale_colour_manual(values = c("FALSE" = "#4a86d8", "TRUE" = "#c0392b"), guide = "none") +
    scale_size_manual(values = c("FALSE" = 2, "TRUE" = 3), guide = "none") +
    geom_smooth(method = "lm", se = FALSE, colour = "black", linewidth = 0.7) +
    geom_text(data = filter(fig_data, country_code %in% lab_iso),
              aes(label = country_code), size = 2.5, vjust = -0.8) +
    labs(x = xl, y = yl, title = ttl) +
    theme_minimal(base_family = "serif") +
    theme(plot.title = element_text(face = "bold", size = 10))
}
p_a <- panel_plot(rents, growth, "Natural resource rents (% of GDP)\n2000-2020 average",
                  "GDP per capita growth (% per year)\n2000-2020 average", "(a) Unconditional")
p_b <- panel_plot(x_res, y_res, "Natural resource rents\n(residual + mean)",
                  "Growth (residual + mean)", "(b) Net of initial income and schooling")
ggsave("output/fig1_rents_growth.png", p_a + p_b, width = 8.2, height = 3.8, dpi = 300)

# ---------------------------------------------------------------
# 4. TABLE 2: MAIN RESULTS (robust HC1 standard errors)
# ---------------------------------------------------------------
cs_inv <- cs_reg %>% filter(!is.na(invest))
m1 <- lm(growth ~ rents,                              data = cs_reg)
m2 <- lm(growth ~ rents + ln_init,                    data = cs_reg)
m3 <- lm(growth ~ rents + ln_init + school,           data = cs_reg)   # baseline
m4 <- lm(growth ~ rents + ln_init + school,           data = cs_inv)
m5 <- lm(growth ~ rents + ln_init + school + invest,  data = cs_inv)

modelsummary(list("(1)" = m1, "(2)" = m2, "(3)" = m3, "(4)" = m4, "(5)" = m5),
             vcov = "HC1", stars = c("*" = .1, "**" = .05, "***" = .01),
             coef_map = c(rents = "Resource rents (% of GDP)", ln_init = "ln(initial GDP per capita)",
                          school = "Secondary enrolment (%)", invest = "Investment (% of GDP)",
                          "(Intercept)" = "Constant"),
             gof_map = c("r.squared", "nobs"), fmt = 3,
             output = "output/table2_main.csv")

rob <- function(m) coeftest(m, vcov = vcovHC(m, type = "HC1"))
rob(m3)
coefci(m3, "rents", vcov. = vcovHC(m3, type = "HC1"))    # 95% CI for the baseline

# Diagnostics
bptest(m3)                       # Breusch-Pagan: p about 0.005 -> use robust SEs
vif(m3)                          # all below 3
cor(cs_reg[, c("rents", "ln_init", "school")])
cook <- cooks.distance(m3); sum(cook > 4 / nobs(m3))     # 14 influential economies

# Quadratic in rents (non-linearity)
mq <- lm(growth ~ rents + I(rents^2) + ln_init + school, data = cs_reg)
linearHypothesis(mq, c("rents = 0", "I(rents^2) = 0"), vcov = vcovHC(mq, "HC1"), test = "F")

# Omitted variable bias: short (m1) minus long (m3) = sum of the two pieces
a_school <- coef(lm(school  ~ rents, data = cs_reg))["rents"]
a_init   <- coef(lm(ln_init ~ rents, data = cs_reg))["rents"]
c(short = coef(m1)["rents"], long = coef(m3)["rents"],
  difference = coef(m1)["rents"] - coef(m3)["rents"],
  via_school = coef(m3)["school"] * a_school,
  via_init   = coef(m3)["ln_init"] * a_init)

# ---------------------------------------------------------------
# 5. TABLE 3 AND FIGURE 2: GOVERNANCE INTERACTION
# ---------------------------------------------------------------
g_cc <- lm(growth ~ rents * cc + ln_init + school, data = cs_reg)
g_rl <- lm(growth ~ rents * rl + ln_init + school, data = cs_reg)
g_ge <- lm(growth ~ rents * ge + ln_init + school, data = cs_reg)

modelsummary(list("Control of Corruption" = g_cc, "Rule of Law" = g_rl, "Govt Effectiveness" = g_ge),
             vcov = "HC1", stars = c("*" = .1, "**" = .05, "***" = .01), fmt = 3,
             gof_map = c("r.squared", "nobs"), output = "output/table3_governance.csv")

# Joint F-test: rents have no effect at any governance level
linearHypothesis(g_cc, c("rents = 0", "rents:cc = 0"), vcov = vcovHC(g_cc, "HC1"), test = "F")
linearHypothesis(g_rl, c("rents = 0", "rents:rl = 0"), vcov = vcovHC(g_rl, "HC1"), test = "F")
linearHypothesis(g_ge, c("rents = 0", "rents:ge = 0"), vcov = vcovHC(g_ge, "HC1"), test = "F")

# Marginal effect of rents across governance (Control of Corruption), 95% CI
V    <- vcovHC(g_cc, type = "HC1")
grid <- seq(quantile(cs_reg$cc, .05, na.rm = TRUE), quantile(cs_reg$cc, .95, na.rm = TRUE), length.out = 50)
me   <- coef(g_cc)["rents"] + coef(g_cc)["rents:cc"] * grid
se   <- sqrt(V["rents", "rents"] + grid^2 * V["rents:cc", "rents:cc"] + 2 * grid * V["rents", "rents:cc"])
ggsave("output/fig2_marginal_effect.png",
       ggplot(tibble(g = grid, me, lo = me - 1.96 * se, hi = me + 1.96 * se), aes(g, me)) +
         geom_ribbon(aes(ymin = lo, ymax = hi), fill = "#4a86d8", alpha = 0.25) +
         geom_line(colour = "#4a86d8", linewidth = 1) + geom_hline(yintercept = 0, linetype = 2) +
         geom_rug(data = cs_reg, aes(x = cc, y = NULL), sides = "b", alpha = 0.4) +
         labs(x = "Control of Corruption (WGI estimate, 2000-2020 average)",
              y = "Effect of +1 point of rents on growth\n(percentage points per year)") +
         theme_minimal(base_family = "serif"),
       width = 5.6, height = 3.6, dpi = 300)

# Effect at the 10th, 50th and 90th percentile of governance
q <- quantile(cs_reg$cc, c(.1, .5, .9), na.rm = TRUE)
coef(g_cc)["rents"] + coef(g_cc)["rents:cc"] * q

# ---------------------------------------------------------------
# 5b. TABLE 4: COMBINED GOVERNANCE INDICATORS
#     Average the indicators in each pair, then all three, so each
#     combination gives ONE governance measure and ONE interaction.
#     (The indicators correlate at 0.93-0.95, so entering them
#     separately in one regression is unstable.)
# ---------------------------------------------------------------
cor(cs_reg[, c("cc", "rl", "ge")], use = "complete.obs")

cs_reg <- cs_reg %>%
  mutate(gov_cc_rl = (cc + rl) / 2,
         gov_cc_ge = (cc + ge) / 2,
         gov_rl_ge = (rl + ge) / 2,
         gov_all3  = (cc + rl + ge) / 3)

g_cc_rl <- lm(growth ~ rents * gov_cc_rl + ln_init + school, data = cs_reg)
g_cc_ge <- lm(growth ~ rents * gov_cc_ge + ln_init + school, data = cs_reg)
g_rl_ge <- lm(growth ~ rents * gov_rl_ge + ln_init + school, data = cs_reg)
g_all3  <- lm(growth ~ rents * gov_all3  + ln_init + school, data = cs_reg)

modelsummary(list("Corruption + Rule of Law" = g_cc_rl, "Corruption + Gov. Eff." = g_cc_ge,
                  "Rule of Law + Gov. Eff." = g_rl_ge, "All three" = g_all3),
             vcov = "HC1", stars = c("*" = .1, "**" = .05, "***" = .01), fmt = 3,
             gof_map = c("r.squared", "nobs"), output = "output/table4_combined_governance.csv")

# joint F-test (rents and rents x governance) and effect at p10 / median / p90
comb <- list(list(g_cc_rl, "gov_cc_rl"), list(g_cc_ge, "gov_cc_ge"),
             list(g_rl_ge, "gov_rl_ge"), list(g_all3, "gov_all3"))
for (cm in comb) {
  m <- cm[[1]]; v <- cm[[2]]
  print(v)
  print(linearHypothesis(m, c("rents = 0", paste0("rents:", v, " = 0")),
                         vcov = vcovHC(m, "HC1"), test = "F"))
  q <- quantile(cs_reg[[v]], c(.1, .5, .9))
  print(coef(m)["rents"] + coef(m)[paste0("rents:", v)] * q)
}

# ---------------------------------------------------------------
# 6. FIGURE 3: ROBUSTNESS
# ---------------------------------------------------------------
f <- growth ~ rents + ln_init + school
r0 <- panel %>% filter(year == 2000) %>% select(country, rents_2000 = rents)
g20 <- panel %>% filter(year == 2020) %>% select(country, gdppc_2020 = gdppc)
d2  <- cs_reg %>%
  left_join(r0, by = "country") %>%
  left_join(g20, by = "country") %>%
  mutate(lgrowth = (log(gdppc_2020) - ln_init) / 20 * 100,
         cook = cooks.distance(lm(f, data = cs_reg)),
         lrents = log1p(rents), high = as.integer(rents >= 20))

sub1 <- build(2000, 2010, 2000) %>% filter(!is.na(growth), !is.na(rents), !is.na(ln_init), !is.na(school))
sub2 <- build(2011, 2020, 2010) %>% filter(!is.na(growth), !is.na(rents), !is.na(ln_init), !is.na(school))

est <- function(name, formula, data, var = "rents") {
  m <- lm(formula, data = data); ct <- coeftest(m, vcov = vcovHC(m, "HC1"))
  tibble(spec = name, b = ct[var, 1], se = ct[var, 2], n = nobs(m)) %>%
    mutate(lo = b - 1.96 * se, hi = b + 1.96 * se)
}
rob_tab <- bind_rows(
  est("Baseline", f, d2),
  est("Drop top 5% of rents", f, filter(d2, rents < quantile(rents, .95))),
  est("Drop Cook's D > 4/N", f, filter(d2, cook <= 4 / nrow(d2))),
  est("Rents in 2000 only", growth ~ rents_2000 + ln_init + school, d2, "rents_2000"),
  est("Log-difference growth", lgrowth ~ rents + ln_init + school, d2),
  est("Growth 2000-2010", f, sub1),
  est("Growth 2011-2020", f, sub2),
  est("ln(1 + rents)  [text only]", growth ~ lrents + ln_init + school, d2, "lrents"),
  est("Rents >= 20% dummy  [text only]", growth ~ high + ln_init + school, d2, "high"),
  est("Excluding Venezuela", f, filter(d2, country != "Venezuela, RB")))
write_csv(rob_tab, "output/table_robustness.csv")

ggsave("output/fig3_robustness.png",
       rob_tab %>% filter(!str_detect(spec, "text only"), spec != "Excluding Venezuela") %>%
         mutate(label = paste0(spec, " (n = ", n, ")"), label = fct_rev(fct_inorder(label))) %>%
         ggplot(aes(b, label)) +
         geom_pointrange(aes(xmin = lo, xmax = hi), colour = "#4a86d8") +
         geom_vline(xintercept = 0, linetype = 2) +
         labs(x = "Coefficient on resource rents (95% CI, robust SE)", y = NULL) +
         theme_minimal(base_family = "serif"),
       width = 5.8, height = 3.6, dpi = 300)

# ---------------------------------------------------------------
# 7. TABLE 6: CASE STUDIES
# ---------------------------------------------------------------
cases <- cs_reg %>% filter(country %in% case)
cases$predicted <- predict(m3, newdata = cases)
cases$residual  <- cases$growth - cases$predicted
cases %>%
  select(country, rents, cc, growth, predicted, residual) %>%
  mutate(across(where(is.numeric), ~ round(.x, 2))) %>%
  write_csv("output/table6_case_studies.csv")

# ---------------------------------------------------------------
# 8. TABLE 7: FIXED-EFFECTS EXTENSION (standard errors clustered by country)
# ---------------------------------------------------------------
pn <- panel %>%
  filter(country %in% cs_reg$country, year >= 2000, year <= 2020) %>%
  arrange(country, year) %>%
  group_by(country) %>% mutate(growth_l = lag(growth)) %>% ungroup()

per <- tibble(period = 1:4, a = c(2001, 2006, 2011, 2016), b = c(2005, 2010, 2015, 2020))
p5 <- map_dfr(1:4, function(k) {
  pn %>% filter(year >= per$a[k], year <= per$b[k]) %>%
    group_by(country) %>%
    summarise(growth = mean_na(growth), rents = mean_na(rents),
              school = mean_na(school), .groups = "drop") %>%
    mutate(period = k)
}) %>%
  arrange(country, period) %>%
  group_by(country) %>% mutate(rents_prev = lag(rents)) %>% ungroup()

fe_est <- function(name, formula, data, var = "rents") {
  data <- drop_na(data, all_of(all.vars(formula)))
  m  <- lm(formula, data = data)
  ct <- coeftest(m, vcov = vcovCL(m, cluster = data$country))
  tibble(spec = name, b = ct[var, 1], se = ct[var, 2], p = ct[var, 4],
         school_b  = ifelse("school" %in% rownames(ct), ct["school", 1], NA_real_),
         school_se = ifelse("school" %in% rownames(ct), ct["school", 2], NA_real_),
         n = nobs(m), countries = n_distinct(data$country))
}
fe_tab <- bind_rows(
  fe_est("(1) Annual, country + year effects",   growth ~ rents + factor(country) + factor(year), pn),
  fe_est("(2) Annual, plus schooling",           growth ~ rents + school + factor(country) + factor(year), pn),
  fe_est("(3) Five-year, country + period effects", growth ~ rents + factor(country) + factor(period), p5),
  fe_est("(4) Five-year, plus schooling",        growth ~ rents + school + factor(country) + factor(period), p5),
  fe_est("(5) Five-year, previous-period rents", growth ~ rents_prev + factor(country) + factor(period), p5, "rents_prev"),
  # no country effects: reproduces the cross-section
  fe_est("Check: annual, year effects only",     growth ~ rents + factor(year), pn),
  # reverse-causality checks: does growth predict rents?
  fe_est("Check: rents on same-year growth",     rents ~ growth + factor(country) + factor(year), pn, "growth"),
  fe_est("Check: rents on last-year growth",     rents ~ growth_l + factor(country) + factor(year), pn, "growth_l"))
write_csv(fe_tab, "output/table7_fixed_effects.csv")
fe_tab
