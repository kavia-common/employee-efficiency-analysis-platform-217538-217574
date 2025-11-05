-- Employee Efficiency Analysis Platform - PostgreSQL Initialization Script
-- This script creates core tables, constraints, and indexes needed by the backend
-- It is idempotent and safe to run multiple times.

-- Ensure we are in the public schema
SET search_path TO public;

-- Table: employees
CREATE TABLE IF NOT EXISTS employees (
    employee_id         BIGSERIAL PRIMARY KEY,
    employee_code       VARCHAR(64) UNIQUE,
    full_name           VARCHAR(255) NOT NULL,
    department          VARCHAR(120) NOT NULL,
    role_title          VARCHAR(160),
    experience_years    NUMERIC(5,2) CHECK (experience_years >= 0),
    work_mode           VARCHAR(32) NOT NULL, -- e.g., Remote, Hybrid, Onsite
    hire_date           DATE,
    is_active           BOOLEAN DEFAULT TRUE,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Table: raw_uploads (track uploaded datasets/files)
CREATE TABLE IF NOT EXISTS raw_uploads (
    upload_id           BIGSERIAL PRIMARY KEY,
    source_name         VARCHAR(255), -- file name or source tag
    uploader            VARCHAR(120),
    rows_ingested       INTEGER,
    status              VARCHAR(32) DEFAULT 'completed', -- completed, failed, partial
    notes               TEXT,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Table: performance_metrics (raw/cleaned row-level metrics per employee per period)
CREATE TABLE IF NOT EXISTS performance_metrics (
    metric_id           BIGSERIAL PRIMARY KEY,
    employee_id         BIGINT NOT NULL REFERENCES employees(employee_id) ON DELETE CASCADE,
    period_start        DATE NOT NULL,
    period_end          DATE NOT NULL,
    tasks_completed     INTEGER CHECK (tasks_completed >= 0),
    hours_worked        NUMERIC(10,2) CHECK (hours_worked >= 0),
    efficiency_score    NUMERIC(6,3) CHECK (efficiency_score >= 0),
    quality_score       NUMERIC(6,3) CHECK (quality_score >= 0),
    absenteeism_days    NUMERIC(6,2) CHECK (absenteeism_days >= 0),
    work_mode           VARCHAR(32), -- captured per period; may differ from profile
    upload_id           BIGINT REFERENCES raw_uploads(upload_id) ON DELETE SET NULL,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_period_valid CHECK (period_end >= period_start)
);

-- Table: analysis_runs (record distinct analysis executions)
CREATE TABLE IF NOT EXISTS analysis_runs (
    run_id              BIGSERIAL PRIMARY KEY,
    run_type            VARCHAR(64) NOT NULL, -- eda, anova, regression, random_forest, kmeans
    parameters_json     JSONB,               -- hyperparams, filters
    status              VARCHAR(32) DEFAULT 'completed',
    started_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    finished_at         TIMESTAMPTZ
);

-- Table: anova_results (ANOVA computations grouped by department/work_mode/etc.)
CREATE TABLE IF NOT EXISTS anova_results (
    anova_id            BIGSERIAL PRIMARY KEY,
    run_id              BIGINT NOT NULL REFERENCES analysis_runs(run_id) ON DELETE CASCADE,
    factor              VARCHAR(64) NOT NULL,     -- e.g., department, work_mode
    dependent_var       VARCHAR(64) NOT NULL,     -- e.g., efficiency_score
    f_stat              NUMERIC(12,6),
    p_value             NUMERIC(12,8),
    group_summary       JSONB,                    -- means, variances per group
    created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Table: model_runs (stores model metadata and metrics)
CREATE TABLE IF NOT EXISTS model_runs (
    model_id            BIGSERIAL PRIMARY KEY,
    run_id              BIGINT REFERENCES analysis_runs(run_id) ON DELETE SET NULL,
    model_type          VARCHAR(64) NOT NULL,    -- linear_regression, random_forest
    target_var          VARCHAR(64) NOT NULL,    -- efficiency_score
    feature_list        TEXT[] NOT NULL,
    train_metrics       JSONB,                   -- r2, rmse, etc.
    valid_metrics       JSONB,
    artifact_path       TEXT,                    -- optional serialized model location
    created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Table: predictions (per-employee predictions from a model)
CREATE TABLE IF NOT EXISTS predictions (
    prediction_id       BIGSERIAL PRIMARY KEY,
    model_id            BIGINT NOT NULL REFERENCES model_runs(model_id) ON DELETE CASCADE,
    employee_id         BIGINT REFERENCES employees(employee_id) ON DELETE SET NULL,
    prediction_value    NUMERIC(12,6),
    actual_value        NUMERIC(12,6),
    input_features      JSONB,
    predicted_at        TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Table: clustering_runs (KMeans metadata)
CREATE TABLE IF NOT EXISTS clustering_runs (
    cluster_run_id      BIGSERIAL PRIMARY KEY,
    run_id              BIGINT REFERENCES analysis_runs(run_id) ON DELETE SET NULL,
    algorithm           VARCHAR(64) NOT NULL DEFAULT 'kmeans',
    n_clusters          INTEGER NOT NULL CHECK (n_clusters > 0),
    feature_list        TEXT[] NOT NULL,
    inertia             NUMERIC(18,6),
    silhouette_score    NUMERIC(12,6),
    created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Table: cluster_assignments (cluster labels for employees)
CREATE TABLE IF NOT EXISTS cluster_assignments (
    assign_id           BIGSERIAL PRIMARY KEY,
    cluster_run_id      BIGINT NOT NULL REFERENCES clustering_runs(cluster_run_id) ON DELETE CASCADE,
    employee_id         BIGINT REFERENCES employees(employee_id) ON DELETE SET NULL,
    cluster_label       INTEGER NOT NULL,
    centroid_distance   NUMERIC(18,8),
    assigned_at         TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (cluster_run_id, employee_id)
);

-- Table: user_filters (saved filter presets for dashboard queries)
CREATE TABLE IF NOT EXISTS user_filters (
    filter_id           BIGSERIAL PRIMARY KEY,
    filter_name         VARCHAR(120) NOT NULL,
    created_by          VARCHAR(120),
    filters_json        JSONB NOT NULL, -- {department:[], experience:[min,max], work_mode:[]}
    created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Useful indexes
CREATE INDEX IF NOT EXISTS idx_employees_department ON employees(department);
CREATE INDEX IF NOT EXISTS idx_employees_work_mode ON employees(work_mode);
CREATE INDEX IF NOT EXISTS idx_perf_emp_period ON performance_metrics(employee_id, period_start, period_end);
CREATE INDEX IF NOT EXISTS idx_perf_work_mode ON performance_metrics(work_mode);
CREATE INDEX IF NOT EXISTS idx_predictions_model_emp ON predictions(model_id, employee_id);
CREATE INDEX IF NOT EXISTS idx_cluster_assignments_run_emp ON cluster_assignments(cluster_run_id, employee_id);
CREATE INDEX IF NOT EXISTS idx_anova_results_factor_dep ON anova_results(factor, dependent_var);

-- Trigger to maintain updated_at
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'employees_set_updated_at') THEN
        CREATE TRIGGER employees_set_updated_at
        BEFORE UPDATE ON employees
        FOR EACH ROW EXECUTE FUNCTION set_updated_at();
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'performance_metrics_set_updated_at') THEN
        CREATE TRIGGER performance_metrics_set_updated_at
        BEFORE UPDATE ON performance_metrics
        FOR EACH ROW EXECUTE FUNCTION set_updated_at();
    END IF;
END$$;

-- Seed minimal departments/work modes for quick smoke tests (idempotent)
INSERT INTO employees (employee_code, full_name, department, role_title, experience_years, work_mode, is_active)
VALUES 
    ('E001','Sample Employee 1','Engineering','Data Analyst',3.5,'Hybrid',TRUE),
    ('E002','Sample Employee 2','HR','HR Specialist',5.0,'Onsite',TRUE)
ON CONFLICT (employee_code) DO NOTHING;
