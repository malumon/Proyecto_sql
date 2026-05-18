
select *
from film f;

--2. Nombres de las películas con clasificación R

select f.title 
from film f 
where f.rating = 'R';

--3. Nombres de actores con id entre 30 y 40

select a.first_name , a.last_name 
from actor a 
where a.actor_id > 30
		and a.actor_id < 40;

--4. Peliculas cuyo idioma coincide con el idioma original

select *
from "language" l;

select *
from film f 
where f.language_id = f.original_language_id ;

select f.original_language_id 
from film f ;

--5. Películas ordenadas por duración de forma ascendente

select f.title , f.length 
from film f 
order by f.length ASC;

--6. Actores que tengan Allen en su apellido

select a.first_name , a.last_name 
from actor a 
where a.last_name ILIKE '%ALLEN%';

--7. Total de películas en cada clasificación

select f.rating , count(f.rating) as "Peliculas por clasificación"
from film f 
group by f.rating ;

--8. Películas PG-13 o con duración > 3 horas

select f.title , f.rating , f.length 
from film f 
where f.rating = 'PG-13' 
	or f.length > 180;

--9. Variabilidad de lo que costaría reemplazar las películas

select round (variance (f.replacement_cost) , 2 )
from film f ;

--10. Mayor y menor duración de películas

select MAX(f.length) as "Duración máxima" , MIN(f.length) as "Duración mínima"
from film f ;

--11. Costo del antepenúltimo alquiler ordenado por día

select r.rental_date , p.amount 
from rental r 
inner join payment p 
	on r.rental_id = p.rental_id 
order by r.rental_date desc 
limit 1
offset 2;

--12. Películas que no tienen clasificación NC o G

select f.title , f.rating 
from film f 
where f.rating not in ('NC-17' , 'G');

--13. Promedio de duración por clasificación

select f.rating , round (AVG(f.length) , 2) as "Duración media" 
from film f 
group by f.rating 
order by "Duración media" desc ;

--14. Películas con duración mayor a 180 minutos

select f.title , f.length 
from film f 
where f.length > 180
order by f.length desc;

--15. Dinero total generado por la empresa

select SUM(p.amount) as "Dinero total"
from payment p ;

--16. Top 10, clientes con mayor ID

select c.first_name , c.last_name , c.customer_id 
from customer c 
order by c.customer_id desc
limit 10;

--17. Actores que aparecen en la película Egg Igby

select a.first_name , a.last_name , f.title 
from actor a 
inner join film_actor fa 
	on a.actor_id = fa.actor_id --Join para unir la tabla actor con la tabla intermedia film_actor
inner join film f 
	on f.film_id = fa.film_id --Join para unir la tabla intermedia film_actor con la tabla film
where f.title = 'EGG IGBY';

--18. Nombres de películas únicos

select distinct(f.title) 
from film f ;

--19. Comedias con duración mayor a 180 minutos

select f.title , c."name" , f.length 
from film f  
inner join film_category fc 
	on f.film_id = fc.film_id
inner join category c 
	on c.category_id = fc.category_id 
where c."name" = 'Comedy' and f.length > 180;

--20. Categorías con duración media > 110 minutos 

select c."name"  , round (avg (f.length), 0) as "Duración promedio" 
from film f 
inner join film_category fc 
	on f.film_id = fc.film_id --Join que asocia la película con la categoría
inner join category c 
	on fc.category_id = c.category_id -- Join que trae la categoría
group by c."name"  
having avg (f.length) > 110 --Aplica filtro en el resultado de una columna agregada
order by "Duración promedio" asc;

--21. Duración media del alquiler de películas

select round(avg(f.rental_duration),0) as "Duración alquiler medio"
from film f ;

--22. Nombre y apellido de todos los actores y actrices

select concat (a.first_name ,' ' , a.last_name) as "Nombre completo"
from actor a ;

--23. No. de alquiles por día, ordenado descendente

select r.rental_date::date as "Fecha" , count(r.rental_id) as "Alquileres"
from rental r 
group by r.rental_date::date 
order by "Alquileres" desc;

--24. Películas con duración superior al promedio

select ROUND(AVG(f.length ),0)
from film f ;

select f.title , f.length
from film f 
where f.length > 
	(select AVG(f2.length )
	from film f2)
order by f.length ASC;

--25. Número de alquileres por mes

select date_part('month' , r.rental_date ) as "Mes" , count(r.rental_id) as "Total alquileres"
from rental r 
group by "Mes"
order by "Mes";

select date_trunc('month' , r.rental_date ) as "Mes" , count (r.rental_id ) as "Total alquileres"
from rental r 
group by "Mes" 
order by "Mes";

--26. Promedio, la desviación estándar y varianza del total pagado

