-- ============================================================================
-- PROJETO: Auditoria de Fechamento de Contêineres & Divergências por Turno
-- AUTOR: Thales Martins | Analista Operacional
-- DIALETO: Google BigQuery Standard SQL
-- AVISO: Esquema e métricas 100% sanitizados para portfólio técnico.
-- ============================================================================

WITH container_closures AS (
  SELECT
    c.hub_code,
    DATE(DATETIME(c.closed_at, 'America/Sao_Paulo')) AS closure_date,
    CASE
      WHEN EXTRACT(HOUR FROM DATETIME(c.closed_at, 'America/Sao_Paulo')) BETWEEN 3 AND 12 THEN 'AM'
      WHEN EXTRACT(HOUR FROM DATETIME(c.closed_at, 'America/Sao_Paulo')) BETWEEN 13 AND 21 THEN 'PM'
      ELSE 'SD'
    END AS shift_code,
    c.sorting_line,
    c.container_id,
    c.closure_type, -- Valores esperados: 'close', 'auto-close', 'auto-close-with-missing-units'
    c.expected_units,
    c.scanned_units,
    GREATEST(c.expected_units - c.scanned_units, 0) AS missing_units
  FROM `analytics_logistics.operations.fct_container_closures` AS c
  WHERE c.closure_date >= DATE_SUB(CURRENT_DATE('America/Sao_Paulo'), INTERVAL 14 DAY)
    AND c.hub_code = 'HUB-DEMO-01'
)

SELECT
  closure_date,
  shift_code,
  sorting_line,
  COUNT(DISTINCT container_id) AS total_conteineres,
  COUNTIF(closure_type = 'close') AS fechamento_manual_ok,
  COUNTIF(closure_type = 'auto-close') AS fechamento_automatico,
  COUNTIF(closure_type = 'auto-close-with-missing-units') AS fechamento_com_faltantes,
  SUM(missing_units) AS total_unidades_divergentes,
  ROUND(
    SAFE_DIVIDE(
      COUNTIF(closure_type = 'auto-close-with-missing-units'),
      COUNT(DISTINCT container_id)
    ) * 100,
    2
  ) AS pct_divergencia_fechamento
FROM container_closures
GROUP BY 1, 2, 3
ORDER BY closure_date DESC, shift_code, pct_divergencia_fechamento DESC;
