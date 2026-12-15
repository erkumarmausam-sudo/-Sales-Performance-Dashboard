import pandas as pd
import plotly.express as px
from dash import Dash, dcc, html, Input, Output

# ---------------- DATA LOADING ----------------
DATA_PATH = "Dataset/Cleaned/superstore_sales_cleaned.csv"

df = pd.read_csv(DATA_PATH, encoding="latin1")
df["Order Date"] = pd.to_datetime(df["Order Date"], errors="coerce")
df["Year"] = df["Order Date"].dt.year

# ---------------- APP INITIALIZATION ----------------
app = Dash(__name__)
app.title = "Sales Performance Dashboard"

YEARS = sorted(df["Year"].dropna().unique())

# ---------------- COLORS ----------------
BG = "#F4F7FB"
CARD = "#FFFFFF"
TEXT = "#1F2937"
ACCENT = "#2563EB"

def card(title, value_id):
    return html.Div([
        html.P(title, style={"color": "#64748B", "margin": "0"}),
        html.H2(id=value_id, style={"color": TEXT, "margin": "10px 0 0"})
    ], style={
        "backgroundColor": CARD,
        "padding": "22px",
        "borderRadius": "12px",
        "boxShadow": "0 2px 8px rgba(0,0,0,0.06)",
        "flex": "1"
    })

def chart_container(chart_id):
    return html.Div(
        dcc.Graph(id=chart_id),
        style={
            "backgroundColor": CARD,
            "padding": "12px",
            "borderRadius": "12px",
            "boxShadow": "0 2px 8px rgba(0,0,0,0.06)",
            "flex": "1",
            "minWidth": "350px"
        }
    )

# ---------------- DASHBOARD LAYOUT ----------------
app.layout = html.Div([
    html.Div([
        html.H1(
            "Sales Performance Dashboard",
            style={"marginBottom": "5px"}
        ),
        html.P(
            "Superstore Sales Analysis | Python • Pandas • Plotly • Dash",
            style={"color": "#CBD5E1", "marginTop": "0"}
        )
    ], style={
        "backgroundColor": "#172554",
        "color": "white",
        "padding": "25px 35px",
        "borderRadius": "12px",
        "marginBottom": "22px"
    }),

    html.Div([
        html.Div([
            html.Label("Select Year"),
            dcc.Dropdown(
                id="year-filter",
                options=[{"label": "All Years", "value": "All"}] +
                        [{"label": str(y), "value": int(y)} for y in YEARS],
                value="All",
                clearable=False
            )
        ], style={"flex": "1", "minWidth": "180px"}),

        html.Div([
            html.Label("Select Region"),
            dcc.Dropdown(
                id="region-filter",
                options=[{"label": "All Regions", "value": "All"}] +
                        [{"label": r, "value": r}
                         for r in sorted(df["Region"].dropna().unique())],
                value="All",
                clearable=False
            )
        ], style={"flex": "1", "minWidth": "180px"}),

        html.Div([
            html.Label("Select Category"),
            dcc.Dropdown(
                id="category-filter",
                options=[{"label": "All Categories", "value": "All"}] +
                        [{"label": c, "value": c}
                         for c in sorted(df["Category"].dropna().unique())],
                value="All",
                clearable=False
            )
        ], style={"flex": "1", "minWidth": "180px"}),

        html.Div([
            html.Label("Select Segment"),
            dcc.Dropdown(
                id="segment-filter",
                options=[{"label": "All Segments", "value": "All"}] +
                        [{"label": s, "value": s}
                         for s in sorted(df["Segment"].dropna().unique())],
                value="All",
                clearable=False
            )
        ], style={"flex": "1", "minWidth": "180px"})
    ], style={
        "display": "flex",
        "gap": "15px",
        "flexWrap": "wrap",
        "backgroundColor": CARD,
        "padding": "20px",
        "borderRadius": "12px",
        "marginBottom": "22px"
    }),

    html.Div([
        card("Total Sales", "total-sales"),
        card("Total Profit", "total-profit"),
        card("Total Orders", "total-orders"),
        card("Average Order Value", "average-order-value")
    ], style={
        "display": "flex",
        "gap": "18px",
        "flexWrap": "wrap",
        "marginBottom": "22px"
    }),

    html.Div([
        chart_container("monthly-sales"),
        chart_container("category-profit")
    ], style={
        "display": "flex",
        "gap": "18px",
        "flexWrap": "wrap",
        "marginBottom": "22px"
    }),

    html.Div([
        chart_container("region-sales"),
        chart_container("segment-sales")
    ], style={
        "display": "flex",
        "gap": "18px",
        "flexWrap": "wrap",
        "marginBottom": "22px"
    }),

    html.Div([
        chart_container("top-products"),
        chart_container("sales-profit")
    ], style={
        "display": "flex",
        "gap": "18px",
        "flexWrap": "wrap",
        "marginBottom": "22px"
    }),

    html.Footer(
        "Sales Performance Dashboard | Built with Python, Pandas, Plotly and Dash",
        style={
            "textAlign": "center",
            "color": "#64748B",
            "padding": "20px"
        }
    )

], style={
    "backgroundColor": BG,
    "padding": "25px",
    "fontFamily": "Arial, sans-serif",
    "minHeight": "100vh"
})