select  
		avg("Total_pagado") as "Valor pagado promedio" , 
		stddev("Total_pagado") as "Desviación estándar" , 
		variance("Total_pagado") as "Varianza"
from (
		select p.customer_id , sum(p.amount) as "Total_pagado"
		from payment p 
		group by customer_id );

--27. Películas que se alquilan por encima de precio medio

select distinct(f.title) , p.amount 
from payment p 
	inner join rental r 
		on p.rental_id = r.rental_id
	inner join inventory i 
		on r.inventory_id = i.inventory_id
	inner join film f 
		on i.film_id = f.film_id
where p.amount > 
	(select AVG(p2.amount) 
		from payment p2 )
order by p.amount asc;

--28. ID de los actores que han participado en más de 40 películas

select a.actor_id 
from actor a 
	inner join film_actor fa 
		on a.actor_id = fa.actor_id
	inner join film f 
		on fa.film_id = f.film_id
group by a.actor_id 
having count(f.film_id) > 40;

--29. Todas las películas, y en las que esten en el inventario, mostrar la cantidad disponible

select f.title , count (i.inventory_id) as "Cantidad en inventario"
from film f 
	left join inventory i 
		on f.film_id = i.film_id
group by f.film_id  
order by "Cantidad en inventario" asc;

--30. Actores y número de películas en las que ha actuado

select concat (a.first_name,' ', a.last_name) as "Actor" , count(fa.film_id) as "Cantidad de películas"
from actor a 
	inner join film_actor fa 
		on a.actor_id = fa.actor_id
group by a.actor_id  
order by "Cantidad de películas";

--31. Todas las películas y los actores que han actuado en ellas, incluso si no tienen actores asociados

select f.title , concat (a.first_name,' ', a.last_name) as "Actor"
from film f 
	left join film_actor fa 
		on f.film_id = fa.film_id
	left join actor a 
		on fa.actor_id = a.actor_id
group by f.title , "Actor" 
order by f.title ;

--32. Todos los actores y las películas en las que han actuado, incluso si algunos actores no han actuado en ninguna película

select concat (a.first_name,' ', a.last_name) as "Actor" , f.title 
from actor a 
	left join film_actor fa 
		on a.actor_id = fa.actor_id
	left join film f 
		on fa.film_id = f.film_id
group by "Actor" , f.title 
order by "Actor" ;

--33. Todas las películas y todos los registros de alquiler

select f.title , r.rental_id 
from film f 
	full join inventory i 
		on f.film_id = i.film_id
	full join rental r 
		on i.inventory_id = r.inventory_id
order by f.title ;

--34. Los 5 clientes que más dinero se han gastado

select concat (c.first_name ,' ',c.last_name) as "Cliente" , sum (p.amount) as "Pagos"
from customer c 
	inner join payment p 
		on c.customer_id = p.customer_id
group by c.customer_id  
order by "Pagos" desc
limit 5;

--35. Todos los actores cuyo primer nombre es 'JOHNNY'

select a.first_name , a.last_name 
from actor a 
where a.first_name = 'JOHNNY';

--36. Renombra la columna “first_name” como Nombre y “last_name” como Apellido

select a.first_name as "Nombre" , a.last_name as "Apellido"
from actor a ;

--37. Actor con ID más bajo y más alto

select min(a.actor_id) as "Mas bajo" , max(a.actor_id) as "Más alto" 
from actor a ;

--38. Contar cuántos actores hay en la tabla actor

select count(a.actor_id) as "Cantidad de actores"
from actor a ;

--39. Todos los actores ordenados por apellido de forma ascendente

select a.last_name as "Apellido" , a.first_name as "Nombre"
from actor a 
order by "Apellido" asc;

--40. Primeras 5 películas de la tabla film

select f.film_id as "ID" , f.title as "Película"
from film f 
order by f.film_id 
limit 5;

--41. Actores agrupados por su nombre y cantidad de actores que tienen el mismo nombre. ¿Cuál es el nombre más repetido?

select a.first_name as "Nombre" , count(a.actor_id ) as "Cantidad de actores"
from actor a 
group by a.first_name 
order by "Cantidad de actores" desc;

--42. Todos los alquileres y los nombres de los clientes que los realizaron

select r.rental_id , r.rental_date , c.first_name , c.last_name 
from rental r 
	inner join customer c 
		on r.customer_id = c.customer_id;

--43. Todos los clientes y sus alquileres si existen, incluyendo aquellos que no tienen alquileres

select c.customer_id , c.first_name , c.last_name , r.rental_id , r.rental_date 
from customer c 
	left join rental r 
		on c.customer_id = r.customer_id 
order by c.customer_id ;

--44. CROSS JOIN entre las tablas film y category

select *
from film f 
cross join category c ;

