# 📊 Proyecto SQL

## Descripción del proyecto

Este proyecto reúne 64 consultas SQL desarrolladas sobre una base de datos de videoclub. El objetivo principal es practicar y consolidar conocimientos de SQL, desde consultas básicas hasta subconsultas, JOINs y funciones de agregación. Cada consulta incluye una breve explicación del proceso y las decisiones tomadas.

---

## 🗂️ Estructura de la base de datos

La base de datos cuenta con **15 tablas** organizadas en torno a tres bloques funcionales bien diferenciados:

### 🎬 Bloque de películas
Gestiona toda la información relacionada con el catálogo:
- **`film`** — Tabla central del bloque. Contiene el título, descripción, año de estreno, duración, clasificación, coste de reposición, etc.
- **`language`** — Almacena los idiomas. Se relaciona con `film` a través de `language_id` y `original_language_id`.
- **`actor`** — Contiene los actores del catálogo.
- **`film_actor`** — Tabla intermedia que resuelve la relación muchos a muchos entre `film` y `actor`.
- **`category`** — Almacena las categorías de las películas (acción, comedia, etc.).
- **`film_category`** — Tabla intermedia que resuelve la relación muchos a muchos entre `film` y `category`.

### 🏪 Bloque operativo (tiendas, inventario y alquileres)
Gestiona el funcionamiento del videoclub:
- **`store`** — Representa cada tienda física. Se relaciona con `staff` (gestor) y con `address`.
- **`inventory`** — Registra las copias físicas disponibles de cada película en cada tienda. Es el nexo entre `film` y `rental`.
- **`staff`** — Contiene los empleados. Se relaciona con `store` y con `address`.
- **`rental`** — Registra cada alquiler: qué copia se alquiló, cuándo, a qué cliente y quién lo gestionó.
- **`payment`** — Registra los pagos asociados a cada alquiler.

### 👤 Bloque de clientes y ubicación
Gestiona la información de los clientes y su localización:
- **`customer`** — Contiene los datos de los clientes. Se relaciona con `store` (tienda habitual) y con `address`.
- **`address`** — Almacena las direcciones. Compartida por `customer`, `staff` y `store`.
- **`city`** — Relacionada con `address` a través de `city_id`.
- **`country`** — Relacionada con `city` a través de `country_id`.

### 🔗 Relaciones clave
El flujo principal de la base de datos sigue esta cadena:

```
country → city → address → customer/staff/store
film → inventory → rental → payment
film ←→ film_actor ←→ actor
film ←→ film_category ←→ category
```

---

## ✅ Buenas prácticas aplicadas

Se ha intentado cumplir con las buenas prácticas de escritura SQL. A continuación se detallan cuáles se han podido aplicar y cuáles no, junto con la razón:

| Buena práctica | Aplicada | Observación |
|---|---|---|
| Finalizar consultas con `;` | ✅ Sí | Aplicado en todas las consultas |
| Comandos en mayúsculas | ⚠️ Parcial | DBeaver los convierte automáticamente a minúsculas |
| Comillas dobles en tablas/columnas | ⚠️ Parcial | La configuración de DBeaver genera error al usarlas en algunos contextos |
| Comentarios de línea `--` | ✅ Sí | Usado para explicar JOINs y pasos clave |
| Comentarios multilínea `/* */` | ✅ Sí | Usado para bloques explicativos |
| Alias en tablas y columnas | ✅ Sí | Mejora la legibilidad de las consultas |

---

## 📋 Consultas

---

### 1. Esquema de la base de datos

Se identificaron las 15 tablas y sus relaciones. Las tres tablas principales son `film`, `customer` y `staff`, a partir de las cuales se conectan el resto de tablas con información de alquileres, pagos, actores, etc.

---

### 2. Películas con clasificación 'R'

Para entender la estructura de la tabla `film` se realizó primero un `SELECT *`. Con eso se pudo identificar que la clasificación por edades está en la columna `rating`.

```sql
SELECT f.title, f.rating
FROM film f
WHERE f.rating = 'R';
```

---

### 3. Actores con `actor_id` entre 30 y 40

Se analizó la tabla `actor` con un `SELECT *` previo. 

```sql
-SELECT a.first_name, a.last_name
FROM actor a
WHERE a.actor_id > 30
  AND a.actor_id < 40;
```

---

### 4. Películas cuyo idioma coincide con el idioma original

```sql
SELECT *
FROM film f
WHERE f.language_id = f.original_language_id;
```

