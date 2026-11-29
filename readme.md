# EA4 - Integración final

Repositorio con todas las actividades que desarrollé durante el semestre, reunidas en un solo lugar y con una carpeta nueva para las pruebas de calidad de datos.

- Estudiante: Carlos A. Hernández M.
- Institución: IUDigital, Ingeniería de Software y Datos
- Año: 2026

## Qué contiene

El repositorio tiene tres actividades anteriores y las pruebas de calidad de datos que se piden en esta entrega.

| Carpeta | Materia | De qué trata |
|---|---|---|
| `EA1_DiagramaClases_CarlosHernandez` | Programación Orientada a Objetos II | Diagrama de clases UML de un sistema de biblioteca, con autores, libros y préstamos, aplicando principios SOLID |
| `EA2_CarlosHernandez_ Staging _Jardineria` | Base de Datos II | Creación de la base de datos Staging a partir de la base Jardinería, con carga y validación |
| `EA3_Carlos_Hernandez_ProcesoETL` | Base de Datos II | Proceso completo de extracción, limpieza, transformación y carga hasta llegar al data mart |
| `Prueba_Calidad_De_Datos` | Base de Datos II | Pruebas en SQL que revisan la calidad de los datos en las cuatro capas del proceso |

## Estructura de carpetas

```
EA4_CarlosHernandez_IntegracionFinal/
├── README.md
├── EA1_DiagramaClases_CarlosHernandez/
│   └── EA1_DiagramaClases_CarlosHernandez.pdf
├── EA2_CarlosHernandez_Staging_Jardineria/
│   ├── EA2_Carlos_Hernandez_Staging _Jardineria.pdf
│   ├── Backups/
│   └── Scripts/
├── EA3_Carlos_Hernandez_ProcesoETL/
│   ├── EA3_Carlos_Hernandez_ProcesoETL.pdf
│   ├── Backups/
│   └── Scripts/
└── Prueba_Calidad_De_Datos/
    ├── README.md
    ├── 01_pruebas_origen_jardineria.sql
    ├── 02_pruebas_staging.sql
    ├── 03_pruebas_limpieza.sql
    ├── 04_pruebas_datamart.sql
    └── Resultados/
        ├── README.md
        └── capturas de pantalla de cada prueba
```

Cada actividad guarda su informe en PDF, sus scripts SQL en la carpeta Scripts y sus copias de seguridad en la carpeta Backups.

## Cómo ejecutar todo

Se necesita MySQL 8.0 o superior y MySQL Workbench. Los scripts de la EA3 están numerados y se ejecutan en ese orden:

1. `00_Crear_Origen_Jardineria.sql` crea y llena la base de datos origen.
2. `01_Crear_Staging.sql` crea las tablas de Staging.
3. `02_Cargar_Staging.sql` copia los datos del origen a Staging.
4. `03_Validar_Staging.sql` compara conteos entre origen y Staging.
5. `04_Calidad_y_Transformacion.sql` revisa problemas y crea las vistas limpias.
6. `05_Crear_DataMart.sql` crea el modelo estrella.
7. `06_Cargar_DataMart.sql` llena el data mart.
8. `07_Analisis.sql` responde las consultas de análisis.

Cuando las tres bases ya existen (`jardineria`, `staging_jardineria` y `datamart_jardineria`), se ejecutan los cuatro archivos de la carpeta `Prueba_Calidad_De_Datos`, en orden y completos. Cada uno devuelve una fila por prueba con el resultado OK o FALLA.

## Resumen de las pruebas de calidad

| Capa revisada | Pruebas | OK | FALLA |
|---|---|---|---|
| Origen (jardineria) | 31 | 22 | 9 |
| Staging | 33 | 33 | 0 |
| Vistas de limpieza | 18 | 18 | 0 |
| Data mart | 22 | 22 | 0 |
| Total | 104 | 95 | 9 |

Las nueve pruebas que fallan son de la base origen, así que son problemas que los datos ya traían. El detalle y las conclusiones están en `Prueba_Calidad_De_Datos/Resultados/README.md`.