/*
 ¿Aporta valor esta consulta? ¿Por qué?
 Esta consulta no agrega ningún valor primero, porque la tabla film y la tabla category, no están relacionadas directamente sino que hay una tabla intermedia (film_category). 
 En este caso, el CROOS JOIN parece ignorar esa relación y crea combinaciones que no existen en realidad, como que la misma película tenga asignadas todas las categorías.
 */

--45. Actores que han participado en películas de la categoría 'Action'

select distinct concat(a.first_name ,' ', a.last_name) as "Actor"  
from actor a 
	inner join film_actor fa 
		on a.actor_id = fa.actor_id
	inner join film f 
		on fa.film_id = f.film_id
	inner join film_category fc 
		on fc.film_id = f.film_id 
	inner join category c 
		on fc.category_id = c.category_id
where c."name" = 'Action'
order by "Actor" ;

--46. Actores que no han participado en películas.

select concat(a.first_name ,' ',a.last_name) as "Actor"
from actor a 
where not exists (
	select 1
	from film_actor fa 
	where a.actor_id = fa.actor_id )
order by "Actor";

/* La consulta no arrojó resultados así que para comprobar que el resultado era correcto:
 * 1. Calculé la cantidad de actores totales en la tabla actor
 * 2. Calculé la cantidad de actores en la tabla film_actor
 * 3. Encontré que el número de actores en film_actor es igual que en actor, por lo que entendería que no hay actores sin película.
*/

select count(*)
from actor a  ;

select count(distinct fa.actor_id)
from film_actor fa ;

--47. Nombre de los actores y la cantidad de películas en las que han participado.

select concat(a.first_name,' ', a.last_name) as "Actor" , count(fa.film_id) as "Cantidad de peliculas"
from actor a 
	inner join film_actor fa 
		on a.actor_id = fa.actor_id
group by a.actor_id 
order by "Cantidad de peliculas";

--48. Creación de una vista llamada “actor_num_peliculas” que muestre los nombres de los actores y el número de películas en las que han participado.

create view actor_num_peliculas as 
	select concat(a.first_name,' ', a.last_name) as "Actor" , count(fa.film_id) as "Cantidad de peliculas"
	from actor a 
		inner join film_actor fa 
			on a.actor_id = fa.actor_id
	group by a.actor_id
	order by "Cantidad de peliculas";

select *
from actor_num_peliculas anp ;

--49. Número total de alquileres realizados por cada cliente

select concat(c.first_name,' ',c.last_name) as "Cliente", count(r.rental_id) as "Cantidad de alquileres"
from customer c 
	inner join rental r 
		on c.customer_id = r.customer_id
group by c.customer_id 
order by "Cantidad de alquileres";

--50. Duración total de las películas en la categoría 'Action'

select c."name" as "Categoría" , sum(f.length) as "Duración_total" 
from film f 
	inner join film_category fc 
		on f.film_id = fc.film_id
	inner join category c 
		on fc.category_id = c.category_id
where c."name" = 'Action'
group by c."name" 
order by "Duración_total" desc;

--51. Tabla temporal “cliente_rentas_temporal” que almacena el total de alquileres por cliente

create temporary table cliente_rentas_temporal as (
		select concat(c.first_name,' ',c.last_name) as "Cliente", count(r.rental_id) as "Cantidad de alquileres"
		from customer c 
			inner join rental r 
				on c.customer_id = r.customer_id
		group by c.customer_id
		order by "Cantidad de alquileres");

select *
from cliente_rentas_temporal;

--52. Tabla temporal “peliculas_alquiladas” que almacena las películas que han sido alquiladas al menos 10 veces

create temporary table peliculas_alquiladas as (
		select f.title , count(r.rental_id) as "Cantidad_alquileres"
		from film f 
			inner join inventory i 
				on f.film_id = i.film_id
			inner join rental r 
				on i.inventory_id = r.inventory_id
		group by f.title 
		having count(r.rental_id) >= 10
		order by "Cantidad_alquileres" asc);

select *
from peliculas_alquiladas;

--53. Título de las películas que han sido alquiladas por el cliente ‘Tammy Sanders’ y que aún no se han devuelto. Resultados ordenados alfabéticamente por título

select f.title , c.first_name , c.last_name , r.return_date 
from film f 
	inner join inventory i 
		on f.film_id = i.film_id
	inner join rental r 
		on i.inventory_id = r.inventory_id
	inner join customer c 
		on c.customer_id = r.customer_id 
where c.first_name = 'TAMMY' 
	and c.last_name = 'SANDERS' 
	and r.return_date is null 
order by f.title asc;

--54. Nombre de los actores que han actuado en al menos una película que pertenece a la categoría ‘Sci-Fi’. Resultados ordenados alfabéticamente por apellido.