# ---------------- INTERACTIVE DASHBOARD ----------------
@app.callback(
    Output("total-sales", "children"),
    Output("total-profit", "children"),
    Output("total-orders", "children"),
    Output("average-order-value", "children"),
    Output("monthly-sales", "figure"),
    Output("category-profit", "figure"),
    Output("region-sales", "figure"),
    Output("segment-sales", "figure"),
    Output("top-products", "figure"),
    Output("sales-profit", "figure"),
    Input("year-filter", "value"),
    Input("region-filter", "value"),
    Input("category-filter", "value"),
    Input("segment-filter", "value")
)
def update_dashboard(year, region, category, segment):

    filtered = df.copy()

    if year != "All":
        filtered = filtered[filtered["Year"] == year]

    if region != "All":
        filtered = filtered[filtered["Region"] == region]

    if category != "All":
        filtered = filtered[filtered["Category"] == category]

    if segment != "All":
        filtered = filtered[filtered["Segment"] == segment]

    sales = filtered["Sales"].sum()
    profit = filtered["Profit"].sum()
    orders = filtered["Order ID"].nunique()
    aov = sales / orders if orders else 0

    sales_text = f"${sales:,.2f}"
    profit_text = f"${profit:,.2f}"
    orders_text = f"{orders:,}"
    aov_text = f"${aov:,.2f}"

    # Monthly Sales Trend
    monthly = (
        filtered.dropna(subset=["Order Date"])
        .groupby(filtered["Order Date"].dt.to_period("M"))["Sales"]
        .sum()
        .reset_index()
    )
    monthly["Month"] = monthly["Order Date"].astype(str)

    fig_monthly = px.line(
        monthly,
        x="Month",
        y="Sales",
        markers=True,
        title="Monthly Sales Trend",
        template="plotly_white"
    )
    fig_monthly.update_traces(line=dict(width=3))

    # Profit by Category
    category_data = (
        filtered.groupby("Category", as_index=False)["Profit"].sum()
    )
    fig_category = px.bar(
        category_data,
        x="Category",
        y="Profit",
        color="Category",
        title="Profit by Category",
        template="plotly_white"
    )

    # Sales by Region
    region_data = (
        filtered.groupby("Region", as_index=False)["Sales"].sum()
    )
    fig_region = px.bar(
        region_data,
        x="Region",
        y="Sales",
        color="Region",
        title="Sales by Region",
        template="plotly_white"
    )

    # Sales by Segment
    segment_data = (
        filtered.groupby("Segment", as_index=False)["Sales"].sum()
    )
    fig_segment = px.pie(
        segment_data,
        names="Segment",
        values="Sales",
        hole=0.45,
        title="Sales by Segment",
        template="plotly_white"
    )

    # Top 10 Products
    product_data = (
        filtered.groupby("Product Name", as_index=False)["Sales"]
        .sum()
        .nlargest(10, "Sales")
        .sort_values("Sales")
    )
    fig_products = px.bar(
        product_data,
        x="Sales",
        y="Product Name",
        orientation="h",
        title="Top 10 Products by Sales",
        template="plotly_white"
    )

    # Sales vs Profit
    fig_scatter = px.scatter(
        filtered,
        x="Sales",
        y="Profit",
        color="Category",
        title="Sales vs Profit",
        hover_data=["Product Name", "Region"],
        template="plotly_white"
    )

    figures = [
        fig_monthly, fig_category, fig_region,
        fig_segment, fig_products, fig_scatter
    ]

    for fig in figures:
        fig.update_layout(
            margin=dict(l=35, r=25, t=65, b=45),
            title_font_size=17,
            font=dict(family="Arial", size=11)
        )

    return (
        sales_text, profit_text, orders_text, aov_text,
        fig_monthly, fig_category, fig_region,
        fig_segment, fig_products, fig_scatter
    )


# ---------------- RUN APPLICATION ----------------
if __name__ == "__main__":
    print("Starting Sales Performance Dashboard...")
    print("Open your browser at http://127.0.0.1:8050")
    app.run(debug=True, host="127.0.0.1", port=8050)