> La consulta no devuelve resultados. Al revisar la base de datos, se comprobó que la columna `original_language_id` está vacía (`NULL`) en todas las filas, por lo que ninguna película puede cumplir la condición.

```sql
-- Consulta de verificación
SELECT f.original_language_id
FROM film f;
```

---

### 5. Películas ordenadas por duración ascendente

```sql
SELECT f.title, f.length
FROM film f
ORDER BY f.length ASC;
```

---

### 6. Actores con apellido 'Allen'

```sql
SELECT a.first_name, a.last_name
FROM actor a
WHERE a.last_name ILIKE  '%ALLEN%';
```

> La consulta devuelve 3 actores con ese apellido. En la revisión del proyecto se sugirió buscar una forma distinta de realizar consultas parciales. Se utilizó ILIKE para realizar una búsqueda parcial del apellido, permitiendo encontrar todos los actores cuyo apellido contiene “Allen” en cualquier posición del texto, en lugar de buscar una coincidencia exacta.

---

### 7. Cantidad de películas por clasificación

Se usa `GROUP BY` para agrupar por clasificación y `COUNT` para contar cuántas películas hay en cada una. El alias mejora la lectura del resultado.

```sql
SELECT f.rating, COUNT(f.rating) AS "Películas por clasificación"
FROM film f
GROUP BY f.rating;
```

---

### 8. Películas 'PG-13' o con duración mayor a 3 horas

La columna `length` almacena la duración en minutos, por lo que 3 horas equivalen a 180 minutos. Se incluyen `rating` y `length` en el `SELECT` para poder validar que los resultados cumplen con los criterios.

```sql
SELECT f.title, f.rating, f.length
FROM film f
WHERE f.rating = 'PG-13'
   OR f.length > 180;
```

---

### 9. Variabilidad del coste de reposición de películas

Se usa la función `VARIANCE` para calcular la variabilidad y `ROUND` para limitar el resultado a 2 decimales y hacerlo más legible.

```sql
SELECT ROUND(VARIANCE(f.replacement_cost), 2)
FROM film f;
```

> Resultado tras el redondeo: **36.61**

---

### 10. Duración máxima y mínima de las películas

```sql
SELECT MAX(f.length) AS "Duración máxima",
       MIN(f.length) AS "Duración mínima"
FROM film f;
```

> Duración máxima: **185 min** | Duración mínima: **46 min**

---

### 11. Coste del antepenúltimo alquiler ordenado por día

Se usa `INNER JOIN` entre `payment` y `rental` para combinar la fecha del alquiler con el importe pagado. Con `ORDER BY` descendente, `LIMIT 1` y `OFFSET 2` se obtiene el antepenúltimo registro.

```sql
SELECT r.rental_date, p.amount
FROM rental r
INNER JOIN payment p ON r.rental_id = p.rental_id
ORDER BY r.rental_date DESC
LIMIT 1
OFFSET 2;
```

---

### 12. Películas que no son 'NC-17' ni 'G'

Se usa `NOT IN` para excluir directamente los valores que no se quieren mostrar.

```sql
SELECT f.title, f.rating
FROM film f
WHERE f.rating NOT IN ('NC-17', 'G');
```

---

### 13. Promedio de duración por clasificación

Se combina `AVG` con `ROUND` para obtener el promedio redondeado a 2 decimales. `GROUP BY` agrupa por clasificación y `ORDER BY` ordena de mayor a menor duración media.

```sql
SELECT f.rating, ROUND(AVG(f.length), 2) AS "Duración media"
FROM film f
GROUP BY f.rating
ORDER BY "Duración media" DESC;
```

---

### 14. Películas con duración mayor a 180 minutos

```sql
SELECT f.title, f.length
FROM film f
WHERE f.length > 180
ORDER BY f.length DESC;
```

> Se encontraron **39 películas**, siendo 185 minutos la duración máxima.

---

### 15. Total de ingresos de la empresa

Se usa la función de agregación `SUM` para sumar todos los importes registrados en la tabla `payment`.

```sql
SELECT SUM(p.amount) AS "Dinero total"
FROM payment p;
```

---

### 16. Los 10 clientes con mayor ID

```sql
SELECT c.first_name, c.last_name, c.customer_id
FROM customer c
ORDER BY c.customer_id DESC
LIMIT 10;
```

> Los resultados van del ID 590 al 599.

---

### 17. Actores que aparecen en 'Egg Igby'

