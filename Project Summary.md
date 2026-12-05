**SuperMart Retail: Profitability Analysis (SQL + Power BI)**

>Sales grew every year. Profit did not. This project finds out why.

An end-to-end business analysis project: a business case, a SQL Server star schema, analytical queries, a Power BI dashboard and a written report with quantified recommendations.


**Table of Contents**
1. Business Problem
2. Key Findings
3. Recommendations
4. Dataset
5. Methodology
6. KPIs and DAX

 **1. Business Problem**

SuperMart Retail sells Furniture, Office Supplies and Technology to Consumer, Corporate and Home Office customers across four US regions. Between 2014 and 2017 sales grew strongly, but the CFO noticed that profit was not growing at the same pace.

**Core question:** Why is profit not keeping pace with sales, and where should the company act to improve profitability without hurting growth?

**Questions answered in this project**
1. How are sales, profit and margin trending over time?
2. Which categories, sub-categories and products make or lose money?
3. How do discounts affect profit?
4. Which regions and states underperform?
5. Who are the most valuable customers, and who is at risk of churning?
6. Are shipping modes and delivery times a problem?

>**Stakeholders:** CEO (overall health), Sales Head (regions and segments), Merchandising Head (products and discounts), Operations Head (shipping).

**2. Key Findings**
1. **Profit is flat while sales grow.** Sales rose from about $0.82M (2014) to about $1.26M (2017), while annual profit stayed near $0.15M from 2015 to 2017. Overall margin is about 14.2%. 

2. **Deep discounts destroy margin.** Margin is about 25% on undiscounted lines, falls to about 1% at 11-20% off, and turns negative above 20% (roughly -11% at 21-30% and -31% above 30%).
   
3. **Some sub-categories lose money.** | Tables and Bookcases are loss-making, and Machines is close to break-even despite high sales. Copiers is the standout at roughly a 32% margin.
 
4. **Some states drag profit down.** | Texas, Illinois and Ohio show weaker profitability than their sales would suggest.
 
5. **A small group of customers drives a large share of sales.** | See the Pareto and RFM analysis (`sql/04_analysis_queries.sql`, Q7 and Q8).
 

> Figures are rounded and based on the included synthetic dataset. Re-run the queries to reproduce exact values.

**3. Recommendations**

High Priority-- Cap discounts should be at 20% except for approved clearance for Merchandising. It might recover part of the losses on lines discounted above 20%.

High Priority-- Reprice or renegotiate supplier costs for Tables and Bookcases for Merchandising. It might move loss-making sub-categories toward break-even.

Medium Priority-- Run a win-back campaign for "At Risk" customers and a loyalty programme for "Champions" in Sales. It might protect revenue from the most valuable customers.

Medium Priority-- Investigate cost-to-serve in Texas, Illinois and Ohio. It would improve regional margin.

Low Priority-- Move customers to faster shipping modes only where late rates justify the cost as better service levels at controlled cost.

**Some other recommendations**

Sales are growing faster than profit. Sales rose from about $0.82M in 2014 to about $1.26M in 2017, but annual profit stayed near $0.15M from 2015 to 2017.

Profit margin is shrinking. Overall margin is about 14.2%, and the margin-by-year chart shows it falling as sales grow.

Sales are seasonal. Revenue peaks in September and in November-December, so those months carry the year.

Regional contribution is uneven. West and East lead on sales. Check the margin label on each region to see whether the biggest region is also the most profitable.

Category and segment mix matters. Compare each category's share of sales with its profit once you add the next page.



>This is an estimate, not a forecast.

**4. Dataset**

Type-- **Synthetic**, modeled on the Sample Superstore schema

Period-- 2014 to 2017

Size-- 11,704 order lines, 5,000 orders, 701 customers, 275 products, 41 locations

Totals-- About $4.23M sales and about $0.60M profit



**5. Data Model**

A star schema: one fact table and four dimensions(location, date, products, customer), related one-to-many from each dimension to the fact table.



**6. Limitations and Next Steps**

**Limitations**
- The dataset is synthetic, so findings illustrate the method rather than real business performance.
- Costs are only visible through profit, so cost drivers (supplier price, freight) cannot be separated.
- The late-delivery threshold (more than 5 days) is an assumption.
- The impact estimate assumes discounted lines could at best break even.


**7. Skills Demonstrated**

**SQL:** data-quality checks, CTEs, window functions (`LAG`, `RANK`, `DENSE_RANK`, `NTILE`), conditional aggregation.

**Power BI:** data modeling, DAX time intelligence, tooltips, conditional formatting, responsive design.

**Business analysis:** problem framing, root-cause analysis, customer segmentation, quantified recommendations.

