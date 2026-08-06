-- 01	INSERT	Insertar propietario	Agregar un nuevo propietario
INSERT INTO tourism.owners (
    first_name, last_name, company_name, email, phone, tax_id, 
    address_line1, city, state, country, postal_code
) VALUES (
    'Daniel', 'Mendoza', 'Mendoza Rentals', 'dani.mendoza@abc.com', '+50361197766', 'SV-12345678',
    'Calle Monseior Romero # 10', 'San Salvador', 'San Salvador', 'El Salvadro', '3332211'
);


-- 02	INSERT	Insertar alojamiento	Crear alojamiento vinculado
INSERT INTO tourism.accommodations (
    owner_id, accommodation_type_id, location_id, name, description, 
    max_guests, bedroom_count, bathroom_count, base_price_per_night, currency_code, is_active
) VALUES (
    1, 3, 1, 'Apartamento Centro Histórico', 'Acojedor apartamento en el centro de la ciudad',
    4, 2, 1, 120.00, 'USD', true
);
INSERT INTO tourism.accommodations (
    owner_id, accommodation_type_id, location_id, name, description, 
    max_guests, bedroom_count, bathroom_count, base_price_per_night, currency_code, is_active
) VALUES (
    1, 3, 1, 'Luna Park El Tamarindo', 'Rancho  de playa en La Union, Playa El Tamarindo',
    4, 2, 1, 100.00, 'USD', true
);
-- 03	INSERT	Huésped y reserva	Registrar huésped y reserva

-- Paso 1: Registrar el huesped
INSERT INTO tourism.guests (
    first_name, last_name, email, phone, nationality
) VALUES (
    'Laura', 'García', 'laura.garcia@abc.com', '+50200000002', 'Guatemala'
);
-- Paso 2 Buscamos el registro para saber su ID
SELECT * FROM tourism.guests WHERE first_name = 'Laura' AND last_name = 'García'


-- Paso 3: Registrar la reserva (guest_id=101, accommodation_id=1 y booking_status_id=2 'Confirmed')
INSERT INTO tourism.bookings (
    guest_id, accommodation_id, booking_status_id, check_in_date, check_out_date,
    adult_count, child_count, subtotal_amount, tax_amount, discount_amount, total_amount, booking_reference
) VALUES (
    101, 1, 2, '2026-08-10', '2026-08-15',
    2, 0, 600.00, 60.00, 0.00, 660.00, 'BK-NUEVA2026'
);

-- 04	INSERT	Insertar pago	Registrar pago
INSERT INTO tourism.payments (
    booking_id, amount, payment_method, payment_status, transaction_reference
) VALUES (
    101, 660.00, 'CreditCard', 'Completed', 'TXN-9988776655'
);

-- 05	SELECT	Alojamientos activos	Filtrar activos

SELECT accommodation_id AS "ID", name AS "HABITACION", 
base_price_per_night  AS "PRECIO / NOCHE", 
currency_code AS "DIVISA"
FROM tourism.accommodations
WHERE is_active = true;

-- 06	SELECT	Huéspedes por país	Filtrar por nacionalidad

SELECT guest_id AS "ID", first_name AS "NOMBRE", last_name AS "APELLIDO",
email AS "CORREO", nationality AS "NACIONALIDAD"
FROM tourism.guests
WHERE nationality = 'Guatemala';



-- 07	SELECT	Reservas por fechas	Uso de BETWEEN
SELECT booking_id AS "ID", booking_reference AS "REFERENCIA", 
check_in_date AS "FECHA DE CHECK IN", check_out_date AS "FECHA CHECK OUT", 
total_amount AS "TOTAL"
FROM tourism.bookings
WHERE check_in_date BETWEEN '2026-06-01' AND '2026-07-31';


-- 08	UPDATE	Actualizar precio	Modificar precio

-- Paso 1 Buscamos el id del resgitro que deseamos modificar
-- SELECCIONAREMOS EL ID 1
SELECT accommodation_id AS "ID", name AS "HABITACION", 
description AS "DETALLES", base_price_per_night AS "PRECIO / NOCHE " 
FROM tourism.accommodations

-- Paso 2 Cambiemos el precio por noche de la Habitacion
UPDATE tourism.accommodations
SET base_price_per_night = 145.00
WHERE accommodation_id = 1;

--Paso 3  Verificamos el cambio
SELECT accommodation_id AS "ID", name AS "HABITACION", 
description AS "DETALLES", base_price_per_night AS "PRECIO / NOCHE " 
FROM tourism.accommodations WHERE accommodation_id = 1;

-- 09	UPDATE	Estado reserva	Actualizar estado
--Paso 1 Buscamos el registro a modificar
SELECT * FROM tourism.bookings

-- Paso 2 Escogimos el registro con ID 1 y cambiamos el estatus de 1 a 4
UPDATE tourism.bookings
SET booking_status_id = 4
WHERE booking_id = 1;
--Paso 3 Ver el cambioo
SELECT * FROM tourism.bookings WHERE booking_id = 1

