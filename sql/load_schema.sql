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
FROM crm_staging.accounts;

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
FROM crm_staging.products;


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
FROM crm_staging.sales_teams;

-- load data into fact_sales_pipeline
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
FROM crm_staging.sales_pipeline s
JOIN crm_db.dim_account a
    ON s.account = a.account_name
JOIN crm_db.dim_product p
    ON s.product = p.product_name
JOIN crm_db.dim_sales_agent sa
    ON s.sales_agent = sa.sales_agent_name;
    

