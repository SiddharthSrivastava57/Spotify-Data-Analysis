# Spotify Data Analysis - Tableau Dashboard Guide

## Overview
This guide helps you build a professional Tableau dashboard for your Spotify data analysis using the cleaned_dataset.csv file.

## Data Source Setup
1. Open Tableau Desktop/Public
2. Click **New Data Source**
3. Select **Text File** and choose: `/data/processed/cleaned_dataset.csv`
4. Review the data types (ensure numeric fields are recognized correctly)
5. Create a new workbook

---

## Dashboard Pages & Visualizations

### Page 1: Executive Overview
**Purpose**: High-level KPIs and trends

#### 1.1 KPI Cards (Top Row)
- **Total Tracks**: `COUNT(Track)`
- **Total Streams**: `SUM(Stream)` (formatted in millions)
- **Unique Artists**: `COUNT(DISTINCT Artist)`
- **Avg. Engagement Rate**: `(SUM(Likes) + SUM(Comments)) / SUM(Views)`

#### 1.2 Top 10 Artists by Stream Count
- **Chart Type**: Horizontal Bar Chart
- **Dimensions**: Artist
- **Measure**: SUM(Stream)
- **Sort**: Descending by Stream
- **Limit**: Top 10

#### 1.3 Stream Distribution by Album Type
- **Chart Type**: Pie Chart
- **Dimensions**: Album_type
- **Measure**: SUM(Stream)
- **Show percentages**

#### 1.4 Stream Trends Over Analysis Period
- **Chart Type**: Area Chart
- **Dimensions**: Track (or Artist as detail)
- **Measure**: SUM(Stream)
- **Add trend line if possible**

---

### Page 2: Audio Features Analysis
**Purpose**: Understand track characteristics vs. performance

#### 2.1 Energy vs. Danceability Scatter Plot
- **Chart Type**: Scatter Plot
- **X-axis**: AVG(Energy)
- **Y-axis**: AVG(Danceability)
- **Size**: SUM(Stream)
- **Color**: AVG(Valence)
- **Detail**: Artist, Track

#### 2.2 Audio Features Heatmap
- **Chart Type**: Heatmap
- **Rows**: Artist (Top 15 by Stream)
- **Columns**: Danceability, Energy, Valence, Acousticness
- **Color intensity**: Average feature values

#### 2.3 Tempo vs. Stream Count
- **Chart Type**: Scatter Plot with Trend Line
- **X-axis**: AVG(Tempo)
- **Y-axis**: SUM(Stream)
- **Color**: AVG(Energy)
- **Insight**: Determine if faster/slower songs trend higher

#### 2.4 Duration Impact on Streams
- **Chart Type**: Box Plot
- **Y-axis**: SUM(Stream)
- **X-axis**: Duration bins (2-3 min, 3-4 min, 4-5 min, 5+ min)

---

### Page 3: Engagement & Video Performance
**Purpose**: Analyze viewer interactions and video impact

#### 3.1 Official Video Impact
- **Chart Type**: Bar Chart
- **X-axis**: official_video (Yes/No)
- **Measures**: 
  - AVG(Views) (left axis)
  - AVG(Likes) (right axis)
- **Show both as separate bars**

#### 3.2 Licensed vs. Unlicensed Comparison
- **Chart Type**: Side-by-Side Bar Chart
- **X-axis**: Licensed (Yes/No)
- **Measures**: AVG(Stream), AVG(Likes), AVG(Views)

#### 3.3 Likes to Views Ratio by Artist
- **Chart Type**: Horizontal Bar Chart
- **Dimensions**: Artist (Top 15)
- **Measure**: `SUM(Likes) / SUM(Views)` (as percentage)
- **Color**: Engagement quality

#### 3.4 Comments vs. Stream Count
- **Chart Type**: Scatter Plot
- **X-axis**: SUM(Stream)
- **Y-axis**: SUM(Comments)
- **Size**: SUM(Views)
- **Detail**: Artist, Track

---

### Page 4: Platform Performance
**Purpose**: Analyze streaming platform distribution

#### 4.1 Most Played Platform Distribution
- **Chart Type**: Pie/Donut Chart
- **Dimensions**: most_playedon
- **Measure**: COUNT(Track)
- **Show percentages**

