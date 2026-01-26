# Spotify Data Analysis

A comprehensive data analysis project exploring Spotify music streaming patterns, artist performance, and engagement metrics. This project combines SQL analytics, exploratory data analysis, and interactive Tableau visualizations.

---

## 📋 Project Overview

This analysis examines a dataset of Spotify tracks including:
- **Audio Features**: Danceability, Energy, Valence, Acousticness, Instrumentalness, Liveness, Speechiness, Loudness, Tempo
- **Engagement Metrics**: Streams, Views, Likes, Comments
- **Track Metadata**: Artist, Album, Album Type (Single/Album/Compilation)
- **Video Information**: Official videos, YouTube channels, licensing status

**Goal**: Understand what makes tracks successful on Spotify and YouTube, identify artist performance patterns, and analyze the relationship between audio features and streaming success.

---

## 📂 Project Structure

```
Spotify Data Analysis/
├── README.md                          # This file
├── requirements.txt                   # Python dependencies
│
├── data/
│   ├── raw/
│   │   └── dataset.csv               # Original Spotify dataset
│   └── processed/
│       └── cleaned_dataset.csv       # Cleaned and processed data
│
├── sql/
│   └── spotify_analysis.sql          # 24 SQL queries (9 basic + 15 advanced)
│
├── notebooks/
│   └── spotify.ipynb                 # Jupyter notebook with analysis
│
└── dashboards/
    ├── TABLEAU_DASHBOARD_GUIDE.md    # Complete dashboard specifications
    ├── ROWS_COLUMNS_SPECIFICATION.md # Detailed Tableau shelf configuration
    ├── dashboard_config.json         # Dashboard technical configuration
    └── [Tableau workbook files]      # .twbx files when created
```

---

## 📊 Dataset Overview

- **Total Tracks**: 20,595
- **Unique Artists**: Multiple
- **Features**: 23 columns
- **Data Source**: Spotify API + YouTube engagement data

### Key Features Explained

| Feature | Range | Meaning |
|---------|-------|---------|
| **Danceability** | 0.0-1.0 | How suitable a track is for dancing (0=not danceable, 1=very danceable) |
| **Energy** | 0.0-1.0 | Intensity and activity (0=calm, 1=intense) |
| **Valence** | 0.0-1.0 | Musical positiveness (0=sad, 1=happy) |
| **Acousticness** | 0.0-1.0 | Likelihood of being acoustic (0=electric, 1=acoustic) |
| **Instrumentalness** | 0.0-1.0 | Predicts lack of vocals (0=has vocals, 1=instrumental) |
| **Liveness** | 0.0-1.0 | Presence of audience (0=studio, 1=live) |
| **Speechiness** | 0.0-1.0 | Presence of spoken words (0=music, 1=speech) |
| **Tempo** | BPM | Speed in beats per minute |
| **Duration** | Minutes | Track length |

---

## 🔍 Analysis Contents

### Basic EDA Queries (9 Queries)
1. Dataset overview (total tracks, artists, albums, types)
2. Artist performance metrics (track count, streams, avg engagement)
3. Audio feature analysis by album
4. High-energy tracks identification
5. Official video impact analysis
6. Album-level view aggregation
7. Platform distribution (Spotify vs YouTube)
8. Artist's top tracks ranking (window functions)
9. Album energy variability analysis

### Advanced Analytics (15 Queries)

#### Window Functions
- Artist performance ranking with percentiles (RANK, DENSE_RANK, PERCENT_RANK, NTILE)
- Track comparison to artist averages with performance categories
- Stream growth analysis using LAG and LEAD functions
- Running totals and moving averages
- Hierarchical multi-level ranking

#### CTEs (Common Table Expressions)
- Multi-level nested CTEs for complex aggregations
- Engagement score calculation across 3 metrics
- Feature consistency analysis with standard deviation
- Cohort analysis with stream tier binning
- Segment-based top performer identification

#### Subqueries
- Scalar subqueries for comparative analysis
- Complex aggregation with multiple filters
- Correlation analysis with normalized data
- Feature impact analysis

---

## 📈 Tableau Dashboard

### 5 Interactive Dashboard Pages

#### **Page 1: Executive Overview**
- KPI Cards: Total tracks, streams, unique artists, engagement rate
- Top 10 artists by streams (horizontal bar)
- Stream distribution by album type (pie chart)
- Stream trends across top artists (area chart)

