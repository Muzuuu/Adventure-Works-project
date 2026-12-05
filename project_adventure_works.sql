create database adventureworks;
use adventureworks;
select*from dimcustomer;
select*from dimdate;
select*from dimproduct;
select*from dimproductcategory;
select*from dimsalesterritory;
select*from subcategory;
select*from factssales;
select*from factsalesnew;

#0)Union
create view  Sales_union as select*from factssales union  select*from factsalesnew;
select*from sales_union;

# merge)

 CREATE VIEW pr_Cat_subcat AS
SELECT
    p.*,
    s.ProductSubcategoryKey AS SubcategoryKey,
    s.EnglishProductSubcategoryName,
    s.ProductCategoryKey,
    c.ProductCategoryKey AS CategoryKey,
    c.EnglishProductCategoryName
FROM dimproduct p
LEFT JOIN subcategory s
    ON p.ProductSubcategoryKey = s.ProductSubcategoryKey
LEFT JOIN dimproductcategory c
    ON s.ProductCategoryKey = c.ProductCategoryKey;

select*from pr_cat_subcat;

#srtarschema

 select pcs.*,c.*,d.* ,st.*from sales_union s 
left join pr_cat_subcat pcs on s.productkey=pcs.productkey
left join  dimcustomer c on c.customerkey=s.customerkey 
left join dimdate d on d.datekey=s.orderdatekey
left join dimsalesterritory st on st.salesterritorykey=s.salesterritorykey;





#1 to 6
CREATE VIEW SalesAnalysis AS
SELECT
    s.*,
p.EnglishProductName AS ProductName,
CONCAT(c.FirstName, ' ', c.LastName) AS CustomerFullName,
s.unitprice as Unit_Price,
STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d') AS Full_Date,
MONTH(s.orderdatekey) AS Month,
YEAR(s.orderdatekey) AS Year,
monthname( s.orderdatekey) AS MonthName,
concat('Q',QUARTER (s.orderdatekey)) AS Quarter,
date_format(s.orderDatekey,'%Y-%b') as YearMonth,
dayofweek(s.orderdatekey) as weekdayName,
Mod(month(s.orderdatekey)+5,12)+1 as financial_Month,
Concat('FQ',CEIL((mod(month(s.orderDatekey)+5,12)+1)/3)) as FinancialQuarter,
p.StandardCost * s.OrderQuantity AS ProductionCost,
s.UnitPrice * s.OrderQuantity AS TotalSales,
(s.UnitPrice - p.StandardCost) * s.OrderQuantity AS Profit
FROM sales_union s
INNER JOIN DimProduct p
    ON s.ProductKey = p.ProductKey
INNER JOIN DimCustomer c
    ON s.CustomerKey = c.CustomerKey;
    

select*from salesanalysis;

#7) month wise Orders,sales & Profit
select monthname,count(orderdatekey) as Month_wise_orders,concat(round(sum(totalsales)/1000,2),"K") as total_sales,
concat(round(sum(profit)/1000,2),"K")  as Total_Profit from salesanalysis
group by monthname,month order by month;

#8) Year wise orders,sales&profit
select year,count(orderdatekey) as Year_wise_orders,concat(round(sum(totalsales)/1000,2),"K") as Yearwisesales,
concat(round(sum(profit)/1000,2),"K") as Year_wise_Profit  from salesanalysis
 group by year order by year   ;
 
#9) quarter wise orders,sales&Profit
select quarter,count(orderdatekey) as quarter_wise_orders,concat(round(sum(totalsales)/1000000,2),"M") as total_sales ,
concat(round(sum(Profit)/1000000,2),"M") as quarterwiseProfit from salesanalysis
 group by quarter order by quarter;
 
 #country wise orders,sales,Profit
 select st.salesterritoryregion as country,count(orderdatekey) as country_wise_orders,concat(round(sum(totalsales)/1000,2),"K") 
 as countrywisesales,concat(round(sum(profit)/1000,2),"K") as country_wise_Profit  from salesanalysis s 
 join  dimsalesterritory st on st.salesterritorykey=s.salesterritorykey
 group by st.salesterritoryregion order by   countrywisesales desc;
 
 #10)Top 10 customers
 select customerfullname,ceil(sum(totalsales)) as Top_10_Customers from salesanalysis
 group by customerfullname order by Top_10_customers desc limit 10;
 
 #top_10 products
 select productname,ceil(sum(totalsales)) as top_10_Products from salesanalysis 
 group by productname order by top_10_products desc limit 10;
 
 #kpis
 select concat(round(sum(totalsales)/1000000,2),"M") as Total_Sales,
 concat(round(sum(profit)/1000000,2),"M") as Total_Profit,
concat(round(count(orderdatekey)/1000,2),"K") as Total_Orders,
ceil(avg(totalsales)) as Avg_Sales,
concat(round(sum(Productioncost)/1000000,2),"M") as Total_Production_Cost from salesanalysis;

#Top_10_male_customers
select s.customerfullname,c.gender,sum(s.totalsales) as Male_Customers from salesanalysis s
join dimcustomer c on  s.customerkey=c.customerkey where c.gender ="M"
group by s.customerfullname order by male_customers desc limit 10;

#Top_10_female_customers
select s.customerfullname,c.gender,ceil(sum(s.totalsales)) as Male_Customers from salesanalysis s 
join dimcustomer c on  s.customerkey=c.customerkey where c.gender ="F"
group by s.customerfullname order by male_customers desc limit 10;

#productSales Category
SELECT ProductName,SUM(SalesAmount) AS TotalSales,
CASE
WHEN (SUM(SalesAmount)) >= 100000 THEN 'High Sales'
WHEN (SUM(SalesAmount)) >= 50000 THEN 'Medium Sales'
ELSE 'Low Sales'
END AS SalesCategory
FROM salesanalysis
GROUP BY ProductName
ORDER BY TotalSales DESC;








 
