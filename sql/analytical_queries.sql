-- Sorgu 1: Her tabloda 200+ satır olduğunun doğrulaması
SELECT 'campus_zones' AS table_name, COUNT(*) FROM public.campus_zones
UNION ALL SELECT 'bus_stops', COUNT(*) FROM public.bus_stops
UNION ALL SELECT 'bus_lines', COUNT(*) FROM public.bus_lines
UNION ALL SELECT 'stop_line_assignment', COUNT(*) FROM public.stop_line_assignment
UNION ALL SELECT 'pedestrian_segments', COUNT(*) FROM public.pedestrian_segments
UNION ALL SELECT 'stop_usage_logs', COUNT(*) FROM public.stop_usage_logs;

-- Sorgu 2: SDG 11.2.1 - Erişilebilir (eğim <= %6) vs. Dik Yaya Yolları Oranı
SELECT 
    is_accessible,
    COUNT(*) AS segment_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS percentage
FROM public.pedestrian_segments
GROUP BY is_accessible;

-- Sorgu 3: 400m içinde en az bir erişilebilir durağı olan kampüs bölgeleri (ST_DWithin)
SELECT DISTINCT z.zone_id, z.zone_name, z.zone_type, b.stop_code, b.elevation_m
FROM public.campus_zones z
JOIN public.bus_stops b 
  ON ST_DWithin(z.geom_polygon::geography, b.geom_point::geography, 400)
WHERE b.accessibility_class = 'Accessible'
LIMIT 20;

-- Sorgu 4: En yoğun kullanılan ilk 10 EGO durağı (Biniş + İniş)
SELECT 
    b.stop_code, 
    b.stop_name, 
    SUM(l.boarding_count + l.alighting_count) AS total_passengers
FROM public.bus_stops b
JOIN public.stop_usage_logs l ON b.stop_id = l.stop_id
GROUP BY b.stop_code, b.stop_name
ORDER BY total_passengers DESC
LIMIT 10;

-- Sorgu 5: Dik eğimli (%6 üstü) yaya yollarının ortalama uzunluk ve eğimi
SELECT 
    z.zone_type,
    COUNT(p.segment_id) AS steep_segments,
    ROUND(AVG(p.length_m), 2) AS avg_length_m,
    ROUND(AVG(p.slope_percent), 2) AS avg_slope_percent
FROM public.campus_zones z
JOIN public.pedestrian_segments p ON z.zone_id = p.zone_id
WHERE p.slope_percent > 6.0
GROUP BY z.zone_type
ORDER BY avg_slope_percent DESC;

-- Sorgu 6: Her Kampüs Bölgesine EN YAKIN Erişilebilir Otobüs Durağı ve Mesafesi (KNN)
SELECT 
    z.zone_id,
    z.zone_name,
    nearest.stop_code,
    nearest.stop_name,
    nearest.distance_m
FROM public.campus_zones z
CROSS JOIN LATERAL (
    SELECT 
        b.stop_code,
        b.stop_name,
        ROUND(ST_Distance(z.geom_polygon::geography, b.geom_point::geography)::numeric, 2) AS distance_m
    FROM public.bus_stops b
    WHERE b.accessibility_class = 'Accessible'
    ORDER BY z.geom_polygon <-> b.geom_point
    LIMIT 1
) nearest
ORDER BY nearest.distance_m DESC
LIMIT 15;
