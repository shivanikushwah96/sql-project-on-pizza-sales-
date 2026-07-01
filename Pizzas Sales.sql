-- Retrieve the total number of orders placed.
SELECT 
    COUNT(order_id) AS total_orders
FROM
    orders;
-- Calculate the total revenue generated from pizza sales.
SELECT 
    SUM(order_details.quantity * pizzas.price) AS Total_revenue
FROM
    order_details
        JOIN
    pizzas ON order_details.pizza_id = pizzas.pizza_id
--  Identify the highest-priced pizza.
SELECT pizza_types.name, pizzas.price AS highest_price
FROM
    pizza_types
        JOIN
    pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id
ORDER BY highest_price DESC
LIMIT 1
-- Identify the most common pizza size ordered._
SELECT P.SIZE, COUNT(O.ORDER_DETAILS_ID)AS TOTAL_COUNT
FROM PIZZAS P JOIN ORDER_DETAILS O
ON P.PIZZA_ID= O.PIZZA_ID
GROUP BY P.SIZE
ORDER BY TOTAL_COUNT DESC
LIMIT 1
-- List the top 5 most ordered pizza types along with their quantities.
SELECT 
    PT.NAME, SUM(o.QUANTITY) AS TOTAL_QUANTITY
FROM
    pizza_types PT
        JOIN
    pizzas P ON PT.pizza_type_id = P.pizza_type_id
        JOIN
    ORDER_DETAILS o ON O.pizza_id = P.pizza_id
GROUP BY PT.NAME
ORDER BY total_quantity DESC
LIMIT 5
-- Join the necessary tables to find the total quantity of each pizza category ordered-- 
SELECT 
    PT.category, SUM(o.QUANTITY) AS total_quantity
FROM
    pizza_types pt
        JOIN
    pizzas p ON pt.pizza_type_id = p.pizza_type_id
        JOIN
    order_details o ON o.pizza_id = p.pizza_id
GROUP BY PT.category
ORDER BY total_quantity DESC
-- Determine the distribution of orders by hour of the day.
SELECT 
    HOUR(time) AS order_time, COUNT(order_id) AS order_count
FROM
    orders
GROUP BY HOUR(time)
-- Join relevant tables to find the category-wise distribution of pizzas.
SELECT 
    category, COUNT(name) AS COUNT 
FROM
    pizza_types 
GROUP BY category
-- Group the orders by date and calculate the average number of pizzas ordered per day.
select round(avg(total_order)) AS AVG_ORDER from
(select o.date,sum(od.quantity) as total_order
from orders  o
join order_details od
on od.order_id= o.order_id 
group by o.date) as order_quantity 
-- Determine the top 3 most ordered pizza types based on revenue.
select pt.name,sum(od.quantity * p.price) as revenue 
from order_details od
join pizzas p
on od.pizza_id=p.pizza_id
join pizza_types pt
on pt.pizza_type_id=p.pizza_type_id
group by pt.name,pt.category 
order by revenue desc
limit 3
-- Calculate the percentage contribution of each pizza type to total revenue.
SELECT
    pt.category,
    round((round(SUM(od.quantity * p.price)) /
    (
        SELECT round(SUM(od.quantity * p.price),2) as total_revenue
        FROM order_details od
        JOIN pizzas p
            ON od.pizza_id = p.pizza_id
    )) * 100 ,2)AS revenue
FROM pizza_types pt
JOIN pizzas p
    ON pt.pizza_type_id = p.pizza_type_id
JOIN order_details od
    ON od.pizza_id = p.pizza_id
GROUP BY pt.category
ORDER BY revenue DESC;
-- Analyze the cumulative revenue generated over time.
select date, sum(revenue) over (order by date)as cum_revenue
from 
(select o.date ,sum(od.quantity*p.price)as revenue  from
order_details od 
join  orders o 
on od.order_id= o.order_id
join pizzas p
on od.pizza_id= p.pizza_id
group by o.date) as sales
-- Determine the top 3 most ordered pizza types based on revenue for each pizza category.
select category ,name  revenue from
(select category, name  ,revenue,
rank() over (partition by category order by revenue desc) as rn 
from 
(select pt.category ,pt.name ,sum(od.quantity*p.price ) as revenue 
from pizza_types pt
join pizzas p
on pt.pizza_type_id= p.pizza_type_id 
join order_details od 
on od.pizza_id= p.pizza_id
group by pt.category ,pt.name ) as a) as b 
where rn<=3



