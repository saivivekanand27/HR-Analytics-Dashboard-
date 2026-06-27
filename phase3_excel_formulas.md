# Phase 3: Excel Data Preparation — Formulas & Techniques Guide

This guide covers all the Excel formulas, pivot table configurations, conditional formatting rules, and data validation steps needed to transform the raw `hr_data_export.csv` into an analysis-ready workbook.

> **Prerequisite:** Import `hr_data_export.csv` into Excel via **Data → From Text/CSV**. Ensure dates in columns H (hire_date) and I (exit_date) are recognized as Date format.

---

## Column Reference

| Column | Letter | Description             |
|--------|--------|-------------------------|
| emp_id | A      | Employee ID             |
| name   | B      | Full name               |
| age    | C      | Age                     |
| gender | D      | Male / Female           |
| department | E  | Department name         |
| job_role | F    | Job title               |
| salary | G      | Annual salary           |
| hire_date | H   | Date of hire            |
| exit_date | I   | Date of exit (if any)   |
| attrition_reason | J | Reason for leaving   |
| status | K      | Active / Attrited       |
| performance_rating | L | Avg rating (2022–2023) |

**Calculated columns to add:**

| New Column | Letter | Description        |
|------------|--------|--------------------|
| Tenure_Years | M   | Years of service   |
| Salary_Band  | N   | Low / Mid / High   |
| Status_Check | O   | Validation formula |

---

## 1. Tenure Calculation (DATEDIF)

**Purpose:** Calculate each employee's completed years of service from their hire date to today (or to their exit date for attrited employees).

### Formula — Column M (Tenure_Years)

For **active** employees (tenure to today):
```excel
=DATEDIF(H2, TODAY(), "Y")
```

For **attrited** employees (tenure to exit date):
```excel
=DATEDIF(H2, I2, "Y")
```

**Combined formula** that handles both cases automatically:
```excel
=DATEDIF(H2, IF(I2="", TODAY(), I2), "Y")
```

### How It Works

| Parameter | Meaning |
|-----------|---------|
| `H2`      | Start date — the employee's hire date |
| `IF(I2="", TODAY(), I2)` | End date — uses today for active employees, exit_date for attrited |
| `"Y"`     | Unit — returns completed **years** only |

### Other DATEDIF Units

| Unit  | Returns                        | Example Formula                        |
|-------|--------------------------------|----------------------------------------|
| `"M"` | Total completed months         | `=DATEDIF(H2, TODAY(), "M")`           |
| `"D"` | Total days                     | `=DATEDIF(H2, TODAY(), "D")`           |
| `"YM"`| Months beyond completed years  | `=DATEDIF(H2, TODAY(), "YM")`          |
| `"MD"`| Days beyond completed months   | `=DATEDIF(H2, TODAY(), "MD")`          |

### Expected Output (Sample)

| emp_id | name           | hire_date  | exit_date  | Tenure_Years |
|--------|----------------|------------|------------|--------------|
| 1      | Rajesh Kumar   | 2018-03-15 |            | 8            |
| 3      | James Wilson   | 2018-11-01 | 2023-06-15 | 4            |
| 9      | Robert Taylor  | 2020-08-03 | 2022-12-01 | 2            |
| 22     | Sophia Turner  | 2023-02-13 |            | 3            |

> [!NOTE]
> `DATEDIF` is an undocumented legacy function in Excel. It works reliably but won't appear in the formula autocomplete. You must type it manually.

---

## 2. Status Label (IF)

**Purpose:** Derive or verify the employee status based on available data.

### Formula Option A — Based on Status Column

```excel
=IF(K2="Active", "Active", "Attrited")
```

This simply validates the existing `status` column value.

### Formula Option B — Based on Exit Date (Recommended)

```excel
=IF(I2="", "Active", "Attrited")
```

This derives status from whether an exit_date exists, which is more reliable since it's based on source data rather than a manually entered label.

### How It Works

| Component    | Meaning                                                  |
|--------------|----------------------------------------------------------|
| `I2=""`      | Logical test — checks if the exit_date cell is empty     |
| `"Active"`   | Value if TRUE — no exit date means employee is active    |
| `"Attrited"` | Value if FALSE — exit date exists means employee has left |

### Cross-Validation Formula

Use this to flag any rows where the status column doesn't match the exit_date:
```excel
=IF(AND(I2="", K2="Active"), "OK", IF(AND(I2<>"", K2="Attrited"), "OK", "MISMATCH"))
```

