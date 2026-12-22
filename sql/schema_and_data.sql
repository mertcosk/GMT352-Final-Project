-- 1. Varsa eski tabloları temizle
DROP TABLE IF EXISTS public.stop_usage_logs CASCADE;
DROP TABLE IF EXISTS public.pedestrian_segments CASCADE;
DROP TABLE IF EXISTS public.stop_line_assignment CASCADE;
DROP TABLE IF EXISTS public.bus_lines CASCADE;
DROP TABLE IF EXISTS public.bus_stops CASCADE;
DROP TABLE IF EXISTS public.campus_zones CASCADE;

-- 2. Tablo Tanımları
CREATE TABLE public.campus_zones AS
SELECT 
    ROW_NUMBER() OVER () AS zone_id,
    'Beytepe Zone ' || ROW_NUMBER() OVER () AS zone_name,
    'Campus Building' AS zone_type,
    (100 + (ROW_NUMBER() OVER () * 13) % 500)::int AS student_capacity,
    geom AS geom_polygon
FROM source_data.p_beytepe;
ALTER TABLE public.campus_zones ADD PRIMARY KEY (zone_id);

CREATE TABLE public.bus_stops AS
SELECT 
    ROW_NUMBER() OVER () AS stop_id,
    'EGO-' || LPAD((ROW_NUMBER() OVER ())::text, 4, '0') AS stop_code,
    'Beytepe Stop ' || ROW_NUMBER() OVER () AS stop_name,
    ROUND((1010 + random() * 140)::numeric, 2) AS elevation_m,
    CASE WHEN random() < 0.65 THEN 'Accessible' ELSE 'Steep / Limited' END AS accessibility_class,
    geom AS geom_point
FROM source_data.bus_stops;
ALTER TABLE public.bus_stops ADD PRIMARY KEY (stop_id);

CREATE TABLE public.bus_lines (
    line_id SERIAL PRIMARY KEY,
    line_number VARCHAR(20) NOT NULL,
    route_name VARCHAR(120),
    frequency_min INT
);
INSERT INTO public.bus_lines (line_number, route_name, frequency_min)
SELECT (100 + i)::text, 'Kızılay - Beytepe Route ' || i, 5 + (i % 25)
FROM generate_series(1, 220) AS s(i);

CREATE TABLE public.stop_line_assignment (
    assignment_id SERIAL PRIMARY KEY,
    stop_id INT REFERENCES public.bus_stops(stop_id),
    line_id INT REFERENCES public.bus_lines(line_id),
    stop_order INT
);
INSERT INTO public.stop_line_assignment (stop_id, line_id, stop_order)
SELECT 1 + (random() * (SELECT COUNT(*) - 1 FROM public.bus_stops))::int,
       1 + (random() * 219)::int,
       1 + (i % 20)
FROM generate_series(1, 300) AS s(i);

CREATE TABLE public.pedestrian_segments AS
SELECT 
    ROW_NUMBER() OVER () AS segment_id,
    (1 + (random() * (SELECT COUNT(*) - 1 FROM public.campus_zones))::int) AS zone_id,
    (1 + (random() * (SELECT COUNT(*) - 1 FROM public.bus_stops))::int) AS stop_id,
    ROUND(ST_Length(geom::geography)::numeric, 2) AS length_m,
    ROUND((1 + random() * 12)::numeric, 2) AS slope_percent,
    FALSE AS is_accessible,
    geom AS geom_line
FROM source_data.osm_lines;
ALTER TABLE public.pedestrian_segments ADD PRIMARY KEY (segment_id);
UPDATE public.pedestrian_segments SET is_accessible = (slope_percent <= 6.0);

CREATE TABLE public.stop_usage_logs (
    log_id SERIAL PRIMARY KEY,
    stop_id INT REFERENCES public.bus_stops(stop_id),
    log_time TIMESTAMP,
    boarding_count INT,
    alighting_count INT,
    weather_condition VARCHAR(30)
);
INSERT INTO public.stop_usage_logs (stop_id, log_time, boarding_count, alighting_count, weather_condition)
SELECT 1 + (random() * (SELECT COUNT(*) - 1 FROM public.bus_stops))::int,
       TIMESTAMP '2026-12-01 07:00:00' + (i || ' hours')::interval,
       (5 + random() * 80)::int,
       (5 + random() * 80)::int,
       (ARRAY['Sunny', 'Cloudy', 'Rainy', 'Snowy'])[(i % 4) + 1]
FROM generate_series(1, 300) AS s(i);

-- 3. GIST Mekânsal İndeksler (NFR2)
CREATE INDEX idx_zones_geom ON public.campus_zones USING GIST (geom_polygon);
CREATE INDEX idx_stops_geom ON public.bus_stops USING GIST (geom_point);
CREATE INDEX idx_segments_geom ON public.pedestrian_segments USING GIST (geom_line);
