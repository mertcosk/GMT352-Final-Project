```mermaid
sequenceDiagram
    actor Student
    participant UI as GIS Web Interface
    participant API as Query Engine
    participant DB as PostGIS Database

    Student->>UI: Request nearest accessible stop
    UI->>API: sendQuery(zone_id, 400m, max_slope_6)
    API->>DB: Execute ST_DWithin and slope SQL
    DB-->>API: Return BusStops and PedestrianSegments
    alt Accessible stop found
        API-->>UI: Format route and bus line info
        UI-->>Student: Display stop, elevation, and path
    else No accessible stop within 400m
        API-->>UI: Flag underserved or steep zone
        UI-->>Student: Show alternative stop with warning
    end
