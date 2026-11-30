# Population Data Visualisation – R Shiny Application

## Project Overview
This project is an interactive **Population Data Visualisation Dashboard** developed using R and Shiny. It allows users to explore, analyse, and visualise population-related data through interactive single-variable and two-variable graphical representations.

The application imports data from an Excel file and automatically identifies numeric and categorical variables to generate suitable visualisations based on user selections.

## Features

### 1. Two-Variable Visualisation
- Select any two variables from the dataset (X and Y axes).
- Automatically generates an appropriate plot based on the selected variable types:
  - **Scatterplot:** For two numeric variables.
  - **Boxplot:** For one numeric and one categorical variable.
  - **Barplot:** For two categorical variables.
- Option to colour visualisations according to an additional categorical variable.
- Automatically displays legends with different positions and formatting.

### 2. Single-Variable Visualisation
- Select any variable from the dataset.
- Automatically generates:
  - **Histogram:** For numeric variables.
  - **Barplot:** For categorical variables.
- Adjustable histogram bins (5–50) using an interactive slider.
- Displays a summary table alongside the visualisation:
  - Descriptive statistics for numeric variables.
  - Frequency distributions for categorical variables.

## Technologies & Libraries Used
- **R:** Data processing and statistical visualisation.
- **Shiny:** Development of the interactive web application.
- **readxl:** Importing Excel datasets.
- **dplyr:** Data cleaning and variable formatting.

## Dataset
The application uses an Excel dataset named `CA3-G2.xlsx`.

The dataset includes population-related information such as:
- Personal identification details
- Age and age ranges
- Salary
- Education
- Criminal record
- Weight and height
- Health information

Variables are converted into appropriate numeric, character, date, and factor formats before analysis.

## Installation & Setup

### Step 1: Clone the Repository
```bash
git clone https://github.com/Tahakhantkz/population-data-visualisation.git
```

### Step 2: Install Required Packages
Run the following command in R:

```r
install.packages(c("shiny", "readxl", "dplyr"))
```

### Step 3: Add the Dataset
Place `CA3-G2.xlsx` in the project working directory.

### Step 4: Run the Application
Open the R script in RStudio and execute:

```r
shiny::runApp()
```

## Project Structure

```text
Population-Data-Visualisation/
│
├── app.R
├── CA3-G2.xlsx
└── README.md
```

## Project Objective
The main objective of this project is to develop an interactive data visualisation tool that makes population data easier to explore and understand. By automatically selecting appropriate plots based on variable types, the application simplifies exploratory data analysis and enables users to identify patterns, distributions, and relationships within the dataset.

## Author
Developed as part of an academic data analysis project using R and Shiny.
