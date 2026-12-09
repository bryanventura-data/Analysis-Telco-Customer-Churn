-- =============================================================
-- 01. Creación de la base de datos y carga de clientes
-- Fuente: data/processed/customers.csv (generado por el notebook)
-- =============================================================

CREATE DATABASE IF NOT EXISTS TelcoCustomerChurn;
USE TelcoCustomerChurn;

DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
    customerID       VARCHAR(20) PRIMARY KEY,
    gender           VARCHAR(20),
    SeniorCitizen    INT,
    Partner          VARCHAR(5),
    Dependents       VARCHAR(5),
    tenure           INT,
    PhoneService     VARCHAR(5),
    MultipleLines    VARCHAR(20),
    InternetService  VARCHAR(30),
    OnlineSecurity   VARCHAR(20),
    OnlineBackup     VARCHAR(20),
    DeviceProtection VARCHAR(20),
    TechSupport      VARCHAR(20),
    StreamingTV      VARCHAR(20),
    StreamingMovies  VARCHAR(20),
    Contract         VARCHAR(50),
    PaperlessBilling VARCHAR(5),
    PaymentMethod    VARCHAR(50),
    MonthlyCharges   DECIMAL(10,2),
    TotalCharges     DECIMAL(10,2),
    Churn            VARCHAR(5)
);

-- Carpeta desde la que MySQL permite cargar archivos.
-- Copia customers.csv en esa carpeta y ajusta la ruta de abajo.
SHOW VARIABLES LIKE 'secure_file_priv';

-- El CSV generado en Windows termina cada línea en \r\n.
-- Si lo generaste en Mac o Linux, cambia la última opción a '\n'.
LOAD DATA INFILE 'C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\customers.csv'
INTO TABLE customers
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

-- -------------------------------------------------------------
-- Validación de la carga
-- -------------------------------------------------------------

-- Debe devolver 7,032 filas.
SELECT COUNT(*) AS filas_cargadas FROM customers;

-- Churn solo debe tener 'No' (largo 2) y 'Yes' (largo 3).
-- Un largo mayor indica caracteres invisibles: revisa LINES TERMINATED BY.
SELECT Churn, LENGTH(Churn) AS largo, COUNT(*) AS clientes
FROM customers
GROUP BY Churn, LENGTH(Churn);