---

## 3. Salary Bands (Nested IF / IFS)

**Purpose:** Categorize employees into salary bands for aggregate analysis.

### Salary Band Definitions

| Band   | Salary Range          |
|--------|-----------------------|
| Low    | Below $40,000         |
| Mid    | $40,000 – $80,000     |
| High   | Above $80,000         |

### Formula Option A — IFS (Excel 2019+ / Microsoft 365)

```excel
=IFS(G2<40000, "Low", G2<=80000, "Mid", G2>80000, "High")
```

`IFS` evaluates conditions in order and returns the value for the **first** TRUE condition.

### Formula Option B — Nested IF (All Excel Versions)

```excel
=IF(G2<40000, "Low", IF(G2<=80000, "Mid", "High"))
```

### How It Works

```
Is salary < 40,000?
  ├── YES → "Low"
  └── NO → Is salary <= 80,000?
              ├── YES → "Mid"
              └── NO → "High"
```

### Expected Distribution

| Salary Band | Count | Example Employees                   |
|-------------|-------|-------------------------------------|
| Low         | 0     | (No employees below $40,000)        |
| Mid         | 33    | Emily Carter ($52K), Aisha Khan ($50K) |
| High        | 17    | Rajesh Kumar ($85K), Chen Wei ($95K)   |

> [!TIP]
> For finer granularity, consider adding a "Very High" band for salaries above $100,000. Only Margaret Chen ($105K) falls into this range in the current dataset.

---

## 4. Department-wise Average Salary (AVERAGEIF)

**Purpose:** Calculate the average salary for each department to compare compensation levels.

### Syntax

```excel
=AVERAGEIF(criteria_range, criteria, average_range)
```

### Formulas for Each Department

| Department | Formula                              |
|------------|--------------------------------------|
| Sales      | `=AVERAGEIF(E:E, "Sales", G:G)`     |
| IT         | `=AVERAGEIF(E:E, "IT", G:G)`        |
| HR         | `=AVERAGEIF(E:E, "HR", G:G)`        |
| Finance    | `=AVERAGEIF(E:E, "Finance", G:G)`   |
| Operations | `=AVERAGEIF(E:E, "Operations", G:G)`|

### How It Works

| Component | Meaning                                                |
|-----------|--------------------------------------------------------|
| `E:E`     | Criteria range — the department column                 |
| `"Sales"` | Criteria — match rows where department equals "Sales"  |
| `G:G`     | Average range — the salary column to average           |

### Expected Results

| Department | Avg Salary | Employee Count |
|------------|------------|----------------|
| Sales      | $62,500    | 10             |
| IT         | $71,583    | 12             |
| HR         | $60,750    | 8              |
| Finance    | $70,700    | 10             |
| Operations | $59,200    | 10             |

### Variations

**Average salary for Active employees only** (AVERAGEIFS — multiple criteria):
```excel
=AVERAGEIFS(G:G, E:E, "Sales", K:K, "Active")
```

**Average salary for Attrited employees only:**
```excel
=AVERAGEIFS(G:G, E:E, "Sales", K:K, "Attrited")
```

---

## 5. Attrition Count by Department and Gender (COUNTIFS)

**Purpose:** Build a cross-tabulation of attrition counts by department and gender.

### Syntax

```excel
=COUNTIFS(criteria_range1, criteria1, criteria_range2, criteria2, ...)
```

### Base Formula

```excel
=COUNTIFS(E:E, "Sales", D:D, "Male", K:K, "Attrited")
```

### How It Works

| Component     | Meaning                                      |
|---------------|----------------------------------------------|
| `E:E, "Sales"`| First criteria — department is "Sales"        |
| `D:D, "Male"` | Second criteria — gender is "Male"            |
| `K:K, "Attrited"` | Third criteria — status is "Attrited"    |

All three conditions must be TRUE for a row to be counted.

### Full Attrition Matrix

Set up a summary table in a separate sheet or area:

|              | Male | Female | Total |
|--------------|------|--------|-------|
| **Sales**    | `=COUNTIFS(E:E,"Sales",D:D,"Male",K:K,"Attrited")` | `=COUNTIFS(E:E,"Sales",D:D,"Female",K:K,"Attrited")` | `=COUNTIFS(E:E,"Sales",K:K,"Attrited")` |
| **IT**       | `=COUNTIFS(E:E,"IT",D:D,"Male",K:K,"Attrited")` | `=COUNTIFS(E:E,"IT",D:D,"Female",K:K,"Attrited")` | `=COUNTIFS(E:E,"IT",K:K,"Attrited")` |
| **HR**       | `=COUNTIFS(E:E,"HR",D:D,"Male",K:K,"Attrited")` | `=COUNTIFS(E:E,"HR",D:D,"Female",K:K,"Attrited")` | `=COUNTIFS(E:E,"HR",K:K,"Attrited")` |
| **Finance**  | `=COUNTIFS(E:E,"Finance",D:D,"Male",K:K,"Attrited")` | `=COUNTIFS(E:E,"Finance",D:D,"Female",K:K,"Attrited")` | `=COUNTIFS(E:E,"Finance",K:K,"Attrited")` |
| **Operations** | `=COUNTIFS(E:E,"Operations",D:D,"Male",K:K,"Attrited")` | `=COUNTIFS(E:E,"Operations",D:D,"Female",K:K,"Attrited")` | `=COUNTIFS(E:E,"Operations",K:K,"Attrited")` |
| **Total**    | `=COUNTIFS(D:D,"Male",K:K,"Attrited")` | `=COUNTIFS(D:D,"Female",K:K,"Attrited")` | `=COUNTIF(K:K,"Attrited")` |

### Expected Values

|              | Male | Female | Total |
|--------------|------|--------|-------|
| **Sales**    | 2    | 1      | 3     |
| **IT**       | 3    | 1      | 4     |
| **HR**       | 0    | 2      | 2     |
| **Finance**  | 1    | 2      | 3     |
| **Operations** | 2  | 1      | 3     |
| **Total**    | 8    | 7      | 15    |

### Attrition Rate Formula

To calculate the attrition rate (%) for each department:
```excel
=COUNTIFS(E:E, "Sales", K:K, "Attrited") / COUNTIF(E:E, "Sales") * 100
```

| Department   | Total | Attrited | Attrition Rate |
|--------------|-------|----------|----------------|
| Sales        | 10    | 3        | 30.0%          |
| IT           | 12    | 4        | 33.3%          |
| HR           | 8     | 2        | 25.0%          |
| Finance      | 10    | 3        | 30.0%          |
| Operations   | 10    | 3        | 30.0%          |
| **Overall**  | **50**| **15**   | **30.0%**      |

---

## 6. Pivot Table Structure

**Purpose:** Create an interactive summary of attrition by department and year using a pivot table.

### Step-by-Step Instructions

#### Step 1: Prepare the Data
Before creating the pivot table, add an **Exit Year** helper column:
```excel
=IF(I2="", "", YEAR(I2))
```
Place this in column P (or any available column) and label it `Exit_Year`.

#### Step 2: Insert the Pivot Table
1. Select the entire data range (A1 through your last column)
2. Go to **Insert → PivotTable**
3. Choose **New Worksheet** (recommended) or specify a location
4. Click **OK**

#### Step 3: Configure the Pivot Table Fields

| Area        | Field(s)                     |
|-------------|------------------------------|
| **Rows**    | Department                   |
| **Columns** | Exit_Year                    |
| **Values**  | Count of emp_id              |
| **Filters** | (Optional) Gender, Job Role  |

**Drag and drop fields:**
- Drag `Department` to the **Rows** area
- Drag `Exit_Year` to the **Columns** area
- Drag `emp_id` to the **Values** area → Right-click → **Value Field Settings** → Select **Count**

#### Step 4: Filter Out Blanks
Since active employees have no exit year, their blank values will appear as a column. To remove:
1. Click the **Column Labels** dropdown arrow
2. Uncheck **(blank)**
3. Click **OK**

### Expected Pivot Table Output

| Department   | 2022 | 2023 | 2024 | Grand Total |
|--------------|------|------|------|-------------|
| Sales        | 1    | 2    | 0    | 3           |
| IT           | 1    | 2    | 1    | 4           |
| HR           | 0    | 1    | 1    | 2           |
| Finance      | 0    | 2    | 1    | 3           |
| Operations   | 1    | 1    | 1    | 3           |
| **Grand Total** | **3** | **8** | **4** | **15**  |

#### Step 5: Add Attrition Rate

To add attrition rate as a calculated field:
1. Click inside the pivot table
2. Go to **PivotTable Analyze → Fields, Items & Sets → Calculated Field**
3. Name: `Attrition_Rate`
4. Formula: `= emp_id / <total employees per dept>`