#### **Page 2: Audio Features Analysis**
- Energy vs Danceability scatter plot (sized by streams, colored by valence)
- Audio features heatmap (top 15 artists across 5 features)
- Tempo vs stream count correlation with trend line
- Duration impact on streams (box plot)

#### **Page 3: Engagement & Video Performance**
- Official video impact on views and likes (dual-axis)
- Licensed vs unlicensed content comparison
- Like-to-view ratio by artist (top 15)
- Comments vs streams scatter plot

#### **Page 4: Platform Performance**
- Platform distribution (Spotify, YouTube, etc.)
- Stream distribution by album type and platform (stacked bar)
- Platform performance metrics table (avg stream, views, likes, comments)

#### **Page 5: Artist Deep Dive** (Interactive)
- Artist filter dropdown
- Artist KPIs (total streams, track count, avg engagement)
- Top 10 tracks by selected artist
- Audio features radar/spider chart

### Design Specifications
- **Color Scheme**: Spotify official colors (#1DB954 primary green)
- **Interactivity**: Artist filters, drill-down capabilities, cross-sheet actions
- **Dimensions x Measures**: Detailed specification in [ROWS_COLUMNS_SPECIFICATION.md](dashboards/ROWS_COLUMNS_SPECIFICATION.md)

---

## 🛠️ Technologies Used

- **SQL**: Data querying and advanced analytics
  - Window Functions: RANK, DENSE_RANK, ROW_NUMBER, PERCENT_RANK, NTILE, LAG, LEAD
  - CTEs: Common Table Expressions for modular queries
  - Subqueries: Nested queries for complex analysis
  - Aggregation: GROUP BY, HAVING, CASE statements

- **Python**: Data processing and exploration
  - Pandas: Data manipulation
  - NumPy: Numerical analysis
  - Matplotlib/Seaborn: Static visualizations

- **Tableau**: Interactive dashboards and visualizations
  - Calculated fields and parameters
  - Multiple chart types (scatter, bar, heatmap, box plot, pie)
  - Dual-axis charts
  - Window functions in Tableau
  - Interactive filters and drill-downs

---

## 🚀 Getting Started

### Prerequisites
- Python 3.8+
- Tableau Desktop or Public (free)
- SQL database (MySQL, PostgreSQL, or SQL Server)
- Git (optional)

### Installation

1. **Clone/Download the project**
   ```bash
   cd "Spotify Data Analysis"
   ```

2. **Install Python dependencies**
   ```bash
   pip install -r requirements.txt
   ```

3. **Set up the database**
   - Import `data/raw/dataset.csv` into your SQL database
   - Run queries from `sql/spotify_analysis.sql`

4. **Build Tableau Dashboard**
   - Open Tableau Desktop/Public
   - Connect to `data/processed/cleaned_dataset.csv`
   - Follow [TABLEAU_DASHBOARD_GUIDE.md](dashboards/TABLEAU_DASHBOARD_GUIDE.md)
   - Use [ROWS_COLUMNS_SPECIFICATION.md](dashboards/ROWS_COLUMNS_SPECIFICATION.md) for exact shelf configuration

---

## 📖 Usage Guide

### Running SQL Analysis

```sql
-- Load and run any query from sql/spotify_analysis.sql
-- Example: Get top 10 artists by streams
SELECT 
    Artist,
    COUNT(*) AS total_tracks,
    ROUND(AVG(Stream), 2) AS avg_stream,
    MAX(Stream) AS highest_stream,
    SUM(Stream) AS total_stream
FROM spotify_data
GROUP BY Artist
ORDER BY total_stream DESC
LIMIT 10;
```

### Using Jupyter Notebook

```bash
jupyter notebook notebooks/spotify.ipynb
```

### Building Tableau Dashboard

1. **Data Connection**
   - File → New Data Source
   - Select CSV: `data/processed/cleaned_dataset.csv`
   - Create new workbook

2. **Create Sheets**
   - Follow Page 1-5 specifications in guide
   - Drag dimensions to ROWS, measures to COLUMNS
   - Apply colors and adjust chart types

3. **Dashboard Assembly**
   - Create dashboard from sheets
   - Add filters for interactivity
   - Configure drill-down actions
   - Export as .twbx

---

## 📊 Key Insights

### What Makes Tracks Successful?

1. **Energy vs Streams**: Higher energy tracks tend to correlate with more streams
2. **Official Videos**: Tracks with official videos show significantly higher engagement
3. **Platform Preference**: Spotify dominates but YouTube shows high engagement metrics
4. **Artist Consistency**: Artists with consistent audio features maintain loyal audiences
5. **Danceability**: Danceable tracks (0.6+) attract more engagement on average

### Performance Tiers

- **Mega (500M+ streams)**: Top 5% of tracks, typically high energy
- **Platinum (100M-500M)**: Diverse features but high engagement
- **Gold (10M-100M)**: Wide variety of artists and styles
- **Silver (<10M)**: Emerging or niche content

---

## 🔗 File Descriptions

### SQL Queries (`sql/spotify_analysis.sql`)
- **Lines 1-200**: Basic EDA queries (queries 1-9)
- **Lines 200+**: Advanced analytics (queries 10-25)
- Each query is documented with comments

### Jupyter Notebook (`notebooks/spotify.ipynb`)
- Data loading and cleaning
- Exploratory data analysis
- Statistical summaries
- Visualization examples

### Dashboard Guides
- **TABLEAU_DASHBOARD_GUIDE.md**: Complete specifications for all 5 pages
- **ROWS_COLUMNS_SPECIFICATION.md**: Detailed drag-and-drop instructions
- **dashboard_config.json**: Technical configuration in JSON format

---

## 📈 Sample Queries

### Top 10 Artists by Total Streams (Basic)
```sql
SELECT 
    Artist,
    SUM(Stream) AS total_stream,
    COUNT(*) AS track_count,
    ROUND(AVG(Views), 2) AS avg_views
FROM spotify_data
GROUP BY Artist
ORDER BY total_stream DESC
LIMIT 10;
```

### Artist Performance with Percentiles (Advanced)
```sql
SELECT 
    Artist,
    SUM(Stream) AS total_stream,
    RANK() OVER (ORDER BY SUM(Stream) DESC) AS stream_rank,
    PERCENT_RANK() OVER (ORDER BY SUM(Stream) DESC) AS stream_percentile,
    NTILE(4) OVER (ORDER BY SUM(Stream) DESC) AS stream_quartile
FROM spotify_data
GROUP BY Artist
HAVING COUNT(*) >= 3
ORDER BY stream_rank;
```

### Track vs Artist Average Performance (Advanced)
```sql
WITH artist_stats AS (
    SELECT 
        Artist,
        AVG(Stream) AS artist_avg_stream,
        STDDEV(Stream) AS stream_stddev
    FROM spotify_data
    GROUP BY Artist
)
SELECT 
    t.Track,
    t.Artist,
    t.Stream,
    a.artist_avg_stream,
    ROUND(((t.Stream - a.artist_avg_stream) / a.artist_avg_stream) * 100, 2) AS percent_diff
FROM spotify_data t
JOIN artist_stats a ON t.Artist = a.Artist
ORDER BY t.Artist, percent_diff DESC;
```

---

## 🐛 Troubleshooting

### SQL Queries Not Running
- Ensure `spotify_data` table exists in your database
- Check data types: numeric fields should be INT, FLOAT, or DECIMAL
- Verify column names match exactly

### Tableau Connection Issues
- Confirm CSV file path is correct
- Check for special characters in file path
- Ensure data types are properly detected (numeric vs text)

### Dashboard Performance
- Limit queries to top 10-15 items when possible
- Use filters to reduce data volume
- Archive old dashboard versions

---

## 📝 Notes

- Dataset contains YouTube engagement metrics alongside Spotify streaming data
- Some tracks may have zero comments/likes if videos aren't public
- Audio features are on 0-1 scale (except Tempo in BPM and Loudness in dB)
- Queries assume SQL syntax compatible with MySQL/PostgreSQL

---

## 🎯 Future Enhancements

- [ ] Time-series analysis if release date data is added
- [ ] Prediction models for stream success
- [ ] Artist collaboration network analysis
- [ ] Genre-based clustering
- [ ] Real-time dashboard updates
- [ ] Mobile-friendly dashboard version

---

## 📞 Support

For issues or questions about:
- **SQL Queries**: Check `sql/spotify_analysis.sql` comments
- **Tableau Build**: See `dashboards/TABLEAU_DASHBOARD_GUIDE.md`
- **Data Processing**: Review `notebooks/spotify.ipynb`

---

## 📄 License

This project is for educational and analytical purposes.

---

## 👤 Author

Siddharth Srivastava
Created: January 2026

---

**Happy Analyzing! 🎵📊**