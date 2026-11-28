# =====================================================================
# MINI PROJECT: Factors Linked to Depression Among Students
# Course  : R Programming for Data Science
# Dataset : Student Depression Dataset (Kaggle)
# Problem : How do sleep, academic pressure, study hours, diet and
#           financial stress relate to student depression?
#
# Lab sheet concepts used:
#   Lab 1 -> vectors, arithmetic, functions
#   Lab 2 -> lists, character vectors, %in%, length
#   Lab 3 -> read.csv, str/summary, missing values, scaling
#   Lab 4 -> dplyr: group_by, summarise, distinct, which.max
#   Lab 5 -> pie, bar, stacked bar, histogram, box, scatter, line plots
#   Lab 8 -> correlation matrix, covariance, corrplot
# =====================================================================

# ---------------------------------------------------------------------
# 0. SETUP
# ---------------------------------------------------------------------
# install.packages(c("dplyr", "ggplot2", "corrplot"))   # run once
library(dplyr)
library(ggplot2)
if (!require("corrplot")) install.packages("corrplot")
library(corrplot)

# Folder to save the charts
if (!dir.exists("plots")) dir.create("plots")

# Small helper function (Lab 1: functions): show a plot and save it
save_plot <- function(p, filename) {
  print(p)
  ggsave(file.path("plots", filename), plot = p, width = 8, height = 5, dpi = 300)
}

# ---------------------------------------------------------------------
# 1. LOAD THE DATASET  (Lab 3 / Lab 4)
# ---------------------------------------------------------------------
# Put the CSV in the same folder as this script (or set the working directory)
# If your file has a different name, change it below.
df <- read.csv("Student Depression Dataset.csv")

# Check that the columns we need are present
required <- c("Gender", "Age", "City", "Academic.Pressure", "CGPA",
              "Sleep.Duration", "Dietary.Habits", "Work.Study.Hours",
              "Financial.Stress", "Depression")
missing_cols <- setdiff(required, names(df))
if (length(missing_cols) > 0) {
  stop(paste("These columns were not found:", paste(missing_cols, collapse = ", "),
             "\nCompare with names(df) and edit the names in this script."))
}

# ---------------------------------------------------------------------
# 2. EXPLORE THE DATA  (Lab 3 / Lab 4)
# ---------------------------------------------------------------------
head(df)       # first 6 rows
dim(df)        # rows and columns
names(df)      # column names
str(df)        # structure
summary(df)    # summary statistics

# ---------------------------------------------------------------------
# 3. DATA CLEANING  (Lab 3 / Lab 4)
# ---------------------------------------------------------------------
# 3.1 Fix odd text: remove stray quote marks from text columns (Lab 2: character vectors)
df$Sleep.Duration  <- trimws(gsub("'", "", df$Sleep.Duration))
df$Dietary.Habits  <- trimws(gsub("'", "", df$Dietary.Habits))
table(df$Sleep.Duration)

# 3.2 Make sure Financial.Stress is numeric (any "?" or text becomes NA)
df$Financial.Stress <- suppressWarnings(as.numeric(as.character(df$Financial.Stress)))

# 3.3 Count missing values in each column
colSums(is.na(df))
summarize_all(df, ~sum(is.na(.)))

# 3.4 Option A: remove rows with missing values
df_removed <- na.omit(df)
cat("Rows before:", nrow(df), "| after na.omit:", nrow(df_removed), "\n")

# 3.5 Option B (used here): fill missing Financial.Stress with the median
df$Financial.Stress[is.na(df$Financial.Stress)] <- median(df$Financial.Stress, na.rm = TRUE)
colSums(is.na(df))

# 3.6 Remove duplicate rows
rows_before <- nrow(df)
df <- distinct(df)
cat("Duplicate rows removed:", rows_before - nrow(df), "\n")

# 3.7 Remove the small "Others" group in sleep and diet so the groups are clear
df <- df %>% filter(Sleep.Duration != "Others", Dietary.Habits != "Others")

# ---------------------------------------------------------------------
# 4. CREATE NEW COLUMNS  (Lab 1: arithmetic + functions)
# ---------------------------------------------------------------------
# Readable label for the 0/1 Depression column
df$Depression_Label <- ifelse(df$Depression == 1, "Depressed", "Not Depressed")

