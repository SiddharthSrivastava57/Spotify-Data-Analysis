# Tableau Dashboard - Detailed Rows & Columns Specification

## Page 1: Executive Overview

### 1.1 KPI Cards (4 Cards - No Rows/Columns)
```
Card 1 - Total Tracks
├─ Measure: COUNT(Track)

Card 2 - Total Streams
├─ Measure: SUM(Stream)

Card 3 - Unique Artists
├─ Measure: COUNT(DISTINCT Artist)

Card 4 - Avg Engagement Rate
├─ Measure: (SUM(Likes) + SUM(Comments)) / SUM(Views) * 100
```

### 1.2 Top 10 Artists by Streams (Horizontal Bar Chart)
```
ROWS:    Artist (Top 10)
COLUMNS: SUM(Stream)
COLOR:   SUM(Stream) [Gradient]
```

### 1.3 Stream Distribution by Album Type (Pie Chart)
```
No Rows/Columns structure for Pie Charts
ANGLE:   SUM(Stream)
COLOR:   Album_type
```

### 1.4 Stream Trends by Top Artists (Area Chart)
```
COLUMNS: Artist (Top 10 by SUM(Stream))
ROWS:    SUM(Stream)
COLOR:   Album_type
```

---

## Page 2: Audio Features Analysis

### 2.1 Energy vs Danceability Scatter (Scatter Plot)
```
COLUMNS: AVG(Energy)
ROWS:    AVG(Danceability)
SIZE:    SUM(Stream)
COLOR:   AVG(Valence)
DETAIL:  Artist, Track [Drag to Detail shelf]
TOOLTIP: Artist, Track, SUM(Stream)
```

### 2.2 Audio Features Heatmap
```
ROWS:    Artist (Dimension - Discrete, Top 15 by SUM(Stream))
COLUMNS: 
  ├─ Danceability (Dimension - Discrete/Attribute)
  ├─ Energy (Dimension - Discrete/Attribute)
  ├─ Valence (Dimension - Discrete/Attribute)
  ├─ Acousticness (Dimension - Discrete/Attribute)
  └─ Liveness (Dimension - Discrete/Attribute)
COLOR:   AVG(Feature Value) (Measure - Continuous) [Green gradient, low to high]
TEXT:    AVG(Feature Value) (Measure - Continuous) [Show value labels]
```

**Note:** Right-click each column field → Convert to Discrete if showing as continuous

### 2.3 Tempo vs Stream Count (Scatter with Trend Line)
```
COLUMNS: AVG(Tempo) (Measure - Continuous)
ROWS:    SUM(Stream) (Measure - Continuous)
COLOR:   AVG(Energy) (Measure - Continuous)
SIZE:    COUNT(Track) (Measure - Continuous)
DETAIL:  Artist, Track [Drag to Detail shelf]
TREND:   Linear trend line enabled
TOOLTIP: Artist, Track, SUM(Stream), AVG(Tempo)
```

### 2.4 Duration Impact on Streams (Box Plot)
```
COLUMNS: Duration_min [Create bins: 2-3, 3-4, 4-5, 5+]
ROWS:    SUM(Stream)
BOX:     SUM(Stream) by Duration bin
COLOR:   Duration bin
```

---

## Page 3: Engagement & Video Performance

### 3.1 Official Video Impact (Dual-Axis Bar Chart)
```
COLUMNS: official_video (TRUE, FALSE)
ROWS:    
  ├─ LEFT AXIS:  AVG(Views) [Blue bars]
  └─ RIGHT AXIS: AVG(Likes) [Green bars]
```

### 3.2 Licensed vs Unlicensed (Grouped Bar Chart)
```
COLUMNS: Licensed (TRUE, FALSE)
ROWS:    Multiple measures:
  ├─ AVG(Stream) [First bar]
  ├─ AVG(Likes) [Second bar]
  └─ AVG(Views) [Third bar]
COLOR:   Measure names (one color per metric)
```

