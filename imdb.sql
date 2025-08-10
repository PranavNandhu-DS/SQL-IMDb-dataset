use imdb;


-- 1. Count the total number of records in each table of the database.
with names as(select count(name_id) as count_names
	from names),
ratings as(select count(movie_id) as count_ratings
	from ratings),
movie as(select count(movie_id) as count_movie
	from movie),
genre as(select count(movie_id) as count_genre
	from genre),
director as(select count(movie_id) as count_director
	from director_mapping),
roles as(select count(movie_id) as count_roles
	from role_mapping)
select * from roles,director,genre,movie,ratings,names;

-- 2. Identify which columns in the movie table contain null values. 
SELECT 
    COUNT(*) - COUNT(movie_id) AS id_null_count,
    COUNT(*) - COUNT(title) AS title_null_count,
    COUNT(*) - COUNT(year) AS year_null_count,
    COUNT(*) - COUNT(date_published) AS date_published_null_count,
    COUNT(*) - COUNT(duration) AS duration_null_count,
    COUNT(*) - COUNT(country) AS country_null_count,
    COUNT(*) - COUNT(worlwide_gross_income) AS worldwide_gross_income_null_count,
    COUNT(*) - COUNT(languages) AS languages_null_count,
    COUNT(*) - COUNT(production_company) AS production_company_null_count
FROM movie;
-- 3. Determine the total number of movies released each year, and analyze how the trend changes month-wise.
SELECT YEAR(Date_published) AS Release_year,
	   MONTH(Date_published) AS Release_month,
       COUNT(*) AS No_of_movies
FROM movie
GROUP BY Release_year,Release_month
ORDER BY Release_year,Release_month;

-- 4. How many movies were produced in either the USA or India in the year 2019? 


SELECT country, COUNT(*) as count_movie
FROM Movie
WHERE YEAR = 2019 AND (Country ='USA' OR Country = 'India')
GROUP BY Country;
-- 5.List the unique genres in the dataset, and count how many movies belong exclusively to one genre. 
select distinct (genre ) as unique_genre,count(movie_id) as count_movies 
from genre
group by genre;
-- 6. Which genre has the highest total number of movies produced? 
select genre, count(movie_id) as highest_movie_pruduced
from genre 
group by genre
order by highest_movie_pruduced desc
limit 1;

-- 7. Calculate the average movie duration for each genre. 
select g.genre,avg(m.duration)as avg_duration
from genre as g
inner join movie as m on m.movie_id = g.movie_id
group by g.genre;

-- 8. Identify actors or actresses who have appeared in more than three movies with an average rating below 5. 
SELECT 
    n.name AS actor_name,
    COUNT(m.movie_id) AS movie_count,
    round(avg(r.avg_rating),2) AS avg_rating
FROM names as n
JOIN role_mapping rm ON n.name_id = rm.name_id
JOIN movie m ON m.movie_id = rm.movie_id
JOIN ratings r ON r.movie_id = m.movie_id
GROUP BY n.name_id
HAVING COUNT(m.movie_id) > 3 AND avg(r.avg_rating) < 5
ORDER BY movie_count DESC;
-- 9. Find the minimum and maximum values for each column in the ratings table, excluding the movie_id column. 
select max(avg_rating) as 'max_rating',min(avg_rating) as 'min_ratings' ,
		max(total_votes)as 'max_votes',min(total_votes) as 'min_votes ',
        max(median_rating) as 'max_rating',min(median_rating) as 'min_rating'
from ratings;

-- 10. Which are the top 10 movies based on their average rating? 
select m.title, r.avg_rating
from movie as m
join ratings as r on r.movie_id=m.movie_id
order by r.avg_rating desc
limit 10;

-- 11. Summarize the ratings table by grouping movies based on their median ratings.
select count(movie_id) as movies,median_rating from ratings 
group by median_rating
order by median_rating;

-- 12. How many movies, released in March 2017 in the USA within a specific genre, had more than 1,000 votes?
select count(m.title) as Total_count , g.genre as genre_name,m.country ,r.total_votes
from genre g
join movie m on m.movie_id = g.movie_id
join ratings r on r.movie_id = m.movie_id
where year(date_published) = "2017" and monthname(date_published) = "March" and m.country = 'USA'
and r.total_votes > 1000 
group by g.genre,m.country ,r.total_votes
order by count(m.title) desc ;