# Sleep as an ordered category
df$Sleep.Duration <- factor(df$Sleep.Duration,
                            levels = c("Less than 5 hours", "5-6 hours",
                                       "7-8 hours", "More than 8 hours"))

# Diet as an ordered category
df$Dietary.Habits <- factor(df$Dietary.Habits,
                            levels = c("Unhealthy", "Moderate", "Healthy"))

# Age groups
df$Age_Group <- cut(df$Age,
                    breaks = c(0, 20, 25, 30, 100),
                    labels = c("18-20", "21-25", "26-30", "31+"))

# A function that turns sleep text into approximate hours (Lab 1: functions)
sleep_to_hours <- function(sleep) {
  ifelse(sleep == "Less than 5 hours", 4,
  ifelse(sleep == "5-6 hours", 5.5,
  ifelse(sleep == "7-8 hours", 7.5, 9)))
}
df$Sleep_Hours <- sleep_to_hours(as.character(df$Sleep.Duration))

head(df)

# ---------------------------------------------------------------------
# 5. SCALING / NORMALISATION  (Lab 3)
# ---------------------------------------------------------------------
min_max      <- function(x) (x - min(x)) / (max(x) - min(x))   # range 0 to 1
z_score      <- function(x) (x - mean(x)) / sd(x)               # mean 0, sd 1
robust_scale <- function(x) (x - median(x)) / IQR(x)            # robust to outliers

scaled <- df %>%
  mutate(CGPA_minmax = min_max(CGPA),
         CGPA_z      = z_score(CGPA),
         CGPA_robust = robust_scale(CGPA),
         Age_minmax  = min_max(Age),
         Age_z       = z_score(Age),
         Age_robust  = robust_scale(Age)) %>%
  select(CGPA, CGPA_minmax, CGPA_z, CGPA_robust,
         Age,  Age_minmax,  Age_z,  Age_robust)
head(scaled)

# ---------------------------------------------------------------------
# 6. VECTORS AND LISTS  (Lab 1 + Lab 2)
# ---------------------------------------------------------------------
sleep_groups <- levels(df$Sleep.Duration)       # character vector
length(sleep_groups)                            # length of the vector
"5-6 hours" %in% sleep_groups                   # check if a value exists

# Simple vector arithmetic: depression percentage in the whole data
depressed_count <- sum(df$Depression == 1)
total_students  <- nrow(df)
depression_pct  <- round(depressed_count / total_students * 100, 1)

# A list with different data types
key_findings <- list(
  total_students = total_students,
  depressed      = depressed_count,
  depression_pct = depression_pct,
  avg_age        = round(mean(df$Age), 1),
  avg_cgpa       = round(mean(df$CGPA), 2),
  sleep_groups   = sleep_groups,
  data_is_clean  = sum(is.na(df$Financial.Stress)) == 0
)
print(key_findings)
length(key_findings)
key_findings$depression_pct          # access one element of a list

# ---------------------------------------------------------------------
# 7. ANALYSIS WITH DPLYR  (Lab 4)
# ---------------------------------------------------------------------
# Overall depression count
df %>% group_by(Depression_Label) %>% summarise(students = n())

# Depression rate by gender
by_gender <- df %>%
  group_by(Gender) %>%
  summarise(students = n(), depression_rate = round(mean(Depression) * 100, 1))
print(by_gender)

# Depression rate by sleep duration
by_sleep <- df %>%
  group_by(Sleep.Duration) %>%
  summarise(students = n(), depression_rate = round(mean(Depression) * 100, 1))
print(by_sleep)

# Depression rate by academic pressure
by_pressure <- df %>%
  group_by(Academic.Pressure) %>%
  summarise(students = n(), depression_rate = round(mean(Depression) * 100, 1))
print(by_pressure)

# Depression rate by diet
by_diet <- df %>%
  group_by(Dietary.Habits) %>%
  summarise(students = n(), depression_rate = round(mean(Depression) * 100, 1))
print(by_diet)

# Depression rate by financial stress
by_finance <- df %>%
  group_by(Financial.Stress) %>%
  summarise(students = n(), depression_rate = round(mean(Depression) * 100, 1))
print(by_finance)

