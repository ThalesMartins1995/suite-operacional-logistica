-- ============================================================================
-- PROJETO: Auditoria de Último Checkpoint ("Último Bipe") em Hub Logístico
-- AUTOR: Thales Martins | Analista Operacional
-- DIALETO: Google BigQuery Standard SQL
-- AVISO: Nomes de projeto, dataset, tabelas e códigos 100% sanitizados/fictícios.
-- ============================================================================

WITH target_packages AS (
  -- Lista parametrizada de códigos de rastreio extraídos da operação
  SELECT package_id
  FROM UNNEST([
    'PKG-2026001045',
    'PKG-2026001088',
    'PKG-2026001120',
    'PKG-2026001194',
    'PKG-2026001251'
  ]) AS package_id
),

latest_checkpoint AS (
  -- Captura o evento mais recente de cada pacote sem necessidade de subquery agregada
  SELECT
    ev.package_id,
    ev.hub_code,
    ev.checkpoint_type,
    ev.station_id,
    ev.operator_id,
    ev.container_id,
    ev.event_timestamp,
    DATETIME(ev.event_timestamp, 'America/Sao_Paulo') AS event_local_dt
  FROM `analytics_logistics.operations.fct_package_events` AS ev
  INNER JOIN target_packages AS tp
    ON ev.package_id = tp.package_id
  WHERE ev.event_date >= DATE_SUB(CURRENT_DATE('America/Sao_Paulo'), INTERVAL 7 DAY)
    AND ev.hub_code = 'HUB-DEMO-01'
  QUALIFY ROW_NUMBER() OVER (
    PARTITION BY ev.package_id
    ORDER BY ev.event_timestamp DESC
  ) = 1
),

process_metadata AS (
  -- Enriquecimento com rota de processo e janela de expedição planejada
  SELECT
    pp.package_id,
    pp.route_cluster,
    pp.process_stage,
    pp.cutoff_timestamp
  FROM `analytics_logistics.operations.dim_process_path` AS pp
  INNER JOIN target_packages AS tp
    ON pp.package_id = tp.package_id
  QUALIFY ROW_NUMBER() OVER (
    PARTITION BY pp.package_id
    ORDER BY pp.updated_at DESC
  ) = 1
)

SELECT
  tp.package_id,
  COALESCE(lc.checkpoint_type, 'SEM_REGISTRO_RECENTE') AS ultimo_checkpoint,
  lc.station_id AS estacao_ultimo_bipe,
  lc.container_id AS conteiner_associado,
  lc.event_local_dt AS data_hora_ultimo_bipe,
  pm.route_cluster AS rota_destino,
  pm.process_stage AS etapa_processo,
  TIMESTAMP_DIFF(CURRENT_TIMESTAMP(), lc.event_timestamp, MINUTE) AS minutos_sem_movimentacao,
  CASE
    WHEN lc.event_timestamp IS NULL THEN 'CRITICO: NAO LOCALIZADO'
    WHEN pm.cutoff_timestamp < CURRENT_TIMESTAMP() AND lc.checkpoint_type != 'DISPATCHED' THEN 'ATRASO_CORTE'
    WHEN TIMESTAMP_DIFF(CURRENT_TIMESTAMP(), lc.event_timestamp, MINUTE) > 120 THEN 'ALERTA_PARADO_2H'
    ELSE 'EM_FLUXO_NORMAL'
  END AS status_auditoria
FROM target_packages AS tp
LEFT JOIN latest_checkpoint AS lc
  ON tp.package_id = lc.package_id
LEFT JOIN process_metadata AS pm
  ON tp.package_id = pm.package_id
ORDER BY minutos_sem_movimentacao DESC NULLS FIRST;