Se usan dos `INNER JOIN`: uno para conectar `actor` con la tabla intermedia `film_actor`, y otro para conectar con `film`. El `WHERE` filtra por el título de la película.

```sql
SELECT a.first_name, a.last_name, f.title
FROM actor a
INNER JOIN film_actor fa ON a.actor_id = fa.actor_id  -- Une actor con la tabla intermedia
INNER JOIN film f ON f.film_id = fa.film_id            -- Une la tabla intermedia con film
WHERE f.title = 'EGG IGBY';
```

> La consulta devuelve **5 actores**.

---

### 18. Títulos únicos de películas

Se usa `DISTINCT` para eliminar duplicados y valores nulos, devolviendo solo valores únicos.

```sql
SELECT DISTINCT f.title
FROM film f;
```

---

### 19. Comedias con duración mayor a 180 minutos

El nombre de la categoría está en la tabla `category`. Se realizan dos `INNER JOIN` para conectar `film` → `film_category` → `category`. El `WHERE` con `AND` filtra por categoría y duración.

```sql
SELECT f.title, c.name, f.length
FROM film f
INNER JOIN film_category fc ON f.film_id = fc.film_id
INNER JOIN category c ON c.category_id = fc.category_id
WHERE c.name = 'Comedy'
  AND f.length > 180;
```

> Se obtienen **3 películas** que cumplen ambas condiciones.

---

### 20. Categorías con promedio de duración superior a 110 minutos

Se usan dos `JOIN` para conectar `film` con `category` a través de la tabla intermedia. `HAVING` permite filtrar sobre el resultado de una función de agregación, que es lo que `WHERE` no puede hacer.

```sql
SELECT c.name, ROUND(AVG(f.length), 0) AS "Duración promedio"
FROM film f
INNER JOIN film_category fc ON f.film_id = fc.film_id  -- Une película con categoría
INNER JOIN category c ON fc.category_id = c.category_id -- Trae el nombre de la categoría
GROUP BY c.name
HAVING AVG(f.length) > 110                             -- Filtra sobre columnas agregadas
ORDER BY "Duración promedio" ASC;
```

---

### 21. Media de duración de alquiler de las películas

```sql
SELECT ROUND(AVG(f.rental_duration), 0) AS "Duración alquiler medio"
FROM film f;
```

> El resultado es una media de **5 días** de alquiler.

---

### 22. Nombre completo de todos los actores

Se usa `CONCAT` para unir las columnas de nombre y apellido, añadiendo un espacio entre ellas.

```sql
SELECT CONCAT(a.first_name, ' ', a.last_name) AS "Nombre completo"
FROM actor a;
```

---

### 23. Número de alquileres por día

Se cuenta el número de `rental_id`, agrupado por fecha y ordenado de forma descendente.

```sql
SELECT r.rental_date::date AS "Fecha", COUNT(r.rental_id) AS "Alquileres"
FROM rental r
GROUP BY r.rental_date::date
ORDER BY "Alquileres" DESC;
```

> Se corrige el error de agrupación por rental_date que, al incluir fecha y hora, hacía que cada alquiler fuera único, por lo que convertí rental_date a tipo date para eliminar la hora y agrupar correctamente los alquileres por día.

---

### 24. Películas con duración superior al promedio

Primero se calculó la media de forma independiente para verificar el resultado. Luego se usó una subconsulta dentro del `WHERE` para calcular el promedio directamente en la consulta principal.

```sql
-- Verificación previa de la media
SELECT ROUND(AVG(f.length), 0)
FROM film f;
```

```sql
-- Consulta principal con subconsulta
SELECT f.title, f.length
FROM film f
WHERE f.length > (
    SELECT AVG(f2.length)
    FROM film f2
)
ORDER BY f.length ASC;
```

---

### 25. Número de alquileres por mes

Se investigaron dos funciones para agrupar por mes: `DATE_PART` y `DATE_TRUNC`.

```sql
-- Opción 1: DATE_PART (agrupa solo por número de mes, sin tener en cuenta el año)
SELECT DATE_PART('month', r.rental_date) AS "Mes", COUNT(r.rental_id) AS "Total alquileres"
FROM rental r
GROUP BY "Mes"
ORDER BY "Mes";
```

```sql
-- Opción 2: DATE_TRUNC (incluye año y mes) ✅ Opción preferida
SELECT DATE_TRUNC('month', r.rental_date) AS "Mes", COUNT(r.rental_id) AS "Total alquileres"
FROM rental r
GROUP BY "Mes"
ORDER BY "Mes";
```

