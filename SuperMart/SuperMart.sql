/*
The Case Study

Company: SuperMart Retail,a US-based seller of Furniture,Office Supplies and Technology to Consumers,Corporates and Home Offices across 4 regions.

Situation: Sales have grown over the last few years but the CFO suspects profit isn't growing at the same pace. The leadership team has asked for a data-driven review.
Business problem: Why is profit not keeping pace with sales, and where should we act to improve profitability without hurting growth?
Stakeholders: CEO (overall health), Sales Head (regions, segments), Merchandising Head (products,discounts), Operations Head(shipping).

*/





--create database superstore
--use superstore

select * from dim_customer
select * from dim_date
select * from dim_location
select * from dim_product

select * from dim_location
select * from fact_sales
select * from product_analysis
select * from location_analysis




-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--DATA QUALITY CHECK

select count (*) as totalrows, sum(case when sales is null or profit is null then 1 else 0 end) as metrics
                        
from fact_sales


SELECT sales_id, order_id, product_id, quantity, sales, COUNT(*) as errors
FROM fact_sales
GROUP BY sales_id, order_id, product_id, quantity, sales
HAVING COUNT(*) > 1;

SELECT COUNT(*) as errors FROM fact_sales WHERE ship_date < order_date;

SELECT PRODUCT_id, count(distinct product_name) as x
from dim_product
group by product_id
having count(distinct product_name)>1;

-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
select f.sales_id,f.ship_mode,f.delivery_days,f.quantity,f.sales,f.discount,round(f.profit,3) as profitt,
		p.product_name, p.category,p.sub_category,
		l.country,l.region,l.state,l.city into overall

from fact_sales f
left join dim_product p
on f.product_id = p.product_id
left join dim_location l
on l.location_id = f.location_id

select * from overall

-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
select  f.sales_id,f.ship_mode,f.delivery_days,f.quantity,f.sales,f.discount,round(f.profit,3) as profitt,
		p.product_name,p.category,p.sub_category into product_analysis
		from fact_sales f
		left join dim_product p
		on f.product_id = p.product_id
		
SELECT
    category,sub_category,product_name,round(sum(sales),2) AS max_sales
FROM product_analysis
GROUP BY category, sub_category, product_name
order by  round(sum(sales),2) desc

-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

select  f.sales_id,f.ship_mode,f.delivery_days,f.quantity,f.sales,f.discount,round(f.profit,3) as profitt,
		l.country,l.region,l.state,l.city into location_analysis
from fact_sales f
left join dim_location l
on l.location_id = f.location_id;


-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
create view kpis as

SELECT ROUND(SUM(sales),0) AS total_sales,
       ROUND(SUM(profit),0) AS total_profit,
       ROUND(100*SUM(profit)/SUM(sales),2) AS margin_pct,
       COUNT(DISTINCT order_id) AS orders,
       COUNT(DISTINCT customer_id) AS customers,
       ROUND(SUM(sales)/COUNT(DISTINCT order_id),2) AS aov
FROM fact_sales;

select * from kpis


/*RESULTS

total_sales	total_profit	margin_pct	orders	customers	aov
4226793	    601304	        14.23	    5000	701     	845.36
*/


-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--Top selling product in each category and sub-category


create view prodview as

SELECT category, sub_category, product_name, round(sum(sales),1) AS max_sales
FROM product_analysis
GROUP BY category, sub_category, product_name;
--order by  round(sum(sales),2) desc


CREATE VIEW V_TOPPRODUCTS as 

with ctemaxx as
(
select * , rank() over ( partition by category,sub_category
order by max_sales desc ) as rnk
  from prodview)

 select category,sub_category,product_name,max_sales
 from ctemaxx
 where rnk = 1;

