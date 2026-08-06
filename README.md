# 🏨 Tourism & Accommodation Booking Engine — Database Documentation

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-18.0+-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)
![Schema](https://img.shields.io/badge/Schema-tourism-2E8B57?style=for-the-badge)
![Status](https://img.shields.io/badge/Status-Production%20Ready-007ACC?style=for-the-badge)
![License](https://img.shields.io/badge/License-MIT-blue?style=for-the-badge)

> Documentación oficial del esquema de base de datos relacional para el sistema de gestión de alojamientos y reservas turísticas. Diseñado para ofrecer alta integridad referencial, escalabilidad y consultas analíticas eficientes en **PostgreSQL**.

---

## 📋 Tabla de Contenidos

1. [Especificaciones del Motor y Entorno](#1-especificaciones-del-motor-y-entorno)
2. [Arquitectura del Esquema (`tourism`)](#2-arquitectura-del-esquema-tourism)
3. [Diagrama de Relaciones (Mermaid ERD)](#3-diagrama-de-relaciones-mermaid-erd)
4. [Diccionario de Datos y Tablas](#4-diccionario-de-datos-y-tablas)
   - [Entidades Base (Propietarios, Huéspedes, Personal, Ubicaciones)](#41-entidades-base)
   - [Gestión de Alojamientos (Alojamientos, Tipos, Habitaciones, Amenidades)](#42-gestión-de-alojamientos)
   - [Operaciones y Reservas (Reservas, Pagos, Reseñas, Estados)](#43-operaciones-y-reservas)
5. [Disparadores, Restricciones y Automatización](#5-disparadores-restricciones-y-automatización)
6. [Guía y Referencia de Consultas SQL (20 Operaciones)](#6-guía-y-referencia-de-consultas-sql-20-operaciones)
7. [Guía de Instalación y Despliegue](#7-guía-de-instalación-y-despliegue)

---

## 1. ⚙️ Especificaciones del Motor y Entorno

| Característica | Especificación |
| :--- | :--- |
| **Motor de Base de Datos** | PostgreSQL (Versión 18+) |
| **Esquema Principal** | `tourism` |
| **Codificación del Cliente** | `UTF8` |
| **Paginación / Zonas Horarias** | Estándar ISO-8601 (`date`, `time`, `timestamp without time zone`) |
| **Manejo de Transacciones** | Estricto (`SET row_security = off`, `conforming_strings = on`) |
| **Generador de Secuencias** | Secuencias automáticas con `BIGSERIAL` / `SERIAL` / `IDENTITY` |

---

## 2. 🏛️ Arquitectura del Esquema (`tourism`)

El esquema **`tourism`** separa la lógica del negocio en **tres dominios principales**:

1. **Dominio de Identidad y Actores:** Administra a los propietarios (`owners`), clientes/huéspedes (`guests`) y personal interno/administrativo (`staff_users`).
2. **Dominio de Catálogo de Alojamientos:** Centraliza la información de propiedades (`accommodations`), sus tipos (`accommodation_types`), ubicaciones geográficas (`locations`), habitaciones (`rooms`), y amenidades disponibles (`amenities` y `accommodation_amenities`).
3. **Dominio Transaccional y Operativo:** Regula el flujo de reservas (`bookings`), estados del ciclo de vida (`booking_statuses`), acompañantes por reserva (`booking_guests`), transacciones financieras (`payments`) y retroalimentación de clientes (`reviews`).

---

## 3. 🗺️ Diagrama de Relaciones (Mermaid ERD)

```mermaid
erDiagram
    owners ||--o{ accommodations : "posee"
    locations ||--o{ accommodations : "ubica"
    accommodation_types ||--o{ accommodations : "clasifica"
    accommodations ||--o{ rooms : "contiene"
    accommodations ||--o{ accommodation_amenities : "ofrece"
    amenities ||--o{ accommodation_amenities : "incluida_en"
    
    guests ||--o{ bookings : "realiza"
    accommodations ||--o{ bookings : "recibe"
    rooms ||--o{ bookings : "asignada_a"
    booking_statuses ||--o{ bookings : "define_estado"
    
    bookings ||--o{ booking_guests : "registra_acompañantes"
    bookings ||--o{ payments : "genera"
    bookings ||--o| reviews : "recibe"
    guests ||--o{ reviews : "escribe"
    accommodations ||--o{ reviews : "evaluada_en"
```

---

## 4. 📚 Diccionario de Datos y Tablas

### 4.1 Entidades Base

#### `tourism.owners`
Almacena la información de los propietarios de propiedades o empresas gestoras.
- **PK:** `owner_id` (BIGINT)
- **Campos principales:** `first_name`, `last_name`, `company_name`, `email` (UNIQUE), `tax_id`, `phone`, datos de dirección, `created_at`, `updated_at`.

#### `tourism.guests`
Registra a los clientes principales que efectúan reservas en la plataforma.
- **PK:** `guest_id` (BIGINT)
- **Campos principales:** `first_name`, `last_name`, `email` (UNIQUE), `phone`, `date_of_birth`, `nationality`, `passport_number`, contacto de emergencia.

#### `tourism.staff_users`
Usuarios del sistema para administración y operativa hotelera.
- **PK:** `staff_user_id` (BIGINT)
- **Campos principales:** `first_name`, `last_name`, `email` (UNIQUE), `password_hash`, `role_name`, `is_active`.

#### `tourism.locations`
Directorio geoespacial de direcciones y coordenadas de las propiedades.
- **PK:** `location_id` (BIGINT)
- **Campos principales:** `country`, `state`, `city`, `address_line1`, `latitude`, `longitude`.

---

### 4.2 Gestión de Alojamientos

#### `tourism.accommodation_types`
Catálogo de categorías (`Hotel`, `Hostel`, `Apartment`, `House`, `Villa`, etc.).
- **PK:** `accommodation_type_id` (INTEGER)
- **Campos principales:** `type_name` (UNIQUE), `description`.

#### `tourism.accommodations`
Entidad principal del inventario de propiedades turísticas.
- **PK:** `accommodation_id` (BIGINT)
- **FKs:** `owner_id` -> `owners`, `accommodation_type_id` -> `accommodation_types`, `location_id` -> `locations`.
- **Campos principales:** `name`, `description`, `max_guests`, `bedroom_count`, `bathroom_count`, `base_price_per_night` (`>= 0`), `currency_code` (`USD` por defecto), `is_active`.

#### `tourism.rooms`
Habitaciones específicas dentro de una propiedad o alojamiento.
- **PK:** `room_id` (BIGINT)
- **FK:** `accommodation_id` -> `accommodations` (`ON DELETE CASCADE`).
- **Restricción Única:** `uq_room_code_per_accommodation` (`accommodation_id`, `room_code`).
- **Campos principales:** `room_name`, `capacity` (`> 0`), `bed_count`, `room_price_per_night`, `is_available`.

#### `tourism.amenities` & `tourism.accommodation_amenities`
Catálogo y tabla intermedia para servicios (WiFi, Piscina, Aire Acondicionado, etc.).
- **PK Intermedia:** (`accommodation_id`, `amenity_id`).
- **FKs:** Referencias en cascada a `accommodations` y `amenities`.

---

### 4.3 Operaciones y Reservas

#### `tourism.booking_statuses`
Catálogo de estados de reserva (`Pending`, `Confirmed`, `CheckedIn`, `CheckedOut`, `Cancelled`, `NoShow`).
- **PK:** `booking_status_id` (INTEGER) | **Unique:** `status_name`

#### `tourism.bookings`
Registro transaccional de reservas hoteleras.
- **PK:** `booking_id` (BIGINT) | **Unique:** `booking_reference`
- **FKs:** `guest_id`, `accommodation_id`, `room_id` (opcional), `booking_status_id`.
- **Campos Calculados y Fechas:** `check_in_date`, `check_out_date` (`check_out_date > check_in_date`), `total_nights` (Columna generada: `check_out_date - check_in_date`), montos financieros (`subtotal_amount`, `tax_amount`, `discount_amount`, `total_amount`).

#### `tourism.booking_guests`
Huéspedes adicionales o acompañantes en cada reserva.
- **PK:** `booking_guest_id` (BIGINT) | **FK:** `booking_id` -> `bookings` (`ON DELETE CASCADE`).

#### `tourism.payments`
Control de pagos efectuados sobre las reservas.
- **PK:** `payment_id` (BIGINT) | **FK:** `booking_id` -> `bookings` (`ON DELETE CASCADE`).
- **Campos principales:** `payment_date`, `amount` (`>= 0`), `payment_method`, `payment_status`, `transaction_reference`.

#### `tourism.reviews`
Calificaciones y comentarios emitidos por los huéspedes.
- **PK:** `review_id` (BIGINT) | **Unique:** `booking_id` (una reseña por reserva).
- **Restricción:** `rating` (`>= 1 AND <= 5`).

---

## 5. 🛡️ Disparadores, Restricciones y Automatización

### Función de Actualización Automática de Marcas de Tiempo
El esquema incluye la función plpgsql `tourism.set_updated_at()` que mantiene actualizada la columna `updated_at` de forma autónoma antes de cualquier modificación (`BEFORE UPDATE` trigger):

```sql
CREATE FUNCTION tourism.set_updated_at() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;
```

**Tablas cubiertas por disparadores `trg_*_updated_at`:**
- `accommodations`, `bookings`, `guests`, `owners`, `rooms`, `staff_users`.

### Restricciones de Integridad Críticas (`CHECK`)
- **Precios y montos financieros no negativos:** `base_price_per_night >= 0`, `subtotal_amount >= 0`, `total_amount >= 0`, `amount >= 0`.
- **Coherencia temporal en reservas:** `check_out_date > check_in_date`.
- **Capacidades realistas:** `max_guests > 0`, `capacity > 0`, `adult_count >= 1`.
- **Límites de evaluación:** `rating` entre `1` y `5`.

---

## 6. 🚀 Guía y Referencia de Consultas SQL (20 Operaciones)

A continuación se detalla la suite de **20 consultas operativas y analíticas** documentadas para el motor PostgreSQL:

| N° | Categoría | Operación | Descripción Breve |
| :-: | :--- | :--- | :--- |
| **01** | `INSERT` | Insertar propietario | Registro de nuevo propietario en `tourism.owners`. |
| **02** | `INSERT` | Insertar alojamiento | Creación de propiedad turística en `tourism.accommodations`. |
| **03** | `INSERT` | Huésped y reserva | Alta transaccional de cliente y reserva asociada. |
| **04** | `INSERT` | Insertar pago | Registro de cobro en tarjeta para una reserva. |
| **05** | `SELECT` | Alojamientos activos | Filtrado de propiedades disponibles (`is_active = true`). |
| **06** | `SELECT` | Huéspedes por país | Consulta de clientes por nacionalidad específica. |
| **07** | `SELECT` | Reservas por fechas | Filtro de rango de entrada utilizando `BETWEEN`. |
| **08** | `UPDATE` | Actualizar precio | Ajuste tarifario sobre un alojamiento existente. |
| **09** | `UPDATE` | Estado reserva | Modificación del ciclo de vida de una reserva. |
| **10** | `DELETE` | Eliminar reseña | Borrado de comentario por identificador único. |
| **11** | `INNER JOIN`| Reservas + huésped | Cruce de reservas con datos del cliente titular. |
| **12** | `INNER JOIN`| Alojamiento completo | Join multi-tabla: propiedad + tipo + ubicación + dueño. |
| **13** | `INNER JOIN`| Pagos + reservas | Reporte de pagos con detalle de referencia y cliente. |
| **14** | `LEFT JOIN` | Sin reseñas | Detección de propiedades sin evaluaciones registradas. |
| **15** | `LEFT JOIN` | Sin reservas | Identificación de alojamientos que nunca han sido reservados. |
| **16** | `AGG` | Total ingresos | Sumatoria (`SUM`) de pagos completados en el sistema. |
| **17** | `AGG` | Promedio rating | Calificación media (`AVG`) por cada alojamiento. |
| **18** | `AGG` | Top alojamientos | Ranking (`COUNT` + `LIMIT`) de las 5 propiedades más reservadas. |
| **19** | `HAVING` | Más de 3 reservas | Filtrado de agrupaciones con alto volumen de reservas. |
| **20** | `SUBQUERY` | Alojamiento más caro | Búsqueda de la propiedad con la tarifa máxima en el catálogo. |

### 💻 Scripts de las Consultas

```sql
-- ============================================================================
-- 01 - 04: CONSULTAS DE INSERCIÓN (INSERT)
-- ============================================================================

-- 01. Insertar propietario
INSERT INTO tourism.owners (
    first_name, last_name, company_name, email, phone, tax_id, 
    address_line1, city, state, country, postal_code
) VALUES (
    'Daniel', 'Mendoza', 'Mendoza Rentals', 'dani.mendoza@abc.com', '+50361197766', 'SV-12345678',
    'Calle Monseior Romero # 10', 'San Salvador', 'San Salvador', 'El Salvadro', '3332211'
);

-- 02. Insertar alojamiento
INSERT INTO tourism.accommodations (
    owner_id, accommodation_type_id, location_id, name, description, 
    max_guests, bedroom_count, bathroom_count, base_price_per_night, currency_code, is_active
) VALUES (
    1, 3, 1, 'Apartamento Centro Histórico', 'Acojedor apartamento en el centro de la ciudad',
    4, 2, 1, 120.00, 'USD', true
);

-- 03. Huésped y reserva
INSERT INTO tourism.guests (first_name, last_name, email, phone, nationality)
VALUES ('Laura', 'García', 'laura.garcia@example.com', '+34600000002', 'España');

INSERT INTO tourism.bookings (
    guest_id, accommodation_id, booking_status_id, check_in_date, check_out_date,
    adult_count, child_count, subtotal_amount, tax_amount, discount_amount, total_amount, booking_reference
) VALUES (
    101, 1, 2, '2026-08-10', '2026-08-15',
    2, 0, 600.00, 60.00, 0.00, 660.00, 'BK-NUEVA2026'
);

-- 04. Insertar pago
INSERT INTO tourism.payments (
    booking_id, amount, payment_method, payment_status, transaction_reference
) VALUES (
    101, 660.00, 'CreditCard', 'Completed', 'TXN-9988776655'
);

-- ============================================================================
-- 05 - 07: CONSULTAS DE SELECCIÓN (SELECT)
-- ============================================================================

-- 05	Alojamientos activos	

SELECT accommodation_id AS "ID", name AS "HABITACION", 
base_price_per_night  AS "PRECIO / NOCHE", 
currency_code AS "DIVISA"
FROM tourism.accommodations
WHERE is_active = true;

-- 06	Huéspedes por país	

SELECT guest_id AS "ID", first_name AS "NOMBRE", last_name AS "APELLIDO",
email AS "CORREO", nationality AS "NACIONALIDAD"
FROM tourism.guests
WHERE nationality = 'Guatemala';

-- 07. Reservas por fechas
SELECT booking_id AS "ID", booking_reference AS "REFERENCIA", 
check_in_date AS "FECHA DE CHECK IN", check_out_date AS "FECHA CHECK OUT", 
total_amount AS "TOTAL"
FROM tourism.bookings
WHERE check_in_date BETWEEN '2026-06-01' AND '2026-07-31';

-- ============================================================================
-- 08 - 10: MODIFICACIÓN Y ELIMINACIÓN (UPDATE / DELETE)
-- ============================================================================

-- 08. Actualizar precio
UPDATE tourism.accommodations
SET base_price_per_night = 145.00
WHERE accommodation_id = 1;

-- 09. Estado reserva (ej: 4 = CheckedOut)
UPDATE tourism.bookings
SET booking_status_id = 4
WHERE booking_id = 1;

-- 10. Eliminar reseña
DELETE FROM tourism.reviews
WHERE review_id = 1;

-- ============================================================================
-- 11 - 13: CRUCES DE TABLAS (INNER JOIN)
-- ============================================================================

-- 11. Reservas + huésped
SELECT 
    b.booking_reference AS "REFERENCIA",
    b.check_in_date AS "FECHA CHECK IN",
    b.check_out_date AS "FECHA CHECK OUT",
    g.first_name || ' ' || g.last_name AS "NOMBRE HUESPED",
    g.email AS "CORREO"
FROM tourism.bookings b
INNER JOIN tourism.guests g ON b.guest_id = g.guest_id;

-- 12. Alojamiento completo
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


-- 13. Pagos + reservas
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

-- ============================================================================
-- 14 - 15: CRUCES EXTERNOS (LEFT JOIN)
-- ============================================================================

-- 14. Sin reseñas
SELECT 
    a.accommodation_id  AS "REGISTRO",
    a.name AS "HOTEL",
    r.review_id AS "RESEÑA",
    r.rating AS "CALIFICACION"
FROM tourism.accommodations a
LEFT JOIN tourism.reviews r ON a.accommodation_id = r.accommodation_id
WHERE r.review_id IS NULL;

-- 15. Sin reservas
SELECT 
    a.accommodation_id AS "REGISTRO",
    a.name AS "HOTEL"
FROM tourism.accommodations a
LEFT JOIN tourism.bookings b ON a.accommodation_id = b.accommodation_id
WHERE b.booking_id IS NULL;

-- ============================================================================
-- 16 - 19: AGREGACIONES Y AGRUPACIONES (SUM, AVG, COUNT, HAVING)
-- ============================================================================

-- 16. Total ingresos
SELECT SUM(amount) AS "TOTAL GANANCIAS"
FROM tourism.payments
WHERE payment_status = 'Completed';

-- 17. Promedio rating
SELECT 
    a.name AS "HOTEL",
    ROUND(AVG(r.rating), 2) AS "CALIFICACION PROMEDIO"
FROM tourism.accommodations a
INNER JOIN tourism.reviews r ON a.accommodation_id = r.accommodation_id
GROUP BY a.accommodation_id, a.name;

-- 18. Top alojamientos
SELECT 
    a.name AS "HOTELES",
    COUNT(b.booking_id) AS "Total Reservas"
FROM tourism.accommodations a
INNER JOIN tourism.bookings b ON a.accommodation_id = b.accommodation_id
GROUP BY a.accommodation_id, a.name
ORDER BY "Total Reservas" DESC
LIMIT 5;

-- 19. Más de 3 reservas
SELECT 
    a.name AS "HOTEL",
    COUNT(b.booking_id) AS "TOTAL RESERVAS"
FROM tourism.accommodations a
INNER JOIN tourism.bookings b ON a.accommodation_id = b.accommodation_id
GROUP BY a.accommodation_id, a.name
HAVING COUNT(b.booking_id) > 3;

-- ============================================================================
-- 20: SUBCONSULTAS (SUBQUERY)
-- ============================================================================

-- 20. Alojamiento más caro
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
```

---

## 7. 🛠️ Guía de Instalación y Despliegue

### Requisitos Previos
- **PostgreSQL 18+** instalado y ejecutándose en el puerto estándar `5432`.
- Herramienta de línea de comandos `psql` o cliente gráfico como **pgAdmin 4**, **DBeaver** o **DataGrip**.

### Paso 1: Crear la Base de Datos
Abre una terminal de PostgreSQL y crea la base de datos receptora:

```sql
CREATE DATABASE tourism_app
    WITH 
    ENCODING = 'UTF8'
    LC_COLLATE = 'en_US.UTF-8'
    LC_CTYPE = 'en_US.UTF-8';
```

### Paso 2: Importar el Esquema y los Datos
Utiliza la utilidad `psql` desde tu terminal para restaurar el archivo de respaldo (`dump.sql` o `accommodation_database_task.sql`):

```bash
psql -U postgres -d tourism_app -f accommodation_database_task.sql
```

### Paso 3: Verificar la Instalación
Inicia sesión en la base de datos importada y verifica el esquema creado:

```sql
\c tourism_app
SET search_path TO tourism;
\dt
```

Deberás observar las **14 tablas principales** listadas en la terminal, junto con sus respectivos índices y restricciones referenciales.

---

> **Mantenimiento y Contribuciones:** Para modificaciones en el modelo relacional, asegúrese de agregar migraciones incrementales y verificar que ninguna restricción de llave foránea (`FOREIGN KEY`) sea vulnerada en el entorno de pruebas antes de fusionar en la rama principal (`main`).