> Se considera mejor `DATE_TRUNC` porque al incluir el año en el resultado, el agrupamiento y ordenamiento son más precisos y fáciles de interpretar.

---

### 26. Promedio, desviación estándar y varianza del total pagado

Se combinan funciones de agregación estadística sobre la columna `amount`.

```sql
SELECT
		AVG("Total_pagado") AS "Valor pagado promedio" , 
		STDDEV("Total_pagado") AS "Desviación estándar" , 
		VARIANCE("Total_pagado") AS "Varianza"
FROM (
		SELECT p.customer_id , sum(p.amount) AS "Total_pagado"
		FROM payment p 
		GROUP BY customer_id );
```

Se corrige planteamiento ya que estaba calculando las métricas sobre el valor individual. y no sobre el total pagado.

---

### 27. Películas alquiladas por encima del precio medio

Se unen las tablas `payment`, `rental`, `inventory` y `film` para relacionar el importe pagado con el título de la película. Una subconsulta calcula el precio medio. `DISTINCT` evita títulos duplicados.

```sql
SELECT DISTINCT f.title, p.amount
FROM payment p
INNER JOIN rental r    ON p.rental_id = r.rental_id
INNER JOIN inventory i ON r.inventory_id = i.inventory_id
INNER JOIN film f      ON i.film_id = f.film_id
WHERE p.amount > (
    SELECT AVG(p2.amount)
    FROM payment p2
)
ORDER BY p.amount ASC;
```

---

### 28. Actores que han participado en más de 40 películas

Se conectan `actor`, `film_actor` y `film` con `INNER JOIN`. `GROUP BY` agrupa por actor y `HAVING COUNT` filtra los que superan 40 películas.

```sql
SELECT a.actor_id
FROM actor a
INNER JOIN film_actor fa ON a.actor_id = fa.actor_id
INNER JOIN film f        ON fa.film_id = f.film_id
GROUP BY a.actor_id
HAVING COUNT(f.film_id) > 40;
```

---

### 29. Todas las películas y su disponibilidad en inventario

Se usa `LEFT JOIN` para incluir todas las películas aunque no estén en el inventario. `COUNT` calcula cuántas copias hay por película.

```sql
SELECT f.title, COUNT(i.inventory_id) AS "Cantidad en inventario"
FROM film f
LEFT JOIN inventory i ON f.film_id = i.film_id
GROUP BY f.title
ORDER BY "Cantidad en inventario" ASC;
```
Se corrige el identificador usado para agrupar para evitar problemas en caso de duplicados.

---

### 30. Actores y número de películas en las que han actuado

Se usa `INNER JOIN` asumiendo que todos los actores tienen al menos una película asociada. `COUNT` calcula el número de películas por actor.

```sql
SELECT CONCAT(a.first_name, ' ', a.last_name) AS "Actor",
       COUNT(fa.film_id) AS "Cantidad de películas"
FROM actor a
INNER JOIN film_actor fa ON a.actor_id = fa.actor_id
GROUP BY a.actor_id
ORDER BY "Cantidad de películas";
```
Se corrige el identificador usado para agrupar para evitar problemas en caso de duplicados.

---

### 31. Todas las películas y los actores que han actuado en ellas

Se usa `LEFT JOIN` desde `film` para incluir también las películas sin actores asociados.

```sql
SELECT f.title, CONCAT(a.first_name, ' ', a.last_name) AS "Actor"
FROM film f
LEFT JOIN film_actor fa ON f.film_id = fa.film_id
LEFT JOIN actor a       ON fa.actor_id = a.actor_id
GROUP BY f.title, "Actor"
ORDER BY f.title;
```

---

### 32. Todos los actores y las películas en las que han actuado

Se invierte la dirección del `LEFT JOIN`: ahora parte desde `actor` para incluir todos los actores, incluso los que no tienen película asociada.

```sql
SELECT CONCAT(a.first_name, ' ', a.last_name) AS "Actor", f.title
FROM actor a
LEFT JOIN film_actor fa ON a.actor_id = fa.actor_id
LEFT JOIN film f        ON fa.film_id = f.film_id
GROUP BY "Actor", f.title
ORDER BY "Actor";
```

---

### 33. Todas las películas y todos los registros de alquiler

