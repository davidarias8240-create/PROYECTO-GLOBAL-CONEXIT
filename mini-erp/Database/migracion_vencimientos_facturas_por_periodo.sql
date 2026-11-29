-- Align future billing-period and invoice due dates with the month each period ends.
UPDATE periodo_facturacion pf
SET pf.fecha_vencimiento = DATE_ADD(
    DATE_FORMAT(pf.fecha_fin, '%Y-%m-01'),
    INTERVAL (
        LEAST(DAY(pf.fecha_vencimiento), DAY(LAST_DAY(pf.fecha_fin))) - 1
    ) DAY
)
WHERE pf.fecha_inicio > CURRENT_DATE()
  AND DATE_ADD(
        DATE_FORMAT(pf.fecha_fin, '%Y-%m-01'),
        INTERVAL (
            LEAST(DAY(pf.fecha_vencimiento), DAY(LAST_DAY(pf.fecha_fin))) - 1
        ) DAY
      ) >= CURRENT_DATE();

UPDATE factura f
INNER JOIN periodo_facturacion pf ON pf.id_periodo = f.id_periodo
SET f.fecha_vencimiento = pf.fecha_vencimiento
WHERE f.estado = 'PENDIENTE'
  AND f.saldo > 0
  AND COALESCE(f.fecha_servicio_inicio, pf.fecha_inicio) > CURRENT_DATE()
  AND pf.fecha_vencimiento >= f.fecha_emision;
