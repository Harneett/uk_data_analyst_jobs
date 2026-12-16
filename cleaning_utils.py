"""Shared cleaning and skills logic for the UK data analyst jobs project."""
import re
import pandas as pd

COURSE_TITLE   = r"no experience|placement programme|kickstart your"
COURSE_DESC    = r"self[- ]funded|fees? apply|course fee"
COURSE_COMPANY = r"ITOL Recruit"

RELEVANT_TITLE = r"data analyst|insights? analyst|business intelligence|\bbi analyst|reporting analyst|\bmi analyst"
EXCLUDE_TITLE  = r"coach|trainer|tutor|lecturer"

SKILLS = {
    "SQL":              r"\bsql\b",
    "Excel":            r"\bexcel\b",
    "Python":           r"\bpython\b",
    "Power BI":         r"power\s?bi",
    "Tableau":          r"\btableau\b",
    "Looker":           r"\blooker\b",
    "R":                r"\bR\b(?![&/])",
    "SAS":              r"\bsas\b",
    "VBA":              r"\bvba\b",
    "DAX":              r"\bdax\b",
    "Snowflake":        r"\bsnowflake\b",
    "Azure":            r"\bazure\b",
    "AWS":              r"\baws\b",
    "Google Analytics": r"google analytics",
    "Statistics":       r"statistic",
    "Machine learning": r"machine learning",
    "Dashboards":       r"dashboard",
    "Stakeholders":     r"stakeholder",
    "Communication":    r"communicat",
}


def is_course_ad(title, description, company):
    """True for training-course ads disguised as jobs."""
    return (title.str.contains(COURSE_TITLE, case=False, regex=True)
            | description.str.contains(COURSE_DESC, case=False, regex=True)
            | company.str.contains(COURSE_COMPANY, case=False, regex=True))


def is_relevant_role(title):
    """True for data analyst / BI / insight / reporting roles."""
    return (title.str.contains(RELEVANT_TITLE, case=False, regex=True)
            & ~title.str.contains(EXCLUDE_TITLE, case=False, regex=True))


def get_seniority(title):
    """Entry / Mid / Senior from job title keywords."""
    t = title.lower()
    if re.search(r"junior|graduate|entry|trainee|apprentice|assistant|intern", t):
        return "Entry level"
    if re.search(r"senior|\bsr\b|lead|principal|staff|head|manager|director", t):
        return "Senior"
    return "Mid level"


def extract_skills(df, id_col, text):
    """Return a long table (id, skill) with one row per skill found in each job."""
    rows = []
    for skill, pattern in SKILLS.items():
        found = text.str.contains(pattern, case=(skill == "R"), regex=True)
        for job_id in df.loc[found, id_col]:
            rows.append({id_col: job_id, "skill": skill})
    return pd.DataFrame(rows)

def drop_reposts(df, title_col, company_col, salary_cols):
    """Remove the same job posted several times: same title (any case), company and salary range."""
    key = df[title_col].str.lower().str.strip()
    out = (df.assign(_key=key)
             .drop_duplicates(subset=["_key", company_col] + salary_cols, keep="first")
             .drop(columns="_key"))
    print(f"Reposts removed: {len(df) - len(out)} ({len(df)} → {len(out)})")
    return out