Se usa `FULL JOIN` para mostrar todas las películas y todos los alquileres, aunque no haya correspondencia entre ellos. Los valores `NULL` aparecen cuando una película no tiene alquiler o viceversa. No se necesita `GROUP BY` porque no se usan funciones de agregación.

```sql
SELECT f.title, r.rental_id
FROM film f
FULL JOIN inventory i ON f.film_id = i.film_id
FULL JOIN rental r    ON i.inventory_id = r.inventory_id
ORDER BY f.title;
```

---

### 34. Los 5 clientes que más dinero han gastado

Se usa `INNER JOIN` entre `customer` y `payment`, `SUM` para acumular el gasto total por cliente y `LIMIT 5` para quedarse con los primeros.

```sql
SELECT CONCAT(c.first_name, ' ', c.last_name) AS "Cliente",
       SUM(p.amount) AS "Pagos"
FROM customer c
INNER JOIN payment p ON c.customer_id = p.customer_id
GROUP BY c.customer_id
ORDER BY "Pagos" DESC
LIMIT 5;
```
Se corrige el identificador usado para agrupar para evitar problemas en caso de duplicados.

---

### 35. Actores cuyo nombre es 'Johnny'

```sql
SELECT a.first_name, a.last_name
FROM actor a
WHERE a.first_name = 'JOHNNY';
```

---

### 36. Renombrar columnas con alias

Se usan alias con `AS` para renombrar las columnas en el resultado.

```sql
SELECT a.first_name AS "Nombre", a.last_name AS "Apellido"
FROM actor a;
```

---

### 37. ID mínimo y máximo de la tabla actor

```sql
SELECT MIN(a.actor_id) AS "Más bajo",
       MAX(a.actor_id) AS "Más alto"
FROM actor a;
```

---

### 38. Total de actores en la tabla actor

```sql
SELECT COUNT(a.actor_id) AS "Cantidad de actores"
FROM actor a;
```

> El resultado es **200**, que coincide con el ID máximo obtenido en la consulta anterior, lo que sirve como verificación.

---

### 39. Actores ordenados por apellido ascendente

Aunque el orden ascendente es el comportamiento por defecto, es buena práctica indicarlo explícitamente.

```sql
SELECT a.last_name AS "Apellido", a.first_name AS "Nombre"
FROM actor a
ORDER BY "Apellido" ASC;
```

---

### 40. Las primeras 5 películas de la tabla film

Se ordena por `film_id` para asegurar que se obtienen las primeras y `LIMIT` limita el resultado a 5 filas.

```sql
SELECT f.film_id AS "ID", f.title AS "Película"
FROM film f
ORDER BY f.film_id
LIMIT 5;
```

---

### 41. Nombre más repetido entre los actores

Se agrupa por nombre con `GROUP BY` y se cuenta con `COUNT`. El `ORDER BY` descendente permite identificar fácilmente los nombres más frecuentes.

```sql
SELECT a.first_name AS "Nombre", COUNT(a.actor_id) AS "Cantidad de actores"
FROM actor a
GROUP BY a.first_name
ORDER BY "Cantidad de actores" DESC;
```

---

### 42. Alquileres y clientes que los realizaron

Se usa `INNER JOIN` ya que solo interesan los alquileres que tienen un cliente asociado.

```sql
SELECT r.rental_id, r.rental_date, c.first_name, c.last_name
FROM rental r
INNER JOIN customer c ON r.customer_id = c.customer_id;
```

---

### 43. Todos los clientes y sus alquileres si existen

Se usa `LEFT JOIN` para incluir también los clientes que no tienen alquileres, mostrando `NULL` en los campos correspondientes.

```sql
SELECT c.customer_id, c.first_name, c.last_name, r.rental_id, r.rental_date
FROM customer c
LEFT JOIN rental r ON c.customer_id = r.customer_id
ORDER BY c.customer_id;
```

---

### 44. CROSS JOIN entre películas y categorías

```sql
SELECT *
FROM film f
CROSS JOIN category c;
```

> **¿Aporta valor esta consulta?**
> No aporta valor real. La tabla `film` y `category` no están relacionadas directamente, sino a través de la tabla intermedia `film_category`. El `CROSS JOIN` ignora esa relación y genera todas las combinaciones posibles entre películas y categorías, creando asociaciones que no existen en la base de datos. En este caso concreto, genera el producto cartesiano de las dos tablas sin ningún criterio lógico de negocio.

---

### 45. Actores que han participado en películas de la categoría 'Action'

