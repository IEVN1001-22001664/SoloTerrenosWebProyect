--
-- PostgreSQL database dump
--

\restrict 6UB6KQ4y84xCL3LnsOJVLFeBujcXgLUpzuyB3HM1y7fTDZWqDgfjv12eTQjfBc3

-- Dumped from database version 18.2
-- Dumped by pg_dump version 18.2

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
-- Name: public; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA public;


--
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON SCHEMA public IS 'standard public schema';


--
-- Name: rol_usuario; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.rol_usuario AS ENUM (
    'usuario',
    'colaborador',
    'admin'
);


--
-- Name: actualizar_search_vector(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.actualizar_search_vector() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.search_vector :=
        setweight(to_tsvector('spanish', coalesce(NEW.titulo, '')), 'A') ||
        setweight(to_tsvector('spanish', coalesce(NEW.descripcion, '')), 'B') ||
        setweight(to_tsvector('spanish', coalesce(NEW.ubicacion, '')), 'A') ||
        setweight(to_tsvector('spanish', coalesce(NEW.municipio, '')), 'A') ||
        setweight(to_tsvector('spanish', coalesce(NEW.estado_region, '')), 'A') ||
        setweight(to_tsvector('spanish', coalesce(NEW.tipo, '')), 'A') ||
        setweight(to_tsvector('spanish', coalesce(NEW.uso_suelo, '')), 'A');
    RETURN NEW;
END
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: conversaciones; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.conversaciones (
    id integer NOT NULL,
    lead_id integer NOT NULL,
    terreno_id integer NOT NULL,
    comprador_id integer NOT NULL,
    vendedor_id integer NOT NULL,
    estado character varying(30) DEFAULT 'activa'::character varying NOT NULL,
    creado_en timestamp without time zone DEFAULT now() NOT NULL,
    actualizado_en timestamp without time zone DEFAULT now() NOT NULL,
    ultimo_mensaje_en timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: conversaciones_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.conversaciones_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: conversaciones_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.conversaciones_id_seq OWNED BY public.conversaciones.id;


--
-- Name: favoritos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.favoritos (
    id integer NOT NULL,
    usuario_id integer NOT NULL,
    terreno_id integer NOT NULL,
    fecha_guardado timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: favoritos_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.favoritos_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: favoritos_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.favoritos_id_seq OWNED BY public.favoritos.id;


--
-- Name: imagenes_terreno; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.imagenes_terreno (
    id integer NOT NULL,
    terreno_id integer NOT NULL,
    url text NOT NULL,
    orden integer DEFAULT 1,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: imagenes_terreno_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.imagenes_terreno_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: imagenes_terreno_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.imagenes_terreno_id_seq OWNED BY public.imagenes_terreno.id;


--
-- Name: leads_terrenos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.leads_terrenos (
    id integer NOT NULL,
    terreno_id integer NOT NULL,
    comprador_id integer NOT NULL,
    vendedor_id integer NOT NULL,
    nombre_contacto character varying(150) NOT NULL,
    email_contacto character varying(150) NOT NULL,
    telefono_contacto character varying(30) NOT NULL,
    mensaje text,
    estado character varying(30) DEFAULT 'nuevo'::character varying NOT NULL,
    creado_en timestamp without time zone DEFAULT now() NOT NULL,
    actualizado_en timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: leads_terrenos_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.leads_terrenos_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: leads_terrenos_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.leads_terrenos_id_seq OWNED BY public.leads_terrenos.id;


--
-- Name: mensajes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.mensajes (
    id integer NOT NULL,
    conversacion_id integer NOT NULL,
    remitente_id integer NOT NULL,
    contenido text NOT NULL,
    leido boolean DEFAULT false NOT NULL,
    creado_en timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: mensajes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.mensajes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: mensajes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.mensajes_id_seq OWNED BY public.mensajes.id;


--
-- Name: notificaciones; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.notificaciones (
    id integer NOT NULL,
    usuario_id integer NOT NULL,
    tipo character varying(50) NOT NULL,
    titulo character varying(200) NOT NULL,
    mensaje text NOT NULL,
    leida boolean DEFAULT false NOT NULL,
    referencia_id integer,
    referencia_tipo character varying(50),
    canal character varying(30) DEFAULT 'interno'::character varying NOT NULL,
    estado_envio character varying(30) DEFAULT 'pendiente'::character varying NOT NULL,
    metadata jsonb,
    creado_en timestamp without time zone DEFAULT now() NOT NULL,
    actualizado_en timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: notificaciones_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.notificaciones_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: notificaciones_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.notificaciones_id_seq OWNED BY public.notificaciones.id;


--
-- Name: planes_suscripcion; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.planes_suscripcion (
    id integer NOT NULL,
    codigo character varying(50) NOT NULL,
    nombre character varying(100) NOT NULL,
    descripcion text,
    precio_mensual numeric(10,2),
    precio_anual numeric(10,2),
    moneda character varying(10) DEFAULT 'MXN'::character varying NOT NULL,
    limite_terrenos integer,
    permite_destacados boolean DEFAULT false NOT NULL,
    duracion_dias_trial integer DEFAULT 0 NOT NULL,
    activo boolean DEFAULT true NOT NULL,
    stripe_price_id_mensual character varying(255),
    stripe_price_id_anual character varying(255),
    creado_en timestamp without time zone DEFAULT now() NOT NULL,
    actualizado_en timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT chk_planes_limite_terrenos CHECK (((limite_terrenos IS NULL) OR (limite_terrenos >= 0))),
    CONSTRAINT chk_planes_trial CHECK ((duracion_dias_trial >= 0))
);


--
-- Name: planes_suscripcion_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.planes_suscripcion_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: planes_suscripcion_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.planes_suscripcion_id_seq OWNED BY public.planes_suscripcion.id;


--
-- Name: revisiones_terrenos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.revisiones_terrenos (
    id integer NOT NULL,
    terreno_id integer NOT NULL,
    admin_id integer NOT NULL,
    estado_revision character varying(30) NOT NULL,
    mensaje text,
    creado_en timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: revisiones_terrenos_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.revisiones_terrenos_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: revisiones_terrenos_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.revisiones_terrenos_id_seq OWNED BY public.revisiones_terrenos.id;


--
-- Name: sepomex; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sepomex (
    id integer NOT NULL,
    codigo_postal character varying(10),
    colonia character varying(255),
    tipo_asentamiento character varying(100),
    municipio character varying(255),
    estado character varying(100),
    ciudad character varying(255)
);


--
-- Name: sepomex_completo; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sepomex_completo (
    d_codigo character varying(10),
    d_asenta character varying(255),
    d_tipo_asenta character varying(100),
    d_mnpio character varying(255),
    d_estado character varying(100),
    d_ciudad character varying(255),
    d_cp character varying(10),
    c_estado character varying(10),
    c_oficina character varying(10),
    c_cp character varying(10),
    c_tipo_asenta character varying(10),
    c_mnpio character varying(10),
    id_asenta_cpcons character varying(10),
    d_zona character varying(50),
    c_cve_ciudad character varying(10)
);


--
-- Name: sepomex_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.sepomex_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: sepomex_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.sepomex_id_seq OWNED BY public.sepomex.id;


--
-- Name: servicios; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.servicios (
    id integer NOT NULL,
    nombre character varying(100) NOT NULL
);


--
-- Name: servicios_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.servicios_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: servicios_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.servicios_id_seq OWNED BY public.servicios.id;


--
-- Name: suscripciones; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.suscripciones (
    id integer NOT NULL,
    usuario_id integer NOT NULL,
    plan_id integer,
    origen character varying(30) DEFAULT 'manual'::character varying NOT NULL,
    estado character varying(30) DEFAULT 'pendiente'::character varying NOT NULL,
    rol_otorgado character varying(30) DEFAULT 'colaborador'::character varying NOT NULL,
    fecha_inicio timestamp without time zone,
    fecha_fin timestamp without time zone,
    fecha_cancelacion timestamp without time zone,
    fecha_ultimo_pago timestamp without time zone,
    fecha_proxima_renovacion timestamp without time zone,
    limite_terrenos_override integer,
    trial_usado boolean DEFAULT false NOT NULL,
    trial_inicio timestamp without time zone,
    trial_fin timestamp without time zone,
    stripe_customer_id character varying(255),
    stripe_subscription_id character varying(255),
    stripe_checkout_session_id character varying(255),
    auto_renovar boolean DEFAULT true NOT NULL,
    asignada_por_admin_id integer,
    observaciones text,
    creada_en timestamp without time zone DEFAULT now() NOT NULL,
    actualizada_en timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT chk_suscripciones_estado CHECK (((estado)::text = ANY (ARRAY[('pendiente'::character varying)::text, ('trialing'::character varying)::text, ('activa'::character varying)::text, ('pago_pendiente'::character varying)::text, ('vencida'::character varying)::text, ('cancelada'::character varying)::text, ('suspendida'::character varying)::text, ('pausada'::character varying)::text]))),
    CONSTRAINT chk_suscripciones_limite_override CHECK (((limite_terrenos_override IS NULL) OR (limite_terrenos_override >= 0))),
    CONSTRAINT chk_suscripciones_origen CHECK (((origen)::text = ANY (ARRAY[('manual'::character varying)::text, ('stripe'::character varying)::text, ('trial'::character varying)::text, ('admin'::character varying)::text])))
);


--
-- Name: suscripciones_historial; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.suscripciones_historial (
    id integer NOT NULL,
    suscripcion_id integer NOT NULL,
    usuario_id integer NOT NULL,
    accion character varying(50) NOT NULL,
    estado_anterior character varying(30),
    estado_nuevo character varying(30),
    plan_anterior_id integer,
    plan_nuevo_id integer,
    detalle text,
    ejecutado_por_admin_id integer,
    stripe_event_id character varying(255),
    creado_en timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: suscripciones_historial_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.suscripciones_historial_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: suscripciones_historial_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.suscripciones_historial_id_seq OWNED BY public.suscripciones_historial.id;


--
-- Name: suscripciones_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.suscripciones_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: suscripciones_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.suscripciones_id_seq OWNED BY public.suscripciones.id;


--
-- Name: terreno_documentos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.terreno_documentos (
    id integer NOT NULL,
    terreno_id integer NOT NULL,
    nombre_original character varying(255) NOT NULL,
    nombre_archivo character varying(255) NOT NULL,
    ruta character varying(500) NOT NULL,
    tipo_mime character varying(150),
    tamano_bytes integer,
    creado_en timestamp without time zone DEFAULT now()
);


--
-- Name: terreno_documentos_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.terreno_documentos_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: terreno_documentos_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.terreno_documentos_id_seq OWNED BY public.terreno_documentos.id;


--
-- Name: terreno_imagenes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.terreno_imagenes (
    id integer NOT NULL,
    terreno_id integer NOT NULL,
    url text NOT NULL,
    orden integer DEFAULT 0,
    creado_en timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: terreno_imagenes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.terreno_imagenes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: terreno_imagenes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.terreno_imagenes_id_seq OWNED BY public.terreno_imagenes.id;


--
-- Name: terreno_servicios; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.terreno_servicios (
    id integer NOT NULL,
    terreno_id integer NOT NULL,
    servicio_id integer NOT NULL
);


--
-- Name: terreno_servicios_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.terreno_servicios_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: terreno_servicios_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.terreno_servicios_id_seq OWNED BY public.terreno_servicios.id;


--
-- Name: terrenos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.terrenos (
    id integer NOT NULL,
    titulo character varying(255) NOT NULL,
    descripcion text,
    precio numeric(12,2) NOT NULL,
    ubicacion character varying(255) NOT NULL,
    tipo character varying(100),
    creado_en timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    poligono jsonb,
    usuario_id integer,
    estado character varying(20) DEFAULT 'borrador'::character varying,
    search_vector tsvector,
    centro_lat numeric,
    centro_lng numeric,
    area_m2 numeric,
    perimetro_m numeric,
    estado_region character varying(100),
    municipio character varying(100),
    colonia character varying(150),
    direccion text,
    codigo_postal character varying(10),
    topografia character varying(50),
    forma character varying(50),
    tipo_propiedad character varying(50),
    uso_suelo character varying(50),
    negociable boolean DEFAULT false,
    actualizado_en timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    escritura character varying(100),
    estatus_legal character varying(100),
    gravamen boolean DEFAULT false,
    destacado boolean DEFAULT false,
    orden_destacado integer,
    destacado_desde timestamp without time zone,
    destacado_hasta timestamp without time zone
);


--
-- Name: terrenos_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.terrenos_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: terrenos_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.terrenos_id_seq OWNED BY public.terrenos.id;


--
-- Name: usuarios; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.usuarios (
    id integer NOT NULL,
    nombre character varying(100) NOT NULL,
    email character varying(150) NOT NULL,
    password text NOT NULL,
    rol public.rol_usuario DEFAULT 'usuario'::public.rol_usuario,
    fecha_creacion timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    telefono character varying(20),
    ciudad character varying(100),
    direccion text,
    suscripcion_activa boolean DEFAULT false,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    auto_aprobado boolean DEFAULT false,
    apellido character varying(100),
    fecha_nacimiento date,
    foto_perfil text,
    puede_publicar boolean DEFAULT false NOT NULL,
    colaborador_desde timestamp without time zone,
    suscripcion_actual_id integer,
    bloqueado_publicacion boolean DEFAULT false NOT NULL
);


--
-- Name: usuarios_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.usuarios_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: usuarios_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.usuarios_id_seq OWNED BY public.usuarios.id;


--
-- Name: visitas_terreno; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.visitas_terreno (
    id integer NOT NULL,
    usuario_id integer,
    terreno_id integer NOT NULL,
    fecha_visita timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: visitas_terreno_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.visitas_terreno_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: visitas_terreno_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.visitas_terreno_id_seq OWNED BY public.visitas_terreno.id;


--
-- Name: conversaciones id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversaciones ALTER COLUMN id SET DEFAULT nextval('public.conversaciones_id_seq'::regclass);


--
-- Name: favoritos id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.favoritos ALTER COLUMN id SET DEFAULT nextval('public.favoritos_id_seq'::regclass);


--
-- Name: imagenes_terreno id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_terreno ALTER COLUMN id SET DEFAULT nextval('public.imagenes_terreno_id_seq'::regclass);


--
-- Name: leads_terrenos id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.leads_terrenos ALTER COLUMN id SET DEFAULT nextval('public.leads_terrenos_id_seq'::regclass);


--
-- Name: mensajes id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mensajes ALTER COLUMN id SET DEFAULT nextval('public.mensajes_id_seq'::regclass);


--
-- Name: notificaciones id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notificaciones ALTER COLUMN id SET DEFAULT nextval('public.notificaciones_id_seq'::regclass);


--
-- Name: planes_suscripcion id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.planes_suscripcion ALTER COLUMN id SET DEFAULT nextval('public.planes_suscripcion_id_seq'::regclass);


--
-- Name: revisiones_terrenos id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.revisiones_terrenos ALTER COLUMN id SET DEFAULT nextval('public.revisiones_terrenos_id_seq'::regclass);


--
-- Name: sepomex id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sepomex ALTER COLUMN id SET DEFAULT nextval('public.sepomex_id_seq'::regclass);


--
-- Name: servicios id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.servicios ALTER COLUMN id SET DEFAULT nextval('public.servicios_id_seq'::regclass);


--
-- Name: suscripciones id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.suscripciones ALTER COLUMN id SET DEFAULT nextval('public.suscripciones_id_seq'::regclass);


--
-- Name: suscripciones_historial id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.suscripciones_historial ALTER COLUMN id SET DEFAULT nextval('public.suscripciones_historial_id_seq'::regclass);


--
-- Name: terreno_documentos id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.terreno_documentos ALTER COLUMN id SET DEFAULT nextval('public.terreno_documentos_id_seq'::regclass);


--
-- Name: terreno_imagenes id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.terreno_imagenes ALTER COLUMN id SET DEFAULT nextval('public.terreno_imagenes_id_seq'::regclass);


--
-- Name: terreno_servicios id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.terreno_servicios ALTER COLUMN id SET DEFAULT nextval('public.terreno_servicios_id_seq'::regclass);


--
-- Name: terrenos id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.terrenos ALTER COLUMN id SET DEFAULT nextval('public.terrenos_id_seq'::regclass);


--
-- Name: usuarios id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuarios ALTER COLUMN id SET DEFAULT nextval('public.usuarios_id_seq'::regclass);


--
-- Name: visitas_terreno id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.visitas_terreno ALTER COLUMN id SET DEFAULT nextval('public.visitas_terreno_id_seq'::regclass);


--
-- Name: conversaciones conversaciones_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversaciones
    ADD CONSTRAINT conversaciones_pkey PRIMARY KEY (id);


--
-- Name: favoritos favoritos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.favoritos
    ADD CONSTRAINT favoritos_pkey PRIMARY KEY (id);


--
-- Name: imagenes_terreno imagenes_terreno_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_terreno
    ADD CONSTRAINT imagenes_terreno_pkey PRIMARY KEY (id);


--
-- Name: leads_terrenos leads_terrenos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.leads_terrenos
    ADD CONSTRAINT leads_terrenos_pkey PRIMARY KEY (id);


--
-- Name: mensajes mensajes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mensajes
    ADD CONSTRAINT mensajes_pkey PRIMARY KEY (id);


--
-- Name: notificaciones notificaciones_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notificaciones
    ADD CONSTRAINT notificaciones_pkey PRIMARY KEY (id);


--
-- Name: planes_suscripcion planes_suscripcion_codigo_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.planes_suscripcion
    ADD CONSTRAINT planes_suscripcion_codigo_key UNIQUE (codigo);


--
-- Name: planes_suscripcion planes_suscripcion_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.planes_suscripcion
    ADD CONSTRAINT planes_suscripcion_pkey PRIMARY KEY (id);


--
-- Name: revisiones_terrenos revisiones_terrenos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.revisiones_terrenos
    ADD CONSTRAINT revisiones_terrenos_pkey PRIMARY KEY (id);


--
-- Name: sepomex sepomex_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sepomex
    ADD CONSTRAINT sepomex_pkey PRIMARY KEY (id);


--
-- Name: servicios servicios_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.servicios
    ADD CONSTRAINT servicios_pkey PRIMARY KEY (id);


--
-- Name: suscripciones_historial suscripciones_historial_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.suscripciones_historial
    ADD CONSTRAINT suscripciones_historial_pkey PRIMARY KEY (id);


--
-- Name: suscripciones suscripciones_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.suscripciones
    ADD CONSTRAINT suscripciones_pkey PRIMARY KEY (id);


--
-- Name: terreno_documentos terreno_documentos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.terreno_documentos
    ADD CONSTRAINT terreno_documentos_pkey PRIMARY KEY (id);


--
-- Name: terreno_imagenes terreno_imagenes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.terreno_imagenes
    ADD CONSTRAINT terreno_imagenes_pkey PRIMARY KEY (id);


--
-- Name: terreno_servicios terreno_servicios_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.terreno_servicios
    ADD CONSTRAINT terreno_servicios_pkey PRIMARY KEY (id);


--
-- Name: terrenos terrenos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.terrenos
    ADD CONSTRAINT terrenos_pkey PRIMARY KEY (id);


--
-- Name: favoritos unique_favorito; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.favoritos
    ADD CONSTRAINT unique_favorito UNIQUE (usuario_id, terreno_id);


--
-- Name: usuarios usuarios_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_email_key UNIQUE (email);


--
-- Name: usuarios usuarios_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_pkey PRIMARY KEY (id);


--
-- Name: visitas_terreno visitas_terreno_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.visitas_terreno
    ADD CONSTRAINT visitas_terreno_pkey PRIMARY KEY (id);


--
-- Name: idx_busqueda_terrenos; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_busqueda_terrenos ON public.terrenos USING btree (ubicacion, tipo, precio);


--
-- Name: idx_conversaciones_comprador_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_conversaciones_comprador_id ON public.conversaciones USING btree (comprador_id);


--
-- Name: idx_conversaciones_lead_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_conversaciones_lead_id ON public.conversaciones USING btree (lead_id);


--
-- Name: idx_conversaciones_terreno_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_conversaciones_terreno_id ON public.conversaciones USING btree (terreno_id);


--
-- Name: idx_conversaciones_ultimo_mensaje_en; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_conversaciones_ultimo_mensaje_en ON public.conversaciones USING btree (ultimo_mensaje_en DESC);


--
-- Name: idx_conversaciones_vendedor_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_conversaciones_vendedor_id ON public.conversaciones USING btree (vendedor_id);


--
-- Name: idx_mensajes_conversacion_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_mensajes_conversacion_id ON public.mensajes USING btree (conversacion_id);


--
-- Name: idx_mensajes_creado_en; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_mensajes_creado_en ON public.mensajes USING btree (creado_en);


--
-- Name: idx_mensajes_leido; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_mensajes_leido ON public.mensajes USING btree (leido);


--
-- Name: idx_mensajes_remitente_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_mensajes_remitente_id ON public.mensajes USING btree (remitente_id);


--
-- Name: idx_notificaciones_creado_en; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_notificaciones_creado_en ON public.notificaciones USING btree (creado_en DESC);


--
-- Name: idx_notificaciones_leida; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_notificaciones_leida ON public.notificaciones USING btree (leida);


--
-- Name: idx_notificaciones_tipo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_notificaciones_tipo ON public.notificaciones USING btree (tipo);


--
-- Name: idx_notificaciones_usuario_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_notificaciones_usuario_id ON public.notificaciones USING btree (usuario_id);


--
-- Name: idx_revisiones_terrenos_admin_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_revisiones_terrenos_admin_id ON public.revisiones_terrenos USING btree (admin_id);


--
-- Name: idx_revisiones_terrenos_creado_en; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_revisiones_terrenos_creado_en ON public.revisiones_terrenos USING btree (creado_en DESC);


--
-- Name: idx_revisiones_terrenos_terreno_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_revisiones_terrenos_terreno_id ON public.revisiones_terrenos USING btree (terreno_id);


--
-- Name: idx_sepomex_cp; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sepomex_cp ON public.sepomex_completo USING btree (d_codigo);


--
-- Name: idx_sepomex_municipio; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sepomex_municipio ON public.sepomex_completo USING btree (d_mnpio);


--
-- Name: idx_suscripciones_estado; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_suscripciones_estado ON public.suscripciones USING btree (estado);


--
-- Name: idx_suscripciones_fecha_fin; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_suscripciones_fecha_fin ON public.suscripciones USING btree (fecha_fin);


--
-- Name: idx_suscripciones_historial_suscripcion_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_suscripciones_historial_suscripcion_id ON public.suscripciones_historial USING btree (suscripcion_id);


--
-- Name: idx_suscripciones_historial_usuario_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_suscripciones_historial_usuario_id ON public.suscripciones_historial USING btree (usuario_id);


--
-- Name: idx_suscripciones_plan_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_suscripciones_plan_id ON public.suscripciones USING btree (plan_id);


--
-- Name: idx_suscripciones_stripe_customer_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_suscripciones_stripe_customer_id ON public.suscripciones USING btree (stripe_customer_id);


--
-- Name: idx_suscripciones_stripe_subscription_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_suscripciones_stripe_subscription_id ON public.suscripciones USING btree (stripe_subscription_id);


--
-- Name: idx_suscripciones_usuario_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_suscripciones_usuario_id ON public.suscripciones USING btree (usuario_id);


--
-- Name: idx_terrenos_estado; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_terrenos_estado ON public.terrenos USING btree (estado);


--
-- Name: idx_terrenos_search; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_terrenos_search ON public.terrenos USING gin (search_vector);


--
-- Name: terrenos trigger_search_vector; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trigger_search_vector BEFORE INSERT OR UPDATE ON public.terrenos FOR EACH ROW EXECUTE FUNCTION public.actualizar_search_vector();


--
-- Name: conversaciones conversaciones_comprador_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversaciones
    ADD CONSTRAINT conversaciones_comprador_id_fkey FOREIGN KEY (comprador_id) REFERENCES public.usuarios(id) ON DELETE CASCADE;


--
-- Name: conversaciones conversaciones_lead_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversaciones
    ADD CONSTRAINT conversaciones_lead_id_fkey FOREIGN KEY (lead_id) REFERENCES public.leads_terrenos(id) ON DELETE CASCADE;


--
-- Name: conversaciones conversaciones_terreno_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversaciones
    ADD CONSTRAINT conversaciones_terreno_id_fkey FOREIGN KEY (terreno_id) REFERENCES public.terrenos(id) ON DELETE CASCADE;


--
-- Name: conversaciones conversaciones_vendedor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversaciones
    ADD CONSTRAINT conversaciones_vendedor_id_fkey FOREIGN KEY (vendedor_id) REFERENCES public.usuarios(id) ON DELETE CASCADE;


--
-- Name: favoritos favoritos_terreno_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.favoritos
    ADD CONSTRAINT favoritos_terreno_id_fkey FOREIGN KEY (terreno_id) REFERENCES public.terrenos(id) ON DELETE CASCADE;


--
-- Name: favoritos favoritos_usuario_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.favoritos
    ADD CONSTRAINT favoritos_usuario_id_fkey FOREIGN KEY (usuario_id) REFERENCES public.usuarios(id);


--
-- Name: usuarios fk_usuarios_suscripcion_actual; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT fk_usuarios_suscripcion_actual FOREIGN KEY (suscripcion_actual_id) REFERENCES public.suscripciones(id) ON DELETE SET NULL;


--
-- Name: imagenes_terreno imagenes_terreno_terreno_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_terreno
    ADD CONSTRAINT imagenes_terreno_terreno_id_fkey FOREIGN KEY (terreno_id) REFERENCES public.terrenos(id) ON DELETE CASCADE;


--
-- Name: leads_terrenos leads_terrenos_comprador_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.leads_terrenos
    ADD CONSTRAINT leads_terrenos_comprador_id_fkey FOREIGN KEY (comprador_id) REFERENCES public.usuarios(id) ON DELETE CASCADE;


--
-- Name: leads_terrenos leads_terrenos_terreno_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.leads_terrenos
    ADD CONSTRAINT leads_terrenos_terreno_id_fkey FOREIGN KEY (terreno_id) REFERENCES public.terrenos(id) ON DELETE CASCADE;


--
-- Name: leads_terrenos leads_terrenos_vendedor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.leads_terrenos
    ADD CONSTRAINT leads_terrenos_vendedor_id_fkey FOREIGN KEY (vendedor_id) REFERENCES public.usuarios(id) ON DELETE CASCADE;


--
-- Name: mensajes mensajes_conversacion_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mensajes
    ADD CONSTRAINT mensajes_conversacion_id_fkey FOREIGN KEY (conversacion_id) REFERENCES public.conversaciones(id) ON DELETE CASCADE;


--
-- Name: mensajes mensajes_remitente_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mensajes
    ADD CONSTRAINT mensajes_remitente_id_fkey FOREIGN KEY (remitente_id) REFERENCES public.usuarios(id) ON DELETE CASCADE;


--
-- Name: notificaciones notificaciones_usuario_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notificaciones
    ADD CONSTRAINT notificaciones_usuario_id_fkey FOREIGN KEY (usuario_id) REFERENCES public.usuarios(id) ON DELETE CASCADE;


--
-- Name: revisiones_terrenos revisiones_terrenos_admin_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.revisiones_terrenos
    ADD CONSTRAINT revisiones_terrenos_admin_id_fkey FOREIGN KEY (admin_id) REFERENCES public.usuarios(id) ON DELETE CASCADE;


--
-- Name: revisiones_terrenos revisiones_terrenos_terreno_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.revisiones_terrenos
    ADD CONSTRAINT revisiones_terrenos_terreno_id_fkey FOREIGN KEY (terreno_id) REFERENCES public.terrenos(id) ON DELETE CASCADE;


--
-- Name: suscripciones suscripciones_asignada_por_admin_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.suscripciones
    ADD CONSTRAINT suscripciones_asignada_por_admin_id_fkey FOREIGN KEY (asignada_por_admin_id) REFERENCES public.usuarios(id) ON DELETE SET NULL;


--
-- Name: suscripciones_historial suscripciones_historial_ejecutado_por_admin_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.suscripciones_historial
    ADD CONSTRAINT suscripciones_historial_ejecutado_por_admin_id_fkey FOREIGN KEY (ejecutado_por_admin_id) REFERENCES public.usuarios(id) ON DELETE SET NULL;


--
-- Name: suscripciones_historial suscripciones_historial_plan_anterior_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.suscripciones_historial
    ADD CONSTRAINT suscripciones_historial_plan_anterior_id_fkey FOREIGN KEY (plan_anterior_id) REFERENCES public.planes_suscripcion(id) ON DELETE SET NULL;


--
-- Name: suscripciones_historial suscripciones_historial_plan_nuevo_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.suscripciones_historial
    ADD CONSTRAINT suscripciones_historial_plan_nuevo_id_fkey FOREIGN KEY (plan_nuevo_id) REFERENCES public.planes_suscripcion(id) ON DELETE SET NULL;


--
-- Name: suscripciones_historial suscripciones_historial_suscripcion_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.suscripciones_historial
    ADD CONSTRAINT suscripciones_historial_suscripcion_id_fkey FOREIGN KEY (suscripcion_id) REFERENCES public.suscripciones(id) ON DELETE CASCADE;


--
-- Name: suscripciones_historial suscripciones_historial_usuario_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.suscripciones_historial
    ADD CONSTRAINT suscripciones_historial_usuario_id_fkey FOREIGN KEY (usuario_id) REFERENCES public.usuarios(id) ON DELETE CASCADE;


--
-- Name: suscripciones suscripciones_plan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.suscripciones
    ADD CONSTRAINT suscripciones_plan_id_fkey FOREIGN KEY (plan_id) REFERENCES public.planes_suscripcion(id) ON DELETE SET NULL;


--
-- Name: suscripciones suscripciones_usuario_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.suscripciones
    ADD CONSTRAINT suscripciones_usuario_id_fkey FOREIGN KEY (usuario_id) REFERENCES public.usuarios(id) ON DELETE CASCADE;


--
-- Name: terreno_documentos terreno_documentos_terreno_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.terreno_documentos
    ADD CONSTRAINT terreno_documentos_terreno_id_fkey FOREIGN KEY (terreno_id) REFERENCES public.terrenos(id) ON DELETE CASCADE;


--
-- Name: terreno_imagenes terreno_imagenes_terreno_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.terreno_imagenes
    ADD CONSTRAINT terreno_imagenes_terreno_id_fkey FOREIGN KEY (terreno_id) REFERENCES public.terrenos(id) ON DELETE CASCADE;


--
-- Name: terreno_servicios terreno_servicios_servicio_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.terreno_servicios
    ADD CONSTRAINT terreno_servicios_servicio_id_fkey FOREIGN KEY (servicio_id) REFERENCES public.servicios(id);


--
-- Name: terreno_servicios terreno_servicios_terreno_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.terreno_servicios
    ADD CONSTRAINT terreno_servicios_terreno_id_fkey FOREIGN KEY (terreno_id) REFERENCES public.terrenos(id) ON DELETE CASCADE;


--
-- Name: terrenos terrenos_usuario_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.terrenos
    ADD CONSTRAINT terrenos_usuario_id_fkey FOREIGN KEY (usuario_id) REFERENCES public.usuarios(id);


--
-- Name: visitas_terreno visitas_terreno_terreno_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.visitas_terreno
    ADD CONSTRAINT visitas_terreno_terreno_id_fkey FOREIGN KEY (terreno_id) REFERENCES public.terrenos(id) ON DELETE CASCADE;


--
-- Name: visitas_terreno visitas_terreno_usuario_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.visitas_terreno
    ADD CONSTRAINT visitas_terreno_usuario_id_fkey FOREIGN KEY (usuario_id) REFERENCES public.usuarios(id);


--
-- PostgreSQL database dump complete
--

\unrestrict 6UB6KQ4y84xCL3LnsOJVLFeBujcXgLUpzuyB3HM1y7fTDZWqDgfjv12eTQjfBc3

