-- create database
CREATE DATABASE IF NOT EXISTS crm_db;

USE crm_db;

-- create tables
CREATE TABLE dim_account (
    account_key INT AUTO_INCREMENT PRIMARY KEY,
    account_name VARCHAR(150) NOT NULL,
    sector VARCHAR(100),
    year_established INT,
    revenue DECIMAL(12,2),
    employees INT,
    office_location VARCHAR(100),
    subsidiary_of VARCHAR(150),
    UNIQUE (account_name)
);

CREATE TABLE dim_product (
    product_key INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(150) NOT NULL,
    series VARCHAR(100),
    sales_price DECIMAL(12,2),
    UNIQUE (product_name)
);

CREATE TABLE dim_sales_agent (
    sales_agent_key INT AUTO_INCREMENT PRIMARY KEY,
    sales_agent_name VARCHAR(150) NOT NULL,
    manager VARCHAR(150),
    regional_office VARCHAR(100),
    UNIQUE (sales_agent_name)
);

CREATE TABLE fact_sales_pipeline (
    sales_key BIGINT AUTO_INCREMENT PRIMARY KEY,
    opportunity_id VARCHAR(50) NOT NULL,

    account_key INT NOT NULL,
    product_key INT NOT NULL,
    sales_agent_key INT NOT NULL,

    deal_stage VARCHAR(50),
    engage_date DATE,
    close_date DATE,
    close_value DECIMAL(14,2),

    FOREIGN KEY (account_key) REFERENCES dim_account(account_key),
    FOREIGN KEY (product_key) REFERENCES dim_product(product_key),
    FOREIGN KEY (sales_agent_key) REFERENCES dim_sales_agent(sales_agent_key)
);

-- load data into dim_account
INSERT INTO crm_db.dim_account (
    account_name,
    sector,
    year_established,
    revenue,
    employees,
    office_location,
    subsidiary_of
)
SELECT DISTINCT
    account,
    sector,
    year_established,
    revenue,
    employees,
    office_location,
    subsidiary_of
FROM crm_staging.stg_accounts;

 -- load data into dim_product
INSERT INTO crm_db.dim_product (
    product_name,
    series,
    sales_price
)
SELECT DISTINCT
    product,
    series,
    sales_price
FROM crm_staging.stg_products;


-- load data into sales_agent
INSERT INTO crm_db.dim_sales_agent (
    sales_agent_name,
    manager,
    regional_office
)
SELECT DISTINCT
    sales_agent,
    manager,
    regional_office
FROM crm_staging.stg_sales_teams;

INSERT INTO crm_db.fact_sales_pipeline (
    opportunity_id,
    account_key,
    product_key,
    sales_agent_key,
    deal_stage,
    engage_date,
    close_date,
    close_value
)
SELECT
    s.opportunity_id,
    a.account_key,
    p.product_key,
    sa.sales_agent_key,
    s.deal_stage,
    s.engage_date,
    s.close_date,
    s.close_value
FROM crm_staging.stg_sales_pipeline s
JOIN crm_db.dim_account a
    ON s.account = a.account_name
JOIN crm_db.dim_product p
    ON s.product = p.product_name
JOIN crm_db.dim_sales_agent sa
    ON s.sales_agent = sa.sales_agent_name;
    

