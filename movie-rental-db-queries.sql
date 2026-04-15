#Output the number of movies in each category, sorted descending.

SELECT 
    c.name AS category_name,
    COUNT(fc.film_id) AS number_of_movies
FROM category c
LEFT JOIN film_category fc ON c.category_id = fc.category_id
GROUP BY c.category_id, c.name
ORDER BY number_of_movies DESC;

#Output the 10 actors whose movies rented the most, sorted in descending order.

SELECT
    a.first_name,
    a.last_name,
    COUNT(r.rental_id) AS total_rentals
FROM actor a
LEFT JOIN film_actor fa ON a.actor_id = fa.actor_id
LEFT JOIN inventory i ON fa.film_id = i.film_id
LEFT JOIN rental r ON i.inventory_id = r.inventory_id
GROUP BY a.actor_id, a.first_name, a.last_name
ORDER BY total_rentals DESC
LIMIT 10;

#Output the category of movies on which the most money was spent.

SELECT
	c.name,
    SUM(p.amount) as total_spent
FROM category c
LEFT JOIN film_category fc ON c.category_id = fc.category_id
LEFT JOIN film f ON fc.film_id = f.film_id
LEFT JOIN inventory i ON f.film_id = i.film_id
LEFT JOIN rental r ON i.inventory_id = r.inventory_id
LEFT JOIN payment p ON r.rental_id = p.rental_id
GROUP BY c.category_id, c.name
ORDER BY total_spent DESC
LIMIT 1; 

#Print the names of movies that are not in the inventory. Write a query without using the IN operator.

SELECT
	f.title
FROM film f
LEFT JOIN inventory i ON f.film_id = i.film_id
WHERE i.inventory_id is null;

#Output the top 3 actors who have appeared the most in movies in the “Children” category. 
#If several actors have the same number of movies, output all of them.

SELECT
    a.first_name,
    a.last_name,
    COUNT(f.film_id) AS number_of_movies
FROM actor a
JOIN film_actor fa ON a.actor_id = fa.actor_id
JOIN film f ON fa.film_id = f.film_id
JOIN film_category fc ON f.film_id = fc.film_id
JOIN category c ON fc.category_id = c.category_id
WHERE c.name = 'Children'
GROUP BY a.actor_id, a.first_name, a.last_name
ORDER BY number_of_movies DESC
LIMIT 3;

SELECT
    a.first_name,
    a.last_name,
    COUNT(f.film_id) AS number_of_movies
FROM actor a
JOIN film_actor fa ON a.actor_id = fa.actor_id
JOIN film f ON fa.film_id = f.film_id
JOIN film_category fc ON f.film_id = fc.film_id
JOIN category c ON fc.category_id = c.category_id
WHERE c.name = 'Children'
GROUP BY a.actor_id, a.first_name, a.last_name
HAVING number_of_movies >= (
    SELECT COUNT(f2.film_id)
    FROM actor a2
    JOIN film_actor fa2 ON a2.actor_id = fa2.actor_id
    JOIN film f2 ON fa2.film_id = f2.film_id
    JOIN film_category fc2 ON f2.film_id = fc2.film_id
    JOIN category c2 ON fc2.category_id = c2.category_id
    WHERE c2.name = 'Children'
    GROUP BY a2.actor_id
    ORDER BY COUNT(f2.film_id) DESC
    LIMIT 1 OFFSET 2
)
ORDER BY number_of_movies DESC;


#Output cities with the number of active and inactive customers (active - customer.active = 1). 
#Sort by the number of inactive customers in descending order.

SELECT
    ci.city,
    SUM(CASE WHEN c.active = 1 THEN 1 ELSE 0 END) AS active_customers,
    SUM(CASE WHEN c.active = 0 THEN 1 ELSE 0 END) AS inactive_customers
FROM city ci
LEFT JOIN address a ON ci.city_id = a.city_id
LEFT JOIN customer c ON a.address_id = c.address_id
GROUP BY ci.city_id, ci.city
ORDER BY inactive_customers DESC;

#Output the category of movies that have the highest number of total rental hours in the city (customer.address_id in this city) 
#and that start with the letter “a”. Do the same for cities that have a “-” in them. Write everything in one query.

(SELECT 
    'Starts with A' AS city_type,
    c.name AS category_name,
    SUM(TIMESTAMPDIFF(HOUR, r.rental_date, r.return_date)) AS total_rental_hours
FROM category c
JOIN film_category fc ON c.category_id = fc.category_id
JOIN film f ON fc.film_id = f.film_id
JOIN inventory i ON f.film_id = i.film_id
JOIN rental r ON i.inventory_id = r.inventory_id
JOIN customer cu ON r.customer_id = cu.customer_id
JOIN address a ON cu.address_id = a.address_id
JOIN city ci ON a.city_id = ci.city_id
WHERE ci.city LIKE 'a%'
GROUP BY c.category_id, c.name
ORDER BY total_rental_hours DESC
LIMIT 1)

UNION

(SELECT 
    'Contains Hyphen' AS city_type,
    c.name AS category_name,
    SUM(TIMESTAMPDIFF(HOUR, r.rental_date, r.return_date)) AS total_rental_hours
FROM category c
JOIN film_category fc ON c.category_id = fc.category_id
JOIN film f ON fc.film_id = f.film_id
JOIN inventory i ON f.film_id = i.film_id
JOIN rental r ON i.inventory_id = r.inventory_id
JOIN customer cu ON r.customer_id = cu.customer_id
JOIN address a ON cu.address_id = a.address_id
JOIN city ci ON a.city_id = ci.city_id
WHERE ci.city LIKE '%-%'
GROUP BY c.category_id, c.name
ORDER BY total_rental_hours DESC
LIMIT 1);