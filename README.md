# Análisis de abandono de clientes en telecomunicaciones

¿Qué segmentos tienen mayor tasa de abandono y dónde conviene evaluar una acción de retención? Analicé **7,032 clientes** con Python, validé los indicadores con SQL y presenté los resultados en Power BI. En el conjunto analizado, **1,869 clientes abandonaron el servicio (26.58%)**.

**Stack:** Python · Pandas · Plotly Express · MySQL · Power BI

[Dashboard](#dashboard-en-power-bi) · [Datos y limpieza](#datos-y-limpieza) · [Consultas SQL](#validación-con-sql) · [Hallazgos](#principales-hallazgos) · [Reproducibilidad](#reproducibilidad)

## Dashboard en Power BI

Haz clic en la imagen para abrir el reporte interactivo.

[![Dashboard de abandono de clientes con indicadores y segmentación por contrato, internet y método de pago](docs/dashboard.png)](https://app.powerbi.com/view?r=eyJrIjoiYTE4OGQ2MjAtOGUxMS00MWQ1LTg0MTUtNWI5NzgzZjg0NjNiIiwidCI6ImY5MzRlNWY3LTAwODgtNGJlZS1hN2RlLWI5ZWNjNWY2OTQxZCIsImMiOjR9)

## Flujo de trabajo

```mermaid
flowchart LR
    A[CSV original] --> B[Limpieza y EDA en Python]
    B --> C[CSV procesado]
    C --> D[Validación en MySQL]
    C --> E[Dashboard en Power BI]
```

## Datos y limpieza

**Fuente:** [Telco Customer Churn - Kaggle (blastchar)](https://www.kaggle.com/datasets/blastchar/telco-customer-churn), dataset de muestra publicado por IBM. Contiene información de clientes sobre contrato, servicios, antigüedad, cargos y estado de abandono (`Churn`).

| Archivo | Clientes | Uso |
|---|---:|---|
| [`WA_Fn-UseC_-Telco-Customer-Churn.csv`](data/raw/WA_Fn-UseC_-Telco-Customer-Churn.csv) | 7,043 | Entrada del notebook |
| [`customers.csv`](data/processed/customers.csv) | 7,032 | Entrada para MySQL y Power BI |

En el [notebook de limpieza y análisis exploratorio](notebooks/telco_churn_eda.ipynb), convertí `TotalCharges` a tipo numérico y excluí **11 registros** con ese campo en blanco. Los 11 correspondían a clientes con **0 meses de antigüedad** y `Churn = No`. El número de abandonos se mantuvo en **1,869** y la tasa pasó de **26.54%** en el original a **26.58%** en el conjunto procesado.

## Validación con SQL

[Creación y carga de la tabla `customers`](sql/01_create_and_load_customers.sql) · [Consultas de análisis](sql/02_churn_analysis.sql)

| Consulta | Qué valida o analiza | Resultado destacado | Evidencia |
|---|---|---|---|
| Q1. Indicadores generales | Total de clientes, abandonos y tasa | 7,032 clientes · 1,869 abandonos · 26.58% | [CSV](sql/resultados/csv/01_indicadores_generales.csv) · [Captura](sql/resultados/capturas/01_indicadores_generales.png) |
| Q2. Contrato | Tasa por tipo de contrato y participación en el total | Mensual: 42.71% de tasa y 88.55% de los abandonos | [CSV](sql/resultados/csv/02_churn_por_contrato.csv) · [Captura](sql/resultados/capturas/02_churn_por_contrato.png) |
| Q3. Servicio de internet | Tasa por servicio y participación en el total | Fibra óptica: 41.89% de tasa y 69.40% de los abandonos | [CSV](sql/resultados/csv/03_churn_por_internet.csv) · [Captura](sql/resultados/capturas/03_churn_por_internet.png) |
| Q4. Pago mensual | Pago promedio según estado de abandono | 74.44 para quienes abandonaron y 61.31 para quienes permanecieron | [CSV](sql/resultados/csv/04_pago_mensual.csv) · [Captura](sql/resultados/capturas/04_pago_mensual.png) |
| Q5. Antigüedad | Meses promedio según estado de abandono | 17.98 meses para quienes abandonaron y 37.65 para quienes permanecieron | [CSV](sql/resultados/csv/05_antiguedad.csv) · [Captura](sql/resultados/capturas/05_antiguedad.png) |
| Q6. Contrato y servicio | Tasa, pago y antigüedad por combinación de contrato e internet | Mensual con fibra óptica: 1,162 de 2,128 clientes (54.61%) | [CSV](sql/resultados/csv/06_contrato_e_internet.csv) · [Captura](sql/resultados/capturas/06_contrato_e_internet.png) |
| Q7. Método de pago | Tasa por método de pago y participación en el total | Cheque electrónico: 45.29% de tasa y 57.30% de los abandonos | [CSV](sql/resultados/csv/07_metodo_pago.csv) · [Captura](sql/resultados/capturas/07_metodo_pago.png) |

Los KPI generales, los conteos de abandono por contrato, internet y método de pago, y los promedios de antigüedad coinciden con los valores visibles en la [captura del dashboard](docs/dashboard.png). La tarjeta de pago mensual promedio muestra **74.44**, el valor del grupo que abandonó.

## Principales hallazgos

- **Contrato mensual:** 1,655 de 3,875 clientes abandonaron el servicio (**42.71%**). Este segmento concentra el **88.55%** de todos los abandonos.
- **Fibra óptica:** 1,297 de 3,096 clientes abandonaron el servicio (**41.89%**). El segmento representa el **69.40%** de todos los abandonos.
- **Contrato mensual y fibra óptica:** 1,162 de 2,128 clientes abandonaron el servicio (**54.61%**). Es la combinación con más abandonos y la tasa más alta en la consulta de contrato y servicio.
- **Cheque electrónico:** 1,071 de 2,365 clientes abandonaron el servicio (**45.29%**). Este método de pago concentra el **57.30%** de todos los abandonos; los otros tres métodos tienen tasas entre 15.25% y 19.20%.
- **Antigüedad:** quienes abandonaron tenían en promedio **17.98 meses** de antigüedad, frente a **37.65** de quienes permanecieron. El **51.8%** de los abandonos (968 de 1,869) ocurre en clientes con 10 meses o menos.
- **Pago mensual:** quienes abandonaron pagaban en promedio **74.44**, frente a **61.31** de quienes permanecieron.

La **tasa de abandono** divide los abandonos entre todos los clientes del segmento. La **participación en el abandono total** los divide entre los 1,869 abandonos del dataset. Los segmentos de contrato, internet y método de pago se superponen.

## Recomendaciones de negocio

1. **Evaluar una acción de retención** para clientes con contrato mensual y fibra óptica. Medir su efecto mediante un piloto con grupo de control.
2. **Desglosar ese segmento por antigüedad, pago mensual y método de pago.** Comparar el tamaño, el número de abandonos y la tasa de cada subgrupo antes de elegir a quién dirigir la acción.
3. **Revisar la experiencia de pago con cheque electrónico.** Comparar si su tasa se mantiene alta dentro de cada tipo de contrato antes de proponer un cambio de método de pago.

## Reproducibilidad

1. Instala Jupyter, Pandas y Plotly. Desde `notebooks/`, ejecuta [`telco_churn_eda.ipynb`](notebooks/telco_churn_eda.ipynb). El notebook lee el CSV de `data/raw/` y genera `data/processed/customers.csv`.
2. En MySQL, revisa `secure_file_priv`, copia el CSV procesado en esa carpeta y ajusta la ruta en el [script de creación y carga](sql/01_create_and_load_customers.sql). El script usa `LINES TERMINATED BY '\r\n'` porque el CSV se generó en Windows; si lo generas en Mac o Linux, cámbialo a `'\n'`. Al final, el script valida que se carguen **7,032 filas**.
3. Ejecuta el [script de análisis](sql/02_churn_analysis.sql). Los resultados deben coincidir con los archivos de [`sql/resultados/csv/`](sql/resultados/csv).
4. Abre el [reporte de Power BI](https://app.powerbi.com/view?r=eyJrIjoiYTE4OGQ2MjAtOGUxMS00MWQ1LTg0MTUtNWI5NzgzZjg0NjNiIiwidCI6ImY5MzRlNWY3LTAwODgtNGJlZS1hN2RlLWI5ZWNjNWY2OTQxZCIsImMiOjR9) y compara los KPI generales con la consulta Q1.

## Limitaciones

- El análisis describe asociaciones observadas en el conjunto de datos. Para estimar el efecto de una acción de retención se necesita una prueba con seguimiento posterior.
- El dataset es una muestra sin fechas, por lo que no permite analizar la evolución del abandono en el tiempo.
- La comparación entre SQL y Power BI se realizó sobre los valores visibles en la captura publicada.

## Siguientes pasos

- Analizar el cheque electrónico dentro de cada tipo de contrato para separar su efecto del contrato mensual.
- Analizar la tasa de abandono por tramos de antigüedad (0-6, 7-12, 13-24 meses, etc.).
- Entrenar un modelo de clasificación (por ejemplo, regresión logística) para estimar la probabilidad de abandono de cada cliente.

## Autor

Bryan Ventura | Ingeniería Industrial · Data Analytics · Business Intelligence

[GitHub](https://github.com/bryanventura-data) · [LinkedIn](https://www.linkedin.com/in/bryanventuravela/)
