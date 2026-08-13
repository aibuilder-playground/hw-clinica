# hw-clinica

Migración de un export legacy en JSON ("Clínica de Juan") a PostgreSQL, más las consultas SQL de práctica sobre el resultado.

El JSON fuente no se incluye en este repo (era un dataset de práctica que ya no está disponible); el proceso de migración y todos los datos derivados sí quedan documentados abajo.

## Estructura

```
db_migration/
  schema.sql          # DDL: tipos, tablas, índices
  generate_csvs.py     # Aplana el JSON fuente a un CSV por tabla
  load.sql             # \copy de cada CSV, en orden de dependencias
  data/*.csv           # CSV generados, listos para cargar
queries/
  consultas.md         # Scripts SQL de las Partes A y B del ejercicio
```

## Esquema

10 tablas: `clinica_info`, `seguros`, `servicios`, `doctores`, `doctor_dias_laborables`,
`pacientes`, `paciente_alergias`, `citas`, `facturas`, `factura_lineas` — con FKs, tipos
`ENUM` (`estado_cita`, `estado_pago`, `categoria_servicio`, etc.) y checks de integridad.
Ver [`db_migration/schema.sql`](db_migration/schema.sql).

## Recrear la base de datos localmente

```bash
createdb clinica_juan
psql -d clinica_juan -f db_migration/schema.sql
psql -d clinica_juan -f db_migration/load.sql   # ejecutar desde db_migration/, usa rutas relativas a data/
```

Conteos esperados tras la carga: 1 clinica_info · 5 seguros · 12 servicios · 10 doctores ·
40 doctor_dias_laborables · 48 pacientes · 39 paciente_alergias · 157 citas · 93 facturas ·
179 factura_lineas (584 filas en total).

## Conexión desde DBeaver (entorno local)

| Campo | Valor |
|---|---|
| Tipo | PostgreSQL |
| Host | `localhost` |
| Puerto | `5432` |
| Base de datos | `clinica_juan` |
| Usuario | tu usuario del sistema |
| Contraseña | vacía (autenticación local `trust`/peer) |

## Consultas

Los 9 scripts de las Partes A y B del ejercicio (filtros, conteos, promedios, rangos y
totales) están en [`queries/consultas.md`](queries/consultas.md).
