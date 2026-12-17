# What Does the UK Job Market Want From a Data Analyst?

An end-to-end analysis of **live UK data analyst job ads**, collected from two job-board APIs, cleaned in Python, analysed in PostgreSQL and presented in a three-page Power BI dashboard.

**Business question:** *Which skills do UK employers ask for, what are they worth, where are the jobs, and how hard is it to get in?*

![Skills page](images/dashboard_skills.png)

---

## Key findings

1. **The typical data analyst job = SQL + Power BI + dashboards + stakeholder skills.**
   Of 135 real job ads with full descriptions, **76% mention stakeholders, 66% SQL, 64% communication and 63% Power BI**. Excel appears in 47% and Python in 32%.

2. **Soft skills are asked for as often as technical ones.**
   "Stakeholders" is the single most common requirement, ahead of every tool.

3. **Python and statistics go with higher pay.**
   Against an overall median of **£45,000**, jobs mentioning statistics pay **+£5,000** and Python **+£3,250**. Comparing **mid-level jobs only** (so seniority is held constant), jobs mentioning Python have a median of **£47,500 vs £42,500** without, a **£5,000 gap**. *(23 vs 45 salaries, so indicative, not conclusive; other factors such as industry or location may contribute.)*

4. **Power BI is asked for about 5x more often than Tableau** (63% vs 13%) in the UK.

5. **Entry-level jobs are scarce and heavily oversubscribed.**
   Only **6% of jobs are entry level**, and they attract a median of **~300 applications each, about 7.5x more than senior roles (40)**. *(Entry-level applications are based on only 3 Reed jobs, so treat the exact figure as indicative.)*

6. **64% of jobs are in London or advertised UK-wide / remote**, and these pay the most (medians **£65,000** and **£71,500**). Most other regions have 6% of jobs or fewer, with medians of roughly £35,000–£48,000.

7. **60% of "data analyst" listings on Reed were not jobs.**
   228 of 378 relevant listings were the **same paid training course, reposted by one provider**.

![Market page](images/dashboard_market.png)
![Getting in page](images/dashboard_getting_in.png)

---

## What this means for someone entering the field
- **Learn the core stack first:** SQL, Power BI (including DAX) and Excel cover most ads.
- **Practise explaining your work:** stakeholder and communication skills appear in about two-thirds of ads.
- **Python and statistics are the step up** to higher-paying analytical roles.
- **Expect heavy competition at entry level**, so a portfolio of real projects helps you stand out.
- **Be wary of "trainee data analyst" ads** that require you to pay for a course.

---

## Data

| Source | What it provides | Snapshot | Used for |
|---|---|---|---|
| **Adzuna API** | Job ads with region, salary, contract info. Descriptions are **500-character previews only**. | 27 Nov 2026 | Regions, seniority mix, salary by seniority |
| **Reed.co.uk API** | **Full job descriptions**, stated salary type (annual / daily / hourly), number of applications | 5 Dec 2026 | Skills, salary by skill, competition |

### Why two sources?
I started with Adzuna, but every description was capped at **500 characters**, which usually cut off the requirements section. Skills were badly undercounted (SQL appeared in just **13%** of ads). Reed's job-details endpoint returns full descriptions (median ~2,600 characters), and SQL then appeared in **66%** of ads. Adzuna is kept for what it does well: regions and seniority.

| | Adzuna (previews) | Reed (full text) |
|---|---|---|
| Median description length | 500 chars | ~2,600 chars |
| Skills found per job | < 1 | 4.9 |
| Jobs mentioning SQL | 13% | 66% |

---

## Data cleaning

**Adzuna:** 1,055 listings → remove 36 training-course ads → remove 454 non-data-analyst roles → 565 → remove 22 reposts → **543 jobs**

**Reed:** 2,395 unique listings → keep 378 data analyst / BI / insight / reporting / MI analyst titles → remove **228 training-course ads (60%)** → 150 → remove 15 reposts → **135 jobs**

