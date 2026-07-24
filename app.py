import streamlit as st
import pandas as pd
import plotly.express as px
import plotly.graph_objects as go
from sqlalchemy import create_engine
from sqlalchemy.engine import URL

# Page Configuration
st.set_page_config(
    page_title="Hospital Operations & Clinical Analytics",
    page_icon="🏥",
    layout= "wide"
)

st.title("🏥 Hospital Operational Efficiency & Clinical Analytics" )
st.markdown("Real-Time executive metrices, clinical risk profiling, and Facility benchmarking")

# Database Connection (Cached for Performance)
@st.cache_resource
def get_db_engine():
    connection_url = URL.create(
        drivername="mysql+pymysql",
        username="*****",
        password="******",  # Your MySQL password
        host="127.0.0.1",
        port=3306,
        database="healthcare_analytics_39cols"
    )
    return create_engine(connection_url)

try:
    engine = get_db_engine()
except Exception as e:
    st.error(f"Failed to connect to MySQL: {e}")
    st.stop()

# Load base data
@st.cache_data
def load_data():
    query = 'Select * from patient_encounters'
    return pd.read_sql(query,con=engine)
with st.spinner("⏳ Loading patient encounters from MySQL..."):
    df = load_data()

# Sidebar Header
st.sidebar.header("🔍 Filter Options")

selected_facilities = st.sidebar.multiselect(
    'Select Facility ID:',
    options=df['facid'].unique(),
    default=df['facid'].unique()
)

complexity_filter = st.sidebar.radio(
    "Patient Complexity Tier: ",
    options = ['All Patients', "High Complexity (>=2 Comorbidities)","Standard Complexity (<2 Comorbidities)"]
)
# Apply Filters
filtered_df = df[df["facid"].isin(selected_facilities)].copy()

if complexity_filter == "High Complexity (>=2 Comorbidities)":
    filtered_df = filtered_df[filtered_df['is_high_complexity'] == 1]
elif complexity_filter == "Standard Complexity (<2 Comorbidities)":
    filtered_df = filtered_df[filtered_df['is_high_complexity'] == 0]

# ---------------------------------------------------------
# Executive KPI Banner
# ---------------------------------------------------------
st.subheader("📊 Executive Key Performance Indicators")

kpi1, kpi2, kpi3, kpi4, kpi5 = st.columns(5)

kpi1.metric(
    label="Total Admissions", 
    value=f"{len(filtered_df):,}"
)
kpi2.metric(
    label="Avg Length of Stay", 
    value=f"{filtered_df['lengthofstay'].mean():.2f} Days"
)
kpi3.metric(
    label="Avg Readmissions", 
    value=f"{filtered_df['rcount'].mean():.2f}"
)
kpi4.metric(
    label="High Complexity Share", 
    value=f"{(filtered_df['is_high_complexity'].mean() * 100):.1f}%"
)
kpi5.metric(
    label="Anemia Prevalence", 
    value=f"{(filtered_df['is_anemic'].mean() * 100):.1f}%"
)

st.divider()

# ---------------------------------------------------------
# Tabbed Visual Dashboard
# ---------------------------------------------------------
tab1, tab2, tab3 = st.tabs([
    "📈 Length of Stay & Operations", 
    "🩺 Clinical Deep Dive", 
    "🏛️ Facility Benchmarking"
])

# ---------------------------------------------------------
# TAB 1: Length of Stay & Operations
# ---------------------------------------------------------
with tab1:
    col1, col2 = st.columns(2)

    with col1:
        st.markdown("### Distribution of Hospital Length of Stay")
        fig_los = px.histogram(
            filtered_df,
            x="lengthofstay",
            nbins=18,
            color="is_high_complexity",
            labels={"lengthofstay": "Stay Duration (Days)", "is_high_complexity": "High Complexity"},
            title="Hospital Stay Duration Distribution (Colored by Complexity)",
            color_discrete_map={0: "#3498db", 1: "#e74c3c"}
        )
        st.plotly_chart(fig_los, use_container_width=True)

    with col2:
        st.markdown("### Weekend vs. Weekday Admission Volume")
        weekend_summary = filtered_df.groupby("is_weekend")["eid"].count().reset_index()
        weekend_summary["Day Type"] = weekend_summary["is_weekend"].map({0: "Weekday", 1: "Weekend"})

        fig_weekend = px.pie(
            weekend_summary,
            names="Day Type",
            values="eid",
            hole=0.4,
            title="Admissions Breakdown by Weekend/Weekday",
            color_discrete_sequence=["#2ecc71", "#f39c12"]
        )
        st.plotly_chart(fig_weekend, use_container_width=True)

# ---------------------------------------------------------
# TAB 2: Clinical Deep Dive
# ---------------------------------------------------------
with tab2:
    col1, col2 = st.columns(2)

    with col1:
        st.markdown("### Impact of Comorbidity Count on Hospital Stay")
        comorb_stay = filtered_df.groupby("comorbidity_count")["lengthofstay"].mean().reset_index()

        fig_comorb = px.bar(
            comorb_stay,
            x="comorbidity_count",
            y="lengthofstay",
            labels={"comorbidity_count": "Number of Comorbidities", "lengthofstay": "Avg Length of Stay (Days)"},
            title="Avg Stay Duration by Chronic Comorbidity Count",
            color="lengthofstay",
            color_continuous_scale="Reds"
        )
        st.plotly_chart(fig_comorb, use_container_width=True)

    with col2:
        st.markdown("### Metabolic Profile: BUN vs. Creatinine")
        fig_scatter = px.scatter(
            filtered_df.sample(min(2000, len(filtered_df))),  # Sample 2000 for fast rendering
            x="creatinine",
            y="bloodureanitro",
            color="is_high_complexity",
            hover_data=["lengthofstay", "rcount"],
            labels={"creatinine": "Creatinine (mg/dL)", "bloodureanitro": "BUN (mg/dL)"},
            title="Renal Marker Distribution (Sampled 2,000 encounters)"
        )
        st.plotly_chart(fig_scatter, use_container_width=True)

# ---------------------------------------------------------
# TAB 3: Facility Benchmarking
# ---------------------------------------------------------
with tab3:
    st.markdown("### Facility Performance Comparison")
    
    fac_summary = filtered_df.groupby("facid").agg(
        Total_Admissions=("eid", "count"),
        Avg_Length_Of_Stay=("lengthofstay", "mean"),
        Avg_Readmissions=("rcount", "mean"),
        High_Complexity_Pct=("is_high_complexity", lambda x: (x.mean() * 100))
    ).reset_index()

    col1, col2 = st.columns(2)

    with col1:
        fig_fac_vol = px.bar(
            fac_summary,
            x="facid",
            y="Total_Admissions",
            title="Total Admissions per Facility",
            color="Total_Admissions",
            color_continuous_scale="Viridis"
        )
        st.plotly_chart(fig_fac_vol, use_container_width=True)

    with col2:
        fig_fac_stay = px.bar(
            fac_summary,
            x="facid",
            y="Avg_Length_Of_Stay",
            title="Average Length of Stay per Facility (Days)",
            color="Avg_Length_Of_Stay",
            color_continuous_scale="Magma"
        )
        st.plotly_chart(fig_fac_stay, use_container_width=True)

    st.markdown("### Detailed Facility Metrics Table")
    st.dataframe(fac_summary.round(2), use_container_width=True)