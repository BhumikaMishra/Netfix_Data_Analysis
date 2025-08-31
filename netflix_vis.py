import pandas as pd
import mysql.connector
import matplotlib.pyplot as plt
import seaborn as sns

# Database connection details
# Ensure 'port' is specified separately and host is correct.
# 'localhost' is typically '127.0.0.1'.
config = {
    'user': 'root',
    'password': 'Bhumika@1435##',
    'host': '127.0.0.1',
    'database': 'netflix_analysis_db',
    'port': 3306  # Standard MySQL port
}

# Function to run a query and return a Pandas DataFrame
def run_query(query):
    """
    Connects to the MySQL database, executes a query, and returns a DataFrame.
    Returns an empty DataFrame on connection or query errors.
    """
    conn = None
    try:
        conn = mysql.connector.connect(**config)
        # Using pd.read_sql_query for convenience
        df = pd.read_sql_query(query, conn)
        return df
    except mysql.connector.Error as err:
        print(f"Error: {err}")
        return pd.DataFrame()  # Return empty DataFrame to prevent downstream errors
    finally:
        if conn and conn.is_connected():
            conn.close()

# --------------------------------------------------------------------------
# VISUALIZATION 1: Bar Chart for Content Type (Movies vs. TV Shows)
# --------------------------------------------------------------------------

print("Generating Bar Chart for Content Types...")
query_1 = """
    SELECT type, COUNT(*) as total_content
    FROM netflix
    GROUP BY type;
"""
df_content_type = run_query(query_1)

if not df_content_type.empty:
    plt.figure(figsize=(8, 6))
    sns.barplot(x='type', y='total_content', data=df_content_type, palette='viridis')
    plt.title('Distribution of Movies vs. TV Shows on Netflix', fontsize=16)
    plt.xlabel('Content Type', fontsize=12)
    plt.ylabel('Total Content Count', fontsize=12)
    # Add text labels on the bars for clarity
    for index, row in df_content_type.iterrows():
        plt.text(index, row.total_content, row.total_content, color='black', ha="center")
    plt.show()
else:
    print("Failed to retrieve data for Content Type bar chart. Skipping plot.")

# --------------------------------------------------------------------------
# VISUALIZATION 2: Pie Chart for Top 10 Genres
# --------------------------------------------------------------------------

print("\nGenerating Pie Chart for Top Genres...")
query_genres = """
    SELECT
        genre,
        COUNT(*) AS total_content
    FROM (
        SELECT
            TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(t1.listed_in, ',', n.n), ',', -1)) AS genre
        FROM netflix AS t1
        JOIN (
            SELECT 1 AS n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5
        ) AS n ON CHAR_LENGTH(t1.listed_in) - CHAR_LENGTH(REPLACE(t1.listed_in, ',', '')) >= n.n - 1
    ) AS derived_table
    WHERE genre IS NOT NULL
    GROUP BY genre
    ORDER BY total_content DESC
    LIMIT 10;
"""
df_genres = run_query(query_genres)

if not df_genres.empty:
    plt.figure(figsize=(10, 10))
    plt.pie(df_genres['total_content'], labels=df_genres['genre'], autopct='%1.1f%%', startangle=140, colors=sns.color_palette('pastel'))
    plt.title('Top 10 Genres on Netflix', fontsize=16)
    plt.ylabel('')
    plt.show()
else:
    print("Failed to retrieve data for Top Genres pie chart. Skipping plot.")

# --------------------------------------------------------------------------
# VISUALIZATION 3: Bar Chart for Top 10 Countries
# --------------------------------------------------------------------------

print("\nGenerating Bar Chart for Top Countries...")
query_top_countries = """
    SELECT
        country,
        COUNT(*) AS total_content
    FROM (
        SELECT
            TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(t1.country, ',', n.n), ',', -1)) AS country
        FROM netflix AS t1
        JOIN (
            SELECT 1 AS n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5
        ) AS n ON CHAR_LENGTH(t1.country) - CHAR_LENGTH(REPLACE(t1.country, ',', '')) >= n.n - 1
    ) AS derived_table
    WHERE country IS NOT NULL
    GROUP BY country
    ORDER BY total_content DESC
    LIMIT 10;
"""
df_top_countries = run_query(query_top_countries)

if not df_top_countries.empty:
    plt.figure(figsize=(12, 8))
    sns.barplot(x='country', y='total_content', data=df_top_countries, palette='magma')
    plt.title('Top 10 Countries by Content Count on Netflix', fontsize=16)
    plt.xlabel('Country', fontsize=12)
    plt.ylabel('Total Content Count', fontsize=12)
    plt.xticks(rotation=45)
    plt.show()
else:
    print("Failed to retrieve data for Top Countries bar chart. Skipping plot.")

# --------------------------------------------------------------------------
# VISUALIZATION 4: Heatmap for Content Added by Month and Year
# --------------------------------------------------------------------------

print("\nGenerating Heatmap for Content Added Over Time...")
query_heatmap_data = """
    SELECT
        YEAR(STR_TO_DATE(date_added, '%M %e, %Y')) AS `year`,
        MONTH(STR_TO_DATE(date_added, '%M %e, %Y')) AS `month`,
        COUNT(*) AS total_content_added
    FROM
        netflix
    WHERE
        date_added IS NOT NULL
    GROUP BY
        `year`, `month`
    ORDER BY
        `year`, `month`;
"""
df_heatmap = run_query(query_heatmap_data)

if not df_heatmap.empty:
    heatmap_data = df_heatmap.pivot_table(
        index='month',
        columns='year',
        values='total_content_added'
    )
    plt.figure(figsize=(15, 8))
    sns.heatmap(heatmap_data, cmap='YlGnBu', linewidths=.5, annot=True, fmt='g')
    plt.title('Content Added to Netflix Over Time', fontsize=16)
    plt.xlabel('Year', fontsize=12)
    plt.ylabel('Month', fontsize=12)
    month_names = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']
    plt.yticks(ticks=plt.yticks()[0], labels=month_names, rotation=0)
    plt.show()
else:
    print("Failed to retrieve data for Content Added heatmap. Skipping plot.")