/*RESULTS

category	        sub_category	product_name	                 max_sales	
Furniture	        Bookcases	    Canon Pro Bookcase 324	        71779.3	    
Furniture	        Chairs	        Xerox Heavy-Duty Chair 350	    46741.1	    
Furniture	        Furnishings	    Bevis Heavy-Duty Furnishing 961	18599.7	    
Furniture	        Tables	        Global Deluxe Table 489     	56618.7	    
Office Supplies 	Appliances	    Cisco Smart Appliance 735	    49765.7	    
Office Supplies	    Art	            Hon Heavy-Duty Art 265	        5969.8	    
Office Supplies	    Binders	        Canon Ergonomic Binder 548	    5667	    
Office Supplies	    Envelopes	    Avery Heavy-Duty Envelope 667	7285.2	    
Office Supplies	    Fasteners	    Eldon Pro Fastener 803	        2624.3	    
Office Supplies	    Labels	        Acme Deluxe Label 998	        3907.8	    
Office Supplies	    Paper	        Global Deluxe Paper 553	        7917.3	    
Office Supplies	    Storage	        Belkin Value Storage 140	    24679.5	    
Office Supplies	    Supplies	    Cisco Premium Supplie 411	    10784.7	    
Technology	        Accessories	    Avery Smart Accessorie 888	    27763.2	    
Technology	        Copiers	        Sauder Premium Copier 736	    312202.5	
Technology	        Machines	    Sauder Eco Machine 286	        172809.7	
Technology	        Phones	        Hon Eco Phone 783	            66877.6	    
*/




-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--DISCOUNT IMPACT


create view v_discimpact as
SELECT
    CASE
        WHEN discount = 0 THEN '0%'
        WHEN discount <= 10 THEN '1-10%'
        WHEN discount <= 20 THEN '11-20%'
        WHEN discount <= 30 THEN '21-30%'
        ELSE '30%+'
    END AS discount_band,
    COUNT(*) AS line_items,ROUND(SUM(sales), 0) AS sales,ROUND(SUM(profit), 0) AS profit,
    ROUND( 100.0 * SUM(profit) / NULLIF(SUM(sales), 0),1) AS margin_pct

FROM fact_sales
GROUP BY
    CASE
        WHEN discount = 0 THEN '0%'
        WHEN discount <= 10 THEN '1-10%'
        WHEN discount <= 20 THEN '11-20%'
        WHEN discount <= 30 THEN '21-30%'
        ELSE '30%+'
    END






/*RESULTS

discount_band	line_items	sales	    profit	    margin_pct
0%	            7059	    2745276	    674335	    24.6
1-10%	        886	        299918	    35583	    11.9
11-20%	        1899	    665071	    8257	    1.2
21-30%	        698	        218266	    -23387	    -10.7
30%+	        1162	    298262	    -93483	    -31.3
*/
-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--SUBCATEGORY PROFITABILITY

create view V_subcatprofit as
SELECT
    p.category,p.sub_category,
    ROUND(SUM(f.sales), 0) AS sales, ROUND(SUM(f.profit), 0) AS profit,

    ROUND(100.0 * SUM(f.profit) / NULLIF(SUM(f.sales), 0), 1) AS margin_pct,

    ROUND(AVG(f.discount) * 100, 1) AS avg_discount_pct

FROM fact_sales f
JOIN dim_product p ON f.product_id = p.product_id
--WHERE PROFIT<0 (to find loss making subcategories)
GROUP BY p.category,p.sub_category
--ORDER BY profit;

/*RESULTS 

category	         sub_category	sales	profit	margin_pct	avg_discount_pct
Technology	         Machines	    284310	-43768	-15.4	2701.300000
Furniture	         Bookcases	    147692	-31171	-21.1	2725.300000
Furniture	         Tables	134643	-30080	-22.3	3010.   500000
Technology	         Phones	125720	-18790	-14.9	3522.   700000
Furniture	         Chairs	91422	-15334	-16.8	3271.   600000
Office Supplies	     Storage	    34312	-5135	-15	    3921.100000
Office Supplies	     Appliances	    26387	-3676	-13.9	4138.700000
Office Supplies	     Supplies	    18192	-3644	-20	    2991.400000
Furniture	         Furnishings	13868	-1844	-13.3	4475.200000
Office Supplies	     Binders	    9358	-1176	-12.6	4700.000000
Technology	         Accessories	14123	-710	-5	    2536.400000
Technology	         Copiers	    12481	-116	-0.9	3000.000000
Office Supplies	     Paper	        244	    -8	    -3.4	3000.000000
Office Supplies	     Art	        173	    -4	    -2.2	3000.000000
Office Supplies	     Fasteners	    66	    -2	    -3.8	3000.000000
Office Supplies	     Envelopes	    64	    0	    -0.7	3000.000000
Office Supplies    	 Labels	        144	    0	    -0.1	3000.000000
*/

-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--Profit per country and region

create view kpilocation as

with cte3 as (
select sales_id, country, region, round(sum(sales),2) as totalsales
from location_analysis
group by sales_id, country,region)

select country,region,totalsales, avg(totalsales) over (partition by country ) as avgcountrysales, avg(totalsales) over (partition by country,region ) as avgregionsales
from cte3 ;


