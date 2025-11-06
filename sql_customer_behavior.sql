show databases;
create database customer_behavior;
use customer_behavior;
show tables;
select * from customer limit 20;

#select 'purchase_amount_(usd)' from customer;
alter table customer rename column `purchase_amount_(usd)` to purchase_amount;
select * from customer;

/* what the total revenue generatef by male and female customers?*/
select gender,sum(purchase_amount) from customer group by gender ;

/*2. which customer used a discount but still spent more than the average purchase amount?*/
select * from customer;
select avg(purchase_amount) from customer;
select customer_id,purchase_amount from customer where discount_applied='Yes' and  purchase_amount>(select avg(purchase_amount) from customer); 

/*3. which are the top 5 product with highest avg review rating */
select item_purchased,avg(review_rating) as avgreview from customer group by item_purchased order by avgreview desc limit 5 ;



/*4. compare the avg purchase amounts between standard and express shipping*/
select*from  customer;
-- select ((select avg(purchase_amount) from customer where shipping_type='Express')-(select avg(purchase_amount) from customer where shipping_type='Express')) as compare from customer;
select shipping_type,round(avg(purchase_amount),2)
from customer where shipping_type in('Standard','Express')
group by shipping_type;


/*5. Do suscribe customer spends more? compare average spend and total revenue between sibscribers and non-subscribers*/
select * from customer;
select subscription_status,count(customer_id),round(avg(purchase_amount),2) as avg_spend,
round(sum(purchase_amount),2)as total_revenue
from customer group by subscription_status
order by total_revenue,avg_spend desc;



/*6.which 5 products have the highest % of purchase with discount applied?*/
select * from customer;
-- select item_purchased,sum(purchase_amount) as TotalPurchase from customer group by item_purchased order by TotalPurchase desc limit 5 ;

select item_purchased,
round(100*sum(case when discount_applied='Yes' then 1 else 0 end)/count(*),2) as discount_rate from customer
group by item_purchased order by discount_rate desc limit 5;

/*7. segment customers into new,returning and loyal based on their total number of pervious purchase,and shiw the count of each segments*/
select * from customer;

WITH customer_type AS (
    SELECT customer_id,
           previous_purchases,
           CASE 
               WHEN previous_purchases = 1 THEN 'New'
               WHEN previous_purchases BETWEEN 2 AND 10 THEN 'Returning'
               ELSE 'Loyal'
           END AS customer_segment
    FROM customer
)
SELECT customer_segment,
       COUNT(*) AS `number_of_customers`
FROM customer_type
GROUP BY customer_segment;



/*8.what are the top 3 most purchased products within each category*/
select * from customer;
with item_counts as(
select category,item_purchased,count(customer_id)as total_orders,
row_number()over(partition by category order by count(customer_id) desc) as item_rank
from customer
group by category,item_purchased)

select item_rank,category,item_purchased,total_orders from item_counts
where item_rank<=3;


/*9. Are customers who are repeat buyers (more than 5 previous purchases)also likely to suscribe*/
select * from customer;
select subscription_status,count(customer_id) as repeat_buyers from customer
where previous_purchases>=5
group by subscription_status;

/* what is the revenue contribution of each age group?*/
select age_group,sum(purchase_amount) as total_revenue
from customer group by age_group
order by total_revenue desc;

