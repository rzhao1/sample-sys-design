import { Cursor, Severity, PodStatus, PodRowVM, AlertItemVM, OverviewVM, RiskMatrixVM, AllocationVM, PerformanceVM, MlflowRunsVM, PodMonitorVM, PodHealthVM } from "../vm/interfaces";

/** Query types */
export type PodsQuery = { asOf?: Date; status?: PodStatus; strategyFamily?: string; limit?: number; cursor?: string; };
export type AlertsQuery = { since?: Date; podId?: string; type?: 'DRAWDOWN_LIMIT'|'CORRELATION'|'VAR_LIMIT'|'OTHER'; severity?: Severity; limit?: number; cursor?: string; };

export interface PodRepo {
  queryPods(q: PodsQuery): Promise<Cursor<PodRowVM>>;
  getPod(podId: string, asOf?: Date): Promise<PodRowVM>;
}
export interface AlertRepo {
  queryAlerts(q: AlertsQuery): Promise<Cursor<AlertItemVM>>;
}
export interface PodActionRepo {
  enqueueAction(podId: string, action: string, params: any, idemKey: string): Promise<string>; // taskId
  getTask(taskId: string): Promise<{status: 'PENDING'|'RUNNING'|'SUCCEEDED'|'FAILED', message?: string}>;
}
export interface OverviewRepo {
  getExecutive(asOf?: Date): Promise<OverviewVM['executive']>;
  queryPodRows(q:{asOf?:Date; family?:string; limit?:number; cursor?:string}): Promise<Cursor<PodRowVM>>;
  getRiskBudgets(asOf?: Date): Promise<OverviewVM['riskBudgets']>;
  listCrowdingPairs(asOf?: Date, limit?: number): Promise<{pair:string;correlation:number}[]>;
  listAlerts(q:{since?:Date; severity?:Severity; limit?:number; cursor?:string}): Promise<Cursor<AlertItemVM>>;
  getGlobalRisk(asOf?: Date): Promise<OverviewVM['globalRisk']>;
}
export interface RiskMatrixRepo {
  getPairwiseCorr(asOf?: Date, families?: string[]): Promise<RiskMatrixVM['pairwiseCorr']>;
  getTailCorr(asOf?: Date, families?: string[]): Promise<RiskMatrixVM['tailCorr']>;
  getFactorCrowding(asOf?: Date): Promise<RiskMatrixVM['factorCrowding']>;
  getDiversification(asOf?: Date): Promise<RiskMatrixVM['diversification']>;
}
export interface AllocationRepo {
  getCurrent(asOf?: Date): Promise<AllocationVM['rows']>;
  getOptimized(asOf?: Date, method?: string): Promise<AllocationVM['rows']>;
  getDecision(asOf?: Date): Promise<AllocationVM['decision']>;
  enqueueRebalance(method:string, params:any, idemKey:string): Promise<string>;
}
export interface PerformanceRepo {
  listPerfAttribution(asOf: Date, q?:{family?:string; limit?:number; cursor?:string}): Promise<Cursor<PerformanceVM['perfAttribution'][number]>>;
  getRiskAttribution(asOf: Date): Promise<PerformanceVM['riskAttribution']>;
}
export interface MlflowRepo {
  listRuns(q:{since?:Date; status?:'RUNNING'|'COMPLETED'|'FAILED'; limit?:number; cursor?:string}): Promise<Cursor<MlflowRunsVM['runs'][number]>>;
}
export interface PodMonitorRepo {
  listSnapshots(q:{from?:Date; to?:Date; podId?:string; family?:string; limit?:number; cursor?:string}): Promise<Cursor<PodMonitorVM['snapshots'][number]>>;
}
export interface PodHealthRepo {
  listHealth(asOf: Date, q?:{grade?:'A'|'B'|'C'|'D'; limit?:number; cursor?:string}): Promise<Cursor<PodHealthVM['rows'][number]>>;
}