-- 13. Find movies from each genre that begin with the word “The” and have an average rating greater than 8. 
SELECT m.title, G.genre, r.avg_rating
FROM Genre AS G
JOIN Movie AS M ON G.movie_id = M.movie_id
JOIN Ratings AS R ON M.movie_id = R.movie_id
WHERE M.title like 'The%'
AND r.avg_rating > 8;

-- 14 . Of the movies released between April 1, 2018, and April 1, 2019, how many received a median rating of 8?
select count(m.title) movie_count
from movie m
join ratings r on r.movie_id = m.movie_id
where date(m.date_published) between "2018-04-01" and "2019-04-01" and r.median_rating = "8" ;

-- 15. Do German movies receive more votes on average than Italian movies?
select m.country,avg(r.avg_rating)
from movie m
join ratings r on r.movie_id = m.movie_id
where m.country = 'Germany' or 'Italian'   
group by m.country
order by avg(r.avg_rating) ;

-- 16. Identify the columns in the names table that contain null values.
SELECT COUNT(*) - count(name_id) AS Null_id,
	   COUNT(*) - COUNT(Name) AS Null_name,
       COUNT(*) - COUNT(Height) AS Null_Height,
       COUNT(*) - COUNT(Date_of_birth) AS Null_D_O_B,
       COUNT(*) - COUNT(Known_for_movies) AS Null_K_F_M
FROM Names ;
select * from names;
-- 17. Who are the top two actors whose movies have a median rating of 8 or higher?
SELECT  n.name, r.median_rating
    FROM movie m
    join ratings r on r.movie_id=m.movie_id
    join role_mapping rm on rm.movie_id=m.movie_id
    join names n on n.name_id= rm.name_id
   WHERE r.median_rating >= 8
     group by n.name, r.median_rating 
     order by r.median_rating desc
    limit 2;

-- 18. Which are the top three production companies based on the total number of votes their movies received?
select m.production_company,sum(r.total_votes) as total_vote
from ratings r
join movie m on m.movie_id = r.movie_id
group by m.production_company
order by sum(r.total_votes) desc
limit 3;

-- 19 How many directors have worked on more than three movies?
SELECT  COUNT(M.movie_id),N.name
FROM director_mapping DM
JOIN movie M
 ON M.movie_id= DM.movie_id
JOIN names N 
ON N.name_id = DM.name_id
group by N.name
HAVING COUNT(M.movie_id) > 3;

SELECT COUNT(*) count_movie
FROM (SELECT name_id 
      FROM Director_mapping
      GROUP BY Name_id
      HAVING COUNT(movie_id) > 3) AS Director_counts;
	

-- 20. Calculate the average height of actors and actresses separately.
SELECT  rm.category,AVG(N.Height) AS avg_height
FROM Names AS N
JOIN Role_mapping AS RM ON N.name_id = RM.NAME_id
GROUP BY RM.category
order by RM.category;

-- 21. List the 10 oldest movies in the dataset along with their title, country, and director.
SELECT M.title, M.country,n.name
FROM movie AS M
JOIN director_mapping DM ON m.MOVIE_id = DM.movie_id 
join names as n on n.name_id = dm.name_id
ORDER BY M.year asc
LIMIT 10;

-- 22. List the top 5 movies with the highest total votes, along with their genres.
SELECT M.title, G.genre 
FROM Movie AS M 
JOIN Ratings AS R ON M.movie_id = R.movie_id 
JOIN Genre AS G ON m.movie_id = G.movie_id 
ORDER BY R.total_votes DESC 
LIMIT 5;

-- 23. Identify the movie with the longest duration, along with its genre and production company.
SELECT M.title, M.production_company, G.genre ,M.duration
FROM Movie AS M 
JOIN Genre G ON M.movie_id = G.movie_id 
ORDER BY M.duration DESC 
limit 2;

-- 24 . Determine the total number of votes for each movie released in 2018.
select m.title,r.total_votes,year(m.date_published)
from ratings r 
join movie m on m.movie_id=r.movie_id
where year="2018"
order by r.total_votes desc;

-- 25. What is the most common language in which movies were produced?

SELECT languages 
FROM movie 
GROUP BY languages 
ORDER BY COUNT(*) DESC 
LIMIT 1;


