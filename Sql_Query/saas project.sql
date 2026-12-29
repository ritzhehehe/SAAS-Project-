create table Booking_data(
	Booking_ID varchar(20),
	Customer_ID varchar(20),
	Space_ID varchar(20) ,
	Provider_ID varchar(20) ,
	Booking_Date date ,
	Start_Date date , 
	End_Date date ,
	Duration Float ,
	
	Booking_Value float , 
	Commission float ,
	Booking_Status Varchar(10)

)
 select * from Booking_data
 -- Monthly booking--
select   
    EXTRACT(MONTH FROM booking_date) AS month,
	count(booking_id) as total_booking
from Booking_data
group by month 
order by total_booking desc

--Average_booking_value
select avg(booking_value) as average_booking_value
from Booking_data
--Booking conversion.
select count( case  when booking_status IN ('Completed', 'Confirm' ,'Active' )THEN 1 END) as confirm_booking,
count(booking_id) as total_booking,
ROUND(
        COUNT(CASE WHEN booking_status IN ('Completed' , 'Confirm' , 'Active') THEN 1 END) * 100.0
        / COUNT(booking_id), 2
    ) AS conversion_rate
from booking_data
--Cancellation rate. 
select count( case  when booking_status = 'Cancelled' THEN 1 END) as cancel_booking,
count(booking_id) as total_booking,
ROUND(
        COUNT(CASE WHEN booking_status = 'Cancelled' THEN 1 END) * 100.0
        / COUNT(booking_id), 2
    ) AS cancellation_rate
from booking_data


-- monthly Revenue4
select booking_value ,
extract( month From Booking_date) as month
from booking_data 
group by Booking_value
order by month

Create Table Provider_data(
			Provider_ID	varchar(20),
			Registration_Date date, 
			City varchar(20),
			Provider_Type Varchar(20),
			Status Varchar(20),
			Verification_Status Varchar(20),
			Rating Float,
			RegistrationYear  INT,
			RegistrationMonth INT


)
 select * from Provider_data
 --Top Provider
SELECT
    Provider_Type,
    COUNT(*) AS provider_count
FROM Provider_Data
GROUP BY Provider_Type
ORDER BY provider_count DESC;


 
 --Provider Ranking
 select provider_id ,
 avg(rating) as average_rating ,
 Dense_RANK() OVER (
        ORDER BY AVG(Rating) DESC
    ) AS provider_rank
 
from Provider_data 

group by provider_id
order by provider_rank

Create Table Customer_data (
			Customer_ID	varchar(20),
			Registration_Date date ,
			City varchar(20),
			Customer_Type varchar(20),
			Acquisition_Channel varchar(20),
			Status varchar(20),
			Last_Activity_Date date,
			RegistrationYear int,
			LastActivityYear int

)
Select * From Customer_data
-- Top Customer
select Customer_type, 
count(*) customer_count
from Customer_data 
group by customer_type 
order by customer_count DEsc
 --Citywise Performance 
 select p.city ,
 count(b.booking_id) as total_bookings
 from  booking_data b 
 join provider_data p
 on p.provider_id = b.provider_id 
 GROUP BY p.City
ORDER BY total_bookings DESC;
--customer Retention
select * from booking_data

select * from 
booking_data  this_month 
left join tbooking_data last_month
on this_month.customer  





--count of customer
select customer_id,
count(booking_id) as total_bookings
from booking_data 
group by customer_id 
having count(booking_id)>1
order by total_bookings

SELECT
    COUNT(*) AS retained_customers
FROM (
    SELECT Customer_ID
    FROM booking_data
    GROUP BY Customer_ID
    HAVING COUNT(DISTINCT Booking_ID) > 1
) AS repeat_customers;


--Monthly revenue
select 
extract (month from booking_date ) as month ,
 sum(booking_value) as total_revenue 
from booking_data 
group by month 
order by total_revenue Desc

--monthly growth 

 with monthly_growth as(
 select 
extract(month from Booking_date ) as month ,
count(Booking_id) as total_bookings
from booking_data 

group by month 
order by total_bookings)

SELECT
    month,
    total_bookings,

    LAG(total_bookings) OVER (
        ORDER BY month
    ) AS previous_month_bookings,

    ROUND(
        (
            total_bookings
            - LAG(total_bookings) OVER (ORDER BY month)
        ) * 100.0
        /
        NULLIF(
            LAG(total_bookings) OVER (ORDER BY month),
            0
        ),
        2
    ) AS monthly_growth

FROM monthly_growth
ORDER BY month;

--running total 
select booking_id ,
booking_value, sum(booking_value) over (order by booking_id) as running_total
from booking_data

--Revenue contribution by city 

select EXTRACT(MONTH FROM Booking_Date) AS month_number,
    
count(booking_id)as total_orders,
sum(booking_value) as  revenue
from booking_data 
group by  month_number 
order by month_number asc