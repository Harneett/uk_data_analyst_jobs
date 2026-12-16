CREATE TABLE adzuna_jobs (
    job_id              BIGINT PRIMARY KEY,
    title               TEXT,
    company             TEXT,
    location            TEXT,
    region              TEXT,
    category            TEXT,
    salary_min          NUMERIC,
    salary_max          NUMERIC,
    salary_is_predicted INTEGER,
    contract_type       TEXT,
    contract_time       TEXT,
    created             DATE,
    seniority           TEXT,
    salary_mid          NUMERIC
);

CREATE TABLE reed_jobs (
    job_id          BIGINT PRIMARY KEY,
    title           TEXT,
    company         TEXT,
    location        TEXT,
    salary_type     TEXT,
    salary_min_year NUMERIC,
    salary_max_year NUMERIC,
    contract_type   TEXT,
    full_time       BOOLEAN,
    date_posted     DATE,
    applications    INTEGER,
    description     TEXT,
    seniority       TEXT,
    salary_mid      NUMERIC
);

CREATE TABLE reed_job_skills (
    job_id BIGINT REFERENCES reed_jobs(job_id),   -- foreign key
    skill  TEXT,
    PRIMARY KEY (job_id, skill)                   -- composite primary key
);