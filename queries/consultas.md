# Consultas — Clínica de Juan

Scripts SQL usados para responder las preguntas de las Partes A y B, contra la base de datos `clinica_juan` (PostgreSQL 16).

---

## Parte A — filtrar y contar

### A1. Agenda de un doctor

Todas las citas de un doctor específico entre el 1 de junio y el 31 de julio, con el nombre del paciente. Ejemplo con `doctor_id = 3` (Dra. Clara Santana Castillo, Cardiología); para otro doctor solo cambia ese valor.

```sql
SELECT c.cita_id, c.fecha, c.hora, p.nombre_completo AS paciente, c.motivo, c.estado
FROM citas c
JOIN pacientes p ON p.paciente_id = c.paciente_id
WHERE c.doctor_id = 3
  AND c.fecha BETWEEN '2026-06-01' AND '2026-07-31'
ORDER BY c.fecha, c.hora;
```

### A2. Pacientes sin citas

Pacientes registrados que nunca han tenido una cita (`LEFT JOIN` + filtro por `NULL`).

```sql
SELECT p.paciente_id, p.cedula, p.nombre_completo, p.ciudad, p.fecha_registro
FROM pacientes p
LEFT JOIN citas c ON c.paciente_id = p.paciente_id
WHERE c.cita_id IS NULL
ORDER BY p.paciente_id;
```

### A3. Citas por estado

Cuántas citas hay en cada estado (`completada`, `cancelada`, `no_asistio`, `programada`).

```sql
SELECT estado, count(*) AS cantidad
FROM citas
GROUP BY estado
ORDER BY cantidad DESC;
```

### A4. Facturas pendientes

Todas las facturas con `estado_pago = 'pendiente'`, ordenadas de mayor a menor monto.

```sql
SELECT f.numero, p.nombre_completo AS paciente, f.total, f.fecha_emision
FROM facturas f
JOIN citas c ON c.cita_id = f.cita_id
JOIN pacientes p ON p.paciente_id = c.paciente_id
WHERE f.estado_pago = 'pendiente'
ORDER BY f.total DESC;
```

---

## Parte B — promedios, rangos y totales

### B1. Monto promedio

Monto promedio de las facturas emitidas en junio (filtro por rango de fechas + `AVG`).

```sql
SELECT count(*) AS n_facturas, round(AVG(total), 2) AS monto_promedio
FROM facturas
WHERE fecha_emision BETWEEN '2026-06-01' AND '2026-06-30';
```

### B2. Rango de facturación

La factura más alta y la más baja de todo el dataset, con el nombre del paciente de cada una.

```sql
WITH fp AS (
  SELECT f.numero, f.total, f.fecha_emision, p.nombre_completo AS paciente
  FROM facturas f
  JOIN citas c ON c.cita_id = f.cita_id
  JOIN pacientes p ON p.paciente_id = c.paciente_id
)
(SELECT 'MAS ALTA' AS tipo, numero, total, paciente, fecha_emision FROM fp ORDER BY total DESC LIMIT 1)
UNION ALL
(SELECT 'MAS BAJA' AS tipo, numero, total, paciente, fecha_emision FROM fp ORDER BY total ASC LIMIT 1);
```

> Nota: hay 4 facturas empatadas en RD$700.00 (FAC-2026-5003, 5027, 5048, 5081); el `LIMIT 1` devuelve solo una de forma arbitraria.

### B3. Total por doctor

Total facturado por cada doctor, de mayor a menor, excluyendo las facturas anuladas.

```sql
SELECT d.nombre_completo AS doctor, d.especialidad, round(SUM(f.total), 2) AS total_facturado, count(*) AS n_facturas
FROM facturas f
JOIN citas c ON c.cita_id = f.cita_id
JOIN doctores d ON d.doctor_id = c.doctor_id
WHERE f.estado_pago <> 'anulada'
GROUP BY d.doctor_id, d.nombre_completo, d.especialidad
ORDER BY total_facturado DESC;
```

### B4. Especialidad más solicitada

Especialidad con más citas — comparando el total de citas contra solo las completadas, para ver si cambia el resultado.

```sql
-- Todas las citas
SELECT especialidad, count(*) AS n_citas
FROM citas
GROUP BY especialidad
ORDER BY n_citas DESC;

-- Solo completadas
SELECT especialidad, count(*) AS n_citas
FROM citas
WHERE estado = 'completada'
GROUP BY especialidad
ORDER BY n_citas DESC;
```

### Extra: edad promedio de pacientes por seguro

Edad calculada desde `fecha_nacimiento` con `age()`, agrupada por seguro (incluye pacientes sin seguro).

```sql
SELECT COALESCE(s.nombre, 'Sin seguro') AS seguro,
       count(*) AS n_pacientes,
       round(AVG(EXTRACT(YEAR FROM age(CURRENT_DATE, p.fecha_nacimiento))), 1) AS edad_promedio
FROM pacientes p
LEFT JOIN seguros s ON s.seguro_id = p.seguro_id
GROUP BY s.nombre
ORDER BY edad_promedio DESC;
```
