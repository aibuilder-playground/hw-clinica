import json
import csv
import os

BASE = os.path.dirname(os.path.abspath(__file__))
SRC = "/Users/leidyspimentel/Desktop/clinica_de_juan.json"
OUT = os.path.join(BASE, "data")

with open(SRC, encoding="utf-8") as f:
    data = json.load(f)


def write_csv(name, header, rows):
    path = os.path.join(OUT, f"{name}.csv")
    with open(path, "w", encoding="utf-8", newline="") as f:
        w = csv.writer(f)
        w.writerow(header)
        w.writerows(rows)
    print(f"{name}: {len(rows)} filas -> {path}")


def nn(v):
    """None -> '' para que \\copy lo trate como NULL"""
    return "" if v is None else v


clinica = data["clinica"]
write_csv(
    "clinica_info",
    ["id", "nombre", "rnc", "direccion", "telefono", "fecha_exportacion", "version_export", "nota"],
    [[1, clinica["nombre"], clinica["rnc"], clinica["direccion"], clinica["telefono"],
      clinica["fecha_exportacion"], clinica["version_export"], nn(clinica.get("nota"))]],
)

write_csv(
    "seguros",
    ["seguro_id", "nombre", "cobertura_pct", "requiere_autorizacion"],
    [[s["seguro_id"], s["nombre"], s["cobertura_pct"], s["requiere_autorizacion"]] for s in data["catalogo_seguros"]],
)

write_csv(
    "servicios",
    ["codigo", "descripcion", "precio_lista", "categoria"],
    [[s["codigo"], s["descripcion"], s["precio_lista"], s["categoria"]] for s in data["catalogo_servicios"]],
)

write_csv(
    "doctores",
    ["doctor_id", "nombre_completo", "especialidad", "numero_licencia", "tarifa_consulta",
     "anos_experiencia", "activo", "fecha_ingreso"],
    [[d["doctor_id"], d["nombre_completo"], d["especialidad"], d["numero_licencia"], d["tarifa_consulta"],
      d["anos_experiencia"], d["activo"], d["fecha_ingreso"]] for d in data["doctores"]],
)

doctor_dias_rows = []
for d in data["doctores"]:
    for dia in d["dias_laborables"]:
        doctor_dias_rows.append([d["doctor_id"], dia])
write_csv("doctor_dias_laborables", ["doctor_id", "dia"], doctor_dias_rows)

pacientes_rows = []
alergias_rows = []
for p in data["pacientes"]:
    seguro = p.get("seguro")
    pacientes_rows.append([
        p["paciente_id"], p["cedula"], p["nombre_completo"], p["genero"], p["fecha_nacimiento"],
        p["telefono"], nn(p.get("email")), p["ciudad"], nn(p.get("tipo_sangre")),
        seguro["seguro_id"] if seguro else "",
        seguro["numero_afiliado"] if seguro else "",
        p["fecha_registro"],
    ])
    for a in p.get("alergias", []):
        alergias_rows.append([p["paciente_id"], a])

write_csv(
    "pacientes",
    ["paciente_id", "cedula", "nombre_completo", "genero", "fecha_nacimiento", "telefono", "email",
     "ciudad", "tipo_sangre", "seguro_id", "numero_afiliado", "fecha_registro"],
    pacientes_rows,
)
write_csv("paciente_alergias", ["paciente_id", "alergia"], alergias_rows)

citas_rows = []
facturas_rows = []
lineas_rows = []
for p in data["pacientes"]:
    for c in p["citas"]:
        citas_rows.append([
            c["cita_id"], p["paciente_id"], c["doctor_id"], c["fecha"], c["hora"], c["especialidad"],
            c["motivo"], c["estado"], c["duracion_minutos"], c["es_primera_vez"], nn(c.get("notas")),
        ])
        fac = c.get("factura")
        if fac:
            facturas_rows.append([
                fac["factura_id"], c["cita_id"], fac["numero"], fac["fecha_emision"], fac["subtotal"],
                fac["cubierto_por_seguro"], fac["monto_paciente"], fac["total"], fac["estado_pago"],
                nn(fac.get("metodo_pago")), nn(fac.get("fecha_pago")),
            ])
            for s in fac["servicios"]:
                lineas_rows.append([
                    fac["factura_id"], s["codigo"], s["descripcion"], s["categoria"], s["cantidad"],
                    s["precio_unitario"], s["subtotal"],
                ])

write_csv(
    "citas",
    ["cita_id", "paciente_id", "doctor_id", "fecha", "hora", "especialidad", "motivo", "estado",
     "duracion_minutos", "es_primera_vez", "notas"],
    citas_rows,
)
write_csv(
    "facturas",
    ["factura_id", "cita_id", "numero", "fecha_emision", "subtotal", "cubierto_por_seguro",
     "monto_paciente", "total", "estado_pago", "metodo_pago", "fecha_pago"],
    facturas_rows,
)
write_csv(
    "factura_lineas",
    ["factura_id", "codigo_servicio", "descripcion", "categoria", "cantidad", "precio_unitario", "subtotal"],
    lineas_rows,
)

print("\nResumen esperado:", clinica["resumen"])
print(f"Generado: {len(data['doctores'])} doctores, {len(data['pacientes'])} pacientes, "
      f"{len(citas_rows)} citas, {len(facturas_rows)} facturas, {len(lineas_rows)} lineas")
