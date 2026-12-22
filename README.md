# Netflix Content Analysis

An exploratory data analysis of the Netflix Movies and TV Shows dataset (8,807 titles) using Python. The project cleans the raw data, fixes data-entry errors, and answers questions about catalogue composition, growth, countries, genres, duration and ratings.

**Status:** Python analysis complete. SQL analysis and an interactive dashboard are planned next (see Roadmap).

## Dataset

- **Source:** Netflix Movies and TV Shows dataset on Kaggle (public, a snapshot of the catalogue).
- **Size:** 8,807 rows and 12 columns: `show_id`, `type`, `title`, `director`, `cast`, `country`, `date_added`, `release_year`, `rating`, `duration`, `listed_in` (genres) and `description`.
- **Note:** this is a public dataset, not Netflix internal data, and the most recent additions are from 2021, so 2021 is a partial year.

## Tools

Python (pandas, NumPy, Matplotlib, Seaborn) in Google Colab / Jupyter.
MySQL , Tableau


## Business questions

1. Does the catalogue have more movies or TV shows?
2. How did content additions change over time?
3. Which countries contribute the most titles, and what is India's share?
4. Which genres are most common?
5. How long are movies, and how many seasons do TV shows usually have?
6. Which maturity ratings dominate?

## Data cleaning

| Issue found | Action |
|---|---|
| 0 duplicate rows and 0 duplicate `show_id` values | No rows removed |
| 3 rows had the movie length (for example "74 min") entered in the `rating` column and `duration` empty | Moved the value to `duration` and set the rating as missing |
| `director` (2,634), `cast` (825) and `country` (831) missing | Filled with "Unknown" instead of guessing |
| `rating` missing in 4 rows (7 after the fix above), plus "NR", "UR" and "Not Rated" labels meaning the same thing | Merged into one "Unrated" category (90 titles) |
| Stray leading or trailing commas in `country` | Stripped; any empty value set to "Unknown" |
| `date_added` stored as text | Converted to a real date; 10 rows have no date and were left empty |
| `duration` mixes minutes and seasons | Split into `duration_minutes` (movies) and `seasons` (TV shows) |
| Extra columns | Added `year_added`, `month_added` and `content_age` (2021 minus release year) |
| Several countries and genres in one cell | Split into separate rows before counting, so each country and genre is counted correctly |

Cleaned data: `Dataset/netflix_cleaned.csv`

## Key findings

- **Movies dominate the catalogue.** Movies make up 69.6% of titles (6,131) and TV shows 30.4% (2,676).
- **Rapid growth, then a plateau.** Titles added per year rose from 82 in 2015 to a peak of 2,016 in 2019. Between 2016 and 2019 alone, about 60% of the catalogue (5,282 titles) was added. Additions were lower in 2020 (1,879) and in the partial year 2021 (1,498).
- **The United States leads, with India second.** The US appears in 3,690 titles (about 46% of titles with a listed country), followed by India (1,046), the United Kingdom (806), Canada (445) and France (393). 122 countries are represented.
- **Genres:** International Movies (2,752), Dramas (2,427) and Comedies (1,674) lead among movies. For TV, International TV Shows (1,351) and TV Dramas (763) lead.
- **Movie length:** the average movie runs about 100 minutes (median 98), with a range of 3 to 312 minutes.
- **TV shows are mostly short-run:** 67% have a single season, and only a handful go past 10.
- **Ratings skew mature:** TV-MA (36.4%) and TV-14 (24.5%) are the most common, and TV-MA, R and NC-17 together account for 45.5% of titles.
- **The catalogue is recent:** 70.6% of titles were released in 2015 or later, and the median title is 4 years old at the 2021 reference date.

## Visualizations

![Movies vs TV Shows](Visualizations/content_distribution.png)
![Titles added per year](Visualizations/titles_added_per_year.png)
![Top countries](Visualizations/country_analysis.png)
![Top genres](Visualizations/genre_analysis.png)
![Movie duration](Visualizations/movie_duration.png)
![Ratings](Visualizations/ratings.png)

## Repository structure

```
Netflix-Content-Analysis/
├── Dataset/
│   ├── netflix_titles.csv        (original)
│   └── netflix_cleaned.csv       (cleaned)
├── Python/
│   └── Netflix_analysis.ipynb
├── Visualizations/
│   └── (PNG charts)
├── SQL/                          (planned)
└── README.md
```

## How to run

1. Download `netflix_titles.csv` from `Dataset/`.
2. Open `Python/Netflix_analysis.ipynb` in Google Colab or Jupyter.
3. Upload the CSV and run the cells from top to bottom.

## Limitations

- The dataset is a snapshot and does not show viewership, popularity or revenue, so the findings describe the catalogue, not audience behaviour.
- A title can list several countries or genres, so country and genre counts add up to more than the number of titles.
- The 10 titles without an added date were excluded from the year analysis.
- One title ("Consequences", 2014, Turkey) appears twice under different `show_id` values. It was kept, since the source treats them as separate records.
- 170 movies run under 40 minutes (short films), and 14 titles have an added date earlier than their release year. Both were left as they are in the source.

## SQL analysis

12 business queries in `SQL/business_analysis.sql` (MySQL 8), using SELECT, GROUP BY, CASE WHEN, JOINs, CTEs and window functions. Country and genre sit in separate tables because a title can have several of each.

![Top countries](SQL/SQL_q3_countries.png)
![Catalogue growth](SQL/SQL_q8_growth.png)
![Top genres](SQL/SQL_q9_genres.png)

- The United States has 2,752 movies and 938 TV shows; India has 962 movies and 84 TV shows.
- Movies of 90-119 minutes are the largest group (3,092).
- India's busiest year for additions was 2018 (349 titles).

## Dashboard

[View the interactive Tableau dashboard](https://public.tableau.com/views/NetflixContentAnalyses/Overview?:language=en-US&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link)

![Overview](Dashboard/netflix_dashboard_overview.png)
![Content Intelligence](Dashboard/netflix_dashboard_intelligence.png)

## Author

Kajal Singh | [LinkedIn](https://www.linkedin.com/in/kajal-singh-111a06220/)