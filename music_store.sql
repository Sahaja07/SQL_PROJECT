create database music_store;
use music_store;


-- 1. Genre and MediaType 
CREATE TABLE Genre ( 
genre_id INT PRIMARY KEY, 
name VARCHAR(120) 
); 
select * from genre;

CREATE TABLE MediaType ( 
media_type_id INT PRIMARY KEY, 
name VARCHAR(120));
select * from mediatype;

-- 2. Employee 
 
CREATE TABLE Employee ( 
 employee_id INT PRIMARY KEY, 
 last_name VARCHAR(120), 
 first_name VARCHAR(120), 
 title VARCHAR(120), 
 reports_to INT, 
  levels VARCHAR(255), 
 birthdate DATE, 
 hire_date DATE, 
 address VARCHAR(255), 
 city VARCHAR(100), 
 state VARCHAR(100), 
 country VARCHAR(100), 
 postal_code VARCHAR(20), 
 phone VARCHAR(50), 
 fax VARCHAR(50), 
 email VARCHAR(100));
 SELECT 
    *
FROM
    employee;
    
 -- 3. Customer 
CREATE TABLE Customer ( 
 customer_id INT PRIMARY KEY, 
 first_name VARCHAR(120), 
 last_name VARCHAR(120), 
 company VARCHAR(120), 
 address VARCHAR(255), 
 city VARCHAR(100), 
 state VARCHAR(100), 
 country VARCHAR(100), 
 postal_code VARCHAR(20), 
 phone VARCHAR(50), 
 fax VARCHAR(50), 
 email VARCHAR(100), 
 support_rep_id INT, 
 FOREIGN KEY (support_rep_id) REFERENCES Employee(employee_id) 
); 
select * from customer;
 -- 4. Artist   
 CREATE TABLE Artist ( 
 artist_id INT PRIMARY KEY, 
 name VARCHAR(120) 
); 
select * from artist;

 -- 5. Album 
CREATE TABLE Album ( 
 album_id INT PRIMARY KEY, 
 title VARCHAR(160), 
 artist_id INT, 
 FOREIGN KEY (artist_id) REFERENCES Artist(artist_id) 
); 
select * from album;
 
 -- track
 SHOW VARIABLES LIKE 'secure_file_priv';
show tables;


-- 6. Track 
CREATE TABLE Track ( 
 
 track_id INT PRIMARY KEY, 
 name VARCHAR(200), 
 album_id INT, 
 media_type_id INT, 
 genre_id INT, 
 composer VARCHAR(220), 
 milliseconds INT, 
 bytes INT, 
 unit_price DECIMAL(10,2), 
 FOREIGN KEY (album_id) REFERENCES Album(album_id), 
 FOREIGN KEY (media_type_id) REFERENCES MediaType(media_type_id), 
 FOREIGN KEY (genre_id) REFERENCES Genre(genre_id) 
 );
LOAD DATA INFILE  'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/track.csv'
INTO TABLE  track
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(track_id, name, album_id, media_type_id, genre_id, composer, milliseconds, bytes, unit_price);
select * from track;

-- 7. Invoice 
CREATE TABLE Invoice ( 
 invoice_id INT PRIMARY KEY, 
 customer_id INT, 
 invoice_date DATE, 
 billing_address VARCHAR(255), 
 billing_city VARCHAR(100), 
 billing_state VARCHAR(100), 
 billing_country VARCHAR(100), 
 billing_postal_code VARCHAR(20), 
 total DECIMAL(10,2), 
 FOREIGN KEY (customer_id) REFERENCES Customer(customer_id) 
); 
select * from invoice;

 -- 8. InvoiceLine 
CREATE TABLE InvoiceLine ( 
 invoice_line_id INT PRIMARY KEY, 
 invoice_id INT, 
 track_id INT, 
 unit_price DECIMAL(10,2), 
 quantity INT, 
 FOREIGN KEY (invoice_id) REFERENCES Invoice(invoice_id), 
 FOREIGN KEY (track_id) REFERENCES Track(track_id) 
); 
select * from invoiceline;
 -- 9. Playlist
CREATE TABLE Playlist ( 
  playlist_id INT PRIMARY KEY, 
 name VARCHAR(255) 
); 
select * from playlist;

-- 10. PlaylistTrack 
CREATE TABLE PlaylistTrack ( 
 playlist_id INT, 
 track_id INT, 
 PRIMARY KEY (playlist_id, track_id), 
 FOREIGN KEY (playlist_id) REFERENCES Playlist(playlist_id), 
 FOREIGN KEY (track_id) REFERENCES Track(track_id) 
);
select * from playlisttrack;

