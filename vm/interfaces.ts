/** Shared types */
export type Cursor<T> = { items: T[]; next?: string };
export type Severity = 'INFO'|'WARN'|'CRITICAL';
export type PodStatus = 'RUNNING'|'PAUSED'|'RISKY'|'STOPPED';

/** Overview */
export interface PodRowVM {
  podId: string; family: string;
  fundsMillion: number; dailyRetPct: number; sharpe: number; drawdownPct: number; varPct: number;
  healthScore: number;
}
export interface AlertItemVM {
  alertId: string; podId?: string; type: 'DRAWDOWN_LIMIT'|'CORRELATION'|'VAR_LIMIT'|'OTHER';
  severity: Severity; message: string; data?: Record<string, string|number>; occurredAt: string;
}
export interface ActionButtonVM { key: string; label: string; enabled: boolean; }
export interface OverviewVM {
  asOf: string;
  executive: {
    totalCapital: number;
    allocationUsedPct: number;
    dailyPnl: number;
    dailyRetPct: number;
    portfolioVaR95Pct: number;
    portfolioVaRAmount: number;
    overallRiskScore: number;
    diversificationRatio: number;
    riskBudgetUsedPct: number;
    sharpe: number;
    activePods: { active: number; total: number };
  };
  pods: PodRowVM[];
  riskBudgets: { varPct: number; volatilityPct: number; concentrationPct: number; leveragePct: number; };
  crowdingPairs: { pair: string; correlation: number }[];
  alerts: AlertItemVM[];
  globalRisk: {
    var95Pct: number; cvarPct: number; expectedShortfallPct: number;
    concentration: number; avgCorr: number; maxCorr: number; tailCorr: number;
    systemicRisk: number; leverage: number; betaStability: number; volStability: number; riskGrade: string;
  };
  actions: ActionButtonVM[];
}

/** Risk Matrix */
export interface RiskMatrixVM {
  asOf: string;
  pairwiseCorr: { rows: string[]; cols: string[]; values: number[][] };
  tailCorr: {
    lowerTailPct: number; upperTailPct: number;
    pairs: { pair: string; normalCorr: number; tailCorr: number; diff: number }[];
  };
  factorCrowding: { factor: string; exposure: number; podCount: number; crowding: number; severity: 'LOW'|'MEDIUM'|'HIGH' }[];
  diversification: { ratio: number; effectivePod: number; activePod: number; herfindahl: number; maxWeightPct: number; top3WeightPct: number; top5WeightPct: number; };
}

/** Allocation */
export interface AllocationRowVM {
  podId: string; family: string;
  current: number; kelly: number; riskParity: number; meanVariance: number;
  adjustFactor: number; newAllocation: number; deltaPct: number;
}
export interface AllocationVM {
  asOf: string;
  rows: AllocationRowVM[];
  decision: {
    expectedImprovement: { sharpeFrom:number; sharpeTo:number; varFromPct:number; varToPct:number; divFrom:number; divTo:number; healthFrom:number; healthTo:number; };
    executionCost: { turnoverPct:number; slippage:number; commission:number; etaHours:number; };
  };
}

/** Performance */
export interface PerformanceRowVM {
  podId: string; family: string;
  returnContribPct: number; riskContribPct: number;
  alpha: number; beta: number; ir: number; te: number; calmar: number;
}
export interface PerformanceVM {
  asOf: string;
  perfAttribution: PerformanceRowVM[];
  riskAttribution: { systematicPct: number; specificPct: number; factorRiskPct: number; factorContrib: { factor: string; contribPct: number }[]; };
}

/** MLflow */
export interface MlflowRunVM {
  name: string; versionHash: string; status: 'RUNNING'|'COMPLETED'|'FAILED';
  startTime: string; duration: string; params: string; metrics: string; artifactsAvailable: boolean;
}
export interface MlflowRunsVM { asOf: string; runs: MlflowRunVM[]; }

/** Pod Monitor */
export interface PodSnapshotVM {
  ts: string; podId: string; family: string;
  holdings: number; grossExposure: number; netExposure: number;
  turnoverPct: number; slippagePct: number; status: string;
}
export interface PodMonitorVM { asOf: string; snapshots: PodSnapshotVM[]; }

/** Pod Health */
export interface PodHealthRowVM {
  podId: string;
  total: number; returnScore: number; riskScore: number; stabilityScore: number; efficiencyScore: number;
  grade: 'A'|'B'|'C'|'D'; advice: string;
}
export interface PodHealthVM { asOf: string; rows: PodHealthRowVM[]; }
