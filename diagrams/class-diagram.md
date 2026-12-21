classDiagram
    class SpatialFeature {
        <<abstract>>
        +int id
        +string name
        +geometry geom
        +getSRID() int
    }
    class BusStop {
        +string stopCode
        +float elevationM
        +string accessibilityClass
        +checkSlopeBarrier() bool
    }
    class CampusZone {
        +string zoneType
        +int studentCapacity
        +calculateBuffer(radius) geometry
    }
    class PedestrianSegment {
        +float lengthM
        +float slopePercent
        +bool isAccessible
    }
    class BusLine {
        +string lineNumber
        +string routeName
        +int frequencyMin
    }
    class StopUsageLog {
        +timestamp logTime
        +int boardingCount
        +int alightingCount
    }

    SpatialFeature <|-- BusStop : Inheritance
    SpatialFeature <|-- CampusZone : Inheritance
    SpatialFeature <|-- PedestrianSegment : Inheritance
    BusStop o-- StopUsageLog : Aggregation
    CampusZone "1" -- "*" PedestrianSegment : connects
    BusStop "1" -- "*" PedestrianSegment : links
    BusStop "*" -- "*" BusLine : served by
