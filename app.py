import pandas as pd
import streamlit as st

st.set_page_config(page_title="Zippto Night Owl", layout="wide")
st.title("Zippto Night Owl Dashboard")

@st.cache_data
def load():
    return pd.read_csv("dashboard_data.csv.gz")

df = load()

# ---- Filters ----
st.sidebar.header("Filters")
for column, label in [("city", "City"), ("hour_band", "Hour band"), ("experiment_group", "Experiment group")]:
    selected = st.sidebar.multiselect(label, sorted(df[column].unique()))
    if selected:
        df = df[df[column].isin(selected)]

first, last = st.sidebar.slider("Week (night launch = week 9)", 1, 16, (9, 16))
df = df[df["week"].between(first, last)]

if df.empty:
    st.warning("No orders for these filters.")
    st.stop()

# ---- Main numbers ----
repeat = (df["customer_id"].value_counts() >= 2).mean() * 100

c1, c2, c3 = st.columns(3)
c1.metric("Orders", f"{len(df):,}")
c2.metric("GMV", f"₹{df['gmv'].sum():,.0f}")
c3.metric("Average order value", f"₹{df['gmv'].mean():,.2f}")

c4, c5, c6 = st.columns(3)
c4.metric("Margin per order", f"₹{df['margin'].mean():,.2f}")
c5.metric("Repeat rate", f"{repeat:.2f}%")
c6.metric("On-time", f"{df['on_time'].mean() * 100:.2f}%")

st.caption("GMV is before refunds. Margin does not subtract refunds. Weeks are counted from 3 August 2026.")

# ---- Charts ----
left, right = st.columns(2)
left.subheader("Margin per order by hour band")
left.bar_chart(df.groupby("hour_band")["margin"].mean())
right.subheader("Orders per week")
right.line_chart(df.groupby("week").size())

# ---- Drill-down: city to store ----
st.subheader("Drill down: pick a city to see its stores")

def summary(data, column):
    return data.groupby(column).agg(
        orders=("gmv", "size"),
        gmv=("gmv", "sum"),
        aov=("gmv", "mean"),
        margin_per_order=("margin", "mean"),
        on_time_pct=("on_time", "mean")
    ).assign(on_time_pct=lambda t: t["on_time_pct"] * 100).round(2)

st.dataframe(summary(df, "city"))
city = st.selectbox("City", sorted(df["city"].unique()))
st.dataframe(summary(df[df["city"] == city], "store_id"))
