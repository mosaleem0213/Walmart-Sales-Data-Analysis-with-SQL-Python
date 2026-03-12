-- Importing Walmart Data from Python pandas --

Select * from walmart;

-- Chack how many rows in the data ? --

Select Count(*) from walmart;

-- Chack how many different payment mode in the data ? --

Select Distinct payment_method from walmart;

Select payment_method,
    Count(*)
   from walmart
Group By 1
Order By 2 Desc;

-- Chack how many different Brances in the data ? --

-- In PSQL Caps columns are not aceptable we need to convert into small letters --
-- Select Distinct Branch from walmart;

--If we are use " Double inverted coloun" than it will be working.

Select Distinct "Branch" from walmart;

-- Also we can rename column name --
Alter Table walmart Rename Column "Branch" To branch;

Alter Table walmart Rename Column "City" To city;

-- Now check all columns name --

Select * from walmart Limit 5;

Select Count(Distinct Branch) from walmart;

-- Bussinees Level Problems --

-- Find different payment method and number of transactions, number of qty sold ? --


Select payment_method,
    Count(*) as no_transections,
	Sum(quantity) as no_qnty_sold
   from walmart
Group By 1
Order By 2 Desc;

-- Identify the highest Avg-rated category in each branch, displaying the branch, category
-- AVG RATING
Select * From
(
Select 
	branch,
	category,
	Avg(rating) as avg_rating,
	Rank() Over(Partition By branch Order By Avg(rating) Desc) as rank
from walmart
Group By 1,2
) ranktable
Where rank=1;

-- Identify the busiest day for each branch based on the number of transactions

Select * From
(
Select branch,
	To_Char(To_Date(date,'DD/MM/YY'),'Day') as day_name,
    Count(*) as no_transections,
	Rank() Over(Partition By branch Order By Count(*) Desc) as rank
    from walmart
Group By 1,2
)
ranktable
Where rank=1;
;

--  Calculate the total quantity of items sold per payment method. List payment_method and total_quantity.

Select payment_method,
	Sum(quantity) as total_qnty
	From walmart
Group By 1
Order By 2 Desc;

-- Determine the average, minimum, and maximum rating of category for each city. 
-- List the city, average_rating, min_rating, and max_rating.
Select city,category,
	Avg(rating) as avg_rating,
	Min(rating) as avg_rating,
	Max(rating) as avg_rating
	From walmart
Group By 1,2;


-- Calculate the total profit for each category by considering total_profit as
-- (unit_price * quantity * profit_margin). 
-- List category and total_profit, ordered from highest to lowest profit.

Select category,
	Sum(unit_price * quantity * profit_margin) as total_profit
	From walmart
Group By 1
Order By 2 Desc;


-- Determine the most common payment method for each Branch. 
-- Display Branch and the preferred_payment_method.
With cte
AS
(
	Select branch,
		payment_method,
		Count(invoice_id) as preferred_payment_method,
		Rank() OVER(Partition By branch Order By Count(invoice_id) Desc)
		From walmart
	Group By 1,2
)

 Select * From cte Where rank=1;  


-- Categorize sales into 3 group MORNING, AFTERNOON, EVENING 
-- Find out each of the shift and number of invoices

Select branch,
Case 
		When Extract (Hour From (time::time)) < 12 Then 'Morning'
		When Extract (Hour From (time::time)) Between 12 AND 17 Then 'AfterNoon'
		Else 'Evening'
	End Days_Name,
	Count(*) as number_of_Invoices
from walmart
Group BY 1,2
Order BY 1,3 Desc
;


-- Identify 5 branch with highest decrese ratio in 
-- revevenue compare to last year(current year 2023 and last year 2022)

-- revevenue decrese ratio== last_rev-cr_rev * 100/last_rev


With revenue_2022
AS
(
	Select branch,
		Sum(total) as revenue
	from walmart
	Where Extract (Year From To_DATE(date ,'dd/mm/yy') )= 2022
	Group BY 1
),
revenue_2023
AS
(
	Select branch,
		Sum(total) as revenue
	from walmart
	Where Extract (Year From To_DATE(date ,'dd/mm/yy') )= 2023
	Group BY 1
)

Select 
	ls.branch,
	ls.revenue as last_year_revenue,
	cr.revenue as current_year_revenue,
	Round((ls.revenue - cr.revenue)::Numeric * 100 / (ls.revenue::Numeric),2) as revevenue_decrese_ratio
	from revenue_2022 ls
	Join
	revenue_2023 cr
	on
	ls.branch=cr.branch
	Where ls.revenue  >cr.revenue 
	Order BY 4 Desc
	Limit 5
	;
 