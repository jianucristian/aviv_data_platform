import streamlit as st
import pandas as pd
from snowflake.snowpark.context import get_active_session

# Configure Streamlit page
st.set_page_config(page_title="Data Platform Dashboard", layout="wide")
st.title("Data Platform Dashboard")
st.markdown("Analytics")

# Get Snowflake session (works when deployed to Snowflake)
session = get_active_session()

# Helper function to execute queries
@st.cache_data(ttl=300)
def run_query(query):
    try:
        df = session.sql(query).to_pandas()
        return df
    except Exception as e:
        st.error(f"Query failed: {e}")
        return None

# Create tabs for different views
tab1, tab2, tab3, tab4 = st.tabs([
    "Leads per Listing", 
    "High Conversion Regions", 
    "Active Listings", 
    "Data Pipeline Stats"
])

# Tab 1: Leads per Listing
with tab1:
    st.subheader("Leads per Active Listing by Region")
    df = run_query("SELECT * FROM MANUFACTURED.VW_LEADS_PER_LISTING LIMIT 100")
    if df is not None:
        st.dataframe(df, use_container_width=True)
        st.metric("Total Records", len(df))

# Tab 2: High Conversion Regions
with tab2:
    st.subheader("Top 10 High Conversion Regions")
    df = run_query("SELECT * FROM MANUFACTURED.VW_HIGH_CONVERSION_REGIONS")
    if df is not None:
        st.dataframe(df, use_container_width=True)
        
        # Visualization
        if 'LEADS_PER_ACTIVE_LISTING' in df.columns and 'REGION' in df.columns:
            st.bar_chart(df.set_index('REGION')[['LEADS_PER_ACTIVE_LISTING']])

# Tab 3: Active Listings
with tab3:
    st.subheader("Active Listings (Last 7 Days)")
    df = run_query("""
        SELECT 
            property_type, 
            COUNT(DISTINCT listing_id) as listing_count,
            COUNT(DISTINCT region) as regions
        FROM MANUFACTURED.VW_ACTIVE_LISTINGS
        GROUP BY property_type
    """)
    if df is not None:
        st.dataframe(df, use_container_width=True)
        
        col1, col2 = st.columns(2)
        with col1:
            st.metric("Property Types", df.shape[0])
        with col2:
            st.metric("Total Regions", int(df['REGIONS'].sum()))

# Tab 4: Data Pipeline Stats
with tab4:
    st.subheader("Data Pipeline Statistics")
    
    col1, col2 = st.columns(2)
    
    with col1:
        st.write("**RAW Layer**")
        df = run_query("SELECT COUNT(*) as count FROM RAW.LEADS")
        if df is not None:
            st.metric("Raw Leads Records", int(df.iloc[0, 0]))
        
        df = run_query("SELECT COUNT(*) as count FROM RAW.LISTINGS")
        if df is not None:
            st.metric("Raw Listings Records", int(df.iloc[0, 0]))
    
    with col2:
        st.write("**STAGE Layer**")
        df = run_query("SELECT COUNT(*) as count FROM STAGE.LEADS")
        if df is not None:
            st.metric("Stage Leads Records", int(df.iloc[0, 0]))
        
        df = run_query("SELECT COUNT(*) as count FROM STAGE.LISTINGS")
        if df is not None:
            st.metric("Stage Listings Records", int(df.iloc[0, 0]))

st.sidebar.info("Cristian Jianu, Lead Data Engineer")
