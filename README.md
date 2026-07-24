---

## 🚀 How to Run Locally

### 1. Database Setup
1. Import `dataset/healthcare_encounters.csv` into MySQL under database `healthcare_analytics`.
2. Run SQL scripts `01` through `05` in order using MySQL Workbench .

### 2. Streamlit Dashboard Setup
```bash
# Install dependencies
python -m pip install -r requirements.txt

# Run dashboard app
python -m streamlit run app.py

---

### Step 3: Verify Dashboard Functionality

In your browser (`http://localhost:8501`), click through all three tabs to confirm everything renders smoothly:

- **Tab 1 (Length of Stay & Operations):** Check that the LOS histogram and weekend pie chart load.
- **Tab 2 (Clinical Deep Dive):** Verify the comorbidity bar chart and renal scatter plot display correctly.
- **Tab 3 (Facility Benchmarking):** Confirm the facility volume/stay bars and summary table populate.

Once those files are saved and your dashboard is verified, your project is **100% complete**! 🎉
