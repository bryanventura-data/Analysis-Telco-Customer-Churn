-- =============================================================
-- 02. Análisis de abandono de clientes (churn)
-- Tabla: TelcoCustomerChurn.customers (7,032 clientes)
--
-- Definiciones:
--   churn_rate          = abandonos del segmento / clientes del segmento
--   pct_del_total_churn = abandonos del segmento / abandonos totales (1,869)
-- =============================================================

USE TelcoCustomerChurn;

-- Q1. Indicadores generales
-- Esperado: 7,032 clientes · 1,869 abandonos · 26.58%
SELECT
    COUNT(*) AS total_clientes,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churn_clientes,
    ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS churn_rate
FROM customers;


-- Q2. Tipo de contrato
-- Tasa de abandono por contrato y su participación en el abandono total.
SELECT
    Contract,
    COUNT(*) AS total_clientes,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churn_clientes,
    ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS churn_rate,
    ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 /
        (SELECT COUNT(*) FROM customers WHERE Churn = 'Yes'), 2) AS pct_del_total_churn
FROM customers
GROUP BY Contract
ORDER BY churn_rate DESC;


-- Q3. Servicio de internet
SELECT
    InternetService,
    COUNT(*) AS total_clientes,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churn_clientes,
    ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS churn_rate,
    ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 /
        (SELECT COUNT(*) FROM customers WHERE Churn = 'Yes'), 2) AS pct_del_total_churn
FROM customers
GROUP BY InternetService
ORDER BY churn_rate DESC;


-- Q4. Pago mensual promedio según estado de abandono
SELECT
    Churn,
    ROUND(AVG(MonthlyCharges), 2) AS pago_mensual_promedio
FROM customers
GROUP BY Churn;


-- Q5. Antigüedad promedio (meses) según estado de abandono
SELECT
    Churn,
    ROUND(AVG(tenure), 2) AS antiguedad_promedio_meses
FROM customers
GROUP BY Churn;


-- Q6. Combinación de contrato y servicio de internet
-- Ordenado por número de abandonos; incluye la tasa de cada combinación.
SELECT
    Contract,
    InternetService,
    COUNT(*) AS total_clientes,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churn_clientes,
    ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS churn_rate,
    ROUND(AVG(MonthlyCharges), 2) AS pago_mensual_promedio,
    ROUND(AVG(tenure), 2) AS antiguedad_promedio_meses
FROM customers
GROUP BY Contract, InternetService
ORDER BY churn_clientes DESC;


-- Q7. Método de pago
SELECT
    PaymentMethod,
    COUNT(*) AS total_clientes,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churn_clientes,
    ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS churn_rate,
    ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 /
        (SELECT COUNT(*) FROM customers WHERE Churn = 'Yes'), 2) AS pct_del_total_churn
FROM customers
GROUP BY PaymentMethod
ORDER BY churn_rate DESC;