Se encadenan varios `INNER JOIN` para conectar actores, películas y categorías. `DISTINCT` evita que aparezca el mismo actor varias veces si ha participado en más de una película de acción.

```sql
SELECT DISTINCT CONCAT(a.first_name, ' ', a.last_name) AS "Actor"
FROM actor a
INNER JOIN film_actor fa  ON a.actor_id = fa.actor_id
INNER JOIN film f         ON fa.film_id = f.film_id
INNER JOIN film_category fc ON fc.film_id = f.film_id
INNER JOIN category c     ON fc.category_id = c.category_id
WHERE c.name = 'Action'
ORDER BY "Actor";
```

---

### 46. Actores que no han actuado en ninguna película

Se usa `NOT EXISTS` para seleccionar actores sin ningún registro en `film_actor`. Se añaden dos consultas de verificación para confirmar que el resultado vacío es correcto.

```sql
SELECT CONCAT(a.first_name, ' ', a.last_name) AS "Actor"
FROM actor a
WHERE NOT EXISTS (
    SELECT 1
    FROM film_actor fa
    WHERE a.actor_id = fa.actor_id
)
ORDER BY "Actor";
```

```sql
-- Verificación: total de actores
SELECT COUNT(*) FROM actor a;

-- Verificación: actores distintos en film_actor
SELECT COUNT(DISTINCT fa.actor_id) FROM film_actor fa;
```

> La consulta no devuelve resultados. Al comparar el total de actores en `actor` con los actores distintos en `film_actor`, se comprueba que el número coincide: **todos los actores tienen al menos una película asociada**.

---

### 47. Nombre de actores y cantidad de películas en las que han participado

```sql
SELECT CONCAT(a.first_name, ' ', a.last_name) AS "Actor",
       COUNT(fa.film_id) AS "Cantidad de películas"
FROM actor a
INNER JOIN film_actor fa ON a.actor_id = fa.actor_id
GROUP BY a.actor_id
ORDER BY "Cantidad de películas";
```
Se corrige el identificador usado para agrupar para evitar problemas en caso de duplicados.

---

### 48. Vista: actor_num_peliculas

Se reutiliza la consulta anterior para crear una vista. Tras refrescar DBeaver, se puede verificar que la vista aparece en: `SQL_Proyecto → Schemas → public → Views → actor_num_peliculas`.

```sql
CREATE VIEW actor_num_peliculas AS
SELECT CONCAT(a.first_name, ' ', a.last_name) AS "Actor",
       COUNT(fa.film_id) AS "Cantidad de peliculas"
FROM actor a
INNER JOIN film_actor fa ON a.actor_id = fa.actor_id
GROUP BY a.actor_id
ORDER BY "Cantidad de peliculas";
```
Se corrige el identificador usado para agrupar para evitar problemas en caso de duplicados.

---

### 49. Total de alquileres realizados por cada cliente

```sql
SELECT CONCAT(c.first_name, ' ', c.last_name) AS "Cliente",
       COUNT(r.rental_id) AS "Cantidad de alquileres"
FROM customer c
INNER JOIN rental r ON c.customer_id = r.customer_id
GROUP BY c.customer_id
ORDER BY "Cantidad de alquileres";
```
Se corrige el identificador usado para agrupar para evitar problemas en caso de duplicados.

---

### 50. Duración total de las películas de la categoría 'Action'

Se unen las tablas necesarias y se filtra por la categoría. `SUM` calcula la duración total acumulada.

```sql
SELECT c.name AS "Categoría", SUM(f.length) AS "Duración_total"
FROM film f
INNER JOIN film_category fc ON f.film_id = fc.film_id
INNER JOIN category c       ON fc.category_id = c.category_id
WHERE c.name = 'Action'
GROUP BY c.name
ORDER BY "Duración_total" DESC;
```

---

### 51. Tabla temporal: cliente_rentas_temporal

Se crea una tabla temporal para almacenar el total de alquileres por cliente. Al ser temporal, no afecta a las tablas originales y solo existe durante la sesión activa.

```sql
CREATE TEMPORARY TABLE cliente_rentas_temporal AS (
    SELECT CONCAT(c.first_name, ' ', c.last_name) AS "Cliente",
           COUNT(r.rental_id) AS "Cantidad de alquileres"
    FROM customer c
    INNER JOIN rental r ON c.customer_id = r.customer_id
    GROUP BY c.customer_id
    ORDER BY "Cantidad de alquileres"
);

-- Verificación
SELECT * FROM cliente_rentas_temporal;
```
Para corregir la tabla temporal fue necesario eliminarla y crearla nuevamente con la consulta corregida. Se corrige el identificador usado para agrupar para evitar problemas en caso de duplicados.

