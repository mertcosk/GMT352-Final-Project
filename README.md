# GMT 352 - Geographical Information Systems Final Project
**Course:** GMT 352 – Geographical Information Systems (Hacettepe University, Department of Geomatics Engineering)  
**Instructor:** Dr. Berk Anbaroğlu  
**Project Title:** Smart Campus Mobility and Pedestrian Accessibility Optimization System for Beytepe Campus  

---

## 1. Project Overview & Mini-World Definition
This project aims to design and implement a spatial database and geospatial engineering workflow focused on **Smart Cities and Sustainable Campus Mobility**. 

**Mini-World Scenario:**  
Hacettepe University's Beytepe Campus experiences high daily pedestrian and public transit demand. Students, faculty, and administrative staff rely heavily on EGO public buses to commute within and outside the campus. However, varying terrain elevations (steep slopes) and uneven spatial distribution of bus stops create accessibility challenges—especially for pedestrians with reduced mobility.  

The proposed system integrates **EGO bus stop locations**, **Beytepe campus boundary/building polygons**, and the **Digital Elevation Model (DEM) of Türkiye** to evaluate stop coverage, analyze terrain slopes along pedestrian access routes, and identify underserved or physically challenging transit zones.

---

## 2. Alignment with UN Sustainable Development Goals (UN SDGs)
This geospatial engineering process directly contributes to the following United Nations Sustainable Development Goals:
* **SDG 11 – Sustainable Cities and Communities (Target 11.2):** By analyzing public transit accessibility and slope barriers, the system supports safe, affordable, accessible, and sustainable transport systems for all campus users, particularly persons with disabilities.
* **SDG 13 – Climate Action (Target 13.2):** Improving public transit efficiency and walkability encourages a modal shift from private vehicles to public buses, helping reduce campus-wide carbon emissions.
* **SDG 9 – Industry, Innovation, and Infrastructure (Target 9.1):** Provides data-driven insights for developing resilient and inclusive campus transit infrastructure.
* **Measuring SDG Indicators:** This system directly supports measuring **UN SDG Indicator 11.2.1** (*Proportion of population that has convenient access to public transport, by sex, age and persons with disabilities*) by calculating the ratio of campus buildings/zones within a 400-meter low-slope (≤ 6%) buffer of EGO bus stops.
---

## 3. Stakeholders (Actors) and System Services
1. **Students & University Staff (Commuters):**
   * *System Service:* Query the nearest EGO bus stops, check bus line availability, and identify low-slope, accessible walking paths to stops.
2. **EGO General Directorate (Transit Planners):**
   * *System Service:* Analyze spatial coverage gaps, passenger demand clusters, and stop service areas to optimize bus routes and determine locations for new stops.
3. **Hacettepe University Campus Management (Infrastructure Planners):**
   * *System Service:* Identify high-slope pedestrian corridors connected to bus stops to prioritize sidewalk improvements, ramps, or shuttle services.
4. **GIS Database Administrator:**
   * *System Service:* Maintain spatial data integrity, update PostGIS tables, and manage spatial indexing and queries.

---

## 4. System Requirements

### Functional Requirements
* **FR1 (Spatial Storage):** The system shall store vector datasets (EGO bus stops, Beytepe campus/zone polygons, pedestrian road segments) and elevation attributes derived from the DEM in a PostGIS spatial database.
* **FR2 (Proximity & Coverage Analysis):** The system shall calculate Euclidean and network distances between campus zones/buildings and EGO bus stops (e.g., identifying areas outside a 400-meter walking buffer).
* **FR3 (Terrain & Slope Assessment):** The system shall assign elevation values from the DEM to bus stops and route segments to classify stops by slope difficulty (e.g., accessible vs. steep).
* **FR4 (Transit Capacity & Usage Tracking):** The system shall store bus line schedules and stop usage logs to evaluate peak-hour demand.

