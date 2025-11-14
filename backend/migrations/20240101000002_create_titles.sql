-- Tabla de títulos (películas y series)
CREATE TABLE titles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    slug TEXT NOT NULL UNIQUE,
    title TEXT NOT NULL,
    description TEXT NOT NULL,
    year INT,
    genre TEXT,
    kind TEXT NOT NULL CHECK (kind IN ('movie', 'series')),
    poster_url TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Índices para búsquedas
CREATE INDEX idx_titles_slug ON titles(slug);
CREATE INDEX idx_titles_kind ON titles(kind);
CREATE INDEX idx_titles_genre ON titles(genre);

-- Tabla de temporadas (solo para series)
CREATE TABLE seasons (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title_id UUID NOT NULL REFERENCES titles(id) ON DELETE CASCADE,
    number INT NOT NULL,
    UNIQUE (title_id, number)
);

CREATE INDEX idx_seasons_title ON seasons(title_id);

-- Tabla de episodios
CREATE TABLE episodes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    season_id UUID NOT NULL REFERENCES seasons(id) ON DELETE CASCADE,
    number INT NOT NULL,
    name TEXT NOT NULL,
    description TEXT,
    video_path TEXT NOT NULL,
    UNIQUE (season_id, number)
);

CREATE INDEX idx_episodes_season ON episodes(season_id);

-- Tabla de vídeos de películas
CREATE TABLE movies_videos (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title_id UUID NOT NULL REFERENCES titles(id) ON DELETE CASCADE,
    video_path TEXT NOT NULL,
    UNIQUE (title_id)
);

CREATE INDEX idx_movies_videos_title ON movies_videos(title_id);