---

### 52. Tabla temporal: peliculas_alquiladas

Se crea una tabla temporal con las películas alquiladas al menos 10 veces. `HAVING` filtra sobre el resultado de `COUNT`.

```sql
CREATE TEMPORARY TABLE peliculas_alquiladas AS (
    SELECT f.title, COUNT(r.rental_id) AS "Cantidad_alquileres"
    FROM film f
    INNER JOIN inventory i ON f.film_id = i.film_id
    INNER JOIN rental r    ON i.inventory_id = r.inventory_id
    GROUP BY f.title
    HAVING COUNT(r.rental_id) >= 10
    ORDER BY "Cantidad_alquileres" ASC
);

-- Verificación
SELECT * FROM peliculas_alquiladas;
```

---

### 53. Películas alquiladas por 'Tammy Sanders' no devueltas aún

Se unen las tablas de películas, inventario, alquileres y clientes. Se filtra por el nombre del cliente y por `return_date IS NULL` para detectar los alquileres pendientes de devolución.

```sql
SELECT f.title, c.first_name, c.last_name, r.return_date
FROM film f
INNER JOIN inventory i ON f.film_id = i.film_id
INNER JOIN rental r    ON i.inventory_id = r.inventory_id
INNER JOIN customer c  ON c.customer_id = r.customer_id
WHERE c.first_name = 'TAMMY'
  AND c.last_name = 'SANDERS'
  AND r.return_date IS NULL
ORDER BY f.title ASC;
```

---

### 54. Actores en películas de la categoría 'Sci-Fi'

Se conectan actores, películas y categorías con `INNER JOIN`. Al filtrar directamente por `'Sci-Fi'`, cualquier actor que aparezca en el resultado ya ha actuado al menos en una película de esa categoría, por lo que no es necesario un filtro adicional con `HAVING`.

```sql
SELECT a.last_name, a.first_name, COUNT(c.category_id) AS "Cantidad_películas"
FROM actor a
INNER JOIN film_actor fa  ON a.actor_id = fa.actor_id
INNER JOIN film f         ON fa.film_id = f.film_id
INNER JOIN film_category fc ON f.film_id = fc.film_id
INNER JOIN category c     ON fc.category_id = c.category_id
WHERE c.name = 'Sci-Fi'
GROUP BY a.last_name, a.first_name
ORDER BY a.last_name ASC;
```

---

### 55. Actores en películas alquiladas después del primer alquiler de 'Spartacus Cheaper'

Se une la cadena de tablas `actor → film_actor → film → inventory → rental`. La subconsulta obtiene la primera fecha de alquiler de 'Spartacus Cheaper' usando `MIN(rental_date)`. `DISTINCT` evita que el mismo actor aparezca más de una vez.

```sql
SELECT DISTINCT a.first_name, a.last_name
FROM actor a
INNER JOIN film_actor fa ON a.actor_id = fa.actor_id
INNER JOIN film f        ON f.film_id = fa.film_id
INNER JOIN inventory i   ON f.film_id = i.film_id
INNER JOIN rental r      ON i.inventory_id = r.inventory_id
WHERE r.rental_date > (
    SELECT MIN(r2.rental_date)
    FROM film f2
    INNER JOIN inventory i2 ON f2.film_id = i2.film_id
    INNER JOIN rental r2    ON i2.inventory_id = r2.inventory_id
    WHERE f2.title = 'SPARTACUS CHEAPER'
)
ORDER BY a.last_name ASC;
```

---

### 56. Actores que no han actuado en ninguna película de 'Music'

Se usa `NOT EXISTS` con una subconsulta que recorre `film_actor → film → film_category → category` para verificar si existe alguna película de la categoría 'Music' asociada al actor.

```sql
SELECT DISTINCT a.first_name, a.last_name
FROM actor a
WHERE NOT EXISTS (
    SELECT 1
    FROM film_actor fa
    INNER JOIN film f         ON fa.film_id = f.film_id
    INNER JOIN film_category fc ON f.film_id = fc.film_id
    INNER JOIN category c     ON c.category_id = fc.category_id
    WHERE a.actor_id = fa.actor_id
      AND c.name = 'Music'
)
ORDER BY a.first_name;
```

---

### 57. Películas alquiladas por más de 8 días

