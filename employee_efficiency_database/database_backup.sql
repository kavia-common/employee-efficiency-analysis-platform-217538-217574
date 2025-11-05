--
-- PostgreSQL database dump
--

\restrict ArX9kybcZWBKDt9NXk5lidy0KREthQr6NaPYLCZ5pBHdjmoUjxqjvjrRKhdREQH

-- Dumped from database version 16.10 (Ubuntu 16.10-0ubuntu0.24.04.1)
-- Dumped by pg_dump version 16.10 (Ubuntu 16.10-0ubuntu0.24.04.1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

DROP DATABASE IF EXISTS myapp;
--
-- Name: myapp; Type: DATABASE; Schema: -; Owner: postgres
--

CREATE DATABASE myapp WITH TEMPLATE = template0 ENCODING = 'UTF8' LOCALE_PROVIDER = libc LOCALE = 'en_US.UTF-8';


ALTER DATABASE myapp OWNER TO postgres;

\unrestrict ArX9kybcZWBKDt9NXk5lidy0KREthQr6NaPYLCZ5pBHdjmoUjxqjvjrRKhdREQH
\connect myapp
\restrict ArX9kybcZWBKDt9NXk5lidy0KREthQr6NaPYLCZ5pBHdjmoUjxqjvjrRKhdREQH

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: set_updated_at(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.set_updated_at() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$;


ALTER FUNCTION public.set_updated_at() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: analysis_runs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.analysis_runs (
    run_id bigint NOT NULL,
    run_type character varying(64) NOT NULL,
    parameters_json jsonb,
    status character varying(32) DEFAULT 'completed'::character varying,
    started_at timestamp with time zone DEFAULT now() NOT NULL,
    finished_at timestamp with time zone
);


ALTER TABLE public.analysis_runs OWNER TO postgres;

--
-- Name: analysis_runs_run_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.analysis_runs_run_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.analysis_runs_run_id_seq OWNER TO postgres;

--
-- Name: analysis_runs_run_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.analysis_runs_run_id_seq OWNED BY public.analysis_runs.run_id;


--
-- Name: anova_results; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.anova_results (
    anova_id bigint NOT NULL,
    run_id bigint NOT NULL,
    factor character varying(64) NOT NULL,
    dependent_var character varying(64) NOT NULL,
    f_stat numeric(12,6),
    p_value numeric(12,8),
    group_summary jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.anova_results OWNER TO postgres;

--
-- Name: anova_results_anova_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.anova_results_anova_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.anova_results_anova_id_seq OWNER TO postgres;

--
-- Name: anova_results_anova_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.anova_results_anova_id_seq OWNED BY public.anova_results.anova_id;


--
-- Name: cluster_assignments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cluster_assignments (
    assign_id bigint NOT NULL,
    cluster_run_id bigint NOT NULL,
    employee_id bigint,
    cluster_label integer NOT NULL,
    centroid_distance numeric(18,8),
    assigned_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.cluster_assignments OWNER TO postgres;

--
-- Name: cluster_assignments_assign_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.cluster_assignments_assign_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.cluster_assignments_assign_id_seq OWNER TO postgres;

--
-- Name: cluster_assignments_assign_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.cluster_assignments_assign_id_seq OWNED BY public.cluster_assignments.assign_id;


--
-- Name: clustering_runs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.clustering_runs (
    cluster_run_id bigint NOT NULL,
    run_id bigint,
    algorithm character varying(64) DEFAULT 'kmeans'::character varying NOT NULL,
    n_clusters integer NOT NULL,
    feature_list text[] NOT NULL,
    inertia numeric(18,6),
    silhouette_score numeric(12,6),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT clustering_runs_n_clusters_check CHECK ((n_clusters > 0))
);


ALTER TABLE public.clustering_runs OWNER TO postgres;

--
-- Name: clustering_runs_cluster_run_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.clustering_runs_cluster_run_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.clustering_runs_cluster_run_id_seq OWNER TO postgres;

--
-- Name: clustering_runs_cluster_run_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.clustering_runs_cluster_run_id_seq OWNED BY public.clustering_runs.cluster_run_id;


--
-- Name: employees; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employees (
    employee_id bigint NOT NULL,
    employee_code character varying(64),
    full_name character varying(255) NOT NULL,
    department character varying(120) NOT NULL,
    role_title character varying(160),
    experience_years numeric(5,2),
    work_mode character varying(32) NOT NULL,
    hire_date date,
    is_active boolean DEFAULT true,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT employees_experience_years_check CHECK ((experience_years >= (0)::numeric))
);


ALTER TABLE public.employees OWNER TO postgres;

--
-- Name: employees_employee_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.employees_employee_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.employees_employee_id_seq OWNER TO postgres;

--
-- Name: employees_employee_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.employees_employee_id_seq OWNED BY public.employees.employee_id;


--
-- Name: model_runs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.model_runs (
    model_id bigint NOT NULL,
    run_id bigint,
    model_type character varying(64) NOT NULL,
    target_var character varying(64) NOT NULL,
    feature_list text[] NOT NULL,
    train_metrics jsonb,
    valid_metrics jsonb,
    artifact_path text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.model_runs OWNER TO postgres;

--
-- Name: model_runs_model_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.model_runs_model_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.model_runs_model_id_seq OWNER TO postgres;

--
-- Name: model_runs_model_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.model_runs_model_id_seq OWNED BY public.model_runs.model_id;


--
-- Name: performance_metrics; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.performance_metrics (
    metric_id bigint NOT NULL,
    employee_id bigint NOT NULL,
    period_start date NOT NULL,
    period_end date NOT NULL,
    tasks_completed integer,
    hours_worked numeric(10,2),
    efficiency_score numeric(6,3),
    quality_score numeric(6,3),
    absenteeism_days numeric(6,2),
    work_mode character varying(32),
    upload_id bigint,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT chk_period_valid CHECK ((period_end >= period_start)),
    CONSTRAINT performance_metrics_absenteeism_days_check CHECK ((absenteeism_days >= (0)::numeric)),
    CONSTRAINT performance_metrics_efficiency_score_check CHECK ((efficiency_score >= (0)::numeric)),
    CONSTRAINT performance_metrics_hours_worked_check CHECK ((hours_worked >= (0)::numeric)),
    CONSTRAINT performance_metrics_quality_score_check CHECK ((quality_score >= (0)::numeric)),
    CONSTRAINT performance_metrics_tasks_completed_check CHECK ((tasks_completed >= 0))
);


ALTER TABLE public.performance_metrics OWNER TO postgres;

--
-- Name: performance_metrics_metric_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.performance_metrics_metric_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.performance_metrics_metric_id_seq OWNER TO postgres;

--
-- Name: performance_metrics_metric_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.performance_metrics_metric_id_seq OWNED BY public.performance_metrics.metric_id;


--
-- Name: predictions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.predictions (
    prediction_id bigint NOT NULL,
    model_id bigint NOT NULL,
    employee_id bigint,
    prediction_value numeric(12,6),
    actual_value numeric(12,6),
    input_features jsonb,
    predicted_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.predictions OWNER TO postgres;

--
-- Name: predictions_prediction_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.predictions_prediction_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.predictions_prediction_id_seq OWNER TO postgres;

--
-- Name: predictions_prediction_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.predictions_prediction_id_seq OWNED BY public.predictions.prediction_id;


--
-- Name: raw_uploads; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.raw_uploads (
    upload_id bigint NOT NULL,
    source_name character varying(255),
    uploader character varying(120),
    rows_ingested integer,
    status character varying(32) DEFAULT 'completed'::character varying,
    notes text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.raw_uploads OWNER TO postgres;

--
-- Name: raw_uploads_upload_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.raw_uploads_upload_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.raw_uploads_upload_id_seq OWNER TO postgres;

--
-- Name: raw_uploads_upload_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.raw_uploads_upload_id_seq OWNED BY public.raw_uploads.upload_id;


--
-- Name: user_filters; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.user_filters (
    filter_id bigint NOT NULL,
    filter_name character varying(120) NOT NULL,
    created_by character varying(120),
    filters_json jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.user_filters OWNER TO postgres;

--
-- Name: user_filters_filter_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.user_filters_filter_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.user_filters_filter_id_seq OWNER TO postgres;

--
-- Name: user_filters_filter_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.user_filters_filter_id_seq OWNED BY public.user_filters.filter_id;


--
-- Name: analysis_runs run_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.analysis_runs ALTER COLUMN run_id SET DEFAULT nextval('public.analysis_runs_run_id_seq'::regclass);


--
-- Name: anova_results anova_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.anova_results ALTER COLUMN anova_id SET DEFAULT nextval('public.anova_results_anova_id_seq'::regclass);


--
-- Name: cluster_assignments assign_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cluster_assignments ALTER COLUMN assign_id SET DEFAULT nextval('public.cluster_assignments_assign_id_seq'::regclass);


--
-- Name: clustering_runs cluster_run_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.clustering_runs ALTER COLUMN cluster_run_id SET DEFAULT nextval('public.clustering_runs_cluster_run_id_seq'::regclass);


--
-- Name: employees employee_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employees ALTER COLUMN employee_id SET DEFAULT nextval('public.employees_employee_id_seq'::regclass);


--
-- Name: model_runs model_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.model_runs ALTER COLUMN model_id SET DEFAULT nextval('public.model_runs_model_id_seq'::regclass);


--
-- Name: performance_metrics metric_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.performance_metrics ALTER COLUMN metric_id SET DEFAULT nextval('public.performance_metrics_metric_id_seq'::regclass);


--
-- Name: predictions prediction_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.predictions ALTER COLUMN prediction_id SET DEFAULT nextval('public.predictions_prediction_id_seq'::regclass);


--
-- Name: raw_uploads upload_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.raw_uploads ALTER COLUMN upload_id SET DEFAULT nextval('public.raw_uploads_upload_id_seq'::regclass);


--
-- Name: user_filters filter_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_filters ALTER COLUMN filter_id SET DEFAULT nextval('public.user_filters_filter_id_seq'::regclass);


--
-- Data for Name: analysis_runs; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.analysis_runs (run_id, run_type, parameters_json, status, started_at, finished_at) FROM stdin;
\.


--
-- Data for Name: anova_results; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.anova_results (anova_id, run_id, factor, dependent_var, f_stat, p_value, group_summary, created_at) FROM stdin;
\.


--
-- Data for Name: cluster_assignments; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cluster_assignments (assign_id, cluster_run_id, employee_id, cluster_label, centroid_distance, assigned_at) FROM stdin;
\.


--
-- Data for Name: clustering_runs; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.clustering_runs (cluster_run_id, run_id, algorithm, n_clusters, feature_list, inertia, silhouette_score, created_at) FROM stdin;
\.


--
-- Data for Name: employees; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.employees (employee_id, employee_code, full_name, department, role_title, experience_years, work_mode, hire_date, is_active, created_at, updated_at) FROM stdin;
1	E001	Sample Employee 1	Engineering	Data Analyst	3.50	Hybrid	\N	t	2025-11-05 11:29:36.816809+00	2025-11-05 11:29:36.816809+00
2	E002	Sample Employee 2	HR	HR Specialist	5.00	Onsite	\N	t	2025-11-05 11:29:36.816809+00	2025-11-05 11:29:36.816809+00
\.


--
-- Data for Name: model_runs; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.model_runs (model_id, run_id, model_type, target_var, feature_list, train_metrics, valid_metrics, artifact_path, created_at) FROM stdin;
\.


--
-- Data for Name: performance_metrics; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.performance_metrics (metric_id, employee_id, period_start, period_end, tasks_completed, hours_worked, efficiency_score, quality_score, absenteeism_days, work_mode, upload_id, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: predictions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.predictions (prediction_id, model_id, employee_id, prediction_value, actual_value, input_features, predicted_at) FROM stdin;
\.


--
-- Data for Name: raw_uploads; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.raw_uploads (upload_id, source_name, uploader, rows_ingested, status, notes, created_at) FROM stdin;
\.


--
-- Data for Name: user_filters; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.user_filters (filter_id, filter_name, created_by, filters_json, created_at) FROM stdin;
\.


--
-- Name: analysis_runs_run_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.analysis_runs_run_id_seq', 1, false);


--
-- Name: anova_results_anova_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.anova_results_anova_id_seq', 1, false);


--
-- Name: cluster_assignments_assign_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.cluster_assignments_assign_id_seq', 1, false);


--
-- Name: clustering_runs_cluster_run_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.clustering_runs_cluster_run_id_seq', 1, false);


--
-- Name: employees_employee_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.employees_employee_id_seq', 2, true);


--
-- Name: model_runs_model_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.model_runs_model_id_seq', 1, false);


--
-- Name: performance_metrics_metric_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.performance_metrics_metric_id_seq', 1, false);


--
-- Name: predictions_prediction_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.predictions_prediction_id_seq', 1, false);


--
-- Name: raw_uploads_upload_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.raw_uploads_upload_id_seq', 1, false);


--
-- Name: user_filters_filter_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.user_filters_filter_id_seq', 1, false);


--
-- Name: analysis_runs analysis_runs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.analysis_runs
    ADD CONSTRAINT analysis_runs_pkey PRIMARY KEY (run_id);


--
-- Name: anova_results anova_results_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.anova_results
    ADD CONSTRAINT anova_results_pkey PRIMARY KEY (anova_id);


--
-- Name: cluster_assignments cluster_assignments_cluster_run_id_employee_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cluster_assignments
    ADD CONSTRAINT cluster_assignments_cluster_run_id_employee_id_key UNIQUE (cluster_run_id, employee_id);


--
-- Name: cluster_assignments cluster_assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cluster_assignments
    ADD CONSTRAINT cluster_assignments_pkey PRIMARY KEY (assign_id);


--
-- Name: clustering_runs clustering_runs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.clustering_runs
    ADD CONSTRAINT clustering_runs_pkey PRIMARY KEY (cluster_run_id);


--
-- Name: employees employees_employee_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_employee_code_key UNIQUE (employee_code);


--
-- Name: employees employees_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_pkey PRIMARY KEY (employee_id);


--
-- Name: model_runs model_runs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.model_runs
    ADD CONSTRAINT model_runs_pkey PRIMARY KEY (model_id);


--
-- Name: performance_metrics performance_metrics_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.performance_metrics
    ADD CONSTRAINT performance_metrics_pkey PRIMARY KEY (metric_id);


--
-- Name: predictions predictions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.predictions
    ADD CONSTRAINT predictions_pkey PRIMARY KEY (prediction_id);


--
-- Name: raw_uploads raw_uploads_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.raw_uploads
    ADD CONSTRAINT raw_uploads_pkey PRIMARY KEY (upload_id);


--
-- Name: user_filters user_filters_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_filters
    ADD CONSTRAINT user_filters_pkey PRIMARY KEY (filter_id);


--
-- Name: idx_anova_results_factor_dep; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_anova_results_factor_dep ON public.anova_results USING btree (factor, dependent_var);


--
-- Name: idx_cluster_assignments_run_emp; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_cluster_assignments_run_emp ON public.cluster_assignments USING btree (cluster_run_id, employee_id);


--
-- Name: idx_employees_department; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_employees_department ON public.employees USING btree (department);


--
-- Name: idx_employees_work_mode; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_employees_work_mode ON public.employees USING btree (work_mode);


--
-- Name: idx_perf_emp_period; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_perf_emp_period ON public.performance_metrics USING btree (employee_id, period_start, period_end);


--
-- Name: idx_perf_work_mode; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_perf_work_mode ON public.performance_metrics USING btree (work_mode);


--
-- Name: idx_predictions_model_emp; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_predictions_model_emp ON public.predictions USING btree (model_id, employee_id);


--
-- Name: employees employees_set_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER employees_set_updated_at BEFORE UPDATE ON public.employees FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: performance_metrics performance_metrics_set_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER performance_metrics_set_updated_at BEFORE UPDATE ON public.performance_metrics FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: anova_results anova_results_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.anova_results
    ADD CONSTRAINT anova_results_run_id_fkey FOREIGN KEY (run_id) REFERENCES public.analysis_runs(run_id) ON DELETE CASCADE;


--
-- Name: cluster_assignments cluster_assignments_cluster_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cluster_assignments
    ADD CONSTRAINT cluster_assignments_cluster_run_id_fkey FOREIGN KEY (cluster_run_id) REFERENCES public.clustering_runs(cluster_run_id) ON DELETE CASCADE;


--
-- Name: cluster_assignments cluster_assignments_employee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cluster_assignments
    ADD CONSTRAINT cluster_assignments_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES public.employees(employee_id) ON DELETE SET NULL;


--
-- Name: clustering_runs clustering_runs_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.clustering_runs
    ADD CONSTRAINT clustering_runs_run_id_fkey FOREIGN KEY (run_id) REFERENCES public.analysis_runs(run_id) ON DELETE SET NULL;


--
-- Name: model_runs model_runs_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.model_runs
    ADD CONSTRAINT model_runs_run_id_fkey FOREIGN KEY (run_id) REFERENCES public.analysis_runs(run_id) ON DELETE SET NULL;


--
-- Name: performance_metrics performance_metrics_employee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.performance_metrics
    ADD CONSTRAINT performance_metrics_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES public.employees(employee_id) ON DELETE CASCADE;


--
-- Name: performance_metrics performance_metrics_upload_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.performance_metrics
    ADD CONSTRAINT performance_metrics_upload_id_fkey FOREIGN KEY (upload_id) REFERENCES public.raw_uploads(upload_id) ON DELETE SET NULL;


--
-- Name: predictions predictions_employee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.predictions
    ADD CONSTRAINT predictions_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES public.employees(employee_id) ON DELETE SET NULL;


--
-- Name: predictions predictions_model_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.predictions
    ADD CONSTRAINT predictions_model_id_fkey FOREIGN KEY (model_id) REFERENCES public.model_runs(model_id) ON DELETE CASCADE;


--
-- Name: DATABASE myapp; Type: ACL; Schema: -; Owner: postgres
--

GRANT ALL ON DATABASE myapp TO appuser;


--
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: pg_database_owner
--

GRANT ALL ON SCHEMA public TO appuser;


--
-- Name: FUNCTION set_updated_at(); Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON FUNCTION public.set_updated_at() TO appuser;


--
-- Name: TABLE analysis_runs; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.analysis_runs TO appuser;


--
-- Name: SEQUENCE analysis_runs_run_id_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON SEQUENCE public.analysis_runs_run_id_seq TO appuser;


--
-- Name: TABLE anova_results; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.anova_results TO appuser;


--
-- Name: SEQUENCE anova_results_anova_id_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON SEQUENCE public.anova_results_anova_id_seq TO appuser;


--
-- Name: TABLE cluster_assignments; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.cluster_assignments TO appuser;


--
-- Name: SEQUENCE cluster_assignments_assign_id_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON SEQUENCE public.cluster_assignments_assign_id_seq TO appuser;


--
-- Name: TABLE clustering_runs; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.clustering_runs TO appuser;


--
-- Name: SEQUENCE clustering_runs_cluster_run_id_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON SEQUENCE public.clustering_runs_cluster_run_id_seq TO appuser;


--
-- Name: TABLE employees; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.employees TO appuser;


--
-- Name: SEQUENCE employees_employee_id_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON SEQUENCE public.employees_employee_id_seq TO appuser;


--
-- Name: TABLE model_runs; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.model_runs TO appuser;


--
-- Name: SEQUENCE model_runs_model_id_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON SEQUENCE public.model_runs_model_id_seq TO appuser;


--
-- Name: TABLE performance_metrics; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.performance_metrics TO appuser;


--
-- Name: SEQUENCE performance_metrics_metric_id_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON SEQUENCE public.performance_metrics_metric_id_seq TO appuser;


--
-- Name: TABLE predictions; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.predictions TO appuser;


--
-- Name: SEQUENCE predictions_prediction_id_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON SEQUENCE public.predictions_prediction_id_seq TO appuser;


--
-- Name: TABLE raw_uploads; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.raw_uploads TO appuser;


--
-- Name: SEQUENCE raw_uploads_upload_id_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON SEQUENCE public.raw_uploads_upload_id_seq TO appuser;


--
-- Name: TABLE user_filters; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.user_filters TO appuser;


--
-- Name: SEQUENCE user_filters_filter_id_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON SEQUENCE public.user_filters_filter_id_seq TO appuser;


--
-- Name: DEFAULT PRIVILEGES FOR SEQUENCES; Type: DEFAULT ACL; Schema: public; Owner: postgres
--

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public GRANT ALL ON SEQUENCES TO appuser;


--
-- Name: DEFAULT PRIVILEGES FOR TYPES; Type: DEFAULT ACL; Schema: public; Owner: postgres
--

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public GRANT ALL ON TYPES TO appuser;


--
-- Name: DEFAULT PRIVILEGES FOR FUNCTIONS; Type: DEFAULT ACL; Schema: public; Owner: postgres
--

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public GRANT ALL ON FUNCTIONS TO appuser;


--
-- Name: DEFAULT PRIVILEGES FOR TABLES; Type: DEFAULT ACL; Schema: public; Owner: postgres
--

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public GRANT ALL ON TABLES TO appuser;


--
-- PostgreSQL database dump complete
--

\unrestrict ArX9kybcZWBKDt9NXk5lidy0KREthQr6NaPYLCZ5pBHdjmoUjxqjvjrRKhdREQH