> [!IMPORTANT]
> Calculated fields in pivot tables divide by the count in each cell. For a proper attrition rate, it's often better to create a separate summary table using COUNTIFS formulas (as shown in Section 5) rather than using pivot table calculated fields.

#### Step 6: Format the Pivot Table
1. Click inside the pivot table
2. Go to **Design** tab (PivotTable Design)
3. Select a style from the **PivotTable Styles** gallery (recommended: a medium blue or grey style)
4. Check **Banded Rows** for readability

---

## 7. Conditional Formatting Rules

### Rule 1: Highlight Departments with Attrition Rate > 25%

**Purpose:** Visually flag departments where attrition exceeds the threshold.

#### Step-by-Step Instructions

1. **Select the range** for the department column: `E2:E51`
2. Go to **Home → Conditional Formatting → New Rule**
3. Select **"Use a formula to determine which cells to format"**
4. Enter this formula:
   ```excel
   =COUNTIFS($E:$E,$E2,$K:$K,"Attrited")/COUNTIF($E:$E,$E2)>0.25
   ```
5. Click **Format** → go to the **Fill** tab
6. Select a **red fill color** (e.g., light red: RGB 255, 199, 206)
7. Optionally set **Font** color to dark red (RGB 156, 0, 6)
8. Click **OK** twice

#### How the Formula Works

| Component | Purpose |
|-----------|---------|
| `COUNTIFS($E:$E,$E2,$K:$K,"Attrited")` | Counts attrited employees in the same department as the current row |
| `COUNTIF($E:$E,$E2)` | Counts total employees in the same department |
| Division | Calculates the attrition rate for that department |
| `>0.25` | Returns TRUE if rate exceeds 25% |
| `$E2` (mixed reference) | Locks the column but allows the row to change as the formula applies to each row |

#### Expected Result
With the current dataset, **all five departments** have attrition rates ≥ 25%, so all department cells will be highlighted:
- Sales: 30% ✗
- IT: 33.3% ✗
- HR: 25% (exactly at threshold — not highlighted since the formula uses `>`)
- Finance: 30% ✗
- Operations: 30% ✗

> [!TIP]
> To include departments at exactly 25%, change `>0.25` to `>=0.25` in the formula.

### Rule 2: Color Scale for Salary Column

**Purpose:** Apply a gradient color scale to visually compare salaries across all employees.

#### Step-by-Step Instructions

1. **Select the salary range**: `G2:G51`
2. Go to **Home → Conditional Formatting → Color Scales**
3. Select **Green – Yellow – Red** (3-color scale) or customize:
   - Click **More Rules** for custom settings
4. Configure the color scale:

| Point    | Type      | Value   | Color                      |
|----------|-----------|---------|----------------------------|
| Minimum  | Lowest Value | (auto) | Red (RGB 248, 105, 107)   |
| Midpoint | Percentile   | 50     | Yellow (RGB 255, 235, 132) |
| Maximum  | Highest Value | (auto) | Green (RGB 99, 190, 123)  |

5. Click **OK**

#### Expected Visual Result

| Salary Range    | Color       | Example Employees                  |
|-----------------|-------------|-------------------------------------|
| $42,000–$55,000 | Red shades  | Sarah Johnson, Kavita Joshi         |
| $55,000–$78,000 | Yellow shades | Nicole White, Lauren Phillips     |
| $80,000–$105,000| Green shades | Margaret Chen, Vikram Singh        |

### Rule 3: Highlight Low Performers (Bonus Rule)

To highlight employees with performance rating below 3.0:

1. Select range `L2:L51`
2. **Home → Conditional Formatting → New Rule**
3. Select **"Use a formula to determine which cells to format"**
4. Formula:
   ```excel
   =L2<3.0
   ```
5. Format: Orange fill with dark text
6. Click **OK**

This will highlight employees like:
- Robert Taylor (2.8)
- Daniel Kim (2.9)
- Jennifer Scott (2.9)
- Kavita Joshi (2.7)

---

## 8. Data Validation Rules

### Rule 1: Status Column — Dropdown List

**Purpose:** Restrict the status column to only allow "Active" or "Attrited" values, preventing data entry errors.

#### Step-by-Step Instructions

1. **Select the status column range**: `K2:K51`
2. Go to **Data → Data Validation** (in the Data Tools group)
3. On the **Settings** tab:
   - **Allow**: Select **List**
   - **Source**: Type `Active,Attrited`
   - Ensure **In-cell dropdown** is checked ✓
