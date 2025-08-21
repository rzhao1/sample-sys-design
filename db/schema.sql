-- Pods current state (snapshot / MV)
CREATE TABLE IF NOT EXISTS pod_state_latest (
  pod_id TEXT PRIMARY KEY,
  pod_name TEXT,
  strategy_family TEXT,
  funds_million NUMERIC(20,3),
  daily_pnl NUMERIC(20,2),
  daily_ret_pct NUMERIC(10,6),
  sharpe NUMERIC(10,6),
  max_drawdown NUMERIC(10,6),
  var95 NUMERIC(10,6),
  health_score INT,
  status TEXT CHECK (status IN ('RUNNING','PAUSED','RISKY','STOPPED')),
  last_updated TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_pod_state_family_status_updated
  ON pod_state_latest(strategy_family, status, last_updated DESC, pod_id DESC);

-- Pods SCD2 (as-of)
CREATE TABLE IF NOT EXISTS pod_state_scd (
  pod_id TEXT,
  strategy_family TEXT,
  funds_million NUMERIC(20,3),
  daily_ret_pct NUMERIC(10,6),
  sharpe NUMERIC(10,6),
  max_drawdown NUMERIC(10,6),
  var95 NUMERIC(10,6),
  health_score INT,
  status TEXT,
  valid_from TIMESTAMPTZ NOT NULL,
  valid_to   TIMESTAMPTZ,
  is_current BOOLEAN NOT NULL DEFAULT true,
  PRIMARY KEY (pod_id, valid_from)
);
CREATE INDEX IF NOT EXISTS idx_pod_state_asof
  ON pod_state_scd(pod_id, valid_from DESC);

-- Alerts (append-only)
CREATE TABLE IF NOT EXISTS pod_alerts (
  alert_id UUID PRIMARY KEY,
  pod_id TEXT,
  type TEXT CHECK (type IN ('DRAWDOWN_LIMIT','CORRELATION','VAR_LIMIT','OTHER')),
  severity TEXT CHECK (severity IN ('INFO','WARN','CRITICAL')),
  message TEXT,
  data JSONB,
  occurred_at TIMESTAMPTZ NOT NULL,
  recorded_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_alerts_time
  ON pod_alerts(occurred_at DESC, alert_id DESC);
CREATE INDEX IF NOT EXISTS idx_alerts_pod_time
  ON pod_alerts(pod_id, occurred_at DESC, alert_id DESC);
CREATE INDEX IF NOT EXISTS idx_alerts_type_sev_time
  ON pod_alerts(type, severity, occurred_at DESC, alert_id DESC);

-- Actions / tasks
CREATE TABLE IF NOT EXISTS pod_actions (
  task_id UUID PRIMARY KEY,
  pod_id TEXT NOT NULL,
  action TEXT NOT NULL,
  params JSONB,
  status TEXT NOT NULL CHECK (status IN ('PENDING','RUNNING','SUCCEEDED','FAILED')),
  idempotency_key TEXT NOT NULL,
  requested_by TEXT,
  requested_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (idempotency_key)
);
CREATE INDEX IF NOT EXISTS idx_actions_pod_time ON pod_actions(pod_id, requested_at DESC);

-- Performance attribution (daily)
CREATE TABLE IF NOT EXISTS perf_attribution_daily (
  as_of DATE NOT NULL,
  pod_id TEXT NOT NULL,
  family TEXT,
  ret_contrib NUMERIC(12,8),
  risk_contrib NUMERIC(12,8),
  alpha NUMERIC(12,8),
  beta NUMERIC(12,8),
  ir NUMERIC(12,8),
  te NUMERIC(12,8),
  calmar NUMERIC(12,8),
  PRIMARY KEY (as_of, pod_id)
);
CREATE INDEX IF NOT EXISTS idx_perf_attribution_family ON perf_attribution_daily(as_of, family, ret_contrib DESC);

-- Risk attribution (daily)
CREATE TABLE IF NOT EXISTS risk_attribution_daily (
  as_of DATE PRIMARY KEY,
  systematic NUMERIC(12,8),
  specific NUMERIC(12,8),
  factor_risk NUMERIC(12,8)
);
CREATE TABLE IF NOT EXISTS risk_factor_contrib (
  as_of DATE NOT NULL,
  factor TEXT NOT NULL,
  contrib_pct NUMERIC(12,8),
  PRIMARY KEY (as_of, factor)
);

-- Allocation snapshots & suggestions
CREATE TABLE IF NOT EXISTS allocation_current (
  as_of TIMESTAMPTZ NOT NULL,
  pod_id TEXT NOT NULL,
  family TEXT,
  amount NUMERIC(20,2),
  PRIMARY KEY (as_of, pod_id)
);
CREATE TABLE IF NOT EXISTS allocation_suggestions (
  as_of TIMESTAMPTZ NOT NULL,
  pod_id TEXT NOT NULL,
  kelly NUMERIC(20,2),
  risk_parity NUMERIC(20,2),
  mean_variance NUMERIC(20,2),
  adjust_factor NUMERIC(12,6),
  new_amount NUMERIC(20,2),
  delta_pct NUMERIC(12,8),
  PRIMARY KEY (as_of, pod_id)
);
CREATE TABLE IF NOT EXISTS rebalance_tasks (
  task_id UUID PRIMARY KEY,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  status TEXT NOT NULL,
  method TEXT,
  params JSONB
);
CREATE INDEX IF NOT EXISTS idx_rebalance_tasks_time ON rebalance_tasks(created_at DESC);

-- MLflow runs
CREATE TABLE IF NOT EXISTS mlflow_runs (
  run_id UUID PRIMARY KEY,
  name TEXT,
  version_hash TEXT,
  status TEXT,
  start_time TIMESTAMPTZ,
  duration_sec INT,
  params TEXT,
  metrics TEXT,
  artifacts_flag BOOLEAN
);
CREATE INDEX IF NOT EXISTS idx_runs_status_start ON mlflow_runs(status, start_time DESC, run_id DESC);

-- Pod monitor snapshots (time series)
CREATE TABLE IF NOT EXISTS pod_snapshots (
  ts TIMESTAMPTZ NOT NULL,
  pod_id TEXT NOT NULL,
  family TEXT,
  holdings INT,
  gross_exposure NUMERIC(20,2),
  net_exposure NUMERIC(20,2),
  turnover_pct NUMERIC(12,8),
  slippage_pct NUMERIC(12,8),
  status TEXT,
  PRIMARY KEY (ts, pod_id)
);
CREATE INDEX IF NOT EXISTS idx_pod_snapshots_time ON pod_snapshots(ts DESC, pod_id);
CREATE INDEX IF NOT EXISTS idx_pod_snapshots_pod_time ON pod_snapshots(pod_id, ts DESC);

-- Pod health daily
CREATE TABLE IF NOT EXISTS pod_health_daily (
  as_of DATE NOT NULL,
  pod_id TEXT NOT NULL,
  total INT,
  return_score INT, risk_score INT, stability_score INT, efficiency_score INT,
  grade TEXT,
  advice TEXT,
  PRIMARY KEY (as_of, pod_id)
);
CREATE INDEX IF NOT EXISTS idx_health_grade ON pod_health_daily(as_of, grade, total DESC, pod_id DESC);

-- Global risk snapshots
CREATE TABLE IF NOT EXISTS global_risk_snapshot (
  as_of TIMESTAMPTZ PRIMARY KEY,
  var95 NUMERIC(12,8),
  cvar NUMERIC(12,8),
  expected_shortfall NUMERIC(12,8),
  concentration NUMERIC(12,8),
  avg_corr NUMERIC(12,8),
  max_corr NUMERIC(12,8),
  tail_corr NUMERIC(12,8),
  systemic_risk NUMERIC(12,8),
  leverage NUMERIC(12,8),
  beta_stability NUMERIC(12,8),
  vol_stability NUMERIC(12,8),
  risk_grade TEXT
);

-- Risk matrix / correlations
CREATE TABLE IF NOT EXISTS corr_matrix (
  as_of TIMESTAMPTZ NOT NULL,
  family_row TEXT NOT NULL,
  family_col TEXT NOT NULL,
  corr NUMERIC(12,8),
  PRIMARY KEY (as_of, family_row, family_col)
);
CREATE INDEX IF NOT EXISTS idx_corr_asof_row ON corr_matrix(as_of, family_row);

CREATE TABLE IF NOT EXISTS tail_corr (
  as_of TIMESTAMPTZ NOT NULL,
  pair TEXT NOT NULL,
  corr_normal NUMERIC(12,8),
  corr_tail NUMERIC(12,8),
  diff NUMERIC(12,8),
  PRIMARY KEY (as_of, pair)
);

CREATE TABLE IF NOT EXISTS factor_crowding (
  as_of TIMESTAMPTZ NOT NULL,
  factor TEXT NOT NULL,
  exposure NUMERIC(12,8),
  pod_count INT,
  crowding NUMERIC(12,8),
  severity TEXT,
  PRIMARY KEY (as_of, factor)
);

CREATE TABLE IF NOT EXISTS diversification_snapshot (
  as_of TIMESTAMPTZ PRIMARY KEY,
  ratio NUMERIC(12,8),
  effective_pod NUMERIC(12,8),
  active_pod INT,
  herfindahl NUMERIC(12,8),
  max_weight_pct NUMERIC(12,8),
  top3_weight_pct NUMERIC(12,8),
  top5_weight_pct NUMERIC(12,8)
);