#### 4.2 Platform Distribution by Stream Count
- **Chart Type**: Stacked Bar Chart
- **X-axis**: Album_type
- **Y-axis**: SUM(Stream)
- **Color**: most_playedon
- **Insight**: Which platforms dominate each album type

#### 4.3 Platform Engagement Metrics
- **Chart Type**: Table
- **Rows**: most_playedon
- **Columns**:
  - AVG(Stream)
  - AVG(Views)
  - AVG(Likes)
  - AVG(Comments)
  - AVG(Duration_min)

---

### Page 5: Artist Deep Dive (Interactive)
**Purpose**: Allow users to explore individual artist performance

#### 5.1 Artist Selection Filter
- **Filter Type**: Dropdown on Artist name
- **Applies to all visuals below**

#### 5.2 Artist KPIs
- Total Streams
- Total Tracks
- Avg. Stream per Track
- Avg. Energy
- Official Video Rate: `COUNT(official_video = TRUE) / COUNT(Track)`

#### 5.3 Top Tracks by Artist
- **Chart Type**: Horizontal Bar Chart
- **Dimensions**: Track
- **Measure**: SUM(Stream)
- **Filter**: Selected Artist

#### 5.4 Audio Feature Radar/Spider Chart
- **Dimensions**: Danceability, Energy, Valence, Acousticness, Instrumentalness, Liveness, Speechiness
- **Filter**: Selected Artist
- **Shows average values**

#### 5.5 Track Performance Timeline
- **Chart Type**: Line Chart
- **X-axis**: Track (ordered by release/appearance)
- **Y-axis**: SUM(Stream), SUM(Views), SUM(Likes)
- **Filter**: Selected Artist

---

## Implementation Steps

### Step 1: Data Preparation
1. Import cleaned_dataset.csv into Tableau
2. Verify all data types are correct:
   - Numeric: Danceability, Energy, Loudness, Speechiness, Acousticness, Instrumentalness, Liveness, Valence, Tempo, Duration_min, Views, Likes, Comments, Stream
   - Text: Artist, Track, Album, Album_type, Channel, Title, Licensed, official_video, most_playedon
3. Create calculated fields as needed

### Step 2: Create Calculated Fields
```
-- Engagement Rate (as percentage)
(SUM(Likes) + SUM(Comments)) / SUM(Views) * 100

-- Likes to Views Ratio
SUM(Likes) / SUM(Views) * 100

-- Stream Popularity Score (normalized)
(SUM(Stream) - MIN(SUM(Stream))) / (MAX(SUM(Stream)) - MIN(SUM(Stream)))

-- Video ROI (Views per Like)
SUM(Views) / SUM(Likes)
```

### Step 3: Build Dashboard
1. Create each sheet as described above
2. Use consistent color scheme (Spotify green: #1DB954)
3. Add filters for interactivity
4. Arrange on dashboard with clear hierarchy
5. Add titles and descriptions

### Step 4: Dashboard Polish
- Use Spotify color palette (Dark background with green accents)
- Add parameters for date ranges if applicable
- Include action filters for cross-sheet interaction
- Create hover-over tooltips with useful insights
- Add a legend explaining color coding

---

## Design Tips

1. **Color Scheme**: Use Spotify's official colors
   - Primary: #1DB954 (Green)
   - Secondary: #191414 (Dark)
   - Text: #FFFFFF (White)

2. **Typography**: Use clear, readable fonts (sans-serif)

3. **Layout**: 
   - Dashboard width: 1920px
   - Use 60/40 rule for visuals vs. white space

4. **Interactivity**:
   - Add artist filter to explore individual performance
   - Use parameters for threshold comparisons
   - Enable drill-down from summary to detail

5. **Performance**:
   - Limit charts showing more than 20 items
   - Use data aggregation for large datasets
   - Index frequently filtered columns

---

## Key Insights to Highlight

- Which audio features correlate with stream success?
- Impact of official videos on engagement
- Platform distribution and preferences
- Top-performing artists and tracks
- Engagement quality (likes/comments per view)
- Duration vs. stream count relationship

---

## Next Steps

1. Connect to your data source
2. Start with Page 1 (Executive Overview)
3. Build incrementally, testing filters as you go
4. Create interactions between sheets
5. Export as .twbx file when complete
6. Consider publishing to Tableau Public for sharing

