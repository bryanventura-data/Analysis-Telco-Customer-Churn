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

El dataset contiene información de clientes sobre contrato, servicios, antigüedad, cargos y estado de abandono (`Churn`).

| Archivo | Clientes | Uso |
|---|---:|---|
| [`WA_Fn-UseC_-Telco-Customer-Churn.csv`](data/raw/WA_Fn-UseC_-Telco-Customer-Churn.csv) | 7,043 | Entrada del notebook |
| [`customers.csv`](data/processed/customers.csv) | 7,032 | Entrada para MySQL y Power BI |

En el [notebook de limpieza y análisis exploratorio](notebooks/telco_churn_eda.ipynb), convertí `TotalCharges` a tipo numérico y excluí **11 registros** con ese campo en blanco. Los 11 correspondían a clientes con **0 meses de antigüedad** y `Churn = No`. El número de abandonos se mantuvo en **1,869** y la tasa pasó de **26.54%** en el original a **26.58%** en el conjunto procesado.

## Validación con SQL

[Creación y carga de la tabla `customers`](sql/01_create_and_load_customers.sql) · [Consultas de análisis](sql/02_churn_analysis.sql)

| Consulta | Qué valida o analiza | Resultado destacado |
|---|---|---|
| Q1. Indicadores generales | Total de clientes, abandonos y tasa | 7,032 clientes · 1,869 abandonos · 26.58% |
| Q2. Contrato | Abandonos por tipo de contrato y participación en el total | Contrato mensual: 1,655 abandonos, equivalentes al 88.55% del total |
| Q3. Servicio de internet | Clientes, abandonos y tasa por servicio | Fibra óptica: 1,297 abandonos entre 3,096 clientes (41.89%) |
| Q4. Pago mensual | Pago promedio según estado de abandono | 74.44 para quienes abandonaron y 61.31 para quienes permanecieron |
| Q5. Antigüedad | Meses promedio según estado de abandono | 17.98 meses para quienes abandonaron y 37.65 para quienes permanecieron |
| Q6. Contrato y servicio | Abandonos y promedios por combinación de contrato e internet | Contrato mensual con fibra óptica: 1,162 abandonos entre 2,128 clientes |

Los KPI generales, los conteos de abandono por contrato e internet y los promedios de antigüedad coinciden con los valores visibles en la [captura del dashboard](docs/dashboard.png). La tarjeta de pago mensual promedio muestra **74.44**, el valor del grupo que abandonó.

## Principales hallazgos

- **Contrato mensual:** 1,655 de 3,875 clientes abandonaron el servicio (**42.71%**). Este segmento concentra el **88.55%** de todos los abandonos.
- **Fibra óptica:** 1,297 de 3,096 clientes abandonaron el servicio (**41.89%**). El segmento representa el **69.40%** de todos los abandonos.
- **Contrato mensual y fibra óptica:** 1,162 de 2,128 clientes abandonaron el servicio (**54.61%**). Es la combinación con más abandonos en la consulta de contrato y servicio.
- **Antigüedad y pago mensual:** quienes abandonaron tenían menor antigüedad promedio (**17.98 frente a 37.65 meses**) y un pago mensual promedio más alto (**74.44 frente a 61.31**).

La **tasa de abandono** divide los abandonos entre todos los clientes del segmento. La **participación en el abandono total** los divide entre los 1,869 abandonos del dataset. Los segmentos de contrato mensual y fibra óptica se superponen.

## Recomendaciones de negocio

1. **Evaluar una acción de retención** para clientes con contrato mensual y fibra óptica. Medir su efecto mediante un piloto con grupo de control.
2. **Desglosar ese segmento por antigüedad y pago mensual.** Comparar el tamaño, el número de abandonos y la tasa de cada subgrupo antes de elegir a quién dirigir la acción.

## Reproducibilidad

1. Instala Jupyter, Pandas y Plotly. Desde `notebooks/`, ejecuta [`telco_churn_eda.ipynb`](notebooks/telco_churn_eda.ipynb). El notebook lee el CSV de `data/raw/` y genera `data/processed/customers.csv`.
2. En MySQL, revisa `secure_file_priv` si vas a usar `LOAD DATA INFILE`. Ajusta la ruta del CSV procesado y ejecuta primero el [script de creación y carga](sql/01_create_and_load_customers.sql).
3. Ejecuta el [script de análisis](sql/02_churn_analysis.sql). La primera consulta debería devolver **7,032 clientes**, **1,869 abandonos** y **26.58%**.
4. Abre el [reporte de Power BI](https://app.powerbi.com/view?r=eyJrIjoiYTE4OGQ2MjAtOGUxMS00MWQ1LTg0MTUtNWI5NzgzZjg0NjNiIiwidCI6ImY5MzRlNWY3LTAwODgtNGJlZS1hN2RlLWI5ZWNjNWY2OTQxZCIsImMiOjR9) y compara los KPI generales con la consulta SQL.

## Limitaciones

El análisis describe asociaciones observadas en el conjunto de datos. Para estimar el efecto de una acción de retención se necesita una prueba con seguimiento posterior. La comparación entre SQL y Power BI se realizó sobre los valores visibles en la captura publicada.

## Autor

Bryan Ventura · [GitHub](https://github.com/bryanventura-data) · [LinkedIn](https://www.linkedin.com/in/bryanventuravela/)
