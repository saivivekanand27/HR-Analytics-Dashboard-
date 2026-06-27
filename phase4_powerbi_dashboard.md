# Phase 4: Power BI Dashboard Design Guide

## Overview

This guide provides a complete blueprint for building a 3-page interactive Power BI dashboard for the HR Analytics project. The dashboard visualizes workforce data for **50 employees** across **5 departments** (Sales, IT, HR, Finance, Operations), with a focus on attrition analysis, compensation insights, and performance tracking.

---

## Data Import & Setup

### Connecting to Data Sources

**Option A — CSV Import:**

1. Open Power BI Desktop → **Home** → **Get Data** → **Text/CSV**
2. Navigate to the project folder and import the following files:
   - `employees.csv` — core employee records (emp_id, name, dept_id, hire_date, salary, job_role, gender, status, performance_rating)
   - `departments.csv` — department lookup table (dept_id, dept_name)
   - `attrition.csv` — attrition records (emp_id, exit_date, exit_reason, exit_type)
3. In the preview window, verify column data types:
   - `hire_date` and `exit_date` → **Date**
   - `salary` → **Decimal Number**
   - `emp_id`, `dept_id` → **Whole Number**
   - All other fields → **Text**
4. Click **Transform Data** to open Power Query Editor for any necessary cleaning

**Option B — SQL Server Import:**

1. **Home** → **Get Data** → **SQL Server**
2. Enter server name and database name
3. Write a custom SQL query or select tables directly:
   ```sql
   SELECT * FROM employees;
   SELECT * FROM departments;
   SELECT * FROM attrition;
   ```
4. Click **Load** or **Transform Data** as needed

### Relationship Setup

Configure the data model in **Model View** (left sidebar icon):

| Primary Table | Primary Key | Foreign Table | Foreign Key | Cardinality | Cross-Filter Direction |
|---------------|-------------|---------------|-------------|-------------|------------------------|
| departments   | dept_id     | employees     | dept_id     | 1 : Many    | Both                   |
| employees     | emp_id      | attrition     | emp_id      | 1 : 1       | Both                   |

**Steps:**
1. Go to **Model View** in the left sidebar
2. Drag `dept_id` from `departments` to `dept_id` in `employees`
3. Double-click the relationship line to verify: Cardinality = **One to Many**, Cross-filter = **Both**
4. Drag `emp_id` from `employees` to `emp_id` in `attrition`
5. Set Cardinality = **One to One**, Cross-filter = **Both**
6. Ensure all relationships show as **Active** (solid line)

### Theme & Color Recommendations

| Element              | Hex Code  | Usage                        |
|----------------------|-----------|------------------------------|
| Primary Blue         | `#2B579A` | Headers, KPI card backgrounds|
| Accent Teal          | `#0078D4` | Active status, positive metrics|
| Warning Amber        | `#FFB900` | Caution indicators           |
| Danger Red           | `#D13438` | Attrition, negative metrics  |
| Neutral Gray         | `#605E5C` | Body text, borders           |
| Background           | `#FAF9F8` | Page background              |
| Card Background      | `#FFFFFF` | Visual card surfaces         |

**Department Color Palette:**
- Sales: `#2B579A` (Blue)
- IT: `#0078D4` (Teal)
- HR: `#8661C5` (Purple)
- Finance: `#107C10` (Green)
- Operations: `#FF8C00` (Orange)

**To apply a custom theme:**
1. **View** tab → **Themes** → **Customize current theme**
2. Set the colors above under **Theme colors**
3. Set font to **Segoe UI** for consistency with Microsoft styling
4. Save the theme as `HR_Analytics_Theme.json` for reuse

---

## DAX Measures

Create all measures in a dedicated **Measures Table** for organization:
1. **Modeling** tab → **New Table** → enter: `Measures = ROW("placeholder", 0)`
2. Add all measures below to this table

---

### Measure 1: Headcount

```dax
Headcount = COUNTROWS(employees)
```

**Explanation:**
- `COUNTROWS(employees)` — counts every row in the employees table, giving total headcount
- Returns **50** for the full dataset (no filters applied)

**Used in:** Page 1 — KPI Card (Total Employees), Line Chart (Y-axis)

---

### Measure 2: Attrition Rate

```dax
Attrition Rate = 
    DIVIDE(
        COUNTROWS(FILTER(employees, employees[status] = "Attrited")),
        COUNTROWS(employees),
        0
    )
```

