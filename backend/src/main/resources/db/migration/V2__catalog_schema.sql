-- Catalog schema: productions with their subtypes, genres, people and credits.

CREATE TYPE production_type AS ENUM ('movie', 'series');

CREATE TYPE credit_type AS ENUM ('actor', 'director', 'writer', 'producer', 'other');

-- Common data for every movie and series.
CREATE TABLE productions (
    production_id   bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title           varchar(255)    NOT NULL,
    description     text,
    release_date    date,
    production_type production_type NOT NULL,
    country_code    char(2),
    created_at      timestamptz     NOT NULL DEFAULT now(),
    CONSTRAINT productions_country_code_format CHECK (country_code ~ '^[A-Z]{2}$')
);

-- Movie subtype. Shares the key with productions.
CREATE TABLE movies (
    production_id    bigint   PRIMARY KEY
        REFERENCES productions (production_id) ON DELETE CASCADE,
    duration_minutes smallint NOT NULL,
    CONSTRAINT movies_duration_positive CHECK (duration_minutes > 0)
);

-- Series subtype. Shares the key with productions.
CREATE TABLE series (
    production_id bigint   PRIMARY KEY
        REFERENCES productions (production_id) ON DELETE CASCADE,
    seasons_count smallint NOT NULL DEFAULT 0,
    CONSTRAINT series_seasons_count_not_negative CHECK (seasons_count >= 0)
);

CREATE TABLE episodes (
    episode_id       bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    series_id        bigint       NOT NULL
        REFERENCES series (production_id) ON DELETE CASCADE,
    season_number    smallint     NOT NULL,
    episode_number   smallint     NOT NULL,
    title            varchar(255) NOT NULL,
    release_date     date,
    duration_minutes smallint,
    CONSTRAINT episodes_season_number_positive CHECK (season_number > 0),
    CONSTRAINT episodes_episode_number_positive CHECK (episode_number > 0),
    CONSTRAINT episodes_duration_positive CHECK (duration_minutes > 0),
    CONSTRAINT episodes_series_season_episode_unique
        UNIQUE (series_id, season_number, episode_number)
);

CREATE TABLE genres (
    genre_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name     varchar(100) NOT NULL,
    CONSTRAINT genres_name_unique UNIQUE (name)
);

-- Join table between productions and genres.
CREATE TABLE production_genres (
    production_id bigint NOT NULL
        REFERENCES productions (production_id) ON DELETE CASCADE,
    genre_id      bigint NOT NULL
        REFERENCES genres (genre_id) ON DELETE CASCADE,
    PRIMARY KEY (production_id, genre_id)
);

CREATE INDEX production_genres_genre_id_idx ON production_genres (genre_id);

CREATE TABLE persons (
    person_id  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name  varchar(200) NOT NULL,
    birth_date date
);

-- Join table between productions and persons with the role in the production.
CREATE TABLE credits (
    credit_id      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    production_id  bigint      NOT NULL
        REFERENCES productions (production_id) ON DELETE CASCADE,
    person_id      bigint      NOT NULL
        REFERENCES persons (person_id) ON DELETE CASCADE,
    credit_type    credit_type NOT NULL,
    character_name varchar(200),
    order_index    smallint,
    CONSTRAINT credits_order_index_not_negative CHECK (order_index >= 0)
);

CREATE INDEX credits_production_id_idx ON credits (production_id);
CREATE INDEX credits_person_id_idx ON credits (person_id);