4. On the **Input Message** tab:
   - **Title**: `Employee Status`
   - **Input message**: `Select Active or Attrited from the dropdown`
5. On the **Error Alert** tab:
   - **Style**: Select **Stop** (prevents invalid entries)
   - **Title**: `Invalid Status`
   - **Error message**: `Please select either "Active" or "Attrited" from the dropdown list.`
6. Click **OK**

#### Error Alert Styles Explained

| Style       | Icon | Behavior                                           |
|-------------|------|----------------------------------------------------|
| **Stop**    | ✗    | Prevents entry entirely — user must pick a valid value |
| **Warning** | ⚠    | Warns the user but allows them to proceed            |
| **Information** | ℹ | Shows info message, always allows the entry         |

> [!WARNING]
> Always use **Stop** style for critical fields like Status to maintain data integrity.

### Rule 2: Gender Column — Dropdown List

#### Step-by-Step Instructions

1. **Select the gender column range**: `D2:D51`
2. Go to **Data → Data Validation**
3. On the **Settings** tab:
   - **Allow**: Select **List**
   - **Source**: Type `Male,Female`
   - Ensure **In-cell dropdown** is checked ✓
4. On the **Input Message** tab:
   - **Title**: `Gender`
   - **Input message**: `Select Male or Female from the dropdown`
5. On the **Error Alert** tab:
   - **Style**: Select **Stop**
   - **Title**: `Invalid Gender`
   - **Error message**: `Please select either "Male" or "Female" from the dropdown list.`
6. Click **OK**

### Rule 3: Salary Column — Whole Number Validation (Bonus)

Restrict salary to a realistic range:

1. Select `G2:G51`
2. **Data → Data Validation**
3. Settings:
   - **Allow**: Whole number
   - **Data**: between
   - **Minimum**: `30000`
   - **Maximum**: `200000`
4. Error Alert:
   - **Style**: Stop
   - **Title**: `Invalid Salary`
   - **Error message**: `Salary must be between $30,000 and $200,000.`

### Rule 4: Performance Rating — Decimal Validation (Bonus)

Restrict rating to a valid range:

1. Select `L2:L51`
2. **Data → Data Validation**
3. Settings:
   - **Allow**: Decimal
   - **Data**: between
   - **Minimum**: `1.0`
   - **Maximum**: `5.0`
4. Error Alert:
   - **Style**: Stop
   - **Title**: `Invalid Rating`
   - **Error message**: `Performance rating must be between 1.0 and 5.0.`

---

## Final Column Layout

After adding all calculated columns, your workbook should have this structure:

| Column | Letter | Source / Formula |
|--------|--------|-----------------|
| emp_id | A | Original data |
| name | B | Original data |
| age | C | Original data |
| gender | D | Original data (validated: Male/Female) |
| department | E | Original data (conditionally formatted) |
| job_role | F | Original data |
| salary | G | Original data (validated, color-scaled) |
| hire_date | H | Original data |
| exit_date | I | Original data |
| attrition_reason | J | Original data |
| status | K | Original data (validated: Active/Attrited) |
| performance_rating | L | Original data (validated 1.0–5.0) |
| **Tenure_Years** | **M** | `=DATEDIF(H2, IF(I2="", TODAY(), I2), "Y")` |
| **Salary_Band** | **N** | `=IFS(G2<40000, "Low", G2<=80000, "Mid", G2>80000, "High")` |
| **Status_Check** | **O** | `=IF(I2="", "Active", "Attrited")` |
| **Exit_Year** | **P** | `=IF(I2="", "", YEAR(I2))` |

---

## Quick Reference: Formula Summary

| Formula | Purpose | Section |
|---------|---------|---------|
| `DATEDIF(start, end, "Y")` | Calculate tenure in years | §1 |
| `IF(condition, true, false)` | Status label / binary decisions | §2 |
| `IFS(cond1, val1, cond2, val2, ...)` | Multi-condition salary bands | §3 |
| `AVERAGEIF(range, criteria, avg_range)` | Department average salary | §4 |
| `COUNTIFS(range1, crit1, range2, crit2)` | Multi-criteria counting | §5 |
| `YEAR(date)` | Extract year from exit_date | §6 |
| Pivot Table | Interactive cross-tabulation | §6 |
| Conditional Formatting | Visual data highlighting | §7 |
| Data Validation | Input restriction & dropdowns | §8 |
