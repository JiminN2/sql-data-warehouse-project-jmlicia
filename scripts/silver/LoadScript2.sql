

INSERT into silver.crm_prd_info (
prd_id,
cat_id,
prd_key,
prd_nm,
prd_cost,
prd_line,
prd_start_dt,
prd_end_dt
)
SELECT
prd_id,
replace(substring(prd_key, 1, 5 ),'-','_') as cat_id,
substring(prd_key, 7, len(prd_key)) as prd_key,
prd_nm,
isnull(prd_cost, 0) as prd_cost,
case upper(trim(prd_line))
WHEN 'M' then 'Mountain'
when 'R' then 'Road'
when 'S' then 'Other Sales'
when 'T' then 'Touring'
else 'n/a'
end as prd_line,
cast (prd_start_dt AS DATE) as prd_start_dt,
cast (lead(prd_start_dt) over (partition by prd_key order by prd_start_dt) -1 as date)
as prd_end_dt
from bronze.crm_prd_info cpi 

-----------------------------------------------------------------------------------------------------------------------------------------------
-- Qualilty Checks

-- check for Nulls or Negative numbers
-- Expectation: No Results
select prd_nm, prd_cost
from silver.crm_prd_info cpi 
where prd_cost < 0 or prd_cost is null

-- Data Standardization & Consistency
select distinct prd_line
from silver.crm_prd_info cpi 

-- Check for Invalid Date Orders
-- the start always smaller than the end. 
select *
from silver.crm_prd_info cpi
where prd_end_dt < prd_start_dt

-- Quality Checks
-- Expectation: No Results
select 
prd_id,
count(*)
from silver.crm_prd_info cpi 
group by cpi.prd_id 
having count(*) > 1 or prd_id is null 

-- prd_nm 앞뒤에 불필요한 공백이 있는 행을 찾는 검사
select prd_nm
from silver.crm_prd_info cpi 
where prd_nm != trim(prd_nm)

select *
from silver.crm_prd_info cpi 