Se hicieron varias pruebas antes de llegar a la consulta final:

- La columna `rental_duration` de `film` no coincidía con los datos reales de alquiler.
- Restar `return_date - rental_date` directamente en el `WHERE` devolvía error porque el resultado es un intervalo, no un entero.
- La solución fue convertir las fechas a tipo `date` con `::date` antes de restarlas.

Se añade `return_date IS NOT NULL` para evitar que los alquileres sin devolver afecten al cálculo.

```sql
SELECT DISTINCT f.title,
       (r.return_date::date - r.rental_date::date) AS "Días_alquiler"
FROM film f
INNER JOIN inventory i ON f.film_id = i.film_id
INNER JOIN rental r    ON i.inventory_id = r.inventory_id
WHERE r.return_date IS NOT NULL
  AND (r.return_date::date - r.rental_date::date) > 8
ORDER BY f.title;
```

---

### 58. Películas de la categoría 'Animation'

```sql
SELECT f.title
FROM film f
INNER JOIN film_category fc ON f.film_id = fc.film_id
INNER JOIN category c       ON fc.category_id = c.category_id
WHERE c.name = 'Animation';
```

---

### 59. Películas con la misma duración que 'Dancing Fever'

Se usa una subconsulta para obtener la duración de 'Dancing Fever' y se compara con el resto de películas.

```sql
SELECT f.title
FROM film f
WHERE f.length = (
    SELECT f2.length
    FROM film f2
    WHERE f2.title = 'DANCING FEVER'
)
ORDER BY f.title ASC;
```

---

### 60. Clientes que han alquilado al menos 7 películas distintas

Se usa `COUNT(DISTINCT i.film_id)` para evitar contar varias veces la misma película. `HAVING` filtra los que cumplen el mínimo de 7.

```sql
SELECT c.last_name, c.first_name, COUNT(DISTINCT i.film_id) AS "Cantidad_películas"
FROM customer c
INNER JOIN rental r    ON c.customer_id = r.customer_id
INNER JOIN inventory i ON i.inventory_id = r.inventory_id
GROUP BY c.customer_id, c.last_name, c.first_name
HAVING COUNT(DISTINCT i.film_id) >= 7
ORDER BY c.last_name ASC;
```

---

### 61. Total de alquileres por categoría

Se parte desde `rental` porque el objetivo es contar alquileres. Se unen las tablas necesarias para llegar hasta `category` y se agrupa por nombre de categoría.

```sql
SELECT c.name, COUNT(r.rental_id) AS "Cantidad_alquileres"
FROM rental r
INNER JOIN inventory i    ON r.inventory_id = i.inventory_id
INNER JOIN film f         ON i.film_id = f.film_id
INNER JOIN film_category fc ON f.film_id = fc.film_id
INNER JOIN category c     ON fc.category_id = c.category_id
GROUP BY c.name
ORDER BY "Cantidad_alquileres" DESC;
```

---

### 62. Número de películas por categoría estrenadas en 2006

Se filtran las películas por año de estreno con `WHERE release_year = 2006` y se agrupa por categoría.

```sql
SELECT c.name AS "Categoría", COUNT(f.film_id) AS "Número_películas"
FROM film f
INNER JOIN film_category fc ON f.film_id = fc.film_id
INNER JOIN category c       ON c.category_id = fc.category_id
WHERE f.release_year = 2006
GROUP BY c.name
ORDER BY "Número_películas" DESC;
```

---

### 63. Combinaciones posibles de trabajadores y tiendas

Se usa `CROSS JOIN` para generar el producto cartesiano entre `staff` y `store`, obteniendo todas las combinaciones posibles. Con 2 empleados y 2 tiendas, el resultado son **4 combinaciones**.

```sql
SELECT s.staff_id, s.first_name, s.last_name, s2.store_id
FROM staff s
CROSS JOIN store s2;
```

---

### 64. Películas distintas alquiladas por cada cliente

Se usa `COUNT(DISTINCT i.film_id)` para contar solo las películas únicas por cliente, evitando duplicados en caso de que una misma película se haya alquilado varias veces.

```sql
SELECT c.customer_id, c.first_name, c.last_name,
       COUNT(DISTINCT i.film_id) AS "Cantidad_películas"
FROM customer c
INNER JOIN rental r    ON c.customer_id = r.customer_id
INNER JOIN inventory i ON r.inventory_id = i.inventory_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY "Cantidad_películas" DESC;
```