-- 1) Who is the senior most employee based on job title?  

select employee_id,first_name,last_name,title,levels from employee order by levels desc limit 1;

-- 2) Which countries have the most Invoices? 

select billing_country, count(*) as total_invoices from invoice group by billing_country order by 
total_invoices desc;

-- 3) What are the top 3 values of total invoice? 

select billing_country,total from invoice order by total desc limit 3;

-- 4. Which city has the best customers? - We would like to throw a promotional Music Festival in 
-- the city we made the most money. Write a query that returns one city that has the highest sum of 
-- invoice totals. Return both the city name & sum of all invoice totals
select billing_city, sum(total) as total_sum from invoice group by billing_city order by
total_sum desc limit 1;

-- 5. Who is the best customer? - The customer who has spent the most money will be declared 
-- the best customer. Write a query that returns the person who has spent the most money 
SELECT c.customer_id,c.first_name,c.last_name,sum(i.total) as total_spent
from customer c join invoice i
on c.customer_id=i.customer_id
group by c.customer_id,c.first_name,c.last_name
order by total_spent desc limit 1;

--  6.Write a query to return the email, first name, last name, & Genre of all Rock Music listeners. 
-- Return your list ordered alphabetically by email starting with A
select c.email,c.first_name,c.last_name ,g.name as genre
from customer c
join invoice i
on c.customer_id=i.customer_id
join invoiceline il
on i.invoice_id=il.invoice_id
join track t
on il.track_id=t.track_id
join genre g
on t.genre_id=g.genre_id
where g.name='rock'
order by c.email;

-- 7. Let's invite the artists who have written the most rock music in our dataset. Write a query that 
-- returns the Artist name and total track count of the top 10 rock bands 
select  ar.name as artist_name,
count(t.track_id)as total_tracks
from artist ar
join album al
on ar.artist_id=al.artist_id
join track t
on al.album_id=t.album_id
join genre g
on t.genre_id=g.genre_id
where g.name ="Rock"
group by ar.artist_id,ar.name
order by total_tracks desc
limit 10;

-- 8. Return all the track names that have a song length longer than the average song length.- 
-- Return the Name and Milliseconds for each track. Order by the song length, with the longest 
-- songs listed first 
select name,milliseconds
from track where milliseconds>
( select avg(milliseconds)
from track
)
order by milliseconds desc;

-- 9. Find how much amount is spent by each customer on artists? Write a query to return 
-- customer name, artist name and total spent 
select concat(c.first_name,' ',c.last_name) as customer_name,
ar.name as artist_name,
sum(il.unit_price * il.quantity) as total_spent
from customer c
join invoice i
on c.customer_id =i.customer_id
join invoiceline il
on i.invoice_id =il.invoice_id
join track t
on il.track_id =t.track_id
join album al
on t.album_id=al.album_id
join artist ar
on al.artist_id =ar.artist_id
group by customer_name,
artist_name
order by total_spent desc;

-- 10. We want to find out the most popular music Genre for each country. We determine the most 
-- popular genre as the genre with the highest amount of purchases. Write a query that returns 
-- each country along with the top Genre. For countries where the maximum number of purchases 
-- is shared, return all Genres 
with genre_sales as
(
select i.billing_country,g.name as genre_name,count(*) as purchases,
dense_rank() over (partition by i.billing_country order by count(*)
desc) as rnk
from invoice i
join invoiceline il
on i.invoice_id =il.invoice_id
join track t
on il.track_id =t.track_id
join genre g
on t.genre_id=g.genre_id
group by i.billing_country,g.name
)
select billing_country,
genre_name,
purchases
from genre_sales
where rnk=1;

-- 11. Write a query that determines the customer that has spent the most on music for each 
-- country. Write a query that returns the country along with the top customer and how much they 
-- spent. For countries where the top amount spent is shared, provide all customers who spent this 
-- amount
with  customer_spend as
(
 select i.billing_country,c.customer_id,c.first_name,
 c.last_name,
 sum(i.total) as total_spent,
 dense_rank()  over
 (
 partition by i.billing_country
 order by sum(i.total) desc
 ) as rnk
 from customer c
 join invoice i
 on c.customer_id=i.customer_id
 group by
 i.billing_country,
 c.customer_id,
 c.first_name,
 c.last_name
 )
 select * from customer_spend
 where rnk=1;