select * from kpilocation


 -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

--Profit per ship mode in each region and state


 WITH cte AS
(
    SELECT
        ship_mode,region,state,SUM(profitt) AS profit
    FROM location_analysis
    GROUP BY ship_mode, region, state
)
SELECT
    ship_mode,region,state,profit,SUM(profit) OVER (PARTITION BY region, state) AS Total_region_state_profit
FROM cte;


/*RESULT

ship_mode	    region	state	        profit	Total_region_state_profit
First Class	    Central	Illinois	    1869.09	    21143.85
Second Class	Central	Illinois	    2504.4	    21143.85
Same Day	    Central	Illinois	    1475.25 	21143.85
Standard Class	Central	Illinois	    15295.11	21143.85
First Class 	Central	Michigan	    3913.05	    15725.37
Standard Class	Central	Michigan	    9276.92	    15725.37
Same Day	    Central	Michigan	    192.39	    15725.37
Second Class	Central	Michigan	    2343.01 	15725.37
Second Class	Central	Minnesota	    10658.11	34146.06
First Class	    Central	Minnesota	    13034.32	34146.06
Standard Class	Central	Minnesota	    9692.12	    34146.06
Same Day	    Central	Minnesota	    761.51	    34146.06
Second Class	Central	Texas	        340.78  	7213.59
Same Day	    Central	Texas	        130.53	    7213.59
First Class	    Central	Texas	        10421.64	7213.59
Standard Class	Central	Texas	        -3679.36	7213.59
First Class	    Central	Wisconsin	    2842.08	    28679.54
Same Day	    Central	Wisconsin	    2401.35	    28679.54
Second Class	Central	Wisconsin	    1781.35	    28679.54
Standard Class	Central	Wisconsin	    21654.76	28679.54
Standard Class	East	Massachusetts	19734.77	29851.05
Same Day	    East	Massachusetts	-215.76 	29851.05
First Class	    East	Massachusetts	1364.42	    29851.05
Second Class	East	Massachusetts	8967.62	    29851.05
Same Day	    East	New York	    1008.95	    41468.38
Standard Class	East	New York	    23296.92	41468.38
First Class	    East	New York	    641.52	    41468.38
Second Class	East	New York	    16520.99	41468.38
First Class	    East	Ohio	        1853.67	    14268.65
Second Class	East	Ohio	        3130.93 	14268.65
Standard Class	East	Ohio	        9696.190	14268.65
Same Day	    East	Ohio	        -412.14 	14268.65
Same Day	    East	Pennsylvania	3170.16	    48769.17
Standard Class	East	Pennsylvania	29158.68	48769.17
Second Class	East	Pennsylvania	14266.56	48769.17
First Class	    East	Pennsylvania	2173.77	    48769.17
First Class 	East	Vermont     	2516.88	    20465.49
Standard Class	East	Vermont     	9872.36	    20465.49
Same Day	    East	Vermont	        1183.26	    20465.49
Second Class	East	Vermont	        6892.99	    20465.49
Standard Class	South	Florida	        6491.7	    13139.43
Same Day	    South	Florida	        687.87	    13139.43
Second Class	South	Florida     	2234.63	    13139.43
First Class	    South	Florida	        3725.23	    13139.43
Standard Class	South	Georgia	        8473.26	    19503.14
Same Day	    South	Georgia	        530	        19503.14
First Class	    South	Georgia	        7375.59	    19503.14
Second Class	South	Georgia	        3124.29	    19503.14
Second Class	South	North Carolina	1039.2	    37073.87
Same Day	    South	North Carolina	11478.99	37073.87
Standard Class	South	North Carolina	23451.6	    37073.87
First Class	    South	North Carolina	1104.08	    37073.87
First Class 	South	Tennessee	    370.1	    10115.67
Second Class	South	Tennessee	    5540.93	    10115.67
Same Day	    South	Tennessee	    -1089.98	10115.67
Standard Class	South	Tennessee	    5294.62	    10115.67
Second Class	South	Virginia	    11451.84	22486.78
First Class	    South	Virginia	    2100.54	    22486.78
Standard Class	South	Virginia	    6317.68	    22486.78
Same Day	    South	Virginia	    2616.72 	22486.78
Second Class	West	Arizona	        1353.21 	49272.68
Same Day	    West	Arizona	        682.5	    49272.68
Standard Class	West	Arizona	        29015.71	49272.68
First Class	    West	Arizona	        18221.26	49272.68
Same Day	    West	California	    660.47	    50596.38
Standard Class	West	California	    25396.6	    50596.38
Second Class	West	California	    18995.12	50596.38
First Class	    West	California	    5544.19	    50596.38
First Class	    West	Colorado	    2539.56 	37312.02
Same Day	    West	Colorado	    2440.26	    37312.02
Second Class	West	Colorado	    7135.03	    37312.02
Standard Class	West	Colorado	    25197.17	37312.02
First Class	    West	Oregon	        4521.59	    29273.86
Second Class	West	Oregon	        5690.29	    29273.86
Standard Class	West	Oregon	        17713.9 	29273.86
Same Day	    West	Oregon	        1348.08	    29273.86
Same Day	    West	Washington  	689.02	    70798.85
Standard Class	West	Washington	    57637.04	70798.85
First Class	    West	Washington	    4416.85	    70798.85
Second Class	West	Washington	    8055.94	    70798.85
*/


