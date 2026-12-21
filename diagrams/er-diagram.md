# GMT 352 – System & Database Design Diagrams

## 1. Entity-Relationship (ER) Diagram
*(6 entities: CAMPUS_ZONES, BUS_STOPS, BUS_LINES, STOP_LINE_ASSIGNMENT, PEDESTRIAN_SEGMENTS, STOP_USAGE_LOGS)*

```mermaid
erDiagram
    CAMPUS_ZONES ||--o{ PEDESTRIAN_SEGMENTS : "connects to"
    BUS_STOPS ||--o{ PEDESTRIAN_SEGMENTS : "accessed via"
    BUS_STOPS ||--o{ STOP_LINE_ASSIGNMENT : "served by"
    BUS_LINES ||--o{ STOP_LINE_ASSIGNMENT : "stops at"
    BUS_STOPS ||--o{ STOP_USAGE_LOGS : "records usage"

    CAMPUS_ZONES {
        int zone_id PK
        string zone_name
        string zone_type
        int student_capacity
        geometry geom_polygon
    }
    BUS_STOPS {
        int stop_id PK
        string stop_code
        string stop_name
        float elevation_m
        string accessibility_class
        geometry geom_point
    }
    BUS_LINES {
        int line_id PK
        string line_number
        string route_name
        int frequency_min
    }
    STOP_LINE_ASSIGNMENT {
        int assignment_id PK
        int stop_id FK
        int line_id FK
        int stop_order
    }
    PEDESTRIAN_SEGMENTS {
        int segment_id PK
        int zone_id FK
        int stop_id FK
        float length_m
        float slope_percent
        boolean is_accessible
        geometry geom_line
    }
    STOP_USAGE_LOGS {
        int log_id PK
        int stop_id FK
        timestamp log_time
        int boarding_count
        int alighting_count
        string weather_condition
    }
