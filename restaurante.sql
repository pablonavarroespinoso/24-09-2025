-- ¿Cuál es la cantidad total que gastó cada cliente en el restaurante?
SELECT s.customer_id, SUM(m.price) AS total_spent
FROM sales s
JOIN menu m ON s.product_id = m.product_id
GROUP BY s.customer_id;
-- ¿Cuántos días ha visitado cada cliente el restaurante?
SELECT customer_id, COUNT(DISTINCT order_date) AS visit_days
FROM sales
GROUP BY customer_id;
-- ¿Cuál fue el primer artículo del menú comprado por cada cliente?
SELECT s.customer_id, s.order_date, m.product_name
FROM sales s
JOIN menu m ON s.product_id = m.product_id
WHERE s.order_date = (
    SELECT MIN(order_date)
    FROM sales
    WHERE customer_id = s.customer_id
);
-- ¿Cuál es el artículo más comprado en el menú y cuántas veces lo compraron todos los clientes?
SELECT m.product_name, COUNT(*) AS times_ordered
FROM sales s
JOIN menu m ON s.product_id = m.product_id
GROUP BY m.product_name
ORDER BY times_ordered DESC
LIMIT 1;
-- ¿Qué artículo fue el más popular para cada cliente?
SELECT customer_id, product_name, order_count
FROM (
    SELECT s.customer_id, m.product_name, COUNT(*) AS order_count,
           RANK() OVER (PARTITION BY s.customer_id ORDER BY COUNT(*) DESC) AS rnk
    FROM sales s
    JOIN menu m ON s.product_id = m.product_id
    GROUP BY s.customer_id, m.product_name
) t
WHERE rnk = 1;
-- ¿Qué artículo compró primero el cliente después de convertirse en miembro?
SELECT s.customer_id, s.order_date, m.product_name
FROM sales s
JOIN members mb ON s.customer_id = mb.customer_id
JOIN menu m ON s.product_id = m.product_id
WHERE s.order_date = (
    SELECT MIN(order_date)
    FROM sales
    WHERE customer_id = s.customer_id
      AND order_date >= mb.join_date
);
-- ¿Qué artículo se compró justo antes de que el cliente se convirtiera en miembro?
SELECT s.customer_id, s.order_date, m.product_name
FROM sales s
JOIN members mb ON s.customer_id = mb.customer_id
JOIN menu m ON s.product_id = m.product_id
WHERE s.order_date = (
    SELECT MAX(order_date)
    FROM sales
    WHERE customer_id = s.customer_id
      AND order_date < mb.join_date
);
-- ¿Cuál es el total de artículos y la cantidad gastada por cada miembro antes de convertirse en miembro?
SELECT s.customer_id,
       COUNT(*) AS total_items,
       SUM(m.price) AS total_spent
FROM sales s
JOIN members mb ON s.customer_id = mb.customer_id
JOIN menu m ON s.product_id = m.product_id
WHERE s.order_date < mb.join_date
GROUP BY s.customer_id;
-- Si cada \$1 gastado equivale a 10 puntos y el sushi tiene un multiplicador de puntos 2x, ¿Cuántos puntos tendría cada cliente?

-- Suposición: Solo los clientes que son miembros reciben puntos al comprar artículos, los puntos los reciben en las órdenes iguales o posteriores a la fecha en la que se convierten en miembros.
SELECT s.customer_id,
       SUM(
         CASE 
           WHEN m.product_name = 'sushi' THEN m.price * 10 * 2
           ELSE m.price * 10
         END
       ) AS total_points
FROM sales s
JOIN members mb ON s.customer_id = mb.customer_id
JOIN menu m ON s.product_id = m.product_id
WHERE s.order_date >= mb.join_date
GROUP BY s.customer_id;


-- Puntos con la regla de la primera semana (20 puntos por $1 gastado)
SELECT s.customer_id,
       SUM(
         CASE 
           WHEN s.order_date BETWEEN mb.join_date AND DATE_ADD(mb.join_date, INTERVAL 6 DAY)
           THEN m.price * 20
           WHEN m.product_name = 'sushi'
           THEN m.price * 10 * 2
           ELSE m.price * 10
         END
       ) AS total_points_jan
FROM sales s
JOIN members mb ON s.customer_id = mb.customer_id
JOIN menu m ON s.product_id = m.product_id
WHERE s.order_date >= mb.join_date
  AND s.order_date <= '2021-01-31'
GROUP BY s.customer_id;
