```mermaid
flowchart LR
    S["Student / Staff"]
    E["EGO Transit Planner"]
    H["Hacettepe Campus Mgmt"]
    A["GIS DB Admin"]

    subgraph System["Beytepe Smart Campus Mobility System"]
        UC1(["Find Nearest Bus Stop"])
        UC2(["View Low-Slope Routes"])
        UC3(["Analyze 400m Coverage Gaps"])
        UC4(["Plan New Bus Stop Locations"])
        UC5(["Prioritize Ramp and Sidewalk Upgrades"])
        UC6(["Import GeoPackage to PostGIS"])
        UC7(["Manage Spatial Indexes"])
    end

    S --> UC1
    S --> UC2
    E --> UC3
    E --> UC4
    H --> UC3
    H --> UC5
    A --> UC6
    A --> UC7