---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

--select * from fact_sales
--select * from dim_date;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

--MoM% and YoY% growth


create view v_timeanalysis as

WITH m AS (
    SELECT
        d.year,d.month_num,d.year_month,
        SUM(f.sales) AS sales,SUM(f.profit) AS profit
    FROM fact_sales f
    JOIN dim_date d ON d.date_key = f.order_date
    GROUP BY d.year,d.month_num,d.year_month
         )
SELECT year_month, ROUND(sales, 0) AS sales,
                   ROUND(profit, 0) AS profit,
            ROUND(100.0 * (sales - LAG(sales) OVER (ORDER BY year_month))  /   NULLIF(LAG(sales) OVER (ORDER BY year_month), 0),1) AS mom_pct,
            ROUND(100.0 * (sales - LAG(sales, 12) OVER (ORDER BY year_month))  /   NULLIF(LAG(sales, 12) OVER (ORDER BY year_month), 0),1) AS yoy_pct
FROM m

select * from v_timeanalysis


/*RESULT

year_month	sales	profit	mom_pct	yoy_pct
2014-01 	44706	6431	NULL	NULL
2014-02	    39170	3384	-12.4	NULL
2014-03	    89686	24469	129	    NULL
2014-04	    48384	4783	-46.1	NULL
2014-05	    75832	13841	56.7	NULL
2014-06	    20147	3026	-73.4	NULL
2014-07	    62537	10591	210.4	NULL
2014-08	    32609	2978	-47.9	NULL
2014-09	    122123	18453	274.5	NULL
2014-10	    107503	20451	-12	    NULL
2014-11	    92647	9057	-13.8	NULL
2014-12	    80646	8643	-13	    NULL
2015-01	    75893	21164	-5.9	69.8
2015-02	    29342	6560	-61.3	-25.1
2015-03	    47975	9892	63.5	-46.5
2015-04	    35271	3751	-26.5	-27.1
2015-05	    22142	2186	-37.2	-70.8
2015-06	    61457	7635	177.6	205
2015-07 	60288	5347	-1.9	-3.6
2015-08 	31622	3023	-47.5	-3
2015-09	    97131	17489	207.2	-20.5
2015-10	    207466	55126	113.6	93
2015-11	    104511	20308	-49.6	12.8
2015-12	    148608	18330	42.2	84.3
2016-01 	53723	5877	-63.8	-29.2
2016-02 	64691	14164	20.4	120.5
2016-03	    82023	3512	26.8	71
2016-04	    105044	22454	28.1	197.8
2016-05	    101768	10788	-3.1	359.6
2016-06	    100313	15470	-1.4	63.2
2016-07	    105159	12322	4.8	    74.4
2016-08 	148989	8040	41.7	371.2
2016-09	    78317	10461	-47.4	-19.4
2016-10	    124283	17972	58.7	-40.1
2016-11	    108973	10318	-12.3	4.3
2016-12	    153528	13304	40.9	3.3
2017-01	    45960	9499	-70.1	-14.5
2017-02	    34243	2189	-25.5	-47.1
2017-03	    97090	12491	183.5	18.4
2017-04	    96185	13280	-0.9	-8.4
2017-05	    122946	10169	27.8	20.8
2017-06	    119321	12295	-2.9	18.9
2017-07	    87349	9827	-26.8	-16.9
2017-08	    97854	16408	12	    -34.3
2017-09	    119028	14483	21.6	52
2017-10	    151961	23530	27.7	22.3
2017-11	    123139	15408	-19	    13
2017-12	    167212	20125	35.8	8.9

*/


