# How to Run the Project Using Google Colab

Follow these steps to execute the Student Depression Analysis project.

## Step 1: Download the Project Files

Download the following files:

- `student_depression_analysis.R`
- `Student Depression Dataset.csv`

Make sure both files are available on your computer.

## Step 2: Open Google Colab

1. Visit https://colab.research.google.com/
2. Sign in using your Google account.
3. Create a new notebook.

## Step 3: Change the Runtime Type

1. Click on **Runtime** in the menu.
2. Select **Change runtime type**.
3. Select **R** under Runtime type, if available.
4. Click **Save**.

No GPU is required for this project.

## Step 4: Upload the Files

1. Open the Files panel on the left side of Google Colab.
2. Click the Upload icon.
3. Upload `student_depression_analysis.R`.
4. Upload `Student Depression Dataset.csv`.

Make sure both files are uploaded to the `/content/` directory.

## Step 5: Execute the R Script

Create a new code cell and execute:

```r
source("/content/student_depression_analysis.R")
```

The script will automatically:

- Load the required R libraries.
- Read and explore the dataset.
- Clean the data and handle missing values.
- Perform statistical and correlation analysis.
- Generate visualizations.
- Display the project conclusion.

## Step 6: View the Results

After successful execution:

- View the analysis results in the notebook output.
- Open the Files panel to find the automatically generated `plots` folder.
- Open the folder to view the generated charts.

The project generates 12 different charts.

## Important Notes

- Both the R script and CSV dataset must be uploaded before execution.
- The CSV filename must be exactly `Student Depression Dataset.csv`.
- An active internet connection may be required to install the R packages.
- The `plots` folder is created automatically when the script runs.
- If the R runtime option is unavailable in your Colab interface, use an R-compatible notebook environment or an alternative Colab setup.

**Project execution is complete once the analysis and visualizations are generated successfully.**