### 3.3 Likes-to-Views Ratio Top 15 Artists (Horizontal Bar)
```
ROWS:    Artist (Top 15 by SUM(Stream))
COLUMNS: SUM(Likes) / SUM(Views) * 100 [Calculate field]
COLOR:   SUM(Likes) / SUM(Views) [Gradient: Red to Green]
```

### 3.4 Comments vs Streams (Scatter)
```
COLUMNS: SUM(Stream)
ROWS:    SUM(Comments)
SIZE:    SUM(Views)
COLOR:   Artist
DETAIL:  Track
TOOLTIP: Artist, Track, SUM(Stream), SUM(Comments), SUM(Views)
```

---

## Page 4: Platform Performance

### 4.1 Platform Distribution (Pie Chart)
```
No Rows/Columns structure
ANGLE:   COUNT(Track)
COLOR:   most_playedon
```

### 4.2 Stream Distribution by Album Type & Platform (Stacked Bar)
```
COLUMNS: Album_type
ROWS:    SUM(Stream)
COLOR:   most_playedon [Stack colors by platform]
```

### 4.3 Platform Performance Metrics (Table)
```
ROWS:    most_playedon
COLUMNS: 
  ├─ AVG(Stream)
  ├─ AVG(Views)
  ├─ AVG(Likes)
  ├─ AVG(Comments)
  └─ COUNT(Track)
```

---

## Page 5: Artist Deep Dive (Interactive)

### 5.1-5.3 KPI Cards (3 Cards - No Rows/Columns)
Filter by Selected Artist:
```
Card 1 - Total Streams
├─ Measure: SUM(Stream)

Card 2 - Total Tracks
├─ Measure: COUNT(Track)

Card 3 - Avg Engagement
├─ Measure: (SUM(Likes) + SUM(Comments)) / SUM(Views) * 100
```

### 5.4 Top Tracks by Selected Artist (Horizontal Bar)
```
ROWS:    Track (filtered by selected Artist, Top 10)
COLUMNS: SUM(Stream)
COLOR:   SUM(Stream) [Gradient]
FILTER:  Artist = [Parameter/Filter selection]
```

### 5.5 Audio Features Radar/Spider Chart
**Note: Tableau requires workaround - Use Polygon visualization or multiple line charts**

Option A - Polygon Chart (If available):
```
ROWS:    Feature names (Danceability, Energy, Valence, etc.)
COLUMNS: AVG(Feature) value
FILTER:  Artist = [Selected Artist]
```

Option B - Multiple Line Chart (Alternative):
```
COLUMNS: Feature name (Danceability, Energy, Valence, Acousticness, Instrumentalness, Liveness, Speechiness)
ROWS:    AVG(Feature value)
COLOR:   Feature name [One line per feature]
FILTER:  Artist = [Selected Artist]
```

---

## Drag & Drop Summary for Tableau

### When building each visualization:

**ROWS Shelf gets:**
- Categorical dimensions (Artist, Track, Album_type, most_playedon)
- Binned numerical fields (Duration bins, Tempo ranges)
- Aggregated measures going vertically

**COLUMNS Shelf gets:**
- Categorical dimensions (official_video, Licensed)
- Aggregated measures going horizontally
- Time periods (if applicable)

**DETAIL Shelf gets:**
- Additional dimensions you want in tooltips
- Breakdowns you don't want visible but want included

**COLOR Shelf gets:**
- Dimensions for categorical coloring
- Measures for gradient coloring
- Measures for intensity encoding

**SIZE Shelf gets:**
- Measures for encoding as bubble size
- Usually stream counts or view counts

**FILTERS/PARAMETERS:**
- Artist (dropdown on Page 5)
- Album_type (optional, all pages)
- most_playedon (optional, all pages)

---

## Quick Tableau Steps

1. Drag dimension to ROWS
2. Drag measure to COLUMNS
3. Adjust chart type based on dimension/measure combination
4. Add color by dragging dimension/measure to COLOR
5. Add size by dragging measure to SIZE
6. Right-click axis to sort, format, or create bins