**Line-by-line explanation:**
- `FILTER(employees, employees[status] = "Attrited")` — creates a virtual table containing only rows where the employee's status is "Attrited"
- `COUNTROWS(...)` — counts the number of attrited employees (15 in the full dataset)
- `COUNTROWS(employees)` — counts all employees (50 in the full dataset)
- `DIVIDE(..., ..., 0)` — safely divides attrited count by total count, returning 0 if the denominator is zero (avoids division errors)
- Returns **0.30** (30%) for the full dataset

**Used in:** Page 1 — KPI Card (Attrition Rate %), Page 2 — Matrix Table

**Formatting:** Select the measure → **Measure tools** → **Format** → **Percentage** → 1 decimal place

---

### Measure 3: Average Salary

```dax
Avg Salary = AVERAGE(employees[salary])
```

**Explanation:**
- `AVERAGE(employees[salary])` — calculates the arithmetic mean of all salary values
- Returns **~$65,120** for the full dataset

**Used in:** Page 1 — KPI Card (Average Salary), Page 3 — Bar Chart (Avg Salary by Job Role)

**Formatting:** **Format** → **Currency** → `$#,##0` → 0 decimal places

---

### Measure 4: Average Tenure

```dax
Avg Tenure = 
    AVERAGEX(
        employees,
        DATEDIFF(employees[hire_date], TODAY(), YEAR)
    )
```

**Line-by-line explanation:**
- `AVERAGEX(employees, ...)` — iterates over each row in the employees table and calculates an average of the expression
- `DATEDIFF(employees[hire_date], TODAY(), YEAR)` — for each employee, calculates the difference in whole years between their hire date and today's date
- Returns **~4.5 years** for the full dataset (hire dates spanning 2018–2024)

**Used in:** Page 1 — KPI Card (Average Tenure)

**Formatting:** **Format** → **Decimal Number** → 1 decimal place, add " yrs" suffix via card formatting

---

### Measure 5: YoY Attrition Change

```dax
YoY Attrition Change = 
    VAR CurrentYear = COUNTROWS(FILTER(attrition, YEAR(attrition[exit_date]) = YEAR(TODAY())))
    VAR PreviousYear = COUNTROWS(FILTER(attrition, YEAR(attrition[exit_date]) = YEAR(TODAY()) - 1))
    RETURN
        CurrentYear - PreviousYear
```

**Line-by-line explanation:**
- `VAR CurrentYear` — stores the count of attrition records where the exit year equals the current calendar year
- `FILTER(attrition, YEAR(attrition[exit_date]) = YEAR(TODAY()))` — filters the attrition table to only the current year's exits
- `VAR PreviousYear` — same logic but for the prior calendar year
- `RETURN CurrentYear - PreviousYear` — returns the difference; positive = more attrition this year, negative = less

**Used in:** Page 2 — KPI card or conditional formatting indicator

---

### Calculated Column 6: Salary Band

```dax
Salary Band = 
    SWITCH(
        TRUE(),
        employees[salary] < 40000, "Low",
        employees[salary] <= 80000, "Mid",
        "High"
    )
```

**Line-by-line explanation:**
- `SWITCH(TRUE(), ...)` — evaluates each condition in order and returns the first match (similar to IF-ELSEIF chain)
- `employees[salary] < 40000, "Low"` — salaries below $40,000 are classified as "Low"
- `employees[salary] <= 80000, "Mid"` — salaries between $40,000 and $80,000 are classified as "Mid"
- `"High"` — any salary above $80,000 falls into the "High" band

**How to create:**
1. Select the `employees` table in the **Data** pane
2. **Table tools** → **New Column**
3. Paste the DAX formula above

**Used in:** Page 3 — Bar Chart (Salary Distribution by Band)

---

### Calculated Column 7: Salary Rank by Department

```dax
Salary Rank = 
    RANKX(
        FILTER(employees, employees[dept_id] = EARLIER(employees[dept_id])),
        employees[salary],
        ,
        ASC
    )
```

**Line-by-line explanation:**
- `RANKX(table, expression, , order)` — ranks each row based on the expression within the given table context
- `FILTER(employees, employees[dept_id] = EARLIER(employees[dept_id]))` — creates a subset of employees that belong to the same department as the current row (EARLIER references the row context before FILTER)
- `employees[salary]` — the value to rank by
- `ASC` — ascending order, so rank 1 = lowest salary in the department

