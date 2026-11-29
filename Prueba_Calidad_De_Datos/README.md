# Resultados de las pruebas de calidad de datos

En esta carpeta están las capturas de pantalla de MySQL Workbench con el resultado de cada archivo de pruebas, y aquí explico qué se encontró y qué significa.

## Qué contiene

| Captura | Prueba que la genera | Base revisada |
|---|---|---|
| `01_pruebas_origen_jardineria.png` | `01_pruebas_origen_jardineria.sql` | jardineria |
| `02_pruebas_staging.png` | `02_pruebas_staging.sql` | staging_jardineria |
| `03_pruebas_limpieza.png` | `03_pruebas_limpieza.sql` | staging_jardineria (vistas limpias) |
| `04_pruebas_datamart.png` | `04_pruebas_datamart.sql` | datamart_jardineria |

## Resultado general

| Capa | Pruebas | OK | FALLA | Porcentaje OK |
|---|---|---|---|---|
| Origen | 31 | 22 | 9 | 71 % |
| Staging | 33 | 33 | 0 | 100 % |
| Vistas de limpieza | 18 | 18 | 0 | 100 % |
| Data mart | 22 | 22 | 0 | 100 % |
| Total | 104 | 95 | 9 | 91 % |

De las nueve fallas, dos son de nivel Crítica (O27 y O29) y siete son de nivel Advertencia.

## Lo que se encontró en la base origen

| Prueba | Hallazgo | Filas |
|---|---|---|
| O06 | Clientes sin región | 5 |
| O10 | Nombre de cliente repetido | 1 |
| O11 | Mismo producto repetido en un pedido | 1 |
| O12 | Número de línea repetido dentro de un pedido | 15 |
| O27 | Fecha de entrega anterior a la fecha del pedido | 3 |
| O28 | Fecha esperada anterior a la fecha del pedido | 4 |
| O29 | Pedidos entregados sin fecha de entrega | 3 |
| O30 | Pedidos pendientes que ya tienen fecha de entrega | 9 |
| O31 | Pedidos sin ningún detalle | 13 |

## Lo que corrigió la limpieza

La captura 03 muestra cada problema de formato antes (en Staging) y después (en las vistas limpias).

| Problema | Antes | Después |
|---|---|---|
| Nombres de producto con espacios al inicio o al final | 47 | 0 |
| Nombres de producto con espacios dobles | 38 | 0 |
| Productos con tildes dañadas | 8 | 0 |
| Clientes con tildes dañadas | 1 | 0 |
| Dimensiones vacías, pasadas a NULL | 62 | 62 |
| Descripciones vacías, pasadas a NULL | 153 | 153 |
| Segundo apellido vacío, pasado a NULL | 16 | 16 |
| Segunda dirección de oficina vacía, pasada a NULL | 3 | 3 |

Las vistas mantienen todas las filas (276 productos, 36 clientes, 31 empleados y 9 oficinas) y no cambian ningún precio ni cantidad en stock.

## Conclusión

Lo más interesante es que los datos de Jardinería tienen dos tipos de problemas distintos, y solo uno de ellos se puede arreglar sin inventar información.

El primer tipo es de formato: espacios sobrantes, tildes dañadas y textos vacíos. Son muchos (cientos de casos entre todos), pero tienen una solución clara, y las vistas limpias los dejaron en cero sin perder filas ni tocar valores numéricos.

El segundo tipo es de lógica del negocio: pedidos con la fecha de entrega antes de la fecha del pedido, pedidos entregados sin fecha de entrega, líneas repetidas y pedidos sin detalle. Son pocos, pero no se pueden corregir sin suponer una fecha o un dato que no existe. Por eso los dejé documentados y sin modificar.

Otras cosas que salen de los resultados:

**El proceso ETL no dañó nada.** Staging pasó las 33 pruebas, lo que quiere decir que es una copia fiel del origen, incluidos sus errores. Eso es lo que debe hacer una capa de Staging. Los problemas no se perdieron ni se multiplicaron en el camino.
**El data mart no se ve afectado por las fallas.** La tabla de hechos tiene 318 filas, igual que los detalles de pedido, con 8.540 unidades y 217.738,00 en ventas, y esos totales coinciden con Staging. Esto pasa porque el año sale de la fecha del pedido y las ventas salen del detalle, que son justo los datos que no fallan.
**Los 13 pedidos sin detalle son el 11 % de los 115 pedidos.** No generan ventas, así que no aparecen en el data mart, pero un conteo de pedidos hecho directamente sobre el origen daría un número distinto al de las ventas reales.
**La mayor falta de datos no aparece como falla.** Más de la mitad de los productos (153 de 276, un 55 %) no tiene descripción y 62 (un 22 %) no tienen dimensiones. Pasar esos vacíos a NULL no inventa información, pero deja claro que faltan. Las pruebas del origen solo revisan que el nombre del producto exista, así que este hueco solo se ve en las pruebas de limpieza. Una mejora para más adelante sería agregar una prueba de completitud sobre estos dos campos.

En resumen, con los datos de este caso el proceso es confiable de punta a punta, y lo que queda por mejorar está en la fuente y no en el ETL.
