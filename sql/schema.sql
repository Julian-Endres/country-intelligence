--
-- PostgreSQL database dump
--

\restrict C3wsdpoKbtYxjBY2jpTRxbGSXlLqAbmbZRqIB3eraKDskPbEllpj0wh2VHZwLqI

-- Dumped from database version 18.6 (Homebrew)
-- Dumped by pg_dump version 18.6 (Homebrew)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: biodiversity; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA biodiversity;


--
-- Name: culture; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA culture;


--
-- Name: history; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA history;


--
-- Name: international; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA international;


--
-- Name: politics; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA politics;


--
-- Name: trade; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA trade;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: species_occurrences; Type: TABLE; Schema: biodiversity; Owner: -
--

CREATE TABLE biodiversity.species_occurrences (
    id integer NOT NULL,
    iso_numeric character(3) NOT NULL,
    year integer NOT NULL,
    scientific_name character varying(255) NOT NULL,
    occurrence_count integer NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: species_occurrences_id_seq; Type: SEQUENCE; Schema: biodiversity; Owner: -
--

CREATE SEQUENCE biodiversity.species_occurrences_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: species_occurrences_id_seq; Type: SEQUENCE OWNED BY; Schema: biodiversity; Owner: -
--

ALTER SEQUENCE biodiversity.species_occurrences_id_seq OWNED BY biodiversity.species_occurrences.id;


--
-- Name: country_facts; Type: TABLE; Schema: culture; Owner: -
--

CREATE TABLE culture.country_facts (
    iso_numeric character(3) NOT NULL,
    country_name character varying(100),
    government_type text,
    driving_side character varying(10),
    national_symbol text,
    currency_name text,
    calling_code text,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: national_dishes; Type: TABLE; Schema: culture; Owner: -
--

CREATE TABLE culture.national_dishes (
    id integer NOT NULL,
    iso_numeric character(3),
    country_name character varying(100),
    dish text
);


--
-- Name: national_dishes_id_seq; Type: SEQUENCE; Schema: culture; Owner: -
--

CREATE SEQUENCE culture.national_dishes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: national_dishes_id_seq; Type: SEQUENCE OWNED BY; Schema: culture; Owner: -
--

ALTER SEQUENCE culture.national_dishes_id_seq OWNED BY culture.national_dishes.id;


--
-- Name: ethnic_groups; Type: TABLE; Schema: history; Owner: -
--

CREATE TABLE history.ethnic_groups (
    id integer NOT NULL,
    iso_numeric character(3),
    gw_id integer,
    country_name character varying(100),
    group_name character varying(200),
    group_id integer,
    year_from integer,
    year_to integer,
    size double precision,
    status character varying(50),
    reg_aut boolean,
    is_successor boolean DEFAULT false
);


--
-- Name: ethnic_groups_id_seq; Type: SEQUENCE; Schema: history; Owner: -
--

CREATE SEQUENCE history.ethnic_groups_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: ethnic_groups_id_seq; Type: SEQUENCE OWNED BY; Schema: history; Owner: -
--

ALTER SEQUENCE history.ethnic_groups_id_seq OWNED BY history.ethnic_groups.id;


--
-- Name: colonial_history; Type: TABLE; Schema: international; Owner: -
--

CREATE TABLE international.colonial_history (
    id integer NOT NULL,
    colony_iso character(3),
    colony_name character varying(150),
    colonizer character varying(50),
    col_start_max smallint,
    col_end_max smallint,
    col_start_mean double precision,
    col_end_mean double precision,
    duration_years double precision
);


--
-- Name: colonial_history_id_seq; Type: SEQUENCE; Schema: international; Owner: -
--

CREATE SEQUENCE international.colonial_history_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: colonial_history_id_seq; Type: SEQUENCE OWNED BY; Schema: international; Owner: -
--

ALTER SEQUENCE international.colonial_history_id_seq OWNED BY international.colonial_history.id;


--
-- Name: diplomatic_relations; Type: TABLE; Schema: international; Owner: -
--

CREATE TABLE international.diplomatic_relations (
    id integer NOT NULL,
    source_iso character(3),
    target_iso character(3),
    year smallint NOT NULL,
    positive_score double precision,
    positive_count integer,
    negative_score double precision,
    negative_count integer,
    ambiguous_count integer,
    event_count integer,
    num_state_visits integer
);


--
-- Name: diplomatic_relations_id_seq; Type: SEQUENCE; Schema: international; Owner: -
--

CREATE SEQUENCE international.diplomatic_relations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: diplomatic_relations_id_seq; Type: SEQUENCE OWNED BY; Schema: international; Owner: -
--

ALTER SEQUENCE international.diplomatic_relations_id_seq OWNED BY international.diplomatic_relations.id;


--
-- Name: diplomatic_representation; Type: TABLE; Schema: international; Owner: -
--

CREATE TABLE international.diplomatic_representation (
    id integer NOT NULL,
    sending_iso character(3),
    destination_iso character(3),
    sending_name character varying(150),
    destination_name character varying(150),
    year smallint NOT NULL,
    embassy smallint,
    focus smallint,
    embassy_focus smallint,
    lor double precision
);


--
-- Name: diplomatic_representation_id_seq; Type: SEQUENCE; Schema: international; Owner: -
--

CREATE SEQUENCE international.diplomatic_representation_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: diplomatic_representation_id_seq; Type: SEQUENCE OWNED BY; Schema: international; Owner: -
--

ALTER SEQUENCE international.diplomatic_representation_id_seq OWNED BY international.diplomatic_representation.id;


--
-- Name: conflict_context; Type: TABLE; Schema: politics; Owner: -
--

CREATE TABLE politics.conflict_context (
    id integer NOT NULL,
    country_iso character varying(3),
    year integer,
    top_headline text,
    where_description text,
    max_fatalities integer
);


--
-- Name: conflict_context_id_seq; Type: SEQUENCE; Schema: politics; Owner: -
--

CREATE SEQUENCE politics.conflict_context_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: conflict_context_id_seq; Type: SEQUENCE OWNED BY; Schema: politics; Owner: -
--

ALTER SEQUENCE politics.conflict_context_id_seq OWNED BY politics.conflict_context.id;


--
-- Name: conflicts_nonstate; Type: TABLE; Schema: politics; Owner: -
--

CREATE TABLE politics.conflicts_nonstate (
    episode_id integer NOT NULL,
    conflict_id integer,
    country_iso character varying(3),
    gwno_loc integer,
    year integer,
    side_a text,
    side_b text,
    fatality_best integer,
    fatality_low integer,
    fatality_high integer,
    start_date date,
    ep_end boolean,
    ep_end_date date,
    source character varying(20) DEFAULT 'UCDP'::character varying
);


--
-- Name: conflicts_nonstate_episode_id_seq; Type: SEQUENCE; Schema: politics; Owner: -
--

CREATE SEQUENCE politics.conflicts_nonstate_episode_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: conflicts_nonstate_episode_id_seq; Type: SEQUENCE OWNED BY; Schema: politics; Owner: -
--

ALTER SEQUENCE politics.conflicts_nonstate_episode_id_seq OWNED BY politics.conflicts_nonstate.episode_id;


--
-- Name: conflicts_onesided; Type: TABLE; Schema: politics; Owner: -
--

CREATE TABLE politics.conflicts_onesided (
    episode_id integer NOT NULL,
    conflict_id integer,
    dyad_id integer,
    country_iso character varying(3),
    gwno_loc integer,
    year integer,
    actor_name text,
    is_government_actor boolean,
    fatality_best integer,
    fatality_low integer,
    fatality_high integer,
    source character varying(20) DEFAULT 'UCDP'::character varying
);


--
-- Name: conflicts_onesided_episode_id_seq; Type: SEQUENCE; Schema: politics; Owner: -
--

CREATE SEQUENCE politics.conflicts_onesided_episode_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: conflicts_onesided_episode_id_seq; Type: SEQUENCE OWNED BY; Schema: politics; Owner: -
--

ALTER SEQUENCE politics.conflicts_onesided_episode_id_seq OWNED BY politics.conflicts_onesided.episode_id;


--
-- Name: conflicts_state; Type: TABLE; Schema: politics; Owner: -
--

CREATE TABLE politics.conflicts_state (
    episode_id integer NOT NULL,
    conflict_id integer,
    country_iso character varying(3),
    gwno_loc integer,
    year integer,
    side_a text,
    side_b text,
    incompatibility smallint,
    intensity_level smallint,
    type_of_conflict smallint,
    start_date date,
    ep_end boolean,
    ep_end_date date,
    bd_best integer,
    bd_low integer,
    bd_high integer,
    source character varying(20) DEFAULT 'UCDP'::character varying
);


--
-- Name: conflicts_state_actors; Type: TABLE; Schema: politics; Owner: -
--

CREATE TABLE politics.conflicts_state_actors (
    id integer NOT NULL,
    conflict_id integer,
    year integer,
    actor_name text,
    actor_role character varying(10)
);


--
-- Name: conflicts_state_actors_id_seq; Type: SEQUENCE; Schema: politics; Owner: -
--

CREATE SEQUENCE politics.conflicts_state_actors_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: conflicts_state_actors_id_seq; Type: SEQUENCE OWNED BY; Schema: politics; Owner: -
--

ALTER SEQUENCE politics.conflicts_state_actors_id_seq OWNED BY politics.conflicts_state_actors.id;


--
-- Name: conflicts_state_episode_id_seq; Type: SEQUENCE; Schema: politics; Owner: -
--

CREATE SEQUENCE politics.conflicts_state_episode_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: conflicts_state_episode_id_seq; Type: SEQUENCE OWNED BY; Schema: politics; Owner: -
--

ALTER SEQUENCE politics.conflicts_state_episode_id_seq OWNED BY politics.conflicts_state.episode_id;


--
-- Name: constitutional_events; Type: TABLE; Schema: politics; Owner: -
--

CREATE TABLE politics.constitutional_events (
    id integer NOT NULL,
    iso_numeric character(3),
    country_name character varying(150),
    year smallint NOT NULL,
    syst_id integer,
    evnt_id integer,
    evnt_type character varying(50)
);


--
-- Name: constitutional_events_id_seq; Type: SEQUENCE; Schema: politics; Owner: -
--

CREATE SEQUENCE politics.constitutional_events_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: constitutional_events_id_seq; Type: SEQUENCE OWNED BY; Schema: politics; Owner: -
--

ALTER SEQUENCE politics.constitutional_events_id_seq OWNED BY politics.constitutional_events.id;


--
-- Name: coups; Type: TABLE; Schema: politics; Owner: -
--

CREATE TABLE politics.coups (
    id integer NOT NULL,
    iso_numeric character(3),
    country_name character varying(150),
    year smallint NOT NULL,
    coup_type character varying(50),
    description text
);


--
-- Name: coups_id_seq; Type: SEQUENCE; Schema: politics; Owner: -
--

CREATE SEQUENCE politics.coups_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: coups_id_seq; Type: SEQUENCE OWNED BY; Schema: politics; Owner: -
--

ALTER SEQUENCE politics.coups_id_seq OWNED BY politics.coups.id;


--
-- Name: marpor_elections; Type: TABLE; Schema: politics; Owner: -
--

CREATE TABLE politics.marpor_elections (
    id integer NOT NULL,
    party_id integer,
    iso_numeric character(3),
    election_date date,
    election_year smallint,
    pervote double precision,
    voteest smallint,
    presvote double precision,
    absseat integer,
    totseats integer,
    rile double precision,
    planeco double precision,
    markeco double precision,
    welfare double precision,
    intpeace double precision,
    per101 double precision,
    per102 double precision,
    per103 double precision,
    per104 double precision,
    per105 double precision,
    per106 double precision,
    per107 double precision,
    per108 double precision,
    per109 double precision,
    per110 double precision,
    per201 double precision,
    per202 double precision,
    per203 double precision,
    per204 double precision,
    per301 double precision,
    per302 double precision,
    per303 double precision,
    per304 double precision,
    per305 double precision,
    per401 double precision,
    per402 double precision,
    per403 double precision,
    per404 double precision,
    per405 double precision,
    per406 double precision,
    per407 double precision,
    per408 double precision,
    per409 double precision,
    per410 double precision,
    per411 double precision,
    per412 double precision,
    per413 double precision,
    per414 double precision,
    per415 double precision,
    per416 double precision,
    per501 double precision,
    per502 double precision,
    per503 double precision,
    per504 double precision,
    per505 double precision,
    per506 double precision,
    per507 double precision,
    per601 double precision,
    per602 double precision,
    per603 double precision,
    per604 double precision,
    per605 double precision,
    per606 double precision,
    per607 double precision,
    per608 double precision,
    per701 double precision,
    per702 double precision,
    per703 double precision,
    per704 double precision,
    per705 double precision,
    per706 double precision
);


--
-- Name: marpor_elections_id_seq; Type: SEQUENCE; Schema: politics; Owner: -
--

CREATE SEQUENCE politics.marpor_elections_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: marpor_elections_id_seq; Type: SEQUENCE OWNED BY; Schema: politics; Owner: -
--

ALTER SEQUENCE politics.marpor_elections_id_seq OWNED BY politics.marpor_elections.id;


--
-- Name: political_parties; Type: TABLE; Schema: politics; Owner: -
--

CREATE TABLE politics.political_parties (
    party_id integer NOT NULL,
    iso_numeric character(3),
    country_name character varying(100),
    name character varying(300),
    name_english character varying(300),
    abbrev character varying(50),
    parfam smallint,
    year_min smallint,
    year_max smallint,
    is_alliance boolean DEFAULT false,
    max_pervote double precision,
    max_presvote double precision,
    year_max_pervote smallint,
    year_max_presvote smallint,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: countries; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.countries (
    iso_numeric character(3) NOT NULL,
    name character varying(100) NOT NULL,
    iso_code_3 character(3) NOT NULL,
    iso_code_2 character(2) NOT NULL,
    region character varying(100),
    subregion character varying(100),
    capital character varying(100),
    latitude double precision,
    longitude double precision,
    area_km2 double precision,
    is_landlocked boolean,
    is_island boolean,
    flag_url character varying(255),
    cow_code integer,
    gw_code integer
);


--
-- Name: indicator_catalog; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.indicator_catalog (
    source_code character varying(150) NOT NULL,
    name text,
    description text,
    unit character varying(100),
    source character varying(50),
    category character varying(100),
    country_coverage integer,
    last_checked date,
    latest_year integer,
    coverage_recent integer
);


--
-- Name: TABLE indicator_catalog; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.indicator_catalog IS 'Suchverzeichnis NICHT geladener Indikatoren (WB 1486, WHO 3058), Stand Mai 2026 (last_checked). Nur zum Finden neuer Kandidaten (Name, Abdeckung bei der Quelle). WHO ohne Beschreibungen. Für geladene Indikatoren gilt ausschließlich indicator_metadata, Abdeckung in der DB: indicator_coverage. Nicht für Namen, Einheiten oder Beschreibungen verwenden';


--
-- Name: indicators; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.indicators (
    id integer NOT NULL,
    iso_numeric character(3),
    indicator_code character varying(100),
    source_id integer NOT NULL,
    value double precision,
    time_period character varying(10),
    obs_status character(1) DEFAULT 'A'::bpchar,
    last_updated timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: COLUMN indicators.source_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.indicators.source_id IS 'Pflicht (NOT NULL seit 15.11.2026, Backlog #1). Ohne source_id greift UNIQUE nicht und jeder Ladelauf verdoppelt die Werte. Loader holen die ID aus sources.short_code und brechen ab, wenn sie fehlt (PIPELINE_STANDARD P15).';


--
-- Name: COLUMN indicators.time_period; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.indicators.time_period IS 'Jahr als Text (JJJJ). Sonderwert static NUR für Eigenschaften ohne Zeitbezug (z. B. Binnenland, Küstenlänge, Unabhängigkeitsjahr). Werte, die den Stand einer bestimmten Ausgabe zeigen (Index-Ausgabe, Datensatz-Version, Studie), bekommen das Jahr dieser Ausgabe, nicht static. Entscheidung Julian 14.11.2026 (#87)';


--
-- Name: indicator_coverage; Type: MATERIALIZED VIEW; Schema: public; Owner: -
--

CREATE MATERIALIZED VIEW public.indicator_coverage AS
 SELECT indicator_code,
    source_id,
    count(*) AS n_values,
    count(DISTINCT iso_numeric) AS n_countries,
    count(DISTINCT time_period) AS n_periods,
    min((time_period)::text) AS first_period,
    max((time_period)::text) AS last_period,
    min(
        CASE
            WHEN ((time_period)::text ~ '^-?\d+$'::text) THEN (time_period)::integer
            ELSE NULL::integer
        END) AS first_year,
    max(
        CASE
            WHEN ((time_period)::text ~ '^-?\d+$'::text) THEN (time_period)::integer
            ELSE NULL::integer
        END) AS last_year,
    min(value) AS min_value,
    max(value) AS max_value,
    now() AS refreshed_at
   FROM public.indicators
  GROUP BY indicator_code, source_id
  WITH NO DATA;


--
-- Name: MATERIALIZED VIEW indicator_coverage; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON MATERIALIZED VIEW public.indicator_coverage IS 'Abdeckung pro Indikator. Nach jedem Laden auffrischen: REFRESH MATERIALIZED VIEW indicator_coverage; Für Jahre first_year/last_year nehmen (numerisch); first_period/last_period sind Textvergleiche.';


--
-- Name: indicator_metadata; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.indicator_metadata (
    indicator_code character varying(100) NOT NULL,
    name character varying(200) NOT NULL,
    description text,
    unit character varying(50),
    source_id integer,
    category character varying(100),
    domain character varying(100),
    dimension character varying(100),
    direction character varying(20),
    scale_type character varying(20),
    scale_min double precision,
    scale_max double precision,
    data_origin character varying(30),
    temporal_type character varying(20),
    is_lead_indicator boolean DEFAULT false NOT NULL,
    keywords text[],
    reference text,
    loader_script character varying(200),
    status character varying(20) DEFAULT 'active'::character varying NOT NULL,
    metadata_reviewed_at timestamp with time zone,
    added_at timestamp with time zone DEFAULT now(),
    key_info text[],
    producer_definition text,
    value_labels text,
    CONSTRAINT chk_im_data_origin CHECK (((data_origin)::text = ANY ((ARRAY['expert_survey'::character varying, 'official_statistics'::character varying, 'population_survey'::character varying, 'model_estimate'::character varying, 'event_count'::character varying, 'administrative_record'::character varying, 'other'::character varying])::text[]))),
    CONSTRAINT chk_im_direction CHECK (((direction)::text = ANY ((ARRAY['higher_is_better'::character varying, 'higher_is_worse'::character varying, 'neutral'::character varying, 'not_applicable'::character varying])::text[]))),
    CONSTRAINT chk_im_key_info_len CHECK (((key_info IS NULL) OR ((cardinality(key_info) >= 1) AND (cardinality(key_info) <= 5)))),
    CONSTRAINT chk_im_scale_range CHECK (((scale_min IS NULL) OR (scale_max IS NULL) OR (scale_min < scale_max))),
    CONSTRAINT chk_im_scale_type CHECK (((scale_type)::text = ANY ((ARRAY['index'::character varying, 'ordinal'::character varying, 'binary'::character varying, 'categorical'::character varying, 'percent'::character varying, 'count'::character varying, 'currency'::character varying, 'rate'::character varying, 'ratio'::character varying, 'measure'::character varying, 'other'::character varying])::text[]))),
    CONSTRAINT chk_im_status CHECK (((status)::text = ANY ((ARRAY['active'::character varying, 'deprecated'::character varying, 'experimental'::character varying])::text[]))),
    CONSTRAINT chk_im_temporal_type CHECK (((temporal_type)::text = ANY ((ARRAY['annual'::character varying, 'survey_wave'::character varying, 'snapshot'::character varying, 'irregular'::character varying, 'other'::character varying])::text[])))
);


--
-- Name: COLUMN indicator_metadata.name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.indicator_metadata.name IS 'Offizieller Name laut Quelle (Englisch, nicht übersetzt), damit man ihn in der Dokumentation wiederfindet';


--
-- Name: COLUMN indicator_metadata.description; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.indicator_metadata.description IS 'Genau EIN Satz (Englisch, höchstens 200 Zeichen): sachlich, was gemessen wird. Gängige Fachwörter erwünscht (prevalence, mortality rate, share, per capita), statistischer Jargon und wertende Alltagssprache nicht. Schwellen, Referenzstandards und Methode gehören in key_info. So formuliert, dass ein hoher Wert "mehr davon" bedeutet. Keine Skalenzahlen, kein Quellenname';


--
-- Name: COLUMN indicator_metadata.unit; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.indicator_metadata.unit IS 'Echte Maßeinheit (z. B. "current US dollars", "deaths per 1,000 live births", "years"), OHNE Wertebereich. Nur bei measure, currency, count, rate, ratio, percent; bei index, ordinal, binary, categorical leer';


--
-- Name: COLUMN indicator_metadata.direction; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.indicator_metadata.direction IS 'Ist ein hoher Wert gut oder schlecht? higher_is_better / higher_is_worse / neutral / not_applicable';


--
-- Name: COLUMN indicator_metadata.scale_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.indicator_metadata.scale_type IS 'Art des Werts: index, ordinal, binary, categorical, percent, count, currency, rate, ratio, measure (Messgröße wie Jahre, Tonnen, km²), other';


--
-- Name: COLUMN indicator_metadata.scale_min; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.indicator_metadata.scale_min IS 'Theoretisches Minimum. Nur wenn die Quelle es nennt oder es mathematisch feststeht (z. B. Prozent 0), sonst leer';


--
-- Name: COLUMN indicator_metadata.scale_max; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.indicator_metadata.scale_max IS 'Theoretisches Maximum. Nur wenn die Quelle es nennt oder es mathematisch feststeht (z. B. Prozent 100), sonst leer';


--
-- Name: COLUMN indicator_metadata.data_origin; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.indicator_metadata.data_origin IS 'expert_survey, official_statistics, population_survey, model_estimate, event_count, administrative_record, other. Prüffrage: Beruht der Wert auf einer eigenen Beobachtung genau dieses Land-Jahres? Ja: Art der Beobachtung (auch wenn danach zu einem Index verrechnet). Nein (interpoliert, fortgeschrieben, modelliert): model_estimate. Nur wenn eindeutig, sonst leer';


--
-- Name: COLUMN indicator_metadata.temporal_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.indicator_metadata.temporal_type IS 'Zeitstruktur: annual, survey_wave, snapshot, irregular, other';


--
-- Name: COLUMN indicator_metadata.is_lead_indicator; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.indicator_metadata.is_lead_indicator IS 'Leitindikator der Quelle bzw. Dimension (Encyclopedia-Konzept)';


--
-- Name: COLUMN indicator_metadata.keywords; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.indicator_metadata.keywords IS 'Suchbegriffe Deutsch und Englisch';


--
-- Name: COLUMN indicator_metadata.reference; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.indicator_metadata.reference IS 'Fundstelle als Abschnitt bzw. Variableneintrag, nicht als Seite, z. B. "V-Dem Codebook v16, section 2.1.2"';


--
-- Name: COLUMN indicator_metadata.loader_script; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.indicator_metadata.loader_script IS 'Skript, das den Indikator lädt (Pfad im Repo)';


--
-- Name: COLUMN indicator_metadata.status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.indicator_metadata.status IS 'active / deprecated (ersetzt, nicht mehr nutzen) / experimental';


--
-- Name: COLUMN indicator_metadata.metadata_reviewed_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.indicator_metadata.metadata_reviewed_at IS 'Zeitpunkt der Freigabe der Metadaten durch Julian (setzt apply.py)';


--
-- Name: COLUMN indicator_metadata.added_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.indicator_metadata.added_at IS 'Wann der Indikator angelegt wurde (leer = vor 09.11.2026)';


--
-- Name: COLUMN indicator_metadata.key_info; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.indicator_metadata.key_info IS '1 bis 5 Kernpunkte "what you should know" (Englisch): wie entsteht der Wert, wie liest man ihn, Grenzen. Jeder Punkt ist aus der Quelle belegt; eigene Hinweise beginnen mit "Note:"';


--
-- Name: COLUMN indicator_metadata.producer_definition; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.indicator_metadata.producer_definition IS 'Wörtliche Definition des Herausgebers. Leer, wenn die Quelle keine hat';


--
-- Name: COLUMN indicator_metadata.value_labels; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.indicator_metadata.value_labels IS 'Bedeutung der Stufen, nur bei ordinal, categorical, binary. Format: "0 = ...; 1 = ...; 2 = ..."';


--
-- Name: indicators_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.indicators_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: indicators_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.indicators_id_seq OWNED BY public.indicators.id;


--
-- Name: known_issues; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.known_issues (
    id integer NOT NULL,
    scope character varying(20) NOT NULL,
    source_id integer,
    indicator_code character varying(100),
    table_name character varying(200),
    title character varying(200) NOT NULL,
    description text NOT NULL,
    decision character varying(20) DEFAULT 'accepted'::character varying NOT NULL,
    decided_by character varying(50) DEFAULT 'julian'::character varying NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    resolved_at timestamp with time zone,
    CONSTRAINT known_issues_check CHECK ((((scope)::text <> 'source'::text) OR (source_id IS NOT NULL))),
    CONSTRAINT known_issues_check1 CHECK ((((scope)::text <> 'indicator'::text) OR (indicator_code IS NOT NULL))),
    CONSTRAINT known_issues_check2 CHECK ((((scope)::text <> 'table'::text) OR (table_name IS NOT NULL))),
    CONSTRAINT known_issues_decision_check CHECK (((decision)::text = ANY ((ARRAY['accepted'::character varying, 'to_fix'::character varying, 'fixed'::character varying, 'wont_fix'::character varying])::text[]))),
    CONSTRAINT known_issues_scope_check CHECK (((scope)::text = ANY ((ARRAY['database'::character varying, 'source'::character varying, 'indicator'::character varying, 'table'::character varying])::text[])))
);


--
-- Name: TABLE known_issues; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.known_issues IS 'Bekannte Auffälligkeiten mit Entscheidung. Agenten melden diese nicht erneut als neu.';


--
-- Name: known_issues_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.known_issues_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: known_issues_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.known_issues_id_seq OWNED BY public.known_issues.id;


--
-- Name: relational_table_metadata; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.relational_table_metadata (
    table_name character varying(100) NOT NULL,
    schema_name character varying(50),
    description text,
    source_id integer,
    domain character varying(100),
    category character varying(100),
    dimension character varying(100),
    data_type character varying(20),
    grain character varying(200),
    join_keys character varying(200),
    loader_script character varying(200),
    status character varying(20) DEFAULT 'active'::character varying NOT NULL,
    metadata_reviewed_at timestamp with time zone,
    CONSTRAINT chk_rtm_status CHECK (((status)::text = ANY ((ARRAY['active'::character varying, 'deprecated'::character varying, 'experimental'::character varying])::text[])))
);


--
-- Name: COLUMN relational_table_metadata.grain; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.relational_table_metadata.grain IS 'Was ist eine Zeile? z. B. "Konflikt-Jahr", "Länderpaar-Jahr", "Land-Produkt-Jahr"';


--
-- Name: COLUMN relational_table_metadata.join_keys; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.relational_table_metadata.join_keys IS 'Spalten für die Verbindung zu Ländern und Jahren, z. B. "iso_numeric, year"';


--
-- Name: COLUMN relational_table_metadata.loader_script; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.relational_table_metadata.loader_script IS 'Skript, das die Tabelle lädt (Pfad im Repo)';


--
-- Name: COLUMN relational_table_metadata.status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.relational_table_metadata.status IS 'active / deprecated / experimental';


--
-- Name: COLUMN relational_table_metadata.metadata_reviewed_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.relational_table_metadata.metadata_reviewed_at IS 'Zeitpunkt der Freigabe der Metadaten durch Julian';


--
-- Name: sources; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sources (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    short_code character varying(20) NOT NULL,
    url character varying(255),
    description text,
    summary text,
    publisher character varying(200),
    license text,
    citation text,
    documentation_url character varying(500),
    loaded_version character varying(50),
    loaded_at date,
    update_frequency character varying(20),
    access_method character varying(20),
    update_check text,
    notion_url character varying(500),
    CONSTRAINT chk_src_access_method CHECK (((access_method)::text = ANY ((ARRAY['api'::character varying, 'download'::character varying, 'scraping'::character varying, 'manual'::character varying, 'other'::character varying])::text[]))),
    CONSTRAINT chk_src_update_frequency CHECK (((update_frequency)::text = ANY ((ARRAY['annual'::character varying, 'biannual'::character varying, 'quarterly'::character varying, 'monthly'::character varying, 'continuous'::character varying, 'irregular'::character varying, 'one_off'::character varying, 'unknown'::character varying])::text[])))
);


--
-- Name: COLUMN sources.summary; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sources.summary IS 'Kurztext (1-2 Sätze) aus dem Abschnitt "Auf einen Blick" des Quellen-Leitfadens';


--
-- Name: COLUMN sources.publisher; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sources.publisher IS 'Herausgebende Institution';


--
-- Name: COLUMN sources.license; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sources.license IS 'Lizenz / Weitergabe-Bedingungen';


--
-- Name: COLUMN sources.citation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sources.citation IS 'Vorgeschriebene bzw. empfohlene Zitierweise';


--
-- Name: COLUMN sources.documentation_url; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sources.documentation_url IS 'Codebook / Methodik';


--
-- Name: COLUMN sources.loaded_version; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sources.loaded_version IS 'In der DB geladene Version, z. B. v16';


--
-- Name: COLUMN sources.loaded_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sources.loaded_at IS 'Datum des letzten Ladens';


--
-- Name: COLUMN sources.update_frequency; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sources.update_frequency IS 'annual, biannual, quarterly, monthly, continuous, irregular, one_off, unknown';


--
-- Name: COLUMN sources.access_method; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sources.access_method IS 'api, download, scraping, manual, other';


--
-- Name: COLUMN sources.update_check; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sources.update_check IS 'Wie man prüft, ob es eine neue Version gibt (für den Quellen-Pfleger)';


--
-- Name: COLUMN sources.notion_url; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sources.notion_url IS 'Link zur Quellen-Seite / zum Leitfaden in Notion';


--
-- Name: sources_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.sources_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: sources_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.sources_id_seq OWNED BY public.sources.id;


--
-- Name: v_all_metadata; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_all_metadata AS
 SELECT 'indicator'::text AS entry_type,
    indicator_metadata.indicator_code AS identifier,
    indicator_metadata.name AS description,
    indicator_metadata.domain,
    indicator_metadata.category,
    indicator_metadata.dimension,
    NULL::character varying AS schema_name,
    NULL::character varying AS data_type
   FROM public.indicator_metadata
UNION ALL
 SELECT 'relational_table'::text AS entry_type,
    relational_table_metadata.table_name AS identifier,
    relational_table_metadata.description,
    relational_table_metadata.domain,
    relational_table_metadata.category,
    relational_table_metadata.dimension,
    relational_table_metadata.schema_name,
    relational_table_metadata.data_type
   FROM public.relational_table_metadata
  ORDER BY 5, 6, 2;


--
-- Name: v_country_coverage; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_country_coverage AS
 SELECT c.name,
    c.region,
    c.subregion,
    count(i.indicator_code) AS anzahl_indikatoren,
    string_agg((i.indicator_code)::text, ', '::text) AS vorhandene_indikatoren
   FROM (public.countries c
     LEFT JOIN public.indicators i ON ((c.iso_numeric = i.iso_numeric)))
  GROUP BY c.name, c.region, c.subregion
  ORDER BY (count(i.indicator_code)) DESC;


--
-- Name: trade_partners; Type: TABLE; Schema: trade; Owner: -
--

CREATE TABLE trade.trade_partners (
    id integer NOT NULL,
    iso_numeric character(3),
    year integer NOT NULL,
    flow_code character(1) NOT NULL,
    partner_code integer NOT NULL,
    partner_iso character varying(3),
    partner_name character varying(200),
    fob_value double precision,
    last_updated timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: trade_partners_id_seq; Type: SEQUENCE; Schema: trade; Owner: -
--

CREATE SEQUENCE trade.trade_partners_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: trade_partners_id_seq; Type: SEQUENCE OWNED BY; Schema: trade; Owner: -
--

ALTER SEQUENCE trade.trade_partners_id_seq OWNED BY trade.trade_partners.id;


--
-- Name: trade_products; Type: TABLE; Schema: trade; Owner: -
--

CREATE TABLE trade.trade_products (
    id integer NOT NULL,
    iso_numeric character(3),
    year integer NOT NULL,
    flow_code character(1) NOT NULL,
    hs4_code character varying(10) NOT NULL,
    fob_value double precision,
    qty double precision,
    net_weight double precision,
    last_updated timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: trade_products_id_seq; Type: SEQUENCE; Schema: trade; Owner: -
--

CREATE SEQUENCE trade.trade_products_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: trade_products_id_seq; Type: SEQUENCE OWNED BY; Schema: trade; Owner: -
--

ALTER SEQUENCE trade.trade_products_id_seq OWNED BY trade.trade_products.id;


--
-- Name: species_occurrences id; Type: DEFAULT; Schema: biodiversity; Owner: -
--

ALTER TABLE ONLY biodiversity.species_occurrences ALTER COLUMN id SET DEFAULT nextval('biodiversity.species_occurrences_id_seq'::regclass);


--
-- Name: national_dishes id; Type: DEFAULT; Schema: culture; Owner: -
--

ALTER TABLE ONLY culture.national_dishes ALTER COLUMN id SET DEFAULT nextval('culture.national_dishes_id_seq'::regclass);


--
-- Name: ethnic_groups id; Type: DEFAULT; Schema: history; Owner: -
--

ALTER TABLE ONLY history.ethnic_groups ALTER COLUMN id SET DEFAULT nextval('history.ethnic_groups_id_seq'::regclass);


--
-- Name: colonial_history id; Type: DEFAULT; Schema: international; Owner: -
--

ALTER TABLE ONLY international.colonial_history ALTER COLUMN id SET DEFAULT nextval('international.colonial_history_id_seq'::regclass);


--
-- Name: diplomatic_relations id; Type: DEFAULT; Schema: international; Owner: -
--

ALTER TABLE ONLY international.diplomatic_relations ALTER COLUMN id SET DEFAULT nextval('international.diplomatic_relations_id_seq'::regclass);


--
-- Name: diplomatic_representation id; Type: DEFAULT; Schema: international; Owner: -
--

ALTER TABLE ONLY international.diplomatic_representation ALTER COLUMN id SET DEFAULT nextval('international.diplomatic_representation_id_seq'::regclass);


--
-- Name: conflict_context id; Type: DEFAULT; Schema: politics; Owner: -
--

ALTER TABLE ONLY politics.conflict_context ALTER COLUMN id SET DEFAULT nextval('politics.conflict_context_id_seq'::regclass);


--
-- Name: conflicts_nonstate episode_id; Type: DEFAULT; Schema: politics; Owner: -
--

ALTER TABLE ONLY politics.conflicts_nonstate ALTER COLUMN episode_id SET DEFAULT nextval('politics.conflicts_nonstate_episode_id_seq'::regclass);


--
-- Name: conflicts_onesided episode_id; Type: DEFAULT; Schema: politics; Owner: -
--

ALTER TABLE ONLY politics.conflicts_onesided ALTER COLUMN episode_id SET DEFAULT nextval('politics.conflicts_onesided_episode_id_seq'::regclass);


--
-- Name: conflicts_state episode_id; Type: DEFAULT; Schema: politics; Owner: -
--

ALTER TABLE ONLY politics.conflicts_state ALTER COLUMN episode_id SET DEFAULT nextval('politics.conflicts_state_episode_id_seq'::regclass);


--
-- Name: conflicts_state_actors id; Type: DEFAULT; Schema: politics; Owner: -
--

ALTER TABLE ONLY politics.conflicts_state_actors ALTER COLUMN id SET DEFAULT nextval('politics.conflicts_state_actors_id_seq'::regclass);


--
-- Name: constitutional_events id; Type: DEFAULT; Schema: politics; Owner: -
--

ALTER TABLE ONLY politics.constitutional_events ALTER COLUMN id SET DEFAULT nextval('politics.constitutional_events_id_seq'::regclass);


--
-- Name: coups id; Type: DEFAULT; Schema: politics; Owner: -
--

ALTER TABLE ONLY politics.coups ALTER COLUMN id SET DEFAULT nextval('politics.coups_id_seq'::regclass);


--
-- Name: marpor_elections id; Type: DEFAULT; Schema: politics; Owner: -
--

ALTER TABLE ONLY politics.marpor_elections ALTER COLUMN id SET DEFAULT nextval('politics.marpor_elections_id_seq'::regclass);


--
-- Name: indicators id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.indicators ALTER COLUMN id SET DEFAULT nextval('public.indicators_id_seq'::regclass);


--
-- Name: known_issues id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.known_issues ALTER COLUMN id SET DEFAULT nextval('public.known_issues_id_seq'::regclass);


--
-- Name: sources id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sources ALTER COLUMN id SET DEFAULT nextval('public.sources_id_seq'::regclass);


--
-- Name: trade_partners id; Type: DEFAULT; Schema: trade; Owner: -
--

ALTER TABLE ONLY trade.trade_partners ALTER COLUMN id SET DEFAULT nextval('trade.trade_partners_id_seq'::regclass);


--
-- Name: trade_products id; Type: DEFAULT; Schema: trade; Owner: -
--

ALTER TABLE ONLY trade.trade_products ALTER COLUMN id SET DEFAULT nextval('trade.trade_products_id_seq'::regclass);


--
-- Name: species_occurrences species_occurrences_pkey; Type: CONSTRAINT; Schema: biodiversity; Owner: -
--

ALTER TABLE ONLY biodiversity.species_occurrences
    ADD CONSTRAINT species_occurrences_pkey PRIMARY KEY (id);


--
-- Name: species_occurrences unique_species_entry; Type: CONSTRAINT; Schema: biodiversity; Owner: -
--

ALTER TABLE ONLY biodiversity.species_occurrences
    ADD CONSTRAINT unique_species_entry UNIQUE (iso_numeric, year, scientific_name);


--
-- Name: country_facts country_facts_pkey; Type: CONSTRAINT; Schema: culture; Owner: -
--

ALTER TABLE ONLY culture.country_facts
    ADD CONSTRAINT country_facts_pkey PRIMARY KEY (iso_numeric);


--
-- Name: national_dishes national_dishes_iso_numeric_key; Type: CONSTRAINT; Schema: culture; Owner: -
--

ALTER TABLE ONLY culture.national_dishes
    ADD CONSTRAINT national_dishes_iso_numeric_key UNIQUE (iso_numeric);


--
-- Name: national_dishes national_dishes_pkey; Type: CONSTRAINT; Schema: culture; Owner: -
--

ALTER TABLE ONLY culture.national_dishes
    ADD CONSTRAINT national_dishes_pkey PRIMARY KEY (id);


--
-- Name: ethnic_groups ethnic_groups_gw_id_group_id_year_from_iso_numeric_key; Type: CONSTRAINT; Schema: history; Owner: -
--

ALTER TABLE ONLY history.ethnic_groups
    ADD CONSTRAINT ethnic_groups_gw_id_group_id_year_from_iso_numeric_key UNIQUE (gw_id, group_id, year_from, iso_numeric);


--
-- Name: ethnic_groups ethnic_groups_pkey; Type: CONSTRAINT; Schema: history; Owner: -
--

ALTER TABLE ONLY history.ethnic_groups
    ADD CONSTRAINT ethnic_groups_pkey PRIMARY KEY (id);


--
-- Name: colonial_history colonial_history_colony_iso_colonizer_key; Type: CONSTRAINT; Schema: international; Owner: -
--

ALTER TABLE ONLY international.colonial_history
    ADD CONSTRAINT colonial_history_colony_iso_colonizer_key UNIQUE (colony_iso, colonizer);


--
-- Name: colonial_history colonial_history_pkey; Type: CONSTRAINT; Schema: international; Owner: -
--

ALTER TABLE ONLY international.colonial_history
    ADD CONSTRAINT colonial_history_pkey PRIMARY KEY (id);


--
-- Name: diplomatic_relations diplomatic_relations_pkey; Type: CONSTRAINT; Schema: international; Owner: -
--

ALTER TABLE ONLY international.diplomatic_relations
    ADD CONSTRAINT diplomatic_relations_pkey PRIMARY KEY (id);


--
-- Name: diplomatic_relations diplomatic_relations_source_iso_target_iso_year_key; Type: CONSTRAINT; Schema: international; Owner: -
--

ALTER TABLE ONLY international.diplomatic_relations
    ADD CONSTRAINT diplomatic_relations_source_iso_target_iso_year_key UNIQUE (source_iso, target_iso, year);


--
-- Name: diplomatic_representation diplomatic_representation_pkey; Type: CONSTRAINT; Schema: international; Owner: -
--

ALTER TABLE ONLY international.diplomatic_representation
    ADD CONSTRAINT diplomatic_representation_pkey PRIMARY KEY (id);


--
-- Name: diplomatic_representation diplomatic_representation_sending_iso_destination_iso_year_key; Type: CONSTRAINT; Schema: international; Owner: -
--

ALTER TABLE ONLY international.diplomatic_representation
    ADD CONSTRAINT diplomatic_representation_sending_iso_destination_iso_year_key UNIQUE (sending_iso, destination_iso, year);


--
-- Name: conflict_context conflict_context_country_iso_year_key; Type: CONSTRAINT; Schema: politics; Owner: -
--

ALTER TABLE ONLY politics.conflict_context
    ADD CONSTRAINT conflict_context_country_iso_year_key UNIQUE (country_iso, year);


--
-- Name: conflict_context conflict_context_pkey; Type: CONSTRAINT; Schema: politics; Owner: -
--

ALTER TABLE ONLY politics.conflict_context
    ADD CONSTRAINT conflict_context_pkey PRIMARY KEY (id);


--
-- Name: conflicts_nonstate conflicts_nonstate_pkey; Type: CONSTRAINT; Schema: politics; Owner: -
--

ALTER TABLE ONLY politics.conflicts_nonstate
    ADD CONSTRAINT conflicts_nonstate_pkey PRIMARY KEY (episode_id);


--
-- Name: conflicts_onesided conflicts_onesided_pkey; Type: CONSTRAINT; Schema: politics; Owner: -
--

ALTER TABLE ONLY politics.conflicts_onesided
    ADD CONSTRAINT conflicts_onesided_pkey PRIMARY KEY (episode_id);


--
-- Name: conflicts_state_actors conflicts_state_actors_pkey; Type: CONSTRAINT; Schema: politics; Owner: -
--

ALTER TABLE ONLY politics.conflicts_state_actors
    ADD CONSTRAINT conflicts_state_actors_pkey PRIMARY KEY (id);


--
-- Name: conflicts_state conflicts_state_pkey; Type: CONSTRAINT; Schema: politics; Owner: -
--

ALTER TABLE ONLY politics.conflicts_state
    ADD CONSTRAINT conflicts_state_pkey PRIMARY KEY (episode_id);


--
-- Name: constitutional_events constitutional_events_iso_numeric_year_evnt_id_key; Type: CONSTRAINT; Schema: politics; Owner: -
--

ALTER TABLE ONLY politics.constitutional_events
    ADD CONSTRAINT constitutional_events_iso_numeric_year_evnt_id_key UNIQUE (iso_numeric, year, evnt_id);


--
-- Name: constitutional_events constitutional_events_pkey; Type: CONSTRAINT; Schema: politics; Owner: -
--

ALTER TABLE ONLY politics.constitutional_events
    ADD CONSTRAINT constitutional_events_pkey PRIMARY KEY (id);


--
-- Name: coups coups_iso_numeric_year_coup_type_key; Type: CONSTRAINT; Schema: politics; Owner: -
--

ALTER TABLE ONLY politics.coups
    ADD CONSTRAINT coups_iso_numeric_year_coup_type_key UNIQUE (iso_numeric, year, coup_type);


--
-- Name: coups coups_pkey; Type: CONSTRAINT; Schema: politics; Owner: -
--

ALTER TABLE ONLY politics.coups
    ADD CONSTRAINT coups_pkey PRIMARY KEY (id);


--
-- Name: marpor_elections marpor_elections_party_id_election_date_key; Type: CONSTRAINT; Schema: politics; Owner: -
--

ALTER TABLE ONLY politics.marpor_elections
    ADD CONSTRAINT marpor_elections_party_id_election_date_key UNIQUE (party_id, election_date);


--
-- Name: marpor_elections marpor_elections_pkey; Type: CONSTRAINT; Schema: politics; Owner: -
--

ALTER TABLE ONLY politics.marpor_elections
    ADD CONSTRAINT marpor_elections_pkey PRIMARY KEY (id);


--
-- Name: political_parties political_parties_pkey; Type: CONSTRAINT; Schema: politics; Owner: -
--

ALTER TABLE ONLY politics.political_parties
    ADD CONSTRAINT political_parties_pkey PRIMARY KEY (party_id);


--
-- Name: countries countries_iso_code_2_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.countries
    ADD CONSTRAINT countries_iso_code_2_key UNIQUE (iso_code_2);


--
-- Name: countries countries_iso_code_3_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.countries
    ADD CONSTRAINT countries_iso_code_3_key UNIQUE (iso_code_3);


--
-- Name: countries countries_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.countries
    ADD CONSTRAINT countries_pkey PRIMARY KEY (iso_numeric);


--
-- Name: indicator_catalog indicator_catalog_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.indicator_catalog
    ADD CONSTRAINT indicator_catalog_pkey PRIMARY KEY (source_code);


--
-- Name: indicator_metadata indicator_metadata_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.indicator_metadata
    ADD CONSTRAINT indicator_metadata_pkey PRIMARY KEY (indicator_code);


--
-- Name: indicators indicators_iso_numeric_indicator_code_source_id_time_period_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.indicators
    ADD CONSTRAINT indicators_iso_numeric_indicator_code_source_id_time_period_key UNIQUE (iso_numeric, indicator_code, source_id, time_period);


--
-- Name: indicators indicators_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.indicators
    ADD CONSTRAINT indicators_pkey PRIMARY KEY (id);


--
-- Name: known_issues known_issues_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.known_issues
    ADD CONSTRAINT known_issues_pkey PRIMARY KEY (id);


--
-- Name: relational_table_metadata relational_table_metadata_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.relational_table_metadata
    ADD CONSTRAINT relational_table_metadata_pkey PRIMARY KEY (table_name);


--
-- Name: sources sources_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sources
    ADD CONSTRAINT sources_pkey PRIMARY KEY (id);


--
-- Name: sources sources_short_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sources
    ADD CONSTRAINT sources_short_code_key UNIQUE (short_code);


--
-- Name: trade_partners trade_partners_iso_numeric_year_flow_code_partner_code_key; Type: CONSTRAINT; Schema: trade; Owner: -
--

ALTER TABLE ONLY trade.trade_partners
    ADD CONSTRAINT trade_partners_iso_numeric_year_flow_code_partner_code_key UNIQUE (iso_numeric, year, flow_code, partner_code);


--
-- Name: trade_partners trade_partners_pkey; Type: CONSTRAINT; Schema: trade; Owner: -
--

ALTER TABLE ONLY trade.trade_partners
    ADD CONSTRAINT trade_partners_pkey PRIMARY KEY (id);


--
-- Name: trade_products trade_products_iso_numeric_year_flow_code_hs4_code_key; Type: CONSTRAINT; Schema: trade; Owner: -
--

ALTER TABLE ONLY trade.trade_products
    ADD CONSTRAINT trade_products_iso_numeric_year_flow_code_hs4_code_key UNIQUE (iso_numeric, year, flow_code, hs4_code);


--
-- Name: trade_products trade_products_pkey; Type: CONSTRAINT; Schema: trade; Owner: -
--

ALTER TABLE ONLY trade.trade_products
    ADD CONSTRAINT trade_products_pkey PRIMARY KEY (id);


--
-- Name: idx_species_lookup; Type: INDEX; Schema: biodiversity; Owner: -
--

CREATE INDEX idx_species_lookup ON biodiversity.species_occurrences USING btree (iso_numeric, year, occurrence_count DESC);


--
-- Name: idx_ch_colonizer; Type: INDEX; Schema: international; Owner: -
--

CREATE INDEX idx_ch_colonizer ON international.colonial_history USING btree (colonizer);


--
-- Name: idx_ch_colony; Type: INDEX; Schema: international; Owner: -
--

CREATE INDEX idx_ch_colony ON international.colonial_history USING btree (colony_iso);


--
-- Name: idx_ddr_dest; Type: INDEX; Schema: international; Owner: -
--

CREATE INDEX idx_ddr_dest ON international.diplomatic_representation USING btree (destination_iso);


--
-- Name: idx_ddr_sending; Type: INDEX; Schema: international; Owner: -
--

CREATE INDEX idx_ddr_sending ON international.diplomatic_representation USING btree (sending_iso);


--
-- Name: idx_ddr_year; Type: INDEX; Schema: international; Owner: -
--

CREATE INDEX idx_ddr_year ON international.diplomatic_representation USING btree (year);


--
-- Name: idx_dr_source; Type: INDEX; Schema: international; Owner: -
--

CREATE INDEX idx_dr_source ON international.diplomatic_relations USING btree (source_iso);


--
-- Name: idx_dr_target; Type: INDEX; Schema: international; Owner: -
--

CREATE INDEX idx_dr_target ON international.diplomatic_relations USING btree (target_iso);


--
-- Name: idx_dr_year; Type: INDEX; Schema: international; Owner: -
--

CREATE INDEX idx_dr_year ON international.diplomatic_relations USING btree (year);


--
-- Name: idx_ce_iso; Type: INDEX; Schema: politics; Owner: -
--

CREATE INDEX idx_ce_iso ON politics.constitutional_events USING btree (iso_numeric);


--
-- Name: idx_ce_type; Type: INDEX; Schema: politics; Owner: -
--

CREATE INDEX idx_ce_type ON politics.constitutional_events USING btree (evnt_type);


--
-- Name: idx_ce_year; Type: INDEX; Schema: politics; Owner: -
--

CREATE INDEX idx_ce_year ON politics.constitutional_events USING btree (year);


--
-- Name: idx_coups_iso; Type: INDEX; Schema: politics; Owner: -
--

CREATE INDEX idx_coups_iso ON politics.coups USING btree (iso_numeric);


--
-- Name: idx_coups_year; Type: INDEX; Schema: politics; Owner: -
--

CREATE INDEX idx_coups_year ON politics.coups USING btree (year);


--
-- Name: idx_me_iso; Type: INDEX; Schema: politics; Owner: -
--

CREATE INDEX idx_me_iso ON politics.marpor_elections USING btree (iso_numeric);


--
-- Name: idx_me_party; Type: INDEX; Schema: politics; Owner: -
--

CREATE INDEX idx_me_party ON politics.marpor_elections USING btree (party_id);


--
-- Name: idx_me_year; Type: INDEX; Schema: politics; Owner: -
--

CREATE INDEX idx_me_year ON politics.marpor_elections USING btree (election_year);


--
-- Name: idx_pp_iso; Type: INDEX; Schema: politics; Owner: -
--

CREATE INDEX idx_pp_iso ON politics.political_parties USING btree (iso_numeric);


--
-- Name: idx_pp_parfam; Type: INDEX; Schema: politics; Owner: -
--

CREATE INDEX idx_pp_parfam ON politics.political_parties USING btree (parfam);


--
-- Name: idx_indicator_coverage; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX idx_indicator_coverage ON public.indicator_coverage USING btree (indicator_code, source_id);


--
-- Name: idx_indicators_code_period; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_indicators_code_period ON public.indicators USING btree (indicator_code, time_period);


--
-- Name: idx_tp_iso_year; Type: INDEX; Schema: trade; Owner: -
--

CREATE INDEX idx_tp_iso_year ON trade.trade_products USING btree (iso_numeric, year);


--
-- Name: idx_tpar_iso_year; Type: INDEX; Schema: trade; Owner: -
--

CREATE INDEX idx_tpar_iso_year ON trade.trade_partners USING btree (iso_numeric, year);


--
-- Name: country_facts country_facts_iso_numeric_fkey; Type: FK CONSTRAINT; Schema: culture; Owner: -
--

ALTER TABLE ONLY culture.country_facts
    ADD CONSTRAINT country_facts_iso_numeric_fkey FOREIGN KEY (iso_numeric) REFERENCES public.countries(iso_numeric);


--
-- Name: national_dishes national_dishes_iso_numeric_fkey; Type: FK CONSTRAINT; Schema: culture; Owner: -
--

ALTER TABLE ONLY culture.national_dishes
    ADD CONSTRAINT national_dishes_iso_numeric_fkey FOREIGN KEY (iso_numeric) REFERENCES public.countries(iso_numeric);


--
-- Name: ethnic_groups ethnic_groups_iso_numeric_fkey; Type: FK CONSTRAINT; Schema: history; Owner: -
--

ALTER TABLE ONLY history.ethnic_groups
    ADD CONSTRAINT ethnic_groups_iso_numeric_fkey FOREIGN KEY (iso_numeric) REFERENCES public.countries(iso_numeric);


--
-- Name: colonial_history colonial_history_colony_iso_fkey; Type: FK CONSTRAINT; Schema: international; Owner: -
--

ALTER TABLE ONLY international.colonial_history
    ADD CONSTRAINT colonial_history_colony_iso_fkey FOREIGN KEY (colony_iso) REFERENCES public.countries(iso_numeric);


--
-- Name: diplomatic_relations diplomatic_relations_source_iso_fkey; Type: FK CONSTRAINT; Schema: international; Owner: -
--

ALTER TABLE ONLY international.diplomatic_relations
    ADD CONSTRAINT diplomatic_relations_source_iso_fkey FOREIGN KEY (source_iso) REFERENCES public.countries(iso_numeric);


--
-- Name: diplomatic_relations diplomatic_relations_target_iso_fkey; Type: FK CONSTRAINT; Schema: international; Owner: -
--

ALTER TABLE ONLY international.diplomatic_relations
    ADD CONSTRAINT diplomatic_relations_target_iso_fkey FOREIGN KEY (target_iso) REFERENCES public.countries(iso_numeric);


--
-- Name: diplomatic_representation diplomatic_representation_destination_iso_fkey; Type: FK CONSTRAINT; Schema: international; Owner: -
--

ALTER TABLE ONLY international.diplomatic_representation
    ADD CONSTRAINT diplomatic_representation_destination_iso_fkey FOREIGN KEY (destination_iso) REFERENCES public.countries(iso_numeric);


--
-- Name: diplomatic_representation diplomatic_representation_sending_iso_fkey; Type: FK CONSTRAINT; Schema: international; Owner: -
--

ALTER TABLE ONLY international.diplomatic_representation
    ADD CONSTRAINT diplomatic_representation_sending_iso_fkey FOREIGN KEY (sending_iso) REFERENCES public.countries(iso_numeric);


--
-- Name: constitutional_events constitutional_events_iso_numeric_fkey; Type: FK CONSTRAINT; Schema: politics; Owner: -
--

ALTER TABLE ONLY politics.constitutional_events
    ADD CONSTRAINT constitutional_events_iso_numeric_fkey FOREIGN KEY (iso_numeric) REFERENCES public.countries(iso_numeric);


--
-- Name: coups coups_iso_numeric_fkey; Type: FK CONSTRAINT; Schema: politics; Owner: -
--

ALTER TABLE ONLY politics.coups
    ADD CONSTRAINT coups_iso_numeric_fkey FOREIGN KEY (iso_numeric) REFERENCES public.countries(iso_numeric);


--
-- Name: marpor_elections marpor_elections_iso_numeric_fkey; Type: FK CONSTRAINT; Schema: politics; Owner: -
--

ALTER TABLE ONLY politics.marpor_elections
    ADD CONSTRAINT marpor_elections_iso_numeric_fkey FOREIGN KEY (iso_numeric) REFERENCES public.countries(iso_numeric);


--
-- Name: marpor_elections marpor_elections_party_id_fkey; Type: FK CONSTRAINT; Schema: politics; Owner: -
--

ALTER TABLE ONLY politics.marpor_elections
    ADD CONSTRAINT marpor_elections_party_id_fkey FOREIGN KEY (party_id) REFERENCES politics.political_parties(party_id);


--
-- Name: political_parties political_parties_iso_numeric_fkey; Type: FK CONSTRAINT; Schema: politics; Owner: -
--

ALTER TABLE ONLY politics.political_parties
    ADD CONSTRAINT political_parties_iso_numeric_fkey FOREIGN KEY (iso_numeric) REFERENCES public.countries(iso_numeric);


--
-- Name: indicator_metadata indicator_metadata_source_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.indicator_metadata
    ADD CONSTRAINT indicator_metadata_source_id_fkey FOREIGN KEY (source_id) REFERENCES public.sources(id);


--
-- Name: indicators indicators_indicator_code_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.indicators
    ADD CONSTRAINT indicators_indicator_code_fkey FOREIGN KEY (indicator_code) REFERENCES public.indicator_metadata(indicator_code);


--
-- Name: indicators indicators_iso_numeric_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.indicators
    ADD CONSTRAINT indicators_iso_numeric_fkey FOREIGN KEY (iso_numeric) REFERENCES public.countries(iso_numeric);


--
-- Name: indicators indicators_source_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.indicators
    ADD CONSTRAINT indicators_source_id_fkey FOREIGN KEY (source_id) REFERENCES public.sources(id);


--
-- Name: known_issues known_issues_indicator_code_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.known_issues
    ADD CONSTRAINT known_issues_indicator_code_fkey FOREIGN KEY (indicator_code) REFERENCES public.indicator_metadata(indicator_code);


--
-- Name: known_issues known_issues_source_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.known_issues
    ADD CONSTRAINT known_issues_source_id_fkey FOREIGN KEY (source_id) REFERENCES public.sources(id);


--
-- Name: trade_partners trade_partners_iso_numeric_fkey; Type: FK CONSTRAINT; Schema: trade; Owner: -
--

ALTER TABLE ONLY trade.trade_partners
    ADD CONSTRAINT trade_partners_iso_numeric_fkey FOREIGN KEY (iso_numeric) REFERENCES public.countries(iso_numeric);


--
-- Name: trade_products trade_products_iso_numeric_fkey; Type: FK CONSTRAINT; Schema: trade; Owner: -
--

ALTER TABLE ONLY trade.trade_products
    ADD CONSTRAINT trade_products_iso_numeric_fkey FOREIGN KEY (iso_numeric) REFERENCES public.countries(iso_numeric);


--
-- Name: SCHEMA biodiversity; Type: ACL; Schema: -; Owner: -
--

GRANT USAGE ON SCHEMA biodiversity TO ci_agent_readonly;


--
-- Name: SCHEMA culture; Type: ACL; Schema: -; Owner: -
--

GRANT USAGE ON SCHEMA culture TO ci_agent_readonly;


--
-- Name: SCHEMA history; Type: ACL; Schema: -; Owner: -
--

GRANT USAGE ON SCHEMA history TO ci_agent_readonly;


--
-- Name: SCHEMA international; Type: ACL; Schema: -; Owner: -
--

GRANT USAGE ON SCHEMA international TO ci_agent_readonly;


--
-- Name: SCHEMA politics; Type: ACL; Schema: -; Owner: -
--

GRANT USAGE ON SCHEMA politics TO ci_agent_readonly;


--
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: -
--

GRANT USAGE ON SCHEMA public TO ci_agent_readonly;


--
-- Name: SCHEMA trade; Type: ACL; Schema: -; Owner: -
--

GRANT USAGE ON SCHEMA trade TO ci_agent_readonly;


--
-- Name: TABLE species_occurrences; Type: ACL; Schema: biodiversity; Owner: -
--

GRANT SELECT ON TABLE biodiversity.species_occurrences TO ci_agent_readonly;


--
-- Name: TABLE country_facts; Type: ACL; Schema: culture; Owner: -
--

GRANT SELECT ON TABLE culture.country_facts TO ci_agent_readonly;


--
-- Name: TABLE national_dishes; Type: ACL; Schema: culture; Owner: -
--

GRANT SELECT ON TABLE culture.national_dishes TO ci_agent_readonly;


--
-- Name: TABLE ethnic_groups; Type: ACL; Schema: history; Owner: -
--

GRANT SELECT ON TABLE history.ethnic_groups TO ci_agent_readonly;


--
-- Name: TABLE colonial_history; Type: ACL; Schema: international; Owner: -
--

GRANT SELECT ON TABLE international.colonial_history TO ci_agent_readonly;


--
-- Name: TABLE diplomatic_relations; Type: ACL; Schema: international; Owner: -
--

GRANT SELECT ON TABLE international.diplomatic_relations TO ci_agent_readonly;


--
-- Name: TABLE diplomatic_representation; Type: ACL; Schema: international; Owner: -
--

GRANT SELECT ON TABLE international.diplomatic_representation TO ci_agent_readonly;


--
-- Name: TABLE conflict_context; Type: ACL; Schema: politics; Owner: -
--

GRANT SELECT ON TABLE politics.conflict_context TO ci_agent_readonly;


--
-- Name: TABLE conflicts_nonstate; Type: ACL; Schema: politics; Owner: -
--

GRANT SELECT ON TABLE politics.conflicts_nonstate TO ci_agent_readonly;


--
-- Name: TABLE conflicts_onesided; Type: ACL; Schema: politics; Owner: -
--

GRANT SELECT ON TABLE politics.conflicts_onesided TO ci_agent_readonly;


--
-- Name: TABLE conflicts_state; Type: ACL; Schema: politics; Owner: -
--

GRANT SELECT ON TABLE politics.conflicts_state TO ci_agent_readonly;


--
-- Name: TABLE conflicts_state_actors; Type: ACL; Schema: politics; Owner: -
--

GRANT SELECT ON TABLE politics.conflicts_state_actors TO ci_agent_readonly;


--
-- Name: TABLE constitutional_events; Type: ACL; Schema: politics; Owner: -
--

GRANT SELECT ON TABLE politics.constitutional_events TO ci_agent_readonly;


--
-- Name: TABLE coups; Type: ACL; Schema: politics; Owner: -
--

GRANT SELECT ON TABLE politics.coups TO ci_agent_readonly;


--
-- Name: TABLE marpor_elections; Type: ACL; Schema: politics; Owner: -
--

GRANT SELECT ON TABLE politics.marpor_elections TO ci_agent_readonly;


--
-- Name: TABLE political_parties; Type: ACL; Schema: politics; Owner: -
--

GRANT SELECT ON TABLE politics.political_parties TO ci_agent_readonly;


--
-- Name: TABLE countries; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.countries TO ci_agent_readonly;


--
-- Name: TABLE indicator_catalog; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.indicator_catalog TO ci_agent_readonly;


--
-- Name: TABLE indicators; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.indicators TO ci_agent_readonly;


--
-- Name: TABLE indicator_coverage; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.indicator_coverage TO ci_agent_readonly;


--
-- Name: TABLE indicator_metadata; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.indicator_metadata TO ci_agent_readonly;


--
-- Name: TABLE known_issues; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.known_issues TO ci_agent_readonly;


--
-- Name: TABLE relational_table_metadata; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.relational_table_metadata TO ci_agent_readonly;


--
-- Name: TABLE sources; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.sources TO ci_agent_readonly;


--
-- Name: TABLE v_all_metadata; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.v_all_metadata TO ci_agent_readonly;


--
-- Name: TABLE v_country_coverage; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.v_country_coverage TO ci_agent_readonly;


--
-- Name: TABLE trade_partners; Type: ACL; Schema: trade; Owner: -
--

GRANT SELECT ON TABLE trade.trade_partners TO ci_agent_readonly;


--
-- Name: TABLE trade_products; Type: ACL; Schema: trade; Owner: -
--

GRANT SELECT ON TABLE trade.trade_products TO ci_agent_readonly;


--
-- Name: DEFAULT PRIVILEGES FOR TABLES; Type: DEFAULT ACL; Schema: biodiversity; Owner: -
--

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA biodiversity GRANT SELECT ON TABLES TO ci_agent_readonly;


--
-- Name: DEFAULT PRIVILEGES FOR TABLES; Type: DEFAULT ACL; Schema: culture; Owner: -
--

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA culture GRANT SELECT ON TABLES TO ci_agent_readonly;


--
-- Name: DEFAULT PRIVILEGES FOR TABLES; Type: DEFAULT ACL; Schema: history; Owner: -
--

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA history GRANT SELECT ON TABLES TO ci_agent_readonly;


--
-- Name: DEFAULT PRIVILEGES FOR TABLES; Type: DEFAULT ACL; Schema: international; Owner: -
--

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA international GRANT SELECT ON TABLES TO ci_agent_readonly;


--
-- Name: DEFAULT PRIVILEGES FOR TABLES; Type: DEFAULT ACL; Schema: politics; Owner: -
--

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA politics GRANT SELECT ON TABLES TO ci_agent_readonly;


--
-- Name: DEFAULT PRIVILEGES FOR TABLES; Type: DEFAULT ACL; Schema: public; Owner: -
--

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public GRANT SELECT ON TABLES TO ci_agent_readonly;


--
-- Name: DEFAULT PRIVILEGES FOR TABLES; Type: DEFAULT ACL; Schema: trade; Owner: -
--

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA trade GRANT SELECT ON TABLES TO ci_agent_readonly;


--
-- PostgreSQL database dump complete
--

\unrestrict C3wsdpoKbtYxjBY2jpTRxbGSXlLqAbmbZRqIB3eraKDskPbEllpj0wh2VHZwLqI