### Non-Functional Requirements
* **NFR1 (Data Interoperability):** Spatial datasets shall be managed using the OGC-compliant **GeoPackage (`.gpkg`)** format before migration to **PostGIS** via QGIS DB Manager.
* **NFR2 (Query Performance):** Spatial columns shall use `GIST` indexing to ensure fast spatial joins and buffer queries.
* **NFR3 (Data Integrity):** Primary keys, foreign keys, and spatial reference system constraints (`EPSG:5254` or `EPSG:32636` for metric calculations in Ankara) shall be strictly enforced.

---

## 5. Legal and Ethical Considerations
* **Legal Compliance (Data Privacy & Open Data):**
  * Public transit stop coordinates and campus boundaries are non-personal, publicly accessible datasets.
  * The system does **not** collect or track real-time personal GPS locations of individual commuters, ensuring full compliance with Türkiye's Personal Data Protection Law (**KVKK - Law No. 6698**) and GDPR principles.
* **Ethical Principles (Inclusivity & Fairness):**
  * Incorporating terrain slope (DEM) into transit analysis prevents the system from treating all distances equally. A 300-meter walk on flat ground differs significantly from a 300-meter walk up a steep hill. Highlighting slope barriers promotes **equity and universal accessibility** for wheelchair users, elderly individuals, and students with physical disabilities.

---

## 6. Datasets & GeoPackage vs. Shapefile (SHP) Rationale
**Core Datasets:**
* EGO Bus Stops (Point vector)
* Beytepe Campus Polygons (Polygon vector)
* Elevation Model of Türkiye (Raster DEM)

**Why GeoPackage (`.gpkg`) over ESRI Shapefile (`.shp`)?**
* **Single-File Structure:** Unlike Shapefiles (which require at least `.shp`, `.shx`, `.dbf`, and `.prj` files), GeoPackage stores all data, metadata, and spatial indexes inside a single SQLite container, eliminating the risk of missing sidecar files.
* **No Field Name or Size Limits:** Shapefiles truncate attribute column names to 10 characters and have a 2 GB file size limit, whereas GeoPackage supports full-length descriptive column names, UTF-8 characters (critical for Turkish place names), and much larger datasets.
* **Multi-Layer & Raster Support:** A single `.gpkg` file can store multiple vector layers alongside raster tiles, simplifying project organization before importing into PostGIS via QGIS DB Manager.
---  
## 7. Scopus Literature Review
To ground our spatial database thresholds and analysis methodology in peer-reviewed research, the following Scopus-indexed study was reviewed:

* **Reference:** El-Geneidy, A., Grimsrud, M., Wasfi, R., Tétreault, P., & Surprenant-Legault, J. (2014). *New evidence on walking distances to transit stops: Identifying redundancies and gaps using variable service areas.* Transportation, 41(1), 193–210. (Indexed in Scopus)
* **Key Findings:** The study demonstrates that traditional fixed Euclidean buffers (e.g., a uniform 400 m radius) often overestimate or misrepresent actual public transit accessibility because pedestrian willingness to walk varies based on real-world environmental and infrastructure conditions. It highlights the importance of identifying underserved gaps and redundant stops using spatial service area analysis.
* **How Findings Are Utilized in Our Design:** 
  * In **FR2 (Proximity & Coverage Analysis)**, we use the 400-meter threshold as a baseline benchmark while evaluating actual campus zone coverage against Beytepe polygons.
  * In **FR3 (Terrain & Slope Assessment)**, we extend this concept by incorporating elevation data from the Türkiye DEM to account for slope barriers, ensuring that steep pedestrian segments are flagged as reduced-accessibility corridors rather than treated equally to flat routes.
---

## 8. Project Roadmap
- [x] **Dec 8:** GitHub repository setup, UN SDGs investigation, problem definition, legal/ethical analysis, and requirements specification.
- [ ] **Dec 15:** Entity-Relationship (ER) diagram (5+ entities) and 3 UML diagrams (Class, Use-Case, Sequence/State-Machine).
- [ ] **Dec 22:** GeoPackage to PostGIS migration via QGIS DB Manager, insertion of 200+ artificial records per table, and execution of 5+ spatial/analytical queries.
- [ ] **Dec 27:** Final engineering report submission (max 10 pages) on Hadi.