---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------


--select * from product_analysis
--select * from fact_sales
--select * from dim_date;

---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

--changing fact_sales column of discount from varchar to decimal

update fact_sales
set discount =  replace(discount, '%', '')
alter table fact_sales
alter column discount decimal(10,2)


---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--RFM customer segmentation


CREATE OR ALTER PROCEDURE customer_rfm @customer_id varchar(50)
AS
BEGIN
    WITH base AS (
        SELECT customer_id,DATEDIFF(DAY,  MAX(order_date),  (SELECT MAX(order_date) FROM fact_sales)) AS recency,
               COUNT(DISTINCT order_id) AS frequency , SUM(sales) AS monetary
        FROM fact_sales
        GROUP BY customer_id
    ),
    scored AS (
        SELECT *,
            NTILE(5) OVER (ORDER BY recency DESC) AS r,
            NTILE(5) OVER (ORDER BY frequency) AS f,
            NTILE(5) OVER (ORDER BY monetary) AS m
        FROM base
    )
    SELECT
        customer_id,recency,frequency,ROUND(monetary, 0) AS monetary,r, f, m,
        CASE
            WHEN r >= 4 AND f >= 4 AND m >= 4 THEN 'Champions'
            WHEN r >= 3 AND f >= 3 THEN 'Loyal'
            WHEN r <= 2 AND f >= 3 THEN 'At Risk'
            WHEN r <= 2 AND f <= 2 THEN 'Lost'
            ELSE 'Potential'
        END AS segment
    FROM scored
    WHERE TRIM(customer_id) = TRIM(@customer_id);

END;
GO

exec customer_rfm @customer_id ='FH-12212';


/*RESULT

customer_id	recency	frequency	monetary	r	f	m	segment
FH-12212	361	1	177	2	1	1	Lost

*/


------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

--what share of sales comes from the top 20% of customers?(PARETO)

CREATE VIEW V_PARETO AS

WITH c AS (
    SELECT
       customer_id, SUM(sales) AS s 
    FROM fact_sales
    GROUP BY customer_id
),
r AS (
    SELECT*, SUM(s) OVER (ORDER BY s DESC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) * 1.0 / SUM(s) OVER () AS cum_share,
            ROW_NUMBER() OVER (ORDER BY s DESC) * 1.0/ COUNT(*) OVER () AS cust_pct
    FROM c
)
SELECT
    ROUND(MAX(cum_share) * 100, 1) AS pct_sales_from_top20pct_customers
FROM r
WHERE cust_pct <= 0.2;



-- 76% sales comes from top 20% customers.

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

--Cohort

CREATE VIEW V_cohort_analysis as
WITH first_o AS (
    SELECT
        customer_id, DATEFROMPARTS( YEAR(MIN(order_date)) , MONTH(MIN(order_date)) , 1) AS cohort
    FROM fact_sales 
    GROUP BY customer_id
),
act AS (
    SELECT DISTINCT f.customer_id,fo.cohort,
            DATEDIFF( MONTH , fo.cohort , DATEFROMPARTS(YEAR(f.order_date),MONTH(f.order_date),1)) AS month_idx

    FROM fact_sales f
    JOIN first_o fo ON f.customer_id = fo.customer_id
)

SELECT TOP 10 cohort,month_idx,COUNT(*) AS active_customers
FROM act
GROUP BY cohort,month_idx

SELECT TOP 10 *
FROM v_cohort_analysis
ORDER BY cohort, month_idx;






/*RESULTS (TOP10)

cohort  	month_idx	active_customers
2014-01-01  	0	        41
2014-01-01	    1	        7
2014-01-01	    2	        10
2014-01-01	    3	        11
2014-01-01	    4	        8
2014-01-01	    5	        6
2014-01-01	    6	        12
2014-01-01	    7	        8
2014-01-01	    8	        10
2014-01-01	    9	        13

*/

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

--Shipping performance

create view v_shippinganalysis as
SELECT 
    ship_mode,
    ROUND(AVG(delivery_days), 1) AS avg_days,
    ROUND(100.0 * SUM(CASE WHEN delivery_days > 5 THEN 1 ELSE 0 END) 
        / COUNT(*), 1) AS pct_late_over_5d
FROM fact_sales
GROUP BY ship_mode;



/*RESULTS

ship_mode	    avg_days	pct_late_over_5d
First Class	    2	        0.0
Same Day	    0	        0.0
Standard Class	5	        50.5
Second Class	3	        0.0

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------