**How to create:**
1. Select the `employees` table
2. **Table tools** → **New Column**
3. Paste the DAX formula

**Used in:** Page 3 — Table (Bottom 10 Employees by Salary)

---

## Page 1: Executive Overview

### Layout Blueprint

```
┌──────────────────────────────────────────────────────────────────┐
│  [KPI Card 1]    [KPI Card 2]    [KPI Card 3]    [KPI Card 4]  │
│  Total Employees  Attrition Rate  Avg Salary      Avg Tenure    │
├──────────────────────────────────┬───────────────────────────────┤
│                                  │                               │
│       Donut Chart                │        Line Chart             │
│    Headcount by Dept             │    Headcount Trend by Year    │
│                                  │                               │
├──────────────────────────────────┴───────────────────────────────┤
│  [Slicer: Department]  [Slicer: Year]  [Slicer: Gender]         │
└──────────────────────────────────────────────────────────────────┘
```

### Visual 1: KPI Cards (4 cards across top row)

**Position:** Top row, equally spaced across the full page width. Each card occupies approximately 25% of the page width.

| Card | Title            | Measure        | Format        | Conditional Formatting         |
|------|------------------|----------------|---------------|-------------------------------|
| 1    | Total Employees  | `[Headcount]`  | Whole number  | None                          |
| 2    | Attrition Rate   | `[Attrition Rate]` | Percentage (1 decimal) | Red if > 25%, Green if ≤ 25% |
| 3    | Avg Salary       | `[Avg Salary]` | Currency ($#,##0) | None                       |
| 4    | Avg Tenure       | `[Avg Tenure]` | Decimal (1 place) + " yrs" | Amber if < 3 yrs       |

**Setup Steps:**
1. **Visualizations** pane → select **Card** visual
2. Drag the corresponding measure to the **Fields** well
3. **Format** pane (paint roller icon):
   - **Callout value** → Font size: **28pt**, Color: `#2B579A`
   - **Category label** → Font size: **12pt**, Color: `#605E5C`
   - **Background** → White (`#FFFFFF`), Transparency: 0%
   - **Shadow** → On, Offset: 2px
   - **Border** → On, Color: `#E1DFDD`, Radius: 8px
4. For conditional formatting (Card 2 — Attrition Rate):
   - Click the **fx** button next to Font Color
   - Set rules: If value > 0.25 → `#D13438` (Red), else → `#107C10` (Green)

---

### Visual 2: Donut Chart — Headcount by Department

**Position:** Left half of the middle section (below KPI cards)

**Fields Configuration:**
| Well     | Field                         |
|----------|-------------------------------|
| Legend   | `departments[dept_name]`      |
| Values   | `[Headcount]` (measure)       |

**Expected Data:**
| Department | Count | Percentage |
|------------|-------|------------|
| IT         | 12    | 24%        |
| Sales      | 10    | 20%        |
| Finance    | 10    | 20%        |
| Operations | 10    | 20%        |
| HR         | 8     | 16%        |

**Formatting:**
1. **Format** pane:
   - **Detail labels** → Label style: **Category, percent of total** → Font size: 10pt
   - **Legend** → Position: **Right**, Font size: 10pt
   - **Colors** → Apply the department color palette (see Theme section)
   - **Inner radius** → 50% (to create a clear donut hole)
2. Add a **text box** in the center of the donut showing "50" (Total Headcount) for visual impact
3. **Title** → "Headcount by Department" → Font size: 14pt, Bold, Color: `#2B579A`

---

### Visual 3: Line Chart — Headcount Trend by Year

**Position:** Right half of the middle section (beside the Donut Chart)

**Fields Configuration:**
| Well    | Field                        |
|---------|------------------------------|
| X-Axis  | `employees[hire_date]` (set to **Year** hierarchy level) |
| Y-Axis  | `[Headcount]` (measure)      |

**To show cumulative headcount:**

Create an additional measure:

```dax
Cumulative Headcount = 
    CALCULATE(
        COUNTROWS(employees),
        FILTER(
            ALL(employees[hire_date]),
            employees[hire_date] <= MAX(employees[hire_date])
        )
    )
```

- `ALL(employees[hire_date])` — removes any date filters to consider all dates
- `employees[hire_date] <= MAX(employees[hire_date])` — includes all employees hired on or before the current point on the X-axis
- This creates a running total that increases over time

Use `[Cumulative Headcount]` on the Y-axis instead.

**Formatting:**
1. **Format** pane:
   - **Line** → Color: `#2B579A`, Width: 3px, Style: Solid
   - **Markers** → On, Shape: Circle, Size: 6
   - **X-axis** → Title: "Year", Font size: 10pt
   - **Y-axis** → Title: "Total Employees", Start: 0
   - **Data labels** → On, Font size: 9pt
2. **Title** → "Headcount Trend (2018–2024)" → Font size: 14pt, Bold

---

### Visual 4: Slicers — Department, Year, Gender

**Position:** Bottom row of Page 1, evenly distributed across the page width

| Slicer     | Field                    | Style    | Multi-Select |
|------------|--------------------------|----------|--------------|
| Department | `departments[dept_name]` | Dropdown | ✅ Yes       |
| Year       | `employees[hire_date]` (Year level) | Dropdown | ✅ Yes |
| Gender     | `employees[gender]`      | Dropdown | ✅ Yes       |

**Setup Steps (repeat for each slicer):**
1. **Visualizations** → select **Slicer**
2. Drag the field to the **Field** well
3. **Format** pane:
   - Click the **dropdown arrow** at top-left of the slicer → change from **List** to **Dropdown**
   - **Selection** → **Single select** → Off (this enables multi-select)
   - **Slicer header** → Font size: 11pt, Bold, Color: `#2B579A`
   - **Values** → Font size: 10pt
   - **Background** → `#FFFFFF`
   - **Border** → On, Color: `#E1DFDD`
4. For the Year slicer, right-click the date field → **Date hierarchy** → select **Year** only

**Slicer Sync (so slicers affect all pages):**
1. Select a slicer → **View** tab → **Sync slicers**
2. Check the sync and visibility boxes for Pages 2 and 3
3. Repeat for all three slicers

---

## Page 2: Attrition Analysis

### Layout Blueprint

```
┌──────────────────────────────────┬───────────────────────────────┐
│                                  │                               │
│     Bar Chart                    │     Stacked Bar Chart         │
│  Attrition Count by Dept         │  Attrition by Exit Reason     │
│                                  │                               │
├──────────────────────────────────┼───────────────────────────────┤
│                                  │                               │
│     Matrix Table                 │     Scatter Plot              │
│  Dept vs Year Attrition Rate     │  Salary vs Tenure by Status   │
│                                  │                               │
└──────────────────────────────────┴───────────────────────────────┘
```

### Visual 1: Bar Chart — Attrition Count by Department

**Position:** Top-left quadrant

**Fields Configuration:**
| Well   | Field                    |
|--------|--------------------------|
| X-Axis | `departments[dept_name]` |
| Y-Axis | Attrition Count (measure below) |

**New measure:**
```dax
Attrition Count = 
    COUNTROWS(FILTER(employees, employees[status] = "Attrited"))
```

**Expected Data:**
| Department | Attrition Count | Attrition Rate |
|------------|-----------------|----------------|
| IT         | 4               | 33%            |
| Sales      | 3               | 30%            |
| Finance    | 3               | 30%            |
| Operations | 3               | 30%            |
| HR         | 2               | 25%            |

**Formatting:**
1. **Format** pane:
   - **Bars** → Color: `#D13438` (Danger Red)
   - **Data labels** → On, Font size: 11pt, Position: Outside end
   - **X-axis** → Sort descending by value
   - **Title** → "Attrition Count by Department"
2. **Add a reference line:**
   - **Analytics** pane → **Average line** → On → Color: `#FFB900` (Amber), Style: Dashed
   - Label: "Avg: 3"

---

### Visual 2: Stacked Bar Chart — Attrition by Exit Reason

**Position:** Top-right quadrant

**Fields Configuration:**
| Well   | Field                     |
|--------|---------------------------|
| X-Axis | `attrition[exit_reason]`  |
| Y-Axis | Count of `attrition[emp_id]` |
| Legend | `departments[dept_name]`   |

**Expected Data:**
| Exit Reason        | Count |
|--------------------|-------|
| Better Opportunity | 3     |
| Low Compensation   | 3     |
| Work-Life Balance  | 3     |
| Career Growth      | 2     |
| Relocation         | 2     |
| Management Issues  | 2     |

**Formatting:**
1. **Format** pane:
   - **Legend** → Position: Top, Font size: 9pt
   - **Colors** → Apply department color palette
   - **Data labels** → On, Display units: None
   - **X-axis** → Sort descending by total count
   - **Title** → "Attrition by Exit Reason (by Department)"
2. Enable **Show total labels** → On (shows the total count above each stacked bar)

---

### Visual 3: Matrix Table — Department vs Year Attrition Rate

**Position:** Bottom-left quadrant

**Fields Configuration:**
| Well    | Field                              |
|---------|------------------------------------|
| Rows    | `departments[dept_name]`           |
| Columns | `attrition[exit_date]` (Year level)|
| Values  | `[Attrition Rate]` (measure)       |

**Formatting:**
1. **Format** pane:
   - **Style** → **Alternating rows** preset
   - **Column headers** → Font size: 11pt, Bold, Background: `#2B579A`, Font color: White
   - **Row headers** → Font size: 10pt, Bold
   - **Values** → Font size: 10pt, Format: Percentage (1 decimal)
2. **Conditional formatting** on values:
   - Right-click any value → **Conditional formatting** → **Background color**
   - Format style: **Rules**
   - Rule 1: If value ≥ 0.30 → Background: `#FDE7E9` (light red)
   - Rule 2: If value ≥ 0.20 → Background: `#FFF4CE` (light amber)
   - Rule 3: If value < 0.20 → Background: `#DFF6DD` (light green)
3. **Title** → "Attrition Rate: Department × Year"
4. Enable **Stepped layout** → Off (use tabular layout for clarity)

---

### Visual 4: Scatter Plot — Salary vs Tenure by Status

**Position:** Bottom-right quadrant

**Fields Configuration:**
| Well     | Field                     |
|----------|---------------------------|
| X-Axis   | `employees[salary]`       |
| Y-Axis   | Tenure (calculated column below) |
| Legend   | `employees[status]`       |
| Details  | `employees[emp_id]`       |

**New calculated column (add to employees table):**
```dax
Tenure Years = DATEDIFF(employees[hire_date], TODAY(), YEAR)
```

**Formatting:**
1. **Format** pane:
   - **Markers** → Size: 10, Shape: Circle
   - **Colors** → Active: `#0078D4` (Teal), Attrited: `#D13438` (Red)
   - **X-axis** → Title: "Salary ($)", Format: Currency
   - **Y-axis** → Title: "Tenure (Years)", Start: 0
   - **Title** → "Salary vs Tenure (Active vs Attrited)"
2. **Analytics** pane:
   - **Trend line** → On for each series
   - **Median line** → On for X-axis (shows median salary reference)
3. Enable **Tooltips** → show employee name, department, and job role on hover

---

### Visual 5: Drill-Through Configuration

Drill-through allows users to right-click a department name on Page 2 and navigate to a detailed employee-level view.

**Step-by-Step Setup:**

**Step 1 — Create the Drill-Through Target Page:**
1. Right-click on the page tab at the bottom → **New Page**
2. Rename it to **"Employee Details"**
3. This page will show individual employee records for the selected department

**Step 2 — Add the Drill-Through Filter:**
1. On the **Employee Details** page, locate the **Visualizations** pane
2. Scroll down to find the **Drill through** section (below the standard Filters section)
3. Drag `departments[dept_name]` into the **Drill through** well
4. This tells Power BI: "When a user drills through on a department, filter this page to that department"

**Step 3 — Configure the "Keep all filters" Option:**
1. In the Drill through section, toggle **Keep all filters** → **On**
2. This preserves any slicer selections (year, gender) when drilling through

**Step 4 — Add Visuals to the Employee Details Page:**
1. Add a **Table** visual with these columns:
   - `employees[emp_id]`
   - `employees[first_name]` & `employees[last_name]`
   - `departments[dept_name]`
   - `employees[job_role]`
   - `employees[salary]`
   - `employees[hire_date]`
   - `employees[status]`
   - `employees[performance_rating]`
2. Add a **Card** showing `departments[dept_name]` as the page header
3. Add KPI cards for department-specific Headcount, Attrition Rate, and Avg Salary

**Step 5 — Add the Back Button:**
1. Power BI automatically adds a **Back arrow** button in the top-left corner
2. To customize: **Insert** → **Buttons** → **Back** → position it prominently
3. Format: Background color: `#2B579A`, Font color: White, Text: "← Back to Attrition Analysis"

**Step 6 — Using Drill-Through:**
1. Go to **Page 2 (Attrition Analysis)**
2. Right-click on any department name in the Bar Chart or Matrix Table
3. Select **Drill through** → **Employee Details**
4. The Employee Details page will automatically filter to that department
5. Click the Back button to return to Page 2

**Step 7 — Hide the Drill-Through Page (Optional):**
1. Right-click the **Employee Details** page tab
2. Select **Hide page**
3. The page is now only accessible via drill-through, keeping the navigation clean

---

## Page 3: Salary & Performance

### Layout Blueprint

```
┌──────────────────────────────────┬───────────────────────────────┐
│                                  │                               │
│     Bar Chart                    │     Bar Chart                 │
│  Salary Distribution by Band     │  Avg Salary by Job Role       │
│                                  │                               │
├──────────────────────────────────┼───────────────────────────────┤
│                                  │                               │
│     Bar Chart                    │     Table                     │
│  Performance Rating Distribution │  Bottom 10 by Salary/Dept     │
│                                  │                               │
└──────────────────────────────────┴───────────────────────────────┘
```

### Visual 1: Bar Chart — Salary Distribution by Band

**Position:** Top-left quadrant

**Fields Configuration:**
| Well   | Field                      |
|--------|----------------------------|
| X-Axis | `employees[Salary Band]` (calculated column) |
| Y-Axis | `[Headcount]` (measure)    |

**Expected Data:**
| Salary Band | Count |
|-------------|-------|
| Low (< $40K)  | ~8–10  |
| Mid ($40K–$80K)| ~30–35 |
| High (> $80K)  | ~7–10  |

**Formatting:**
1. **Format** pane:
   - **Colors** → Low: `#D13438`, Mid: `#FFB900`, High: `#107C10`
   - **Data labels** → On, Font size: 12pt
   - **X-axis** → Sort order: Low → Mid → High (use **Sort by column**: create a sort-order column if needed)
   - **Title** → "Salary Distribution by Band"
2. **Sort order fix:**
   - Create a calculated column: `Salary Band Sort = SWITCH(employees[Salary Band], "Low", 1, "Mid", 2, "High", 3)`
   - Select `Salary Band` column → **Column tools** → **Sort by column** → select `Salary Band Sort`

---

### Visual 2: Bar Chart — Average Salary by Job Role

**Position:** Top-right quadrant

**Fields Configuration:**
| Well   | Field                      |
|--------|----------------------------|
| X-Axis | `employees[job_role]`      |
| Y-Axis | `[Avg Salary]` (measure)   |

**Formatting:**
1. **Format** pane:
   - **Bars** → Color: `#2B579A`
   - **Data labels** → On, Format: Currency ($#,##0), Font size: 9pt
   - **X-axis** → Sort descending by Avg Salary
   - **Title** → "Average Salary by Job Role"
2. **Analytics** pane:
   - **Average line** → On, Color: `#FFB900`, Style: Dashed, Label: "Company Avg"
3. Consider using a **Horizontal Bar Chart** if there are many job roles (improves label readability)

---

### Visual 3: Bar Chart — Performance Rating Distribution

**Position:** Bottom-left quadrant

**Fields Configuration:**
| Well   | Field                              |
|--------|------------------------------------|
| X-Axis | `employees[performance_rating]`    |
| Y-Axis | `[Headcount]` (measure)            |

**Formatting:**
1. **Format** pane:
   - **Colors** → Apply gradient: Rating 1 = `#D13438`, Rating 3 = `#FFB900`, Rating 5 = `#107C10`
   - Or apply **conditional formatting** → **Background color** → Format by: **Gradient** → Minimum: Red, Maximum: Green
   - **Data labels** → On, Font size: 11pt
   - **X-axis** → Title: "Performance Rating (1–5)", treat as **Categorical** (not continuous)
   - **Title** → "Performance Rating Distribution"
2. To treat ratings as categorical:
   - In Power Query, change `performance_rating` column type to **Text**
   - Or right-click X-axis field → **Show items with no data** → On

---

### Visual 4: Table — Bottom 10 Employees by Salary (Within Each Department)

**Position:** Bottom-right quadrant

**Fields Configuration:**
| Column          | Field                        |
|-----------------|------------------------------|
| Employee Name   | `employees[first_name]` & `employees[last_name]` |
| Department      | `departments[dept_name]`     |
| Job Role        | `employees[job_role]`        |
| Salary          | `employees[salary]`          |
| Salary Rank     | `employees[Salary Rank]` (calculated column) |
| Status          | `employees[status]`          |

**Filtering to Bottom 10:**
1. Add the table visual with all columns above
2. In the **Filters** pane (on the right), expand **Salary Rank**
3. Change filter type to **Basic filtering**
4. Set: **is less than or equal to** → **10**
5. This shows only employees ranked 1–10 (lowest salaries) within their department

**Alternative — Visual-Level Top N Filter:**
1. In the **Filters** pane → **Visual level filters** → drag `employees[salary]` 
2. Change to **Top N** → Show: **Bottom 10** items → By value: `employees[salary]`

**Formatting:**
1. **Format** pane:
   - **Style** → **Alternating rows**
   - **Column headers** → Background: `#2B579A`, Font color: White, Bold
   - **Values** → Font size: 10pt
   - **Salary column** → Format: Currency ($#,##0)
2. **Conditional formatting** on Salary column:
   - Right-click → **Conditional formatting** → **Background color**
   - Format by: **Rules**
   - < $40,000 → `#FDE7E9` (light red highlight)
   - $40,000–$50,000 → `#FFF4CE` (light amber)
3. **Title** → "Lowest-Paid Employees by Department (Bottom 10)"
4. Enable **Totals** → Off (totals don't make sense for a ranked list)

---

## Best Practices Checklist

### Formatting Standards
- [ ] All visuals have descriptive titles (14pt, Bold, `#2B579A`)
- [ ] All currency values formatted as `$#,##0` (no decimals)
- [ ] All percentages show 1 decimal place
- [ ] Consistent font (Segoe UI) across all visuals
- [ ] Card shadows and rounded borders applied uniformly

### Interactivity
- [ ] Slicers synced across all three pages
- [ ] Cross-filtering enabled (clicking one visual filters others on the same page)
- [ ] Drill-through configured from Page 2 to Employee Details
- [ ] Tooltips customized to show relevant context on hover
- [ ] Back button styled and functional on drill-through page

### Performance
- [ ] Use measures (not calculated columns) wherever possible for aggregations
- [ ] Avoid using `COUNTROWS(FILTER(...))` in visuals with high cardinality — use `CALCULATE` with `KEEPFILTERS` instead
- [ ] Remove unused columns from the data model to reduce file size
- [ ] Set **Data load** → **Enable background refresh** for large datasets

### Publishing
1. **File** → **Publish** → select your Power BI workspace
2. Set up **Scheduled Refresh** if connected to a live SQL data source
3. Configure **Row-Level Security (RLS)** if needed (e.g., managers see only their department)
4. Share the dashboard link or embed in Microsoft Teams

---

## Summary of All DAX Measures

| # | Measure/Column Name     | Type              | Formula Summary                              | Page Used |
|---|-------------------------|-------------------|----------------------------------------------|-----------|
| 1 | Headcount               | Measure           | `COUNTROWS(employees)`                       | 1, 2, 3   |
| 2 | Attrition Rate          | Measure           | `DIVIDE(attrited count, total count, 0)`     | 1, 2      |
| 3 | Avg Salary              | Measure           | `AVERAGE(employees[salary])`                 | 1, 3      |
| 4 | Avg Tenure              | Measure           | `AVERAGEX(DATEDIFF hire to today)`           | 1         |
| 5 | YoY Attrition Change    | Measure           | `Current year exits − Previous year exits`   | 2         |
| 6 | Attrition Count         | Measure           | `COUNTROWS(FILTER status=Attrited)`          | 2         |
| 7 | Cumulative Headcount    | Measure           | `CALCULATE with running total`               | 1         |
| 8 | Salary Band             | Calculated Column | `SWITCH: Low / Mid / High`                   | 3         |
| 9 | Salary Rank             | Calculated Column | `RANKX within department, ASC`               | 3         |
|10 | Salary Band Sort        | Calculated Column | `SWITCH: 1 / 2 / 3`                         | 3 (sort)  |
|11 | Tenure Years            | Calculated Column | `DATEDIFF hire to today`                     | 2         |
