sequenceDiagram
    actor Student as Student / Commuter
    participant UI as GIS Web Interface
    participant API as Query Engine
    participant DB as PostGIS Database

    Student->>UI: Request nearest accessible stop from Campus Zone
    UI->>API: sendQuery(zone_id, max_distance=400m, max_slope=6%)
    API->>DB: Execute ST_DWithin & slope filter SQL
    DB-->>API: Return matching BusStops & PedestrianSegments
    alt Accessible stop found
        API-->>UI: Format route & bus line info
        UI-->>Student: Display stop, elevation, and walking path
    else No accessible stop within 400m
        API-->>UI: Flag underserved / steep zone
        UI-->>Student: Show nearest alternative stop with slope warning
    end