# Depression rate by age (for the line plot)
by_age <- df %>%
  filter(Age <= 35) %>%
  group_by(Age) %>%
  summarise(depression_rate = round(mean(Depression) * 100, 1))

# Top 10 cities by depression rate (only cities with at least 200 students)
by_city <- df %>%
  group_by(City) %>%
  summarise(students = n(), depression_rate = round(mean(Depression) * 100, 1)) %>%
  filter(students >= 200) %>%
  arrange(desc(depression_rate)) %>%
  head(10)
print(by_city)

# Highest-risk sleep group and city (which.max, like Lab 4)
highest_sleep_group <- as.character(by_sleep$Sleep.Duration[which.max(by_sleep$depression_rate)])
highest_city        <- by_city$City[which.max(by_city$depression_rate)]
cat("Sleep group with highest depression rate:", highest_sleep_group, "\n")
cat("City with highest depression rate:", highest_city, "\n")

# ---------------------------------------------------------------------
# 8. CORRELATION AND COVARIANCE  (Lab 8)
# ---------------------------------------------------------------------
num_vars <- df[, c("Age", "CGPA", "Academic.Pressure", "Work.Study.Hours",
                   "Financial.Stress", "Sleep_Hours", "Depression")]

cor_matrix <- cor(num_vars)
round(cor_matrix, 2)

round(cov(num_vars), 2)

# ---------------------------------------------------------------------
# 9. VISUALISATIONS  (Lab 5 + Lab 8)
# ---------------------------------------------------------------------

# 9.1 Pie chart - how many students are depressed? (base R, like Lab 5)
dep_count   <- table(df$Depression_Label)
dep_percent <- round(dep_count / sum(dep_count) * 100, 1)
pie_labels  <- paste(names(dep_count), dep_percent, "%", sep = " - ")

png(file.path("plots", "01_pie_depression.png"), width = 1800, height = 1500, res = 300)
pie(dep_count, labels = pie_labels, col = c("#de2d26", "#2ca25f"),
    main = "Share of Students With and Without Depression")
dev.off()
pie(dep_count, labels = pie_labels, col = c("#de2d26", "#2ca25f"),
    main = "Share of Students With and Without Depression")

# 9.2 Bar plot - depression rate by sleep duration
p2 <- ggplot(by_sleep, aes(x = Sleep.Duration, y = depression_rate, fill = Sleep.Duration)) +
  geom_col() +
  geom_text(aes(label = paste0(depression_rate, "%")), vjust = -0.5) +
  labs(title = "Depression Rate by Sleep Duration",
       x = "Sleep Duration", y = "Depression Rate (%)") +
  theme(legend.position = "none")
save_plot(p2, "02_bar_sleep.png")

# 9.3 Bar plot - depression rate by academic pressure
p3 <- ggplot(by_pressure, aes(x = factor(Academic.Pressure), y = depression_rate)) +
  geom_col(fill = "steelblue") +
  labs(title = "Depression Rate by Academic Pressure",
       x = "Academic Pressure (0 = low, 5 = high)", y = "Depression Rate (%)")
save_plot(p3, "03_bar_pressure.png")

# 9.4 Stacked bar plot - depressed vs not depressed within each sleep group
p4 <- ggplot(df, aes(x = Sleep.Duration, fill = Depression_Label)) +
  geom_bar() +
  scale_fill_manual(values = c("Depressed" = "#de2d26", "Not Depressed" = "#2ca25f")) +
  labs(title = "Number of Students by Sleep Duration and Depression",
       x = "Sleep Duration", y = "Number of Students", fill = "Status")
save_plot(p4, "04_stacked_bar_sleep.png")

# 9.5 Histogram - age distribution
p5 <- ggplot(df, aes(x = Age)) +
  geom_histogram(bins = 20, fill = "orange", colour = "white") +
  labs(title = "Age Distribution of Students", x = "Age", y = "Frequency")
save_plot(p5, "05_histogram_age.png")

# 9.6 Box plot - CGPA for depressed vs not depressed
p6 <- ggplot(df, aes(x = Depression_Label, y = CGPA, fill = Depression_Label)) +
  geom_boxplot() +
  scale_fill_manual(values = c("Depressed" = "#de2d26", "Not Depressed" = "#2ca25f")) +
  labs(title = "CGPA Distribution by Depression Status",
       x = "Status", y = "CGPA") +
  theme(legend.position = "none")
save_plot(p6, "06_boxplot_cgpa.png")

# 9.7 Box plot - work/study hours for depressed vs not depressed
p7 <- ggplot(df, aes(x = Depression_Label, y = Work.Study.Hours, fill = Depression_Label)) +
  geom_boxplot() +
  scale_fill_manual(values = c("Depressed" = "#de2d26", "Not Depressed" = "#2ca25f")) +
  labs(title = "Daily Work/Study Hours by Depression Status",
       x = "Status", y = "Hours per day") +
  theme(legend.position = "none")
save_plot(p7, "07_boxplot_study_hours.png")

# 9.8 Scatter plot - study hours vs CGPA (500 random students so it stays readable)
set.seed(42)
df_sample <- sample_n(df, 500)
p8 <- ggplot(df_sample, aes(x = Work.Study.Hours, y = CGPA, colour = Depression_Label)) +
  geom_jitter(alpha = 0.6, size = 2) +
  scale_colour_manual(values = c("Depressed" = "#de2d26", "Not Depressed" = "#2ca25f")) +
  labs(title = "Study Hours vs CGPA (500 random students)",
       x = "Work/Study Hours per day", y = "CGPA", colour = "Status")
save_plot(p8, "08_scatter_hours_cgpa.png")

# 9.9 Line plot - depression rate by age
p9 <- ggplot(by_age, aes(x = Age, y = depression_rate)) +
  geom_line(colour = "purple", linewidth = 1) +
  geom_point(colour = "purple", size = 2) +
  labs(title = "Depression Rate by Age", x = "Age", y = "Depression Rate (%)")
save_plot(p9, "09_line_age.png")

# 9.10 Bar plot - depression rate by financial stress
p10 <- ggplot(by_finance, aes(x = factor(Financial.Stress), y = depression_rate)) +
  geom_col(fill = "darkorange") +
  labs(title = "Depression Rate by Financial Stress Level",
       x = "Financial Stress (1 = low, 5 = high)", y = "Depression Rate (%)")
save_plot(p10, "10_bar_finance.png")

# 9.11 Bar plot - top 10 cities
p11 <- ggplot(by_city, aes(x = reorder(City, depression_rate), y = depression_rate)) +
  geom_col(fill = "tomato") +
  coord_flip() +
  labs(title = "Top 10 Cities by Depression Rate",
       x = "City", y = "Depression Rate (%)")
save_plot(p11, "11_bar_cities.png")

# 9.12 Correlation plot (Lab 8)
png(file.path("plots", "12_correlation_plot.png"), width = 2000, height = 2000, res = 300)
corrplot(cor_matrix, method = "color", type = "upper",
         addCoef.col = "black", tl.col = "black", tl.srt = 45,
         title = "Correlation Matrix of Student Factors",
         mar = c(0, 0, 2, 0))
dev.off()
corrplot(cor_matrix, method = "color", type = "upper",
         addCoef.col = "black", tl.col = "black", tl.srt = 45,
         title = "Correlation Matrix of Student Factors",
         mar = c(0, 0, 2, 0))

# ---------------------------------------------------------------------
# 10. CONCLUSION  (printed from the data)
# ---------------------------------------------------------------------
cat("\n========== PROJECT CONCLUSION ==========\n")
cat("Students analysed                    :", key_findings$total_students, "\n")
cat("Students with depression             :", key_findings$depression_pct, "%\n")
cat("Highest-risk sleep group             :", highest_sleep_group, "\n")
cat("City with highest depression rate    :", as.character(highest_city), "\n")
cat("Correlation Depression ~ Academic Pressure:",
    round(cor_matrix["Depression", "Academic.Pressure"], 2), "\n")
cat("Correlation Depression ~ Financial Stress :",
    round(cor_matrix["Depression", "Financial.Stress"], 2), "\n")
cat("Correlation Depression ~ Sleep Hours      :",
    round(cor_matrix["Depression", "Sleep_Hours"], 2), "\n")
cat("Correlation Depression ~ Work/Study Hours :",
    round(cor_matrix["Depression", "Work.Study.Hours"], 2), "\n")
cat("All charts are saved in the 'plots' folder.\n")