-- 10	DELETE	Eliminar reseña	DELETE WHERE

---Paso 1 Busquemos el registro que queremos eliminar
SELECT * FROM tourism.reviews

-- Paso 2 Vamos eliminar el registro ID 60 de la tabla reviews
DELETE FROM tourism.reviews
WHERE review_id = 60;
-- Paso 3 Verificamos el registro eliminado
SELECT * FROM tourism.reviews WHERE review_id  = 60

-- 11	JOIN	Reservas + huésped	INNER JOIN

SELECT 
    b.booking_reference AS "REFERENCIA",
    b.check_in_date AS "FECHA CHECK IN",
    b.check_out_date AS "FECHA CHECK OUT",
    g.first_name || ' ' || g.last_name AS "NOMBRE HUESPED",
    g.email AS "CORREO"
FROM tourism.bookings b
INNER JOIN tourism.guests g ON b.guest_id = g.guest_id;



-- 12	JOIN	Alojamiento completo	INNER JOIN múltiple
SELECT 
    a.name AS "HOTEL",
    at.type_name AS "TIPO HOTEL",
    l.country AS "PAIS",
    l.city AS "CIUDAD",
    o.first_name || ' ' || o.last_name AS "PROPIETARIO",
    a.base_price_per_night AS "PRECIO / NOCHE"
FROM tourism.accommodations a
INNER JOIN tourism.accommodation_types at ON a.accommodation_type_id = at.accommodation_type_id
INNER JOIN tourism.locations l ON a.location_id = l.location_id
INNER JOIN tourism.owners o ON a.owner_id = o.owner_id;

-- 13	JOIN	Pagos + reservas	JOIN combinado
SELECT 
    p.payment_id AS "PAGO",
    p.amount AS "MONTO",
    p.payment_method AS "METODO PAGO",
    p.payment_status AS "ESTADO PAGO",
    b.booking_reference AS "RESERVA REFERENCIA",
    g.first_name || ' ' || g.last_name AS "NOMBRE HUESPED"
FROM tourism.payments p
INNER JOIN tourism.bookings b ON p.booking_id = b.booking_id
INNER JOIN tourism.guests g ON b.guest_id = g.guest_id;


-- 14	LEFT JOIN	Sin reseñas	Incluye nulls

SELECT 
    a.accommodation_id  AS "REGISTRO",
    a.name AS "HOTEL",
    r.review_id AS "RESEÑA",
    r.rating AS "CALIFICACION"
FROM tourism.accommodations a
LEFT JOIN tourism.reviews r ON a.accommodation_id = r.accommodation_id
WHERE r.review_id IS NULL;

-- 15	LEFT JOIN	Sin reservas	Filtrar null

SELECT 
    a.accommodation_id AS "REGISTRO",
    a.name AS "HOTEL"
FROM tourism.accommodations a
LEFT JOIN tourism.bookings b ON a.accommodation_id = b.accommodation_id
WHERE b.booking_id IS NULL;


-- 16	AGG	Total ingresos	SUM
SELECT SUM(amount) AS "TOTAL GANANCIAS"
FROM tourism.payments
WHERE payment_status = 'Completed';

-- 17	AGG	Promedio rating	AVG

SELECT 
    a.name AS "HOTEL",
    ROUND(AVG(r.rating), 2) AS "CALIFICACION PROMEDIO"
FROM tourism.accommodations a
INNER JOIN tourism.reviews r ON a.accommodation_id = r.accommodation_id
GROUP BY a.accommodation_id, a.name;


-- 18	AGG	Top alojamientos	COUNT + LIMIT

SELECT 
    a.name AS "HOTELES",
    COUNT(b.booking_id) AS "Total Reservas"
FROM tourism.accommodations a
INNER JOIN tourism.bookings b ON a.accommodation_id = b.accommodation_id
GROUP BY a.accommodation_id, a.name
ORDER BY "Total Reservas" DESC
LIMIT 5;


-- 19	HAVING	Más de 3 reservas	GROUP BY + HAVING

SELECT 
    a.name AS "HOTEL",
    COUNT(b.booking_id) AS "TOTAL RESERVAS"
FROM tourism.accommodations a
INNER JOIN tourism.bookings b ON a.accommodation_id = b.accommodation_id
GROUP BY a.accommodation_id, a.name
HAVING COUNT(b.booking_id) > 3;

-- 20	Subconsulta	Alojamiento más caro	Subquery
SELECT 
    accommodation_id AS "REGISTRO",
    name AS "HOTEL",
    base_price_per_night AS "PRECIO / NOCHE",
    currency_code AS "DIVISA"
FROM tourism.accommodations
WHERE base_price_per_night = (
    SELECT MAX(base_price_per_night) 
    FROM tourism.accommodations
);