select a.last_name , a.first_name , count(c.category_id) as "Cantidad_películas"
from actor a 
	inner join film_actor fa 
		on a.actor_id = fa.actor_id 
	inner join film f 
		on fa.film_id = f.film_id
	inner join film_category fc 
		on f.film_id = fc.film_id
	inner join category c 
		on fc.category_id = c.category_id
where c."name" = 'Sci-Fi'
group by a.last_name , a.first_name 
order by a.last_name asc;

--55. Nombre y apellido de los actores que han actuado en películas que se alquilaron después de que la película ‘Spartacus Cheaper’ se alquilara por primera vez. Resultados ordenados alfabéticamente por apellido.

select distinct a.first_name , a.last_name 
from actor a 
	inner join film_actor fa 
		on a.actor_id = fa.actor_id 
	inner join film f 
		on f.film_id = fa.film_id 
	inner join inventory i 
		on f.film_id = i.film_id 
	inner join rental r 
		on i.inventory_id = r.inventory_id 
where r.rental_date > 
		(
		select min(r2.rental_date)
		from film f2 
			inner join inventory i2 
				on f2.film_id = i2.film_id 
			inner join rental r2 
				on i2.inventory_id = r2.inventory_id 
		where f2.title = 'SPARTACUS CHEAPER'
		)
order by a.last_name asc;

--56. Nombre y apellido de los actores que no han actuado en ninguna película de la categoría ‘Music’

select distinct a.first_name , a.last_name
from actor a 
where not exists (
			select 1
			from film_actor fa 
				inner join film f 
					on fa.film_id = f.film_id
				inner join film_category fc 
					on f.film_id = fc.film_id 
				inner join category c 
					on c.category_id = fc.category_id
				where a.actor_id = fa.actor_id 
					and c."name" = 'Music'
			)
order by a.first_name ;

--57. Título de todas las películas que fueron alquiladas por más de 8 días

select distinct f.title , (r.return_date::date - r.rental_date::date) as "Días_alquiler"
from film f 
	inner join inventory i 
		on f.film_id = i.film_id 
	inner join rental r 
		on i.inventory_id = r.inventory_id 
where r.return_date is not null
and (r.return_date::date - r.rental_date::date) > 8
order by f.title ;

--58. Título de todas las películas que son de la misma categoría que ‘Animation’

select f.title
from film f 
	inner join film_category fc 
		on f.film_id = fc.film_id
	inner join category c 
		on fc.category_id = c.category_id
where c."name" = 'Animation';

--59. Nombre de las películas que tienen la misma duración que la película con el título ‘Dancing Fever’. Ordenado por título.

select f.title
from film f 
where f.length = 
	(
	select f2.length 
	from film f2 
	where f2.title = 'DANCING FEVER'
	)
order by f.title asc;

--60. Nombre de los clientes que han alquilado al menos 7 películas distintas. Ordenado por apellido.

select c.last_name , c.first_name , count (distinct i.film_id) as "Cantidad_películas"
from customer c 
	inner join rental r 
		on c.customer_id = r.customer_id 
	inner join inventory i 
		on i.inventory_id = r.inventory_id 
group by c.customer_id , c.last_name , c.first_name 
having count (distinct i.film_id) >= 7
order by c.last_name asc;

--61. Cantidad total de películas alquiladas por categoría y muestra el nombre de la categoría junto con el recuento de alquileres.

select c."name" , count (r.rental_id) as "Cantidad_alquileres"  
from rental r 
	inner join inventory i 
		on r.inventory_id = i.inventory_id
	inner join film f 
		on i.film_id = f.film_id
	inner join film_category fc 
		on f.film_id = fc.film_id
	inner join category c 
		on fc.category_id = c.category_id
group by c."name" 
order by "Cantidad_alquileres" desc;

--62. Número de películas por categoría estrenadas en 2006.

select c."name" as "Categoría" , count (f.film_id ) as "Número_películas"
from film f 
	inner join film_category fc 
		on f.film_id = fc.film_id 
	inner join category c  
		on c.category_id = fc.category_id 
where f.release_year = 2006
group by c."name"
order by "Número_películas" desc;

--63. Todas las combinaciones posibles de trabajadores con las tiendas que tenemos

select s.staff_id , s.first_name , s.last_name , s2.store_id 
from staff s 
cross join store s2 ;

--64. Cantidad total de películas alquiladas por cada cliente y muestra el ID del cliente, su nombre y apellido junto con la cantidad de películas alquiladas.

select c.customer_id , c.first_name , c.last_name , count(distinct i.film_id) as "Cantidad_películas"
from customer c 
	inner join rental r 
		on c.customer_id = r.customer_id
	inner join inventory i 
		on r.inventory_id = i.inventory_id
group by c.customer_id , c.first_name , c.last_name 
order by "Cantidad_películas" desc;





