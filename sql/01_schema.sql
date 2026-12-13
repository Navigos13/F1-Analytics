CREATE SCHEMA IF NOT EXISTS f1;

CREATE TABLE f1.seasons (
    year INTEGER,
    PRIMARY KEY (year)
);

CREATE TABLE f1.drivers (
    id TEXT,
    name TEXT,
    full_name TEXT,
    nationality_country_id TEXT,
    date_of_birth DATE,
    PRIMARY KEY (id)
);

CREATE TABLE f1.constructors (
    id TEXT,
    name TEXT,
    full_name TEXT,
    country_id TEXT,
    PRIMARY KEY (id)
);

CREATE TABLE f1.circuits (
    id TEXT,
    name TEXT,
    full_name TEXT,
    type TEXT,
    place_name TEXT,
    country_id TEXT,
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    length NUMERIC,
    turns INTEGER,
    PRIMARY KEY (id)
);

CREATE TABLE f1.races (
    id INTEGER,
    year INTEGER NOT NULL,
    round INTEGER,
    date DATE,
    grand_prix_id TEXT,
    official_name TEXT,
    circuit_id TEXT NOT NULL,
    circuit_layout_id TEXT,
    circuit_type TEXT,
    qualifying_format TEXT,
    course_length NUMERIC,
    turns INTEGER,
    laps INTEGER,
    distance NUMERIC,
    PRIMARY KEY (id),
    FOREIGN KEY (circuit_id) REFERENCES f1.circuits(id),
    FOREIGN KEY (year) REFERENCES f1.seasons(year)
);

CREATE TABLE f1.race_results (
    race_id INTEGER NOT NULL,
    position_display_order INTEGER,
    driver_id TEXT NOT NULL,
    constructor_id TEXT NOT NULL,
    position_number INTEGER,
    position_text TEXT,
    grid_position_number INTEGER,
    grid_position_text TEXT,
    qualification_position_number INTEGER,
    positions_gained INTEGER,
    laps INTEGER,
    points NUMERIC,
    reason_retired TEXT,
    time_millis BIGINT,
    gap_millis BIGINT,
    pit_stops INTEGER,
    fastest_lap BOOLEAN,
    driver_of_the_day BOOLEAN,
    PRIMARY KEY (race_id, position_display_order),
    FOREIGN KEY (race_id) REFERENCES f1.races(id),
    FOREIGN KEY (driver_id) REFERENCES f1.drivers(id),
    FOREIGN KEY (constructor_id) REFERENCES f1.constructors(id)
);

CREATE TABLE f1.qualifying_results (
    race_id INTEGER NOT NULL,
    position_display_order INTEGER,
    driver_id TEXT NOT NULL,
    constructor_id TEXT NOT NULL,
    position_number INTEGER,
    position_text TEXT,
    time_millis BIGINT,
    q1_millis BIGINT,
    q2_millis BIGINT,
    q3_millis BIGINT,
    laps INTEGER,
    PRIMARY KEY (race_id, position_display_order),
    FOREIGN KEY (race_id) REFERENCES f1.races(id),
    FOREIGN KEY (driver_id) REFERENCES f1.drivers(id),
    FOREIGN KEY (constructor_id) REFERENCES f1.constructors(id)
);

CREATE TABLE f1.starting_grid (
    race_id INTEGER NOT NULL,
    position_display_order INTEGER,
    driver_id TEXT NOT NULL,
    constructor_id TEXT NOT NULL,
    position_number INTEGER,
    position_text TEXT,
    qualification_position_number INTEGER,
    grid_penalty TEXT,
    grid_penalty_positions INTEGER,
    PRIMARY KEY (race_id, position_display_order),
    FOREIGN KEY (race_id) REFERENCES f1.races(id),
    FOREIGN KEY (driver_id) REFERENCES f1.drivers(id),
    FOREIGN KEY (constructor_id) REFERENCES f1.constructors(id)
);

CREATE TABLE f1.pit_stops (
    race_id INTEGER NOT NULL,
    position_display_order INTEGER,
    driver_id TEXT NOT NULL,
    constructor_id TEXT NOT NULL,
    stop INTEGER,
    lap INTEGER,
    time_millis BIGINT,
    PRIMARY KEY (race_id, position_display_order),
    FOREIGN KEY (race_id) REFERENCES f1.races(id),
    FOREIGN KEY (driver_id) REFERENCES f1.drivers(id),
    FOREIGN KEY (constructor_id) REFERENCES f1.constructors(id)
);

CREATE TABLE f1.fastest_laps (
    race_id INTEGER NOT NULL,
    position_display_order INTEGER,
    driver_id TEXT NOT NULL,
    constructor_id TEXT NOT NULL,
    position_number INTEGER,
    lap INTEGER,
    time_millis BIGINT,
    gap_millis BIGINT,
    PRIMARY KEY (race_id, position_display_order),
    FOREIGN KEY (race_id) REFERENCES f1.races(id),
    FOREIGN KEY (driver_id) REFERENCES f1.drivers(id),
    FOREIGN KEY (constructor_id) REFERENCES f1.constructors(id)
);

CREATE TABLE f1.driver_standings (
    race_id INTEGER NOT NULL,
    position_display_order INTEGER,
    driver_id TEXT NOT NULL,
    position_number INTEGER,
    points NUMERIC,
    positions_gained INTEGER,
    PRIMARY KEY (race_id, position_display_order),
    FOREIGN KEY (race_id) REFERENCES f1.races(id),
    FOREIGN KEY (driver_id) REFERENCES f1.drivers(id)
);

CREATE TABLE f1.constructor_standings (
    race_id INTEGER NOT NULL,
    position_display_order INTEGER,
    constructor_id TEXT NOT NULL,
    engine_manufacturer_id TEXT,
    position_number INTEGER,
    points NUMERIC,
    positions_gained INTEGER,
    PRIMARY KEY (race_id, position_display_order),
    FOREIGN KEY (race_id) REFERENCES f1.races(id),
    FOREIGN KEY (constructor_id) REFERENCES f1.constructors(id)
);