**Decisions and why:**
- **Training-course ads removed.** Detected by title ("no experience needed", "placement programme"), description ("self-funded", "fees apply") and provider name. The description rule alone caught only 111 of the 228 course ads, so the provider rule was essential.
- **Only data analyst roles kept.** "Analyst" covers many professions (business, fraud, security analyst…), so only titles containing *data analyst*, or *BI / insight / reporting / MI analyst*, were kept.
- **Reposts removed.** The same job is often posted many times. In one region a single £26,000 job appeared six times, dragging the East Midlands median down by almost **£9,000**. After removing reposts, skill rankings were unchanged and every skill percentage moved by 2 points or less (**sensitivity check**).
- **Seniority** was derived from title keywords (Entry: junior, graduate, trainee, apprentice, assistant, intern; Senior: senior, lead, principal, staff, head, manager, director; otherwise Mid).
- **Salaries:**
  - Adzuna: only **employer-stated** salaries were used (58% were Adzuna's own estimates and were excluded); values under £15k or over £150k were excluded (broken values or contractor day rates converted to yearly figures, e.g. £126,360 = £486/day × 260).
  - Reed: only salaries stated **per annum** were used for salary analysis; day and hourly rates were excluded.
  - Medians are used throughout, not averages, so a few very high salaries don't distort results.
- **Skills** were extracted with regular expressions (e.g. whole-word `SQL`, `Power ?BI`). The single-letter pattern for **R** was checked manually and matches were genuine (e.g. "Python or R").

---

## Approach & tools

| Stage | Tools | Files |
|---|---|---|
| Collect | Python, `requests`, Adzuna & Reed APIs (keys stored in `.env`, never committed), paginated and resumable collection | `01_adzuna_collect.ipynb`, `03_reed_collect.ipynb` |
| Clean | pandas, regex, shared functions (`cleaning_utils.py`) | `02_adzuna_explore.ipynb`, `04_reed_clean_skills.ipynb` |
| Store | PostgreSQL: 3 tables with primary and foreign keys, loaded from Python (SQLAlchemy) | `05_load_to_postgres.ipynb`, `sql/01_create_tables.sql` |
| Analyse | SQL: JOINs, a self-join (skill pairs), a LEFT JOIN anti-join (with/without Python), CTEs, window functions, `PERCENTILE_CONT` medians, `HAVING` | `sql/02_analysis.sql` |
| Visualise | Power BI: 3-table data model, DAX measures (`CALCULATE`, `REMOVEFILTERS`, `ALLSELECTED`, `CROSSFILTER`, `VAR`/`IF`), calculated columns, conditional formatting; every key figure validated against SQL on a hidden validation page | `uk_data_analyst_jobs.pbix`, `uk_data_analyst_jobs_dashboard.pdf` |

---

## Limitations
- **Snapshots, not trends.** Data reflects job ads live on 27 Nov 2026 (Adzuna) and 5 Dec 2026 (Reed).
- **Sample sizes.** 135 Reed jobs is enough to rank skills (roughly ±8 percentage points), but subgroups are small: only **3 entry-level** Reed jobs, and skill-salary comparisons are shown only where a skill has **10+ salaries**.
- **Correlation, not causation.** Skills linked to higher pay are not proven to *cause* higher pay.
- **Seniority from titles.** A job titled just "Data Analyst" could be any level; it is classed as Mid.
- **Reposts across different advertisers** (same job, different company name) are not detected.
- **Adzuna salaries** can't reliably separate contractor day rates from salaries under £150k.
- **Skill mentions ≠ requirements.** Many ads list Python or R as "a bonus" rather than essential; essential vs desirable is not distinguished.
- **Regional medians** may partly reflect differences in seniority mix between regions.

## Possible next steps
- Collect weekly snapshots to track demand over time and grow the sample.
- Separate **essential** from **desirable** skills.
- Use postcodes to map Reed jobs to regions.

---

## Use of AI
I used an AI assistant (Claude) as a guide while building this project. It helped me plan the steps, debug code, draft this README and sense-check the analysis. I ran every step myself, made the analysis decisions, and checked every key figure across Python, SQL and Power BI.

---

## How to run
1. Install the libraries:
   ```
   pip install -r requirements.txt
   ```
2. Create a `.env` file (see `.env.example`) with your own free Adzuna and Reed API keys and your PostgreSQL password.
3. Run the notebooks in order (`01` → `05`). Notebooks `01` and `03` call the APIs and will collect a **new** snapshot.
4. Create the database `uk_jobs` and run `sql/01_create_tables.sql` before notebook `05`.
5. Run the queries in `sql/02_analysis.sql`, and open `uk_data_analyst_jobs.pbix` in Power BI Desktop (or view the PDF).
