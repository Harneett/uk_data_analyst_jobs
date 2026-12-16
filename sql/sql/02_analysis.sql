-- =========================================================
-- UK Data Analyst Job Market – Analysis Queries
-- Database: uk_jobs | Tables: adzuna_jobs, reed_jobs, reed_job_skills
-- =========================================================


-- Q1: Share of Reed jobs mentioning each skill
SELECT
    skill,
    COUNT(*) AS jobs,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM reed_jobs), 1) AS pct_of_jobs
FROM reed_job_skills
GROUP BY skill
ORDER BY jobs DESC;


-- Q2: Median salary of jobs mentioning each skill vs the overall median
WITH overall AS (
    SELECT PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY salary_mid) AS med
    FROM reed_jobs
    WHERE salary_mid IS NOT NULL
)
SELECT
    s.skill,
    COUNT(*) AS jobs_with_salary,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY j.salary_mid)::numeric, 0) AS median_salary,
    ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY j.salary_mid) - MAX(o.med))::numeric, 0) AS vs_overall
FROM reed_job_skills s
JOIN reed_jobs j ON s.job_id = j.job_id
CROSS JOIN overall o
WHERE j.salary_mid IS NOT NULL
GROUP BY s.skill
HAVING COUNT(*) >= 10
ORDER BY median_salary DESC;


-- Q3: Most common skill pairs within the same job (self-join)
SELECT
    a.skill AS skill_1,
    b.skill AS skill_2,
    COUNT(*) AS jobs
FROM reed_job_skills a
JOIN reed_job_skills b
  ON a.job_id = b.job_id        -- same job
 AND a.skill < b.skill          -- different skills, each pair counted once
GROUP BY a.skill, b.skill
ORDER BY jobs DESC
LIMIT 10;


-- Q4: Jobs with vs without Python – salary and seniority mix (LEFT JOIN anti-join)
WITH py AS (
    SELECT job_id FROM reed_job_skills WHERE skill = 'Python'
)
SELECT
    CASE WHEN py.job_id IS NULL THEN 'Without Python' ELSE 'With Python' END AS job_group,
    COUNT(*) AS jobs,
    COUNT(j.salary_mid) AS jobs_with_salary,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY j.salary_mid)::numeric, 0) AS median_salary,
    ROUND(100.0 * AVG(CASE WHEN j.seniority = 'Senior' THEN 1 ELSE 0 END), 1) AS pct_senior
FROM reed_jobs j
LEFT JOIN py ON j.job_id = py.job_id
GROUP BY job_group;


-- Q4b: Same as Q4, mid-level jobs only (controls for seniority)
WITH py AS (
    SELECT job_id FROM reed_job_skills WHERE skill = 'Python'
)
SELECT
    CASE WHEN py.job_id IS NULL THEN 'Without Python' ELSE 'With Python' END AS job_group,
    COUNT(*) AS jobs,
    COUNT(j.salary_mid) AS jobs_with_salary,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY j.salary_mid)::numeric, 0) AS median_salary
FROM reed_jobs j
LEFT JOIN py ON j.job_id = py.job_id
WHERE j.seniority = 'Mid level'
GROUP BY job_group;


-- Q5: Applications per job by seniority and salary type
SELECT
    seniority,
    salary_type,
    COUNT(*) AS jobs,
    ROUND(AVG(applications)) AS avg_applications,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY applications) AS median_applications
FROM reed_jobs
GROUP BY seniority, salary_type
ORDER BY seniority, salary_type;


-- Q6: Jobs and median salary by region (Adzuna)
SELECT
    region,
    COUNT(*) AS jobs,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_jobs,
    COUNT(salary_mid) AS salaries,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY salary_mid)::numeric, 0) AS median_salary
FROM adzuna_jobs
GROUP BY region
ORDER BY jobs DESC;


-- Q6b: Check – East Midlands salaries (found reposted jobs)
SELECT title, seniority, contract_time, salary_mid
FROM adzuna_jobs
WHERE region = 'East Midlands' AND salary_mid IS NOT NULL
ORDER BY salary_mid;


-- Q7a: Total listings vs distinct jobs (same title + company + salary = same job)
SELECT 'adzuna' AS source,
       COUNT(*) AS listings,
       (SELECT COUNT(*) FROM (
            SELECT DISTINCT LOWER(title), company, salary_min, salary_max
            FROM adzuna_jobs) t) AS distinct_jobs
FROM adzuna_jobs
UNION ALL
SELECT 'reed',
       COUNT(*),
       (SELECT COUNT(*) FROM (
            SELECT DISTINCT LOWER(title), company, salary_min_year, salary_max_year
            FROM reed_jobs) t)
FROM reed_jobs;


-- Q7b: Most-reposted jobs (Adzuna)
SELECT title, company, salary_min, salary_max,
       COUNT(*) AS copies,
       STRING_AGG(DISTINCT region, ', ') AS regions
FROM adzuna_jobs
GROUP BY title, company, salary_min, salary_max
HAVING COUNT(*) > 1
ORDER BY copies DESC
LIMIT 15;