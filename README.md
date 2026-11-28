# Student Depression Analysis Using R

## Project Overview

Student Depression Analysis is a data analysis mini-project developed using R Programming. It explores the relationship between depression among students and factors such as sleep duration, academic pressure, study hours, dietary habits, financial stress, age and CGPA.

The project uses the Student Depression Dataset and applies data cleaning, statistical analysis, correlation analysis and data visualization to identify patterns in student depression.

## Why This Project?

Student depression is an important issue that can affect academic performance, daily routines and overall quality of life.

Students may experience pressure due to academics, financial difficulties, irregular sleep schedules and unhealthy lifestyle habits.

Understanding how these factors are associated with depression can help highlight potential risk patterns and encourage awareness about student well-being.

This project aims to explore these relationships through data analysis and visualization.

## Objectives

- Analyze the relationship between academic pressure and depression.
- Explore how sleep duration relates to student depression.
- Study the association between financial stress and depression.
- Understand the relationship between dietary habits and depression.
- Examine study hours, CGPA and age patterns.
- Identify groups with comparatively higher depression rates.
- Visualize findings using different statistical charts.
- Apply R programming concepts for real-world data analysis.

## Technologies Used

- **Programming Language:** R
- **Platform:** Google Colab
- **Libraries:** dplyr, ggplot2, corrplot
- **Dataset:** Student Depression Dataset

## Dataset

This project uses the Student Depression Dataset, which contains student-related information, including:

- Gender and Age
- Academic Pressure
- CGPA
- Sleep Duration
- Dietary Habits
- Work/Study Hours
- Financial Stress
- Depression Status

The original dataset is available on Kaggle:

[Student Depression Dataset – Kaggle](https://www.kaggle.com/datasets/hopesb/student-depression-dataset)

The CSV dataset is also included in this GitHub repository, allowing users to download it directly.

## Project Workflow

1. **Data Collection:** Load the Student Depression Dataset.
2. **Data Exploration:** Examine dataset structure, dimensions and summary statistics.
3. **Data Cleaning:** Handle missing values, remove duplicates and clean categorical values.
4. **Feature Preparation:** Create depression labels, age groups and approximate sleep-hour values.
5. **Data Scaling:** Apply Min-Max normalization, Z-score standardization and robust scaling.
6. **Statistical Analysis:** Calculate depression rates across different student groups.
7. **Correlation Analysis:** Examine relationships between numerical variables using correlation and covariance.
8. **Data Visualization:** Generate charts to understand patterns and relationships.
9. **Conclusion:** Summarize the major findings from the analysis.

## Visualizations

The project generates the following visualizations:

1. Depression distribution pie chart
2. Depression rate by sleep duration
3. Depression rate by academic pressure
4. Stacked bar chart of sleep duration and depression
5. Student age distribution histogram
6. CGPA distribution by depression status
7. Work/study hours by depression status
8. Study hours versus CGPA scatter plot
9. Depression rate by age line plot
10. Depression rate by financial stress
11. Top 10 cities by depression rate
12. Correlation matrix

All generated charts are automatically saved in a `plots` folder when the R script is executed successfully.

## Project Structure

```text
student_depression_analysis/
│
├── student_depression_analysis.R
├── Student Depression Dataset.csv
├── README.md
└── HOW_TO_RUN.md
```

**Note:** The `plots` folder is created automatically during project execution and contains the generated visualizations.

## Results and Insights

The analysis explores how different lifestyle, academic and financial factors are associated with student depression.

It calculates depression percentages, compares depression rates across categories and uses correlation analysis to identify numerical relationships.

The actual findings are generated from the dataset when the R script is executed.

## Conclusion

This project demonstrates how R programming can be used for data cleaning, statistical analysis and visualization.

By examining academic pressure, sleep duration, financial stress, dietary habits and other factors, the project provides a data-driven overview of patterns associated with student depression.

**Note:** This project identifies statistical associations and does not establish causation or diagnose depression. The findings should not be interpreted as medical conclusions.

## Author

Developed as part of the R Programming for Data Science course.