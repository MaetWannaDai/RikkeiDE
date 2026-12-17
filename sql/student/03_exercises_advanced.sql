-- Buổi 3

--SELECT current_database();
set search_path TO core;

-- TODO 1: Refactor business report bằng CTE nhiều bước.
--	with completed as (
--            select order_id, order_date::date as order_day, order_total, customer_id
--            from orders 
--            where status='completed'
--        ) ,
--         daily as (
--            select count(*) as orders_completed, SUM(order_total) as total_rev, count(distinct customer_id) as active_customers, order_day
--            from completed
--            group by order_day 
--         )
--	 select * 
--	 from daily
--	 order by order_day
-- TODO 2: Running revenue theo ngày.
--    select order_total, order_date, 
--    	sum(order_total) over(partition by order_date) as total_revenue
--    from orders 
--    order by order_date
-- TODO 3: DENSE_RANK product trong từng category.
--	with product_revenue as (
--		select c.category_name,p.product_id, p.product_name, sum(oi.quantity*oi.unit_price - oi.discount_amount) as revenue
--		from orders o
--			join order_items oi on oi.order_id = o.order_id 
--			join products p on p.product_id = oi.product_id 
--			join categories c on c.category_id = p.category_id 
--		where o.status = 'completed'
--		group by c.category_name, p.product_name, p.product_id 
--	)
--	select category_name, product_name, product_id, revenue, dense_rank() over(partition by category_name order by revenue desc) as category_rank
--	from product_revenue 
--	order by category_name, category_rank, product_id
-- TODO 4: first_purchase, recency, frequency, monetary.
	
-- TODO 5: cohort_month × activity_month.
