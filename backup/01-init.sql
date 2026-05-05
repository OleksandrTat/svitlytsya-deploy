--
-- PostgreSQL database dump
--

\restrict 8FSZ6kOs6Eip6bDpdJR3kFolF0qz1Dr8hvHz1iRPonmMNUSWUJKvFcCnCGDcfP6

-- Dumped from database version 17.6
-- Dumped by pg_dump version 17.9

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

CREATE SCHEMA IF NOT EXISTS public;


--
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON SCHEMA public IS 'standard public schema';


--
-- Name: audit_action; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.audit_action AS ENUM (
    'INSERT',
    'UPDATE',
    'DELETE',
    'LOGIN',
    'LOGOUT',
    'EXPORT'
);


--
-- Name: audit_actor_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.audit_actor_type AS ENUM (
    'admin',
    'client',
    'system',
    'anonymous'
);


--
-- Name: blog_comment_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.blog_comment_status AS ENUM (
    'pending',
    'approved',
    'rejected'
);


--
-- Name: chat_role; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.chat_role AS ENUM (
    'user',
    'assistant'
);


--
-- Name: deal_message_channel; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.deal_message_channel AS ENUM (
    'internal',
    'viber',
    'whatsapp',
    'email',
    'phone_note'
);


--
-- Name: deal_message_sender; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.deal_message_sender AS ENUM (
    'client',
    'admin',
    'system'
);


--
-- Name: deal_priority; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.deal_priority AS ENUM (
    'normal',
    'urgent'
);


--
-- Name: deal_stage; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.deal_stage AS ENUM (
    'lead',
    'contacted',
    'quoted',
    'consulting',
    'design',
    'approved',
    'production',
    'ready',
    'installation',
    'completed',
    'lost',
    'archived'
);


--
-- Name: formula_component_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.formula_component_type AS ENUM (
    'material',
    'consumable',
    'labor',
    'overhead',
    'tax',
    'margin'
);


--
-- Name: inquiry_channel; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.inquiry_channel AS ENUM (
    'web_form',
    'ai_chat',
    'phone',
    'direct',
    'referral'
);


--
-- Name: inquiry_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.inquiry_status AS ENUM (
    'new',
    'in_progress',
    'done',
    'archived',
    'contacted',
    'quoted',
    'won',
    'lost'
);


--
-- Name: order_document_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.order_document_type AS ENUM (
    'contract',
    'act'
);


--
-- Name: order_message_sender_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.order_message_sender_type AS ENUM (
    'client',
    'admin'
);


--
-- Name: order_notification_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.order_notification_type AS ENUM (
    'status_changed',
    'photo_added',
    'message_received',
    'order_ready'
);


--
-- Name: order_priority; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.order_priority AS ENUM (
    'normal',
    'urgent'
);


--
-- Name: order_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.order_status AS ENUM (
    'new',
    'consulting',
    'design',
    'approved',
    'production',
    'ready',
    'installation',
    'completed',
    'archived'
);


--
-- Name: price_preset_category; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.price_preset_category AS ENUM (
    'material',
    'consumable',
    'labor',
    'overhead'
);


--
-- Name: pricing_product_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.pricing_product_type AS ENUM (
    'door',
    'furniture',
    'window',
    'restoration'
);


--
-- Name: product_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.product_status AS ENUM (
    'active',
    'draft',
    'archived'
);


--
-- Name: product_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.product_type AS ENUM (
    'door',
    'furniture',
    'window'
);


--
-- Name: support_channel; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.support_channel AS ENUM (
    'internal',
    'email',
    'viber',
    'whatsapp'
);


--
-- Name: support_chat_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.support_chat_status AS ENUM (
    'open',
    'waiting',
    'resolved',
    'closed'
);


--
-- Name: support_message_sender; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.support_message_sender AS ENUM (
    'client',
    'admin',
    'system'
);


--
-- Name: audit_trigger_function(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.audit_trigger_function() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
declare
  actor_kind audit_actor_type;
begin
  actor_kind := case
    when auth.uid() is null then 'system'
    else 'admin'
  end;

  insert into audit_log (
    actor_id,
    actor_type,
    action,
    table_name,
    record_id,
    old_value,
    new_value,
    ip_address,
    user_agent,
    created_at
  ) values (
    auth.uid(),
    actor_kind,
    tg_op::audit_action,
    tg_table_name,
    coalesce(new.id, old.id),
    case when tg_op in ('UPDATE', 'DELETE') then to_jsonb(old) else null end,
    case when tg_op in ('INSERT', 'UPDATE') then to_jsonb(new) else null end,
    null,
    null,
    timezone('utc', now())
  );

  return coalesce(new, old);
end;
$$;


--
-- Name: cleanup_rate_limit_store(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.cleanup_rate_limit_store() RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
begin
  delete from public.rate_limit_store
  where updated_at < timezone('utc', now()) - interval '1 hour';
end;
$$;


--
-- Name: generate_invoice_number(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.generate_invoice_number() RETURNS text
    LANGUAGE plpgsql
    AS $$
declare
  current_year text;
  seq_number bigint;
begin
  current_year := to_char(timezone('utc', now()), 'YYYY');
  seq_number := nextval('invoice_number_seq');
  return format('INV-%s-%s', current_year, lpad(seq_number::text, 4, '0'));
end;
$$;


--
-- Name: generate_order_number(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.generate_order_number() RETURNS text
    LANGUAGE plpgsql
    AS $$
declare
  current_year text;
  seq_number bigint;
begin
  current_year := to_char(timezone('utc', now()), 'YYYY');
  seq_number := nextval('order_number_seq');
  return format('SM-%s-%s', current_year, lpad(seq_number::text, 3, '0'));
end;
$$;


--
-- Name: get_orders_summary(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.get_orders_summary() RETURNS json
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
declare
  result json;
begin
  select json_build_object(
    'total', count(*),
    'active', count(*) filter (where status not in ('completed', 'archived')),
    'completed_this_month', count(*) filter (
      where status = 'completed'
      and date_trunc('month', updated_at) = date_trunc('month', now())
    ),
    'urgent', count(*) filter (where priority = 'urgent' and status not in ('completed', 'archived'))
  )
  into result
  from public.orders;

  return result;
end;
$$;


--
-- Name: get_related_blog_posts(text, text, text[], integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.get_related_blog_posts(current_slug text, post_category text, post_tags text[], result_limit integer DEFAULT 3) RETURNS TABLE(id uuid, title text, slug text, excerpt text, cover_image text, category text, reading_time_min integer, published_at timestamp with time zone, author_name text)
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
BEGIN
  RETURN QUERY
  SELECT
    bp.id, bp.title, bp.slug, bp.excerpt,
    bp.cover_image, bp.category, bp.reading_time_min,
    bp.published_at, bp.author_name
  FROM public.blog_posts bp
  WHERE
    bp.is_published = true
    AND bp.slug != current_slug
    AND (
      bp.category = post_category
      OR bp.tags && post_tags  -- перетин масивів тегів
    )
  ORDER BY
    -- Пости з тієї ж категорії + спільними тегами — найвища пріоритетність
    (CASE WHEN bp.category = post_category THEN 1 ELSE 0 END +
     array_length(ARRAY(SELECT unnest(bp.tags) INTERSECT SELECT unnest(post_tags)), 1)) DESC,
    bp.published_at DESC
  LIMIT result_limit;
END;
$$;


--
-- Name: handle_new_user_profile(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.handle_new_user_profile() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
begin
  insert into public.user_profiles (id, display_name)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'name', split_part(new.email, '@', 1))
  )
  on conflict (id) do nothing;

  return new;
end;
$$;


--
-- Name: increment_blog_post_views(text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.increment_blog_post_views(post_slug text) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
BEGIN
  UPDATE public.blog_posts
  SET views_count = views_count + 1
  WHERE slug = post_slug
    AND is_published = true;
END;
$$;


--
-- Name: log_order_status_change(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.log_order_status_change() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
begin
  if (tg_op = 'INSERT') then
    insert into order_status_history (
      order_id, from_status, to_status, comment, is_visible_to_client, created_by, created_at
    ) values (
      new.id, null, new.status, 'Order created', true, auth.uid(), timezone('utc', now())
    );
    return new;
  end if;

  if (tg_op = 'UPDATE' and new.status is distinct from old.status) then
    insert into order_status_history (
      order_id, from_status, to_status, comment, is_visible_to_client, created_by, created_at
    ) values (
      new.id, old.status, new.status, null, new.status <> 'archived', auth.uid(), timezone('utc', now())
    );
  end if;

  return new;
end;
$$;


--
-- Name: search_blog_posts(text, integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.search_blog_posts(search_query text, result_limit integer DEFAULT 10) RETURNS TABLE(id uuid, title text, slug text, excerpt text, cover_image text, category text, tags text[], reading_time_min integer, published_at timestamp with time zone, author_name text, rank real)
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
BEGIN
  RETURN QUERY
  SELECT
    bp.id,
    bp.title,
    bp.slug,
    bp.excerpt,
    bp.cover_image,
    bp.category,
    bp.tags,
    bp.reading_time_min,
    bp.published_at,
    bp.author_name,
    ts_rank(
      to_tsvector('simple', coalesce(bp.title, '') || ' ' || coalesce(bp.excerpt, '') || ' ' || coalesce(bp.content, '')),
      plainto_tsquery('simple', search_query)
    ) AS rank
  FROM public.blog_posts bp
  WHERE
    bp.is_published = true
    AND to_tsvector('simple', coalesce(bp.title, '') || ' ' || coalesce(bp.excerpt, '') || ' ' || coalesce(bp.content, ''))
      @@ plainto_tsquery('simple', search_query)
  ORDER BY rank DESC, bp.published_at DESC
  LIMIT result_limit;
END;
$$;


--
-- Name: services_set_updated_at(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.services_set_updated_at() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
begin
  new.updated_at := timezone('utc', now());
  return new;
end;
$$;


--
-- Name: set_blog_post_metadata(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.set_blog_post_metadata() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
begin
  if new.is_published and (tg_op = 'INSERT' or not coalesce(old.is_published, false)) then
    new.published_at := coalesce(new.published_at, timezone('utc', now()));
  end if;

  if not new.is_published then
    new.published_at := null;
  end if;

  new.updated_at := timezone('utc', now());
  return new;
end;
$$;


--
-- Name: set_blog_published_at(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.set_blog_published_at() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  IF NEW.is_published = true AND NEW.published_at IS NULL THEN
    NEW.published_at = timezone('utc', now());
  ELSIF NEW.is_published = false AND OLD.is_published = true THEN
    -- Unpublishing clears the timestamp; republishing will restamp.
    NEW.published_at = NULL;
  END IF;
  RETURN NEW;
END;
$$;


--
-- Name: set_blog_published_at_on_insert(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.set_blog_published_at_on_insert() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  IF NEW.is_published = true AND NEW.published_at IS NULL THEN
    NEW.published_at = now();
  END IF;
  RETURN NEW;
END;
$$;


--
-- Name: set_updated_at(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.set_updated_at() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  NEW.updated_at = timezone('utc', now());
  RETURN NEW;
END;
$$;


--
-- Name: sync_product_material_junction(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.sync_product_material_junction() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  -- Auto-seed missing material slugs
  INSERT INTO public.materials (slug, label_uk)
  SELECT DISTINCT m, m
  FROM unnest(COALESCE(NEW.materials, ARRAY[]::text[])) AS m
  WHERE m IS NOT NULL AND m <> ''
  ON CONFLICT (slug) DO NOTHING;

  DELETE FROM public.product_materials
  WHERE product_id = NEW.id
    AND material_slug <> ALL(COALESCE(NEW.materials, ARRAY[]::text[]));

  INSERT INTO public.product_materials (product_id, material_slug)
  SELECT NEW.id, m
  FROM unnest(COALESCE(NEW.materials, ARRAY[]::text[])) AS m
  WHERE m IS NOT NULL AND m <> ''
  ON CONFLICT DO NOTHING;

  RETURN NEW;
END;
$$;


--
-- Name: sync_product_style_junction(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.sync_product_style_junction() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  INSERT INTO public.styles (slug, label_uk)
  SELECT DISTINCT s, s
  FROM unnest(COALESCE(NEW.style, ARRAY[]::text[])) AS s
  WHERE s IS NOT NULL AND s <> ''
  ON CONFLICT (slug) DO NOTHING;

  DELETE FROM public.product_styles
  WHERE product_id = NEW.id
    AND style_slug <> ALL(COALESCE(NEW.style, ARRAY[]::text[]));

  INSERT INTO public.product_styles (product_id, style_slug)
  SELECT NEW.id, s
  FROM unnest(COALESCE(NEW.style, ARRAY[]::text[])) AS s
  WHERE s IS NOT NULL AND s <> ''
  ON CONFLICT DO NOTHING;

  RETURN NEW;
END;
$$;


--
-- Name: toggle_blog_post_like(text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.toggle_blog_post_like(post_slug text) RETURNS integer
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
DECLARE
  new_count integer;
BEGIN
  UPDATE public.blog_posts
  SET likes_count = likes_count + 1
  WHERE slug = post_slug
    AND is_published = true
  RETURNING likes_count INTO new_count;
  
  RETURN COALESCE(new_count, 0);
END;
$$;


--
-- Name: touch_deals_updated_at(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.touch_deals_updated_at() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;


--
-- Name: touch_services_updated_at(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.touch_services_updated_at() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;


--
-- Name: update_chat_session_messages_count(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.update_chat_session_messages_count() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
begin
  update public.ai_chat_sessions
  set
    messages_count = (
      select count(*)
      from public.ai_chat_messages
      where chat_session_id = new.chat_session_id
    ),
    last_message_at = new.created_at
  where id = new.chat_session_id;
  return new;
end;
$$;


--
-- Name: update_invoice_after_payment(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.update_invoice_after_payment() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
declare
  total_paid numeric(12, 2);
  inv record;
begin
  select sum(amount) into total_paid
  from public.payments
  where invoice_id = new.invoice_id;

  select total, due_date into inv
  from public.invoices
  where id = new.invoice_id;

  update public.invoices set
    paid_amount = coalesce(total_paid, 0),
    status = case
      when coalesce(total_paid, 0) >= inv.total then 'paid'
      when coalesce(total_paid, 0) > 0 then 'partial'
      when inv.due_date is not null and inv.due_date < current_date then 'overdue'
      else status
    end,
    paid_at = case
      when coalesce(total_paid, 0) >= inv.total then now()
      else null
    end
  where id = new.invoice_id;

  return new;
end;
$$;


--
-- Name: update_support_chat_last_message(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.update_support_chat_last_message() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
begin
  update public.support_chats
  set last_message_at = new.created_at, status = 'waiting'
  where id = new.chat_id and new.sender_type = 'client';
  return new;
end;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: audit_log; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.audit_log (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    actor_id uuid,
    actor_type public.audit_actor_type DEFAULT 'system'::public.audit_actor_type NOT NULL,
    action public.audit_action NOT NULL,
    table_name text NOT NULL,
    record_id uuid,
    old_value jsonb,
    new_value jsonb,
    ip_address text,
    user_agent text,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);


--
-- Name: blog_categories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.blog_categories (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    slug text NOT NULL,
    label_uk text NOT NULL,
    label_en text,
    sort_order integer DEFAULT 0 NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);


--
-- Name: blog_posts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.blog_posts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    title text NOT NULL,
    slug text NOT NULL,
    excerpt text NOT NULL,
    content text NOT NULL,
    cover_image text,
    category text NOT NULL,
    tags text[] DEFAULT '{}'::text[] NOT NULL,
    reading_time_min integer DEFAULT 1 NOT NULL,
    is_published boolean DEFAULT false NOT NULL,
    published_at timestamp with time zone,
    seo_title text,
    seo_description text,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    author_name text DEFAULT 'Команда Світлиці'::text NOT NULL,
    author_avatar text,
    is_featured boolean DEFAULT false NOT NULL,
    views_count integer DEFAULT 0 NOT NULL,
    likes_count integer DEFAULT 0 NOT NULL,
    related_service_id uuid,
    related_product_id uuid,
    title_en text,
    excerpt_en text,
    content_en text,
    seo_title_en text,
    seo_description_en text,
    author_name_en text,
    CONSTRAINT blog_posts_reading_time_min_check CHECK ((reading_time_min > 0))
);


--
-- Name: blog_stats; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.blog_stats AS
 SELECT count(*) FILTER (WHERE (is_published = true)) AS published_count,
    count(*) FILTER (WHERE (is_published = false)) AS draft_count,
    count(*) FILTER (WHERE ((is_featured = true) AND (is_published = true))) AS featured_count,
    sum(views_count) AS total_views,
    sum(likes_count) AS total_likes,
    count(DISTINCT category) AS categories_count
   FROM public.blog_posts;


--
-- Name: certificates; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.certificates (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    title text NOT NULL,
    issuer text NOT NULL,
    issued_year integer,
    description text,
    image_url text,
    sort_order integer DEFAULT 0 NOT NULL,
    is_published boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    title_en text,
    description_en text,
    issuer_en text,
    seo_title text,
    seo_description text,
    seo_title_en text,
    seo_description_en text
);


--
-- Name: client_invitations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.client_invitations (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    inquiry_id uuid,
    email text NOT NULL,
    status text DEFAULT 'pending'::text NOT NULL,
    invited_by uuid,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    expires_at timestamp with time zone DEFAULT (timezone('utc'::text, now()) + '7 days'::interval) NOT NULL,
    accepted_at timestamp with time zone,
    token_hash text NOT NULL
);


--
-- Name: company_info; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.company_info (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name text DEFAULT 'Світлиця Майстра'::text NOT NULL,
    tagline text,
    description text,
    founded_year integer,
    email text,
    phone text,
    phone_secondary text,
    address text,
    city text DEFAULT 'Київ'::text,
    country text DEFAULT 'Україна'::text,
    working_hours text DEFAULT 'Пн-Пт 9:00-18:00'::text,
    logo_url text,
    og_image_url text,
    social_facebook text,
    social_instagram text,
    social_youtube text,
    social_tiktok text,
    updated_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);


--
-- Name: contacts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.contacts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    phone text,
    email text,
    source text DEFAULT 'manual'::text NOT NULL,
    notes text,
    linked_user_id uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    last_activity_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: deal_messages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.deal_messages (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    deal_id uuid NOT NULL,
    sender_type public.deal_message_sender DEFAULT 'admin'::public.deal_message_sender NOT NULL,
    sender_id uuid,
    channel public.deal_message_channel DEFAULT 'internal'::public.deal_message_channel NOT NULL,
    content text NOT NULL,
    is_read boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: deal_stage_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.deal_stage_history (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    deal_id uuid NOT NULL,
    from_stage public.deal_stage,
    to_stage public.deal_stage NOT NULL,
    comment text,
    created_by uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: deals; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.deals (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    contact_id uuid NOT NULL,
    title text NOT NULL,
    service_type text,
    stage public.deal_stage DEFAULT 'lead'::public.deal_stage NOT NULL,
    priority public.deal_priority DEFAULT 'normal'::public.deal_priority NOT NULL,
    value numeric(12,2),
    expected_date date,
    internal_notes text,
    inquiry_id uuid,
    order_id uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: faq_categories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.faq_categories (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    slug text NOT NULL,
    label_uk text NOT NULL,
    label_en text,
    sort_order integer DEFAULT 0 NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);


--
-- Name: faq_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.faq_items (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    question text NOT NULL,
    answer text NOT NULL,
    category text DEFAULT 'general'::text NOT NULL,
    sort_order integer DEFAULT 0 NOT NULL,
    is_published boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    question_en text,
    answer_en text
);


--
-- Name: formula_components; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.formula_components (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    formula_id uuid NOT NULL,
    type public.formula_component_type NOT NULL,
    label text NOT NULL,
    preset_id uuid,
    expression text NOT NULL,
    condition text,
    sort_order integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    notes text,
    is_discount boolean DEFAULT false NOT NULL
);


--
-- Name: inquiries; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.inquiries (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    phone text,
    email text,
    service_type text NOT NULL,
    message text,
    source_page text,
    status public.inquiry_status DEFAULT 'new'::public.inquiry_status NOT NULL,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    configuration jsonb,
    channel public.inquiry_channel DEFAULT 'web_form'::public.inquiry_channel NOT NULL,
    contact_id uuid
);


--
-- Name: invoice_number_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.invoice_number_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: materials; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.materials (
    slug text NOT NULL,
    label_uk text NOT NULL,
    label_en text,
    sort_order integer DEFAULT 0 NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);


--
-- Name: newsletter_subscribers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.newsletter_subscribers (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    email text NOT NULL,
    name text,
    status text DEFAULT 'active'::text NOT NULL,
    source text DEFAULT 'website'::text,
    subscribed_at timestamp with time zone DEFAULT now() NOT NULL,
    unsubscribed_at timestamp with time zone,
    CONSTRAINT newsletter_subscribers_status_check CHECK ((status = ANY (ARRAY['active'::text, 'unsubscribed'::text, 'bounced'::text])))
);


--
-- Name: order_messages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.order_messages (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    order_id uuid NOT NULL,
    sender_type public.order_message_sender_type NOT NULL,
    sender_id uuid,
    content text NOT NULL,
    attachment_url text,
    is_read boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);


--
-- Name: order_number_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.order_number_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: order_status_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.order_status_history (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    order_id uuid NOT NULL,
    from_status public.order_status,
    to_status public.order_status NOT NULL,
    comment text,
    is_visible_to_client boolean DEFAULT true NOT NULL,
    created_by uuid,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);


--
-- Name: orders; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.orders (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    order_number text DEFAULT public.generate_order_number() NOT NULL,
    inquiry_id uuid,
    user_id uuid,
    status public.order_status DEFAULT 'new'::public.order_status NOT NULL,
    expected_date date,
    actual_date date,
    internal_notes text,
    priority public.order_priority DEFAULT 'normal'::public.order_priority NOT NULL,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    product_id uuid
);


--
-- Name: products; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.products (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    title text NOT NULL,
    slug text NOT NULL,
    description text NOT NULL,
    short_description text,
    category text NOT NULL,
    materials text[] DEFAULT '{}'::text[] NOT NULL,
    style text[] DEFAULT '{}'::text[] NOT NULL,
    cover_image text,
    images text[] DEFAULT '{}'::text[] NOT NULL,
    price_from numeric(12,2),
    formula_id uuid,
    status public.product_status DEFAULT 'draft'::public.product_status NOT NULL,
    sort_order integer DEFAULT 0 NOT NULL,
    is_featured boolean DEFAULT false NOT NULL,
    seo_title text,
    seo_description text,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    priority integer DEFAULT 5 NOT NULL,
    model_3d_url text,
    usdz_url text,
    title_en text,
    description_en text,
    short_description_en text,
    seo_title_en text,
    seo_description_en text,
    CONSTRAINT products_priority_check CHECK (((priority >= 1) AND (priority <= 10)))
);


--
-- Name: user_profiles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_profiles (
    id uuid NOT NULL,
    display_name text,
    avatar_url text,
    bio text,
    account_types text[] DEFAULT '{}'::text[] NOT NULL,
    email_preferences jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    last_seen_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);


--
-- Name: orders_with_clients; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.orders_with_clients AS
 SELECT o.id,
    o.order_number,
    o.status,
    o.priority,
    o.expected_date,
    o.actual_date,
    o.internal_notes,
    o.created_at,
    o.updated_at,
    i.name AS client_name,
    i.phone AS client_phone,
    i.email AS client_email,
    i.service_type,
    up.display_name AS registered_client_name,
    p.title AS product_title
   FROM (((public.orders o
     LEFT JOIN public.inquiries i ON ((i.id = o.inquiry_id)))
     LEFT JOIN public.user_profiles up ON ((up.id = o.user_id)))
     LEFT JOIN public.products p ON ((p.id = o.product_id)));


--
-- Name: price_formulas; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.price_formulas (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    product_type public.pricing_product_type NOT NULL,
    description text,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    user_inputs jsonb DEFAULT '[]'::jsonb NOT NULL
);


--
-- Name: price_presets; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.price_presets (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    category public.price_preset_category NOT NULL,
    unit text NOT NULL,
    value numeric(12,2) NOT NULL,
    currency text DEFAULT 'UAH'::text NOT NULL,
    notes text,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    variable_key text NOT NULL,
    CONSTRAINT price_presets_value_check CHECK ((value >= (0)::numeric))
);


--
-- Name: product_categories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_categories (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    slug text NOT NULL,
    label_uk text NOT NULL,
    label_en text,
    sort_order integer DEFAULT 0 NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);


--
-- Name: product_materials; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_materials (
    product_id uuid NOT NULL,
    material_slug text NOT NULL
);


--
-- Name: product_styles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_styles (
    product_id uuid NOT NULL,
    style_slug text NOT NULL
);


--
-- Name: rate_limit_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rate_limit_events (
    key text NOT NULL,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);


--
-- Name: saved_configurations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.saved_configurations (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    session_id text,
    user_id uuid,
    product_type public.product_type NOT NULL,
    configuration jsonb DEFAULT '{}'::jsonb NOT NULL,
    name text,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    CONSTRAINT saved_configurations_check CHECK (((session_id IS NOT NULL) OR (user_id IS NOT NULL)))
);


--
-- Name: service_categories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.service_categories (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    slug text NOT NULL,
    label_uk text NOT NULL,
    label_en text,
    sort_order integer DEFAULT 0 NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);


--
-- Name: services; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.services (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    title text NOT NULL,
    slug text NOT NULL,
    short_description text NOT NULL,
    description text NOT NULL,
    process_steps jsonb DEFAULT '[]'::jsonb NOT NULL,
    cover_image text,
    sort_order integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    tagline text,
    icon text,
    gallery text[] DEFAULT '{}'::text[] NOT NULL,
    category text DEFAULT 'production'::text NOT NULL,
    features jsonb DEFAULT '[]'::jsonb NOT NULL,
    price_from numeric(12,2),
    price_unit text DEFAULT 'грн'::text,
    duration_days_from integer,
    duration_days_to integer,
    is_active boolean DEFAULT true NOT NULL,
    is_featured boolean DEFAULT false NOT NULL,
    seo_title text,
    seo_description text,
    title_en text,
    tagline_en text,
    short_description_en text,
    description_en text,
    seo_title_en text,
    seo_description_en text,
    features_en jsonb,
    process_steps_en jsonb,
    price_unit_en text,
    CONSTRAINT services_duration_days_order CHECK (((duration_days_from IS NULL) OR (duration_days_to IS NULL) OR (duration_days_from <= duration_days_to))),
    CONSTRAINT services_duration_days_positive CHECK ((((duration_days_from IS NULL) OR (duration_days_from > 0)) AND ((duration_days_to IS NULL) OR (duration_days_to > 0)))),
    CONSTRAINT services_price_from_non_negative CHECK (((price_from IS NULL) OR (price_from >= (0)::numeric)))
);


--
-- Name: site_settings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.site_settings (
    key text NOT NULL,
    value jsonb NOT NULL,
    description text,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);


--
-- Name: styles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.styles (
    slug text NOT NULL,
    label_uk text NOT NULL,
    label_en text,
    sort_order integer DEFAULT 0 NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);


--
-- Name: support_chats; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.support_chats (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    order_id uuid,
    subject text,
    channel public.support_channel DEFAULT 'internal'::public.support_channel NOT NULL,
    status public.support_chat_status DEFAULT 'open'::public.support_chat_status NOT NULL,
    preferred_contact text,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    last_message_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    resolved_at timestamp with time zone
);


--
-- Name: support_messages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.support_messages (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    chat_id uuid NOT NULL,
    sender_type public.support_message_sender NOT NULL,
    sender_id uuid,
    content text NOT NULL,
    is_read boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);


--
-- Name: team_members; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.team_members (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    name_en text,
    role text,
    role_en text,
    bio text,
    bio_en text,
    photo_url text,
    sort_order integer DEFAULT 0 NOT NULL,
    is_visible boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);


--
-- Name: testimonials; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.testimonials (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    author_name text NOT NULL,
    author_location text,
    content text NOT NULL,
    rating integer NOT NULL,
    is_visible boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    content_en text,
    product_id uuid,
    author_location_en text,
    CONSTRAINT testimonials_rating_check CHECK (((rating >= 1) AND (rating <= 5)))
);


--
-- Name: wishlist_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.wishlist_items (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    product_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Data for Name: audit_log; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.audit_log (id, actor_id, actor_type, action, table_name, record_id, old_value, new_value, ip_address, user_agent, created_at) FROM stdin;
1b648008-6758-48f1-bf13-75a9c2d799af	\N	system	INSERT	orders	f9d2f554-e5b2-4d29-a728-abeb20896673	\N	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "new", "user_id": null, "priority": "urgent", "created_at": "2026-02-27T12:00:10.391133+00:00", "inquiry_id": "5fddbe96-6c58-4d0e-93a2-eb55e0f2029b", "updated_at": "2026-02-27T12:00:10.391133+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-02-21", "internal_notes": null}	\N	\N	2026-02-27 12:00:10.391133+00
0fe45f33-9ea1-4c97-8e9d-b119e217ee97	\N	system	INSERT	inquiries	c9876585-696f-4680-8fec-0444788dac57	\N	{"id": "c9876585-696f-4680-8fec-0444788dac57", "name": "OLEKSANDR TATARYN", "email": "user1@example.com", "phone": "+380670000001", "status": "new", "message": "мукму вииіуеиваим уікиівам укиуіиапчви иеукі м", "created_at": "2026-02-27T12:15:30.49538+00:00", "source_page": "/contact", "service_type": "Реставрація", "configuration": null, "project_ref_id": null, "chat_session_id": null}	\N	\N	2026-02-27 12:15:30.49538+00
5cca176c-fd2d-404c-acaf-cff7f6107337	\N	system	UPDATE	inquiries	c3fa1561-bc6a-4295-b245-693cb58f2879	{"id": "c3fa1561-bc6a-4295-b245-693cb58f2879", "name": "Максим", "email": "user2@example.com", "phone": "+380670000001", "status": "new", "message": "fefe", "created_at": "2026-02-27T09:57:04.660815+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": null, "project_ref_id": null, "chat_session_id": null}	{"id": "c3fa1561-bc6a-4295-b245-693cb58f2879", "name": "Максим", "email": "user2@example.com", "phone": "+380670000001", "status": "archived", "message": "fefe", "created_at": "2026-02-27T09:57:04.660815+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": null, "project_ref_id": null, "chat_session_id": null}	\N	\N	2026-02-27 12:15:58.169399+00
43cc11ef-600b-41a0-afc0-592313a95251	\N	system	INSERT	projects	d90c1bf6-4d77-4668-9fb8-72ed0b757270	\N	{"id": "d90c1bf6-4d77-4668-9fb8-72ed0b757270", "slug": "Дуб", "style": ["Модерн", "Класика"], "title": "Двері1", "images": [], "status": "public", "category": "doors", "location": "Ternopil", "materials": ["Дуб", "Береза"], "created_at": "2026-02-27T12:18:57.553409+00:00", "dimensions": "180x90", "updated_at": "2026-02-27T12:18:57.553409+00:00", "cover_image": "https://tse2.mm.bing.net/th/id/OIP.I28Pey4rvOR-anB00AAP1wHaDf?rs=1&pid=ImgDetMain&o=7&rm=3", "description": "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum.", "is_featured": true, "completed_at": "2026-02-27", "duration_days": 40, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-27 12:18:57.553409+00
6ebd5c70-bd1c-4321-a59e-acc43ce46bc8	\N	system	INSERT	projects	10000000-0000-4000-8000-000000000001	\N	{"id": "10000000-0000-4000-8000-000000000001", "slug": "oak-entrance-door", "style": ["класика"], "title": "Вхідні дубові двері", "images": ["https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T10:58:58.369+00:00", "dimensions": "1100 x 2300 мм", "updated_at": "2026-02-28T10:58:58.369+00:00", "cover_image": "https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "description": "Вхідний блок з масиву дуба.", "is_featured": true, "completed_at": "2025-11-17", "duration_days": 24, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 10:58:58.422679+00
bf259cb2-6f39-4c6b-9815-1dea4bcf0d04	\N	system	INSERT	projects	10000000-0000-4000-8000-000000000002	\N	{"id": "10000000-0000-4000-8000-000000000002", "slug": "ash-kitchen-set", "style": ["мінімалізм"], "title": "Кухня з ясеня", "images": ["https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "furniture", "location": "Львів", "materials": ["ясен", "скло"], "created_at": "2026-02-28T10:58:58.369+00:00", "dimensions": "3.8м + 2.1м", "updated_at": "2026-02-28T10:58:58.369+00:00", "cover_image": "https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80", "description": "Кухонний комплект під індивідуальні розміри.", "is_featured": true, "completed_at": "2025-09-03", "duration_days": 31, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 10:58:58.422679+00
321fbf94-ea06-466f-a259-8ea610dbf39f	\N	system	INSERT	projects	10000000-0000-4000-8000-000000000003	\N	{"id": "10000000-0000-4000-8000-000000000003", "slug": "panoramic-pvc-windows", "style": ["модерн"], "title": "Панорамні ПВХ вікна", "images": ["https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "windows", "location": "Дніпро", "materials": ["ПВХ", "скло"], "created_at": "2026-02-28T10:58:58.369+00:00", "dimensions": "2400 x 2100 мм", "updated_at": "2026-02-28T10:58:58.369+00:00", "cover_image": "https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80", "description": "Енергоефективні віконні системи.", "is_featured": true, "completed_at": "2025-07-21", "duration_days": 12, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 10:58:58.422679+00
5e58be19-9107-4a40-8da6-975fb9b08622	\N	system	INSERT	projects	10000000-0000-4000-8000-000000000004	\N	{"id": "10000000-0000-4000-8000-000000000004", "slug": "office-doors-nda", "style": ["мінімалізм"], "title": "Офісні двері під NDA", "images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80"], "status": "nda", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T10:58:58.369+00:00", "dimensions": "1200 x 2400 мм", "updated_at": "2026-02-28T10:58:58.369+00:00", "cover_image": "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80", "description": "Проєкт з обмеженим публічним доступом.", "is_featured": false, "completed_at": "2024-12-11", "duration_days": 21, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 10:58:58.422679+00
008a11b8-40e5-4701-926b-bd3fa368d968	\N	system	INSERT	inquiries	30000000-0000-4000-8000-000000000001	\N	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "message": "Потрібні вхідні дубові двері.", "created_at": "2026-02-28T10:59:18.196+00:00", "source_page": "/catalog/oak-entrance-door", "service_type": "Двері", "configuration": null, "project_ref_id": "10000000-0000-4000-8000-000000000001", "chat_session_id": null}	\N	\N	2026-02-28 10:59:18.938164+00
5ad1acdb-e04b-4f17-b6d2-358a68348c1b	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000001	{"id": "10000000-0000-4000-8000-000000000001", "slug": "oak-entrance-door", "style": ["класика"], "title": "Вхідні дубові двері", "images": ["https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T10:58:58.369+00:00", "dimensions": "1100 x 2300 мм", "updated_at": "2026-02-28T10:58:58.369+00:00", "cover_image": "https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "description": "Вхідний блок з масиву дуба.", "is_featured": true, "completed_at": "2025-11-17", "duration_days": 24, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000001", "slug": "oak-entrance-door", "style": ["класика"], "title": "Вхідні дубові двері", "images": ["https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T10:59:18.196+00:00", "dimensions": "1100 x 2300 мм", "updated_at": "2026-02-28T10:59:18.194856+00:00", "cover_image": "https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "description": "Вхідний блок з масиву дуба.", "is_featured": true, "completed_at": "2025-11-17", "duration_days": 24, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 10:59:18.194856+00
121333b9-fec1-4cf6-8caa-d747f8a22584	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000002	{"id": "10000000-0000-4000-8000-000000000002", "slug": "ash-kitchen-set", "style": ["мінімалізм"], "title": "Кухня з ясеня", "images": ["https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "furniture", "location": "Львів", "materials": ["ясен", "скло"], "created_at": "2026-02-28T10:58:58.369+00:00", "dimensions": "3.8м + 2.1м", "updated_at": "2026-02-28T10:58:58.369+00:00", "cover_image": "https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80", "description": "Кухонний комплект під індивідуальні розміри.", "is_featured": true, "completed_at": "2025-09-03", "duration_days": 31, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000002", "slug": "ash-kitchen-set", "style": ["мінімалізм"], "title": "Кухня з ясеня", "images": ["https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "furniture", "location": "Львів", "materials": ["ясен", "скло"], "created_at": "2026-02-28T10:59:18.196+00:00", "dimensions": "3.8м + 2.1м", "updated_at": "2026-02-28T10:59:18.194856+00:00", "cover_image": "https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80", "description": "Кухонний комплект під індивідуальні розміри.", "is_featured": true, "completed_at": "2025-09-03", "duration_days": 31, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 10:59:18.194856+00
fbb99108-3f5d-478f-a054-36952537f50a	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000003	{"id": "10000000-0000-4000-8000-000000000003", "slug": "panoramic-pvc-windows", "style": ["модерн"], "title": "Панорамні ПВХ вікна", "images": ["https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "windows", "location": "Дніпро", "materials": ["ПВХ", "скло"], "created_at": "2026-02-28T10:58:58.369+00:00", "dimensions": "2400 x 2100 мм", "updated_at": "2026-02-28T10:58:58.369+00:00", "cover_image": "https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80", "description": "Енергоефективні віконні системи.", "is_featured": true, "completed_at": "2025-07-21", "duration_days": 12, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000003", "slug": "panoramic-pvc-windows", "style": ["модерн"], "title": "Панорамні ПВХ вікна", "images": ["https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "windows", "location": "Дніпро", "materials": ["ПВХ", "скло"], "created_at": "2026-02-28T10:59:18.196+00:00", "dimensions": "2400 x 2100 мм", "updated_at": "2026-02-28T10:59:18.194856+00:00", "cover_image": "https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80", "description": "Енергоефективні віконні системи.", "is_featured": true, "completed_at": "2025-07-21", "duration_days": 12, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 10:59:18.194856+00
352e310e-6a19-4e0a-808d-fa44557ed56b	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000004	{"id": "10000000-0000-4000-8000-000000000004", "slug": "office-doors-nda", "style": ["мінімалізм"], "title": "Офісні двері під NDA", "images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80"], "status": "nda", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T10:58:58.369+00:00", "dimensions": "1200 x 2400 мм", "updated_at": "2026-02-28T10:58:58.369+00:00", "cover_image": "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80", "description": "Проєкт з обмеженим публічним доступом.", "is_featured": false, "completed_at": "2024-12-11", "duration_days": 21, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000004", "slug": "office-doors-nda", "style": ["мінімалізм"], "title": "Офісні двері під NDA", "images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80"], "status": "nda", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T10:59:18.196+00:00", "dimensions": "1200 x 2400 мм", "updated_at": "2026-02-28T10:59:18.194856+00:00", "cover_image": "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80", "description": "Проєкт з обмеженим публічним доступом.", "is_featured": false, "completed_at": "2024-12-11", "duration_days": 21, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 10:59:18.194856+00
30666652-1a1b-4c31-800f-d1da646d6aa5	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000001	{"id": "10000000-0000-4000-8000-000000000001", "slug": "oak-entrance-door", "style": ["класика"], "title": "Вхідні дубові двері", "images": ["https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T10:59:18.196+00:00", "dimensions": "1100 x 2300 мм", "updated_at": "2026-02-28T10:59:18.194856+00:00", "cover_image": "https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "description": "Вхідний блок з масиву дуба.", "is_featured": true, "completed_at": "2025-11-17", "duration_days": 24, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000001", "slug": "oak-entrance-door", "style": ["класика"], "title": "Вхідні дубові двері", "images": ["https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T10:59:18.196+00:00", "dimensions": "1100 x 2300 мм", "updated_at": "2026-02-28T10:59:18.360604+00:00", "cover_image": "https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "description": "Вхідний блок з масиву дуба.", "is_featured": true, "completed_at": "2025-11-17", "duration_days": 24, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 10:59:18.360604+00
24d70643-b0a3-463e-b117-5e66f52ffdab	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000002	{"id": "10000000-0000-4000-8000-000000000002", "slug": "ash-kitchen-set", "style": ["мінімалізм"], "title": "Кухня з ясеня", "images": ["https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "furniture", "location": "Львів", "materials": ["ясен", "скло"], "created_at": "2026-02-28T10:59:18.196+00:00", "dimensions": "3.8м + 2.1м", "updated_at": "2026-02-28T10:59:18.194856+00:00", "cover_image": "https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80", "description": "Кухонний комплект під індивідуальні розміри.", "is_featured": true, "completed_at": "2025-09-03", "duration_days": 31, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000002", "slug": "ash-kitchen-set", "style": ["мінімалізм"], "title": "Кухня з ясеня", "images": ["https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "furniture", "location": "Львів", "materials": ["ясен", "скло"], "created_at": "2026-02-28T10:59:18.196+00:00", "dimensions": "3.8м + 2.1м", "updated_at": "2026-02-28T10:59:18.460053+00:00", "cover_image": "https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80", "description": "Кухонний комплект під індивідуальні розміри.", "is_featured": true, "completed_at": "2025-09-03", "duration_days": 31, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 10:59:18.460053+00
7b0db7f3-3522-4971-9d6b-fc6a9aa8d845	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000003	{"id": "10000000-0000-4000-8000-000000000003", "slug": "panoramic-pvc-windows", "style": ["модерн"], "title": "Панорамні ПВХ вікна", "images": ["https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "windows", "location": "Дніпро", "materials": ["ПВХ", "скло"], "created_at": "2026-02-28T10:59:18.196+00:00", "dimensions": "2400 x 2100 мм", "updated_at": "2026-02-28T10:59:18.194856+00:00", "cover_image": "https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80", "description": "Енергоефективні віконні системи.", "is_featured": true, "completed_at": "2025-07-21", "duration_days": 12, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000003", "slug": "panoramic-pvc-windows", "style": ["модерн"], "title": "Панорамні ПВХ вікна", "images": ["https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "windows", "location": "Дніпро", "materials": ["ПВХ", "скло"], "created_at": "2026-02-28T10:59:18.196+00:00", "dimensions": "2400 x 2100 мм", "updated_at": "2026-02-28T10:59:18.557496+00:00", "cover_image": "https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80", "description": "Енергоефективні віконні системи.", "is_featured": true, "completed_at": "2025-07-21", "duration_days": 12, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 10:59:18.557496+00
190d19a4-6e75-47af-a007-5030d0913cf1	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000004	{"id": "10000000-0000-4000-8000-000000000004", "slug": "office-doors-nda", "style": ["мінімалізм"], "title": "Офісні двері під NDA", "images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80"], "status": "nda", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T10:59:18.196+00:00", "dimensions": "1200 x 2400 мм", "updated_at": "2026-02-28T10:59:18.194856+00:00", "cover_image": "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80", "description": "Проєкт з обмеженим публічним доступом.", "is_featured": false, "completed_at": "2024-12-11", "duration_days": 21, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000004", "slug": "office-doors-nda", "style": ["мінімалізм"], "title": "Офісні двері під NDA", "images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80"], "status": "nda", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T10:59:18.196+00:00", "dimensions": "1200 x 2400 мм", "updated_at": "2026-02-28T10:59:18.647588+00:00", "cover_image": "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80", "description": "Проєкт з обмеженим публічним доступом.", "is_featured": false, "completed_at": "2024-12-11", "duration_days": 21, "privacy_level": "nda_partial", "private_notes": null, "blurred_images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=30"], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 10:59:18.647588+00
88f57628-baaf-4074-b4cb-35a400f2995f	\N	system	INSERT	price_presets	70000000-0000-4000-8000-000000000001	\N	{"id": "70000000-0000-4000-8000-000000000001", "name": "oak_sheet_per_m2", "unit": "м²", "notes": "Дубовий листовий матеріал", "value": 850.00, "category": "material", "currency": "UAH", "created_at": "2026-02-28T10:59:43.559+00:00", "updated_at": "2026-02-28T10:59:43.559+00:00"}	\N	\N	2026-02-28 10:59:44.645452+00
953e0d66-e933-4d17-b7df-97bd3e3f2ef9	\N	system	INSERT	inquiries	30000000-0000-4000-8000-000000000002	\N	{"id": "30000000-0000-4000-8000-000000000002", "name": "Анна Коваль", "email": "anna@example.com", "phone": "+380670000003", "status": "in_progress", "message": "Цікавить кухня з ясеня.", "created_at": "2026-02-28T10:59:18.196+00:00", "source_page": "/constructor/door", "service_type": "Меблі", "configuration": null, "project_ref_id": "10000000-0000-4000-8000-000000000002", "chat_session_id": null}	\N	\N	2026-02-28 10:59:18.938164+00
88bb5864-0a12-456b-be37-8ef5178df5cf	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000004	{"id": "10000000-0000-4000-8000-000000000004", "slug": "office-doors-nda", "style": ["мінімалізм"], "title": "Офісні двері під NDA", "images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80"], "status": "nda", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T10:59:43.559+00:00", "dimensions": "1200 x 2400 мм", "updated_at": "2026-02-28T10:59:43.517344+00:00", "cover_image": "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80", "description": "Проєкт з обмеженим публічним доступом.", "is_featured": false, "completed_at": "2024-12-11", "duration_days": 21, "privacy_level": "nda_partial", "private_notes": null, "blurred_images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=30"], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000004", "slug": "office-doors-nda", "style": ["мінімалізм"], "title": "Офісні двері під NDA", "images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80"], "status": "nda", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T10:59:43.559+00:00", "dimensions": "1200 x 2400 мм", "updated_at": "2026-02-28T10:59:43.90827+00:00", "cover_image": "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80", "description": "Проєкт з обмеженим публічним доступом.", "is_featured": false, "completed_at": "2024-12-11", "duration_days": 21, "privacy_level": "nda_partial", "private_notes": null, "blurred_images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=30"], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 10:59:43.90827+00
3ef9a04b-21e0-4d41-99f6-fdf04b3502b6	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000001	{"id": "10000000-0000-4000-8000-000000000001", "slug": "oak-entrance-door", "style": ["класика"], "title": "Вхідні дубові двері", "images": ["https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T10:59:54.554+00:00", "dimensions": "1100 x 2300 мм", "updated_at": "2026-02-28T10:59:54.505021+00:00", "cover_image": "https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "description": "Вхідний блок з масиву дуба.", "is_featured": true, "completed_at": "2025-11-17", "duration_days": 24, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000001", "slug": "oak-entrance-door", "style": ["класика"], "title": "Вхідні дубові двері", "images": ["https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T10:59:54.554+00:00", "dimensions": "1100 x 2300 мм", "updated_at": "2026-02-28T10:59:54.587784+00:00", "cover_image": "https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "description": "Вхідний блок з масиву дуба.", "is_featured": true, "completed_at": "2025-11-17", "duration_days": 24, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 10:59:54.587784+00
6c85ccf0-9067-4dea-b7da-76fc8604982d	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000001	{"id": "10000000-0000-4000-8000-000000000001", "slug": "oak-entrance-door", "style": ["класика"], "title": "Вхідні дубові двері", "images": ["https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T10:59:18.196+00:00", "dimensions": "1100 x 2300 мм", "updated_at": "2026-02-28T10:59:18.360604+00:00", "cover_image": "https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "description": "Вхідний блок з масиву дуба.", "is_featured": true, "completed_at": "2025-11-17", "duration_days": 24, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000001", "slug": "oak-entrance-door", "style": ["класика"], "title": "Вхідні дубові двері", "images": ["https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T10:59:43.559+00:00", "dimensions": "1100 x 2300 мм", "updated_at": "2026-02-28T10:59:43.517344+00:00", "cover_image": "https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "description": "Вхідний блок з масиву дуба.", "is_featured": true, "completed_at": "2025-11-17", "duration_days": 24, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 10:59:43.517344+00
909801f9-948e-490a-bd32-e5b3dcee4e02	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000002	{"id": "10000000-0000-4000-8000-000000000002", "slug": "ash-kitchen-set", "style": ["мінімалізм"], "title": "Кухня з ясеня", "images": ["https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "furniture", "location": "Львів", "materials": ["ясен", "скло"], "created_at": "2026-02-28T10:59:18.196+00:00", "dimensions": "3.8м + 2.1м", "updated_at": "2026-02-28T10:59:18.460053+00:00", "cover_image": "https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80", "description": "Кухонний комплект під індивідуальні розміри.", "is_featured": true, "completed_at": "2025-09-03", "duration_days": 31, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000002", "slug": "ash-kitchen-set", "style": ["мінімалізм"], "title": "Кухня з ясеня", "images": ["https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "furniture", "location": "Львів", "materials": ["ясен", "скло"], "created_at": "2026-02-28T10:59:43.559+00:00", "dimensions": "3.8м + 2.1м", "updated_at": "2026-02-28T10:59:43.517344+00:00", "cover_image": "https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80", "description": "Кухонний комплект під індивідуальні розміри.", "is_featured": true, "completed_at": "2025-09-03", "duration_days": 31, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 10:59:43.517344+00
657321c8-90e6-47a7-a33d-b15908e23f3d	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000003	{"id": "10000000-0000-4000-8000-000000000003", "slug": "panoramic-pvc-windows", "style": ["модерн"], "title": "Панорамні ПВХ вікна", "images": ["https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "windows", "location": "Дніпро", "materials": ["ПВХ", "скло"], "created_at": "2026-02-28T10:59:18.196+00:00", "dimensions": "2400 x 2100 мм", "updated_at": "2026-02-28T10:59:18.557496+00:00", "cover_image": "https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80", "description": "Енергоефективні віконні системи.", "is_featured": true, "completed_at": "2025-07-21", "duration_days": 12, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000003", "slug": "panoramic-pvc-windows", "style": ["модерн"], "title": "Панорамні ПВХ вікна", "images": ["https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "windows", "location": "Дніпро", "materials": ["ПВХ", "скло"], "created_at": "2026-02-28T10:59:43.559+00:00", "dimensions": "2400 x 2100 мм", "updated_at": "2026-02-28T10:59:43.517344+00:00", "cover_image": "https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80", "description": "Енергоефективні віконні системи.", "is_featured": true, "completed_at": "2025-07-21", "duration_days": 12, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 10:59:43.517344+00
02c42d15-9118-458c-8200-ec3f36c8dcc2	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000004	{"id": "10000000-0000-4000-8000-000000000004", "slug": "office-doors-nda", "style": ["мінімалізм"], "title": "Офісні двері під NDA", "images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80"], "status": "nda", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T10:59:18.196+00:00", "dimensions": "1200 x 2400 мм", "updated_at": "2026-02-28T10:59:18.647588+00:00", "cover_image": "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80", "description": "Проєкт з обмеженим публічним доступом.", "is_featured": false, "completed_at": "2024-12-11", "duration_days": 21, "privacy_level": "nda_partial", "private_notes": null, "blurred_images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=30"], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000004", "slug": "office-doors-nda", "style": ["мінімалізм"], "title": "Офісні двері під NDA", "images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80"], "status": "nda", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T10:59:43.559+00:00", "dimensions": "1200 x 2400 мм", "updated_at": "2026-02-28T10:59:43.517344+00:00", "cover_image": "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80", "description": "Проєкт з обмеженим публічним доступом.", "is_featured": false, "completed_at": "2024-12-11", "duration_days": 21, "privacy_level": "nda_partial", "private_notes": null, "blurred_images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=30"], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 10:59:43.517344+00
011e3025-a334-476d-8c67-8e0b4cffa715	\N	system	INSERT	price_presets	99c5d22c-1aa7-489b-a961-facb07700a07	\N	{"id": "99c5d22c-1aa7-489b-a961-facb07700a07", "name": "Дуб (дошка)", "unit": "м2", "notes": "Ціна за м2 дубової дошки", "value": 1200.00, "category": "material", "currency": "UAH", "created_at": "2026-03-18T15:26:34.64699+00:00", "updated_at": "2026-03-18T15:26:34.64699+00:00", "variable_key": "oak_board"}	\N	\N	2026-03-18 15:26:34.64699+00
6da05d02-d529-436b-a7a6-80c538854523	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000001	{"id": "10000000-0000-4000-8000-000000000001", "slug": "oak-entrance-door", "style": ["класика"], "title": "Вхідні дубові двері", "images": ["https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T10:59:43.559+00:00", "dimensions": "1100 x 2300 мм", "updated_at": "2026-02-28T10:59:43.517344+00:00", "cover_image": "https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "description": "Вхідний блок з масиву дуба.", "is_featured": true, "completed_at": "2025-11-17", "duration_days": 24, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000001", "slug": "oak-entrance-door", "style": ["класика"], "title": "Вхідні дубові двері", "images": ["https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T10:59:43.559+00:00", "dimensions": "1100 x 2300 мм", "updated_at": "2026-02-28T10:59:43.642365+00:00", "cover_image": "https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "description": "Вхідний блок з масиву дуба.", "is_featured": true, "completed_at": "2025-11-17", "duration_days": 24, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 10:59:43.642365+00
28b0f18e-a511-4787-8e07-33e0340af72f	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000003	{"id": "10000000-0000-4000-8000-000000000003", "slug": "panoramic-pvc-windows", "style": ["модерн"], "title": "Панорамні ПВХ вікна", "images": ["https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "windows", "location": "Дніпро", "materials": ["ПВХ", "скло"], "created_at": "2026-02-28T11:00:07.703+00:00", "dimensions": "2400 x 2100 мм", "updated_at": "2026-02-28T11:00:07.65854+00:00", "cover_image": "https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80", "description": "Енергоефективні віконні системи.", "is_featured": true, "completed_at": "2025-07-21", "duration_days": 12, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000003", "slug": "panoramic-pvc-windows", "style": ["модерн"], "title": "Панорамні ПВХ вікна", "images": ["https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "windows", "location": "Дніпро", "materials": ["ПВХ", "скло"], "created_at": "2026-02-28T11:00:07.703+00:00", "dimensions": "2400 x 2100 мм", "updated_at": "2026-02-28T11:00:07.892046+00:00", "cover_image": "https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80", "description": "Енергоефективні віконні системи.", "is_featured": true, "completed_at": "2025-07-21", "duration_days": 12, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 11:00:07.892046+00
1386cbb7-4262-4b6b-8900-164588ee563b	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000001	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "message": "Потрібні вхідні дубові двері.", "created_at": "2026-02-28T11:00:07.703+00:00", "source_page": "/catalog/oak-entrance-door", "service_type": "Двері", "configuration": {"size": "200x90", "color": "natural", "material": "oak", "door_type": "entry", "product_type": "door", "configuration_key": "entry_oak_natural_no-glass_modern_200x90"}, "project_ref_id": "10000000-0000-4000-8000-000000000001", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "message": "Потрібні вхідні дубові двері.", "created_at": "2026-02-28T11:00:07.703+00:00", "source_page": "/catalog/oak-entrance-door", "service_type": "Двері", "configuration": {"size": "200x90", "color": "natural", "material": "oak", "door_type": "entry", "product_type": "door", "configuration_key": "entry_oak_natural_no-glass_modern_200x90"}, "project_ref_id": "10000000-0000-4000-8000-000000000001", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	\N	\N	2026-02-28 11:00:08.406488+00
24545d61-f78d-4ce5-b3b5-d63db117d0a0	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000002	{"id": "10000000-0000-4000-8000-000000000002", "slug": "ash-kitchen-set", "style": ["мінімалізм"], "title": "Кухня з ясеня", "images": ["https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "furniture", "location": "Львів", "materials": ["ясен", "скло"], "created_at": "2026-02-28T10:59:43.559+00:00", "dimensions": "3.8м + 2.1м", "updated_at": "2026-02-28T10:59:43.517344+00:00", "cover_image": "https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80", "description": "Кухонний комплект під індивідуальні розміри.", "is_featured": true, "completed_at": "2025-09-03", "duration_days": 31, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000002", "slug": "ash-kitchen-set", "style": ["мінімалізм"], "title": "Кухня з ясеня", "images": ["https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "furniture", "location": "Львів", "materials": ["ясен", "скло"], "created_at": "2026-02-28T10:59:43.559+00:00", "dimensions": "3.8м + 2.1м", "updated_at": "2026-02-28T10:59:43.735689+00:00", "cover_image": "https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80", "description": "Кухонний комплект під індивідуальні розміри.", "is_featured": true, "completed_at": "2025-09-03", "duration_days": 31, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 10:59:43.735689+00
280b40ad-1d76-4697-a370-5fec85b2099f	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000003	{"id": "10000000-0000-4000-8000-000000000003", "slug": "panoramic-pvc-windows", "style": ["модерн"], "title": "Панорамні ПВХ вікна", "images": ["https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "windows", "location": "Дніпро", "materials": ["ПВХ", "скло"], "created_at": "2026-02-28T10:59:43.559+00:00", "dimensions": "2400 x 2100 мм", "updated_at": "2026-02-28T10:59:43.517344+00:00", "cover_image": "https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80", "description": "Енергоефективні віконні системи.", "is_featured": true, "completed_at": "2025-07-21", "duration_days": 12, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000003", "slug": "panoramic-pvc-windows", "style": ["модерн"], "title": "Панорамні ПВХ вікна", "images": ["https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "windows", "location": "Дніпро", "materials": ["ПВХ", "скло"], "created_at": "2026-02-28T10:59:43.559+00:00", "dimensions": "2400 x 2100 мм", "updated_at": "2026-02-28T10:59:43.816149+00:00", "cover_image": "https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80", "description": "Енергоефективні віконні системи.", "is_featured": true, "completed_at": "2025-07-21", "duration_days": 12, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 10:59:43.816149+00
d5b70748-eb79-439f-b69c-73eb95483791	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000001	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "message": "Потрібні вхідні дубові двері.", "created_at": "2026-02-28T10:59:43.559+00:00", "source_page": "/catalog/oak-entrance-door", "service_type": "Двері", "configuration": null, "project_ref_id": "10000000-0000-4000-8000-000000000001", "chat_session_id": null}	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "message": "Потрібні вхідні дубові двері.", "created_at": "2026-02-28T10:59:43.559+00:00", "source_page": "/catalog/oak-entrance-door", "service_type": "Двері", "configuration": {"size": "200x90", "color": "natural", "material": "oak", "door_type": "entry", "product_type": "door", "configuration_key": "entry_oak_natural_no-glass_modern_200x90"}, "project_ref_id": "10000000-0000-4000-8000-000000000001", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	\N	\N	2026-02-28 10:59:44.381231+00
77ea0445-6f4f-4ee8-a408-ad337a422199	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000001	{"id": "10000000-0000-4000-8000-000000000001", "slug": "oak-entrance-door", "style": ["класика"], "title": "Вхідні дубові двері", "images": ["https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T10:59:43.559+00:00", "dimensions": "1100 x 2300 мм", "updated_at": "2026-02-28T10:59:43.642365+00:00", "cover_image": "https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "description": "Вхідний блок з масиву дуба.", "is_featured": true, "completed_at": "2025-11-17", "duration_days": 24, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000001", "slug": "oak-entrance-door", "style": ["класика"], "title": "Вхідні дубові двері", "images": ["https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T10:59:54.554+00:00", "dimensions": "1100 x 2300 мм", "updated_at": "2026-02-28T10:59:54.505021+00:00", "cover_image": "https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "description": "Вхідний блок з масиву дуба.", "is_featured": true, "completed_at": "2025-11-17", "duration_days": 24, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 10:59:54.505021+00
59b0c446-fe0e-4d8d-9fa4-3cb6866bc6ca	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000002	{"id": "30000000-0000-4000-8000-000000000002", "name": "Анна Коваль", "email": "anna@example.com", "phone": "+380670000003", "status": "in_progress", "message": "Цікавить кухня з ясеня.", "created_at": "2026-02-28T10:59:43.559+00:00", "source_page": "/constructor/door", "service_type": "Меблі", "configuration": null, "project_ref_id": "10000000-0000-4000-8000-000000000002", "chat_session_id": null}	{"id": "30000000-0000-4000-8000-000000000002", "name": "Анна Коваль", "email": "anna@example.com", "phone": "+380670000003", "status": "in_progress", "message": "Цікавить кухня з ясеня.", "created_at": "2026-02-28T10:59:54.554+00:00", "source_page": "/constructor/door", "service_type": "Меблі", "configuration": null, "project_ref_id": "10000000-0000-4000-8000-000000000002", "chat_session_id": null}	\N	\N	2026-02-28 10:59:55.051092+00
74246dcf-af02-441a-8685-a3945015f6e2	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000001	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "message": "Потрібні вхідні дубові двері.", "created_at": "2026-02-28T10:59:18.196+00:00", "source_page": "/catalog/oak-entrance-door", "service_type": "Двері", "configuration": null, "project_ref_id": "10000000-0000-4000-8000-000000000001", "chat_session_id": null}	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "message": "Потрібні вхідні дубові двері.", "created_at": "2026-02-28T10:59:43.559+00:00", "source_page": "/catalog/oak-entrance-door", "service_type": "Двері", "configuration": null, "project_ref_id": "10000000-0000-4000-8000-000000000001", "chat_session_id": null}	\N	\N	2026-02-28 10:59:44.208331+00
e8bda69f-04fa-4ba4-8dec-fc41c892aaaf	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000002	{"id": "30000000-0000-4000-8000-000000000002", "name": "Анна Коваль", "email": "anna@example.com", "phone": "+380670000003", "status": "in_progress", "message": "Цікавить кухня з ясеня.", "created_at": "2026-02-28T10:59:18.196+00:00", "source_page": "/constructor/door", "service_type": "Меблі", "configuration": null, "project_ref_id": "10000000-0000-4000-8000-000000000002", "chat_session_id": null}	{"id": "30000000-0000-4000-8000-000000000002", "name": "Анна Коваль", "email": "anna@example.com", "phone": "+380670000003", "status": "in_progress", "message": "Цікавить кухня з ясеня.", "created_at": "2026-02-28T10:59:43.559+00:00", "source_page": "/constructor/door", "service_type": "Меблі", "configuration": null, "project_ref_id": "10000000-0000-4000-8000-000000000002", "chat_session_id": null}	\N	\N	2026-02-28 10:59:44.208331+00
18f1f829-9032-4b57-910d-108a9815d84f	\N	system	INSERT	price_formulas	71000000-0000-4000-8000-000000000001	\N	{"id": "71000000-0000-4000-8000-000000000001", "name": "door_interior_oak", "is_active": true, "created_at": "2026-02-28T10:59:43.559+00:00", "updated_at": "2026-02-28T10:59:43.559+00:00", "description": "Базова формула дверей", "input_schema": [{"key": "width_m", "type": "number", "unit": "m"}, {"key": "height_m", "type": "number", "unit": "m"}], "product_type": "door"}	\N	\N	2026-02-28 10:59:44.711128+00
c1b0b75a-dcd2-4f58-8a15-7799f190125e	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000002	{"id": "10000000-0000-4000-8000-000000000002", "slug": "ash-kitchen-set", "style": ["мінімалізм"], "title": "Кухня з ясеня", "images": ["https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "furniture", "location": "Львів", "materials": ["ясен", "скло"], "created_at": "2026-02-28T11:00:07.703+00:00", "dimensions": "3.8м + 2.1м", "updated_at": "2026-02-28T11:00:07.65854+00:00", "cover_image": "https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80", "description": "Кухонний комплект під індивідуальні розміри.", "is_featured": true, "completed_at": "2025-09-03", "duration_days": 31, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000002", "slug": "ash-kitchen-set", "style": ["мінімалізм"], "title": "Кухня з ясеня", "images": ["https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "furniture", "location": "Львів", "materials": ["ясен", "скло"], "created_at": "2026-02-28T11:00:07.703+00:00", "dimensions": "3.8м + 2.1м", "updated_at": "2026-02-28T11:00:07.828566+00:00", "cover_image": "https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80", "description": "Кухонний комплект під індивідуальні розміри.", "is_featured": true, "completed_at": "2025-09-03", "duration_days": 31, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 11:00:07.828566+00
9e9699c3-063c-4c9c-bd3d-61947e955774	\N	system	UPDATE	orders	f9d2f554-e5b2-4d29-a728-abeb20896673	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "new", "user_id": null, "priority": "urgent", "created_at": "2026-02-27T12:00:10.391133+00:00", "inquiry_id": "5fddbe96-6c58-4d0e-93a2-eb55e0f2029b", "updated_at": "2026-02-27T12:00:10.391133+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-02-21", "internal_notes": null}	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "production", "user_id": null, "priority": "urgent", "created_at": "2026-02-28T11:00:07.703+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "updated_at": "2026-02-28T11:00:08.875421+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-03-20", "internal_notes": "Клієнт просить тихий замок."}	\N	\N	2026-02-28 11:00:08.875421+00
9a23fedf-972c-4983-a9aa-7904e9c3ca63	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000002	{"id": "10000000-0000-4000-8000-000000000002", "slug": "ash-kitchen-set", "style": ["мінімалізм"], "title": "Кухня з ясеня", "images": ["https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "furniture", "location": "Львів", "materials": ["ясен", "скло"], "created_at": "2026-02-28T10:59:43.559+00:00", "dimensions": "3.8м + 2.1м", "updated_at": "2026-02-28T10:59:43.735689+00:00", "cover_image": "https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80", "description": "Кухонний комплект під індивідуальні розміри.", "is_featured": true, "completed_at": "2025-09-03", "duration_days": 31, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000002", "slug": "ash-kitchen-set", "style": ["мінімалізм"], "title": "Кухня з ясеня", "images": ["https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "furniture", "location": "Львів", "materials": ["ясен", "скло"], "created_at": "2026-02-28T10:59:54.554+00:00", "dimensions": "3.8м + 2.1м", "updated_at": "2026-02-28T10:59:54.505021+00:00", "cover_image": "https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80", "description": "Кухонний комплект під індивідуальні розміри.", "is_featured": true, "completed_at": "2025-09-03", "duration_days": 31, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 10:59:54.505021+00
55204077-1d67-4023-bcc3-1f2228994a2f	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000003	{"id": "10000000-0000-4000-8000-000000000003", "slug": "panoramic-pvc-windows", "style": ["модерн"], "title": "Панорамні ПВХ вікна", "images": ["https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "windows", "location": "Дніпро", "materials": ["ПВХ", "скло"], "created_at": "2026-02-28T10:59:43.559+00:00", "dimensions": "2400 x 2100 мм", "updated_at": "2026-02-28T10:59:43.816149+00:00", "cover_image": "https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80", "description": "Енергоефективні віконні системи.", "is_featured": true, "completed_at": "2025-07-21", "duration_days": 12, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000003", "slug": "panoramic-pvc-windows", "style": ["модерн"], "title": "Панорамні ПВХ вікна", "images": ["https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "windows", "location": "Дніпро", "materials": ["ПВХ", "скло"], "created_at": "2026-02-28T10:59:54.554+00:00", "dimensions": "2400 x 2100 мм", "updated_at": "2026-02-28T10:59:54.505021+00:00", "cover_image": "https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80", "description": "Енергоефективні віконні системи.", "is_featured": true, "completed_at": "2025-07-21", "duration_days": 12, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 10:59:54.505021+00
3b53cd7b-08a0-44a7-86db-f0527eab0bf9	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000004	{"id": "10000000-0000-4000-8000-000000000004", "slug": "office-doors-nda", "style": ["мінімалізм"], "title": "Офісні двері під NDA", "images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80"], "status": "nda", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T10:59:43.559+00:00", "dimensions": "1200 x 2400 мм", "updated_at": "2026-02-28T10:59:43.90827+00:00", "cover_image": "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80", "description": "Проєкт з обмеженим публічним доступом.", "is_featured": false, "completed_at": "2024-12-11", "duration_days": 21, "privacy_level": "nda_partial", "private_notes": null, "blurred_images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=30"], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000004", "slug": "office-doors-nda", "style": ["мінімалізм"], "title": "Офісні двері під NDA", "images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80"], "status": "nda", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T10:59:54.554+00:00", "dimensions": "1200 x 2400 мм", "updated_at": "2026-02-28T10:59:54.505021+00:00", "cover_image": "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80", "description": "Проєкт з обмеженим публічним доступом.", "is_featured": false, "completed_at": "2024-12-11", "duration_days": 21, "privacy_level": "nda_partial", "private_notes": null, "blurred_images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=30"], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 10:59:54.505021+00
e70267db-7a6c-4069-b3e8-61830d40d43c	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000001	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "message": "Потрібні вхідні дубові двері.", "created_at": "2026-02-28T10:59:43.559+00:00", "source_page": "/catalog/oak-entrance-door", "service_type": "Двері", "configuration": {"size": "200x90", "color": "natural", "material": "oak", "door_type": "entry", "product_type": "door", "configuration_key": "entry_oak_natural_no-glass_modern_200x90"}, "project_ref_id": "10000000-0000-4000-8000-000000000001", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "message": "Потрібні вхідні дубові двері.", "created_at": "2026-02-28T10:59:54.554+00:00", "source_page": "/catalog/oak-entrance-door", "service_type": "Двері", "configuration": {"size": "200x90", "color": "natural", "material": "oak", "door_type": "entry", "product_type": "door", "configuration_key": "entry_oak_natural_no-glass_modern_200x90"}, "project_ref_id": "10000000-0000-4000-8000-000000000001", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	\N	\N	2026-02-28 10:59:55.051092+00
d9d47863-bd88-49fe-b421-3015efa86bbd	\N	system	UPDATE	price_presets	70000000-0000-4000-8000-000000000001	{"id": "70000000-0000-4000-8000-000000000001", "name": "oak_sheet_per_m2", "unit": "м²", "notes": "Дубовий листовий матеріал", "value": 850.00, "category": "material", "currency": "UAH", "created_at": "2026-02-28T10:59:43.559+00:00", "updated_at": "2026-02-28T10:59:43.559+00:00"}	{"id": "70000000-0000-4000-8000-000000000001", "name": "oak_sheet_per_m2", "unit": "м²", "notes": "Дубовий листовий матеріал", "value": 850.00, "category": "material", "currency": "UAH", "created_at": "2026-02-28T10:59:54.554+00:00", "updated_at": "2026-02-28T10:59:55.497475+00:00"}	\N	\N	2026-02-28 10:59:55.497475+00
bcd4ea5d-08dc-487b-a8ab-3157fe05a1bb	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000002	{"id": "10000000-0000-4000-8000-000000000002", "slug": "ash-kitchen-set", "style": ["мінімалізм"], "title": "Кухня з ясеня", "images": ["https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "furniture", "location": "Львів", "materials": ["ясен", "скло"], "created_at": "2026-02-28T10:59:54.554+00:00", "dimensions": "3.8м + 2.1м", "updated_at": "2026-02-28T10:59:54.505021+00:00", "cover_image": "https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80", "description": "Кухонний комплект під індивідуальні розміри.", "is_featured": true, "completed_at": "2025-09-03", "duration_days": 31, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000002", "slug": "ash-kitchen-set", "style": ["мінімалізм"], "title": "Кухня з ясеня", "images": ["https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "furniture", "location": "Львів", "materials": ["ясен", "скло"], "created_at": "2026-02-28T10:59:54.554+00:00", "dimensions": "3.8м + 2.1м", "updated_at": "2026-02-28T10:59:54.650148+00:00", "cover_image": "https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80", "description": "Кухонний комплект під індивідуальні розміри.", "is_featured": true, "completed_at": "2025-09-03", "duration_days": 31, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 10:59:54.650148+00
cc4ece56-e9cc-4b05-b77e-e2aaf53b6293	\N	system	UPDATE	price_presets	70000000-0000-4000-8000-000000000001	{"id": "70000000-0000-4000-8000-000000000001", "name": "oak_sheet_per_m2", "unit": "м²", "notes": "Дубовий листовий матеріал", "value": 850.00, "category": "material", "currency": "UAH", "created_at": "2026-02-28T10:59:54.554+00:00", "updated_at": "2026-02-28T10:59:55.497475+00:00"}	{"id": "70000000-0000-4000-8000-000000000001", "name": "oak_sheet_per_m2", "unit": "м²", "notes": "Дубовий листовий матеріал", "value": 850.00, "category": "material", "currency": "UAH", "created_at": "2026-02-28T11:00:07.703+00:00", "updated_at": "2026-02-28T11:00:08.694819+00:00"}	\N	\N	2026-02-28 11:00:08.694819+00
24ac31d9-b427-4908-8c0d-210b0fd7f5a1	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000003	{"id": "10000000-0000-4000-8000-000000000003", "slug": "panoramic-pvc-windows", "style": ["модерн"], "title": "Панорамні ПВХ вікна", "images": ["https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "windows", "location": "Дніпро", "materials": ["ПВХ", "скло"], "created_at": "2026-02-28T10:59:54.554+00:00", "dimensions": "2400 x 2100 мм", "updated_at": "2026-02-28T10:59:54.505021+00:00", "cover_image": "https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80", "description": "Енергоефективні віконні системи.", "is_featured": true, "completed_at": "2025-07-21", "duration_days": 12, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000003", "slug": "panoramic-pvc-windows", "style": ["модерн"], "title": "Панорамні ПВХ вікна", "images": ["https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "windows", "location": "Дніпро", "materials": ["ПВХ", "скло"], "created_at": "2026-02-28T10:59:54.554+00:00", "dimensions": "2400 x 2100 мм", "updated_at": "2026-02-28T10:59:54.706565+00:00", "cover_image": "https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80", "description": "Енергоефективні віконні системи.", "is_featured": true, "completed_at": "2025-07-21", "duration_days": 12, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 10:59:54.706565+00
c939dae7-41ea-49a3-9d86-7407652b3ff9	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000001	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "message": "Потрібні вхідні дубові двері.", "created_at": "2026-02-28T10:59:54.554+00:00", "source_page": "/catalog/oak-entrance-door", "service_type": "Двері", "configuration": {"size": "200x90", "color": "natural", "material": "oak", "door_type": "entry", "product_type": "door", "configuration_key": "entry_oak_natural_no-glass_modern_200x90"}, "project_ref_id": "10000000-0000-4000-8000-000000000001", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "message": "Потрібні вхідні дубові двері.", "created_at": "2026-02-28T10:59:54.554+00:00", "source_page": "/catalog/oak-entrance-door", "service_type": "Двері", "configuration": {"size": "200x90", "color": "natural", "material": "oak", "door_type": "entry", "product_type": "door", "configuration_key": "entry_oak_natural_no-glass_modern_200x90"}, "project_ref_id": "10000000-0000-4000-8000-000000000001", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	\N	\N	2026-02-28 10:59:55.255859+00
8ec8eecc-55d3-4e3a-8132-3b85a5f7c867	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000001	{"id": "10000000-0000-4000-8000-000000000001", "slug": "oak-entrance-door", "style": ["класика"], "title": "Вхідні дубові двері", "images": ["https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T10:59:54.554+00:00", "dimensions": "1100 x 2300 мм", "updated_at": "2026-02-28T10:59:54.587784+00:00", "cover_image": "https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "description": "Вхідний блок з масиву дуба.", "is_featured": true, "completed_at": "2025-11-17", "duration_days": 24, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000001", "slug": "oak-entrance-door", "style": ["класика"], "title": "Вхідні дубові двері", "images": ["https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T11:00:07.703+00:00", "dimensions": "1100 x 2300 мм", "updated_at": "2026-02-28T11:00:07.65854+00:00", "cover_image": "https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "description": "Вхідний блок з масиву дуба.", "is_featured": true, "completed_at": "2025-11-17", "duration_days": 24, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 11:00:07.65854+00
fb7ea340-26fc-4012-a9c4-bb8e356c5359	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000002	{"id": "10000000-0000-4000-8000-000000000002", "slug": "ash-kitchen-set", "style": ["мінімалізм"], "title": "Кухня з ясеня", "images": ["https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "furniture", "location": "Львів", "materials": ["ясен", "скло"], "created_at": "2026-02-28T10:59:54.554+00:00", "dimensions": "3.8м + 2.1м", "updated_at": "2026-02-28T10:59:54.650148+00:00", "cover_image": "https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80", "description": "Кухонний комплект під індивідуальні розміри.", "is_featured": true, "completed_at": "2025-09-03", "duration_days": 31, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000002", "slug": "ash-kitchen-set", "style": ["мінімалізм"], "title": "Кухня з ясеня", "images": ["https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "furniture", "location": "Львів", "materials": ["ясен", "скло"], "created_at": "2026-02-28T11:00:07.703+00:00", "dimensions": "3.8м + 2.1м", "updated_at": "2026-02-28T11:00:07.65854+00:00", "cover_image": "https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80", "description": "Кухонний комплект під індивідуальні розміри.", "is_featured": true, "completed_at": "2025-09-03", "duration_days": 31, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 11:00:07.65854+00
f39b8bd9-4329-4634-a6fa-ba7cedd3f2ab	\N	system	UPDATE	orders	f9d2f554-e5b2-4d29-a728-abeb20896673	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "production", "user_id": null, "priority": "urgent", "created_at": "2026-02-28T11:00:07.703+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "updated_at": "2026-02-28T11:00:08.875421+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-03-20", "internal_notes": "Клієнт просить тихий замок."}	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "production", "user_id": null, "priority": "urgent", "created_at": "2026-02-28T11:01:44.484+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "updated_at": "2026-02-28T11:01:45.75369+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-03-20", "internal_notes": "Клієнт просить тихий замок."}	\N	\N	2026-02-28 11:01:45.75369+00
e1db187d-1513-47de-9fa1-9c1dfab7c3af	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000004	{"id": "10000000-0000-4000-8000-000000000004", "slug": "office-doors-nda", "style": ["мінімалізм"], "title": "Офісні двері під NDA", "images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80"], "status": "nda", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T10:59:54.554+00:00", "dimensions": "1200 x 2400 мм", "updated_at": "2026-02-28T10:59:54.505021+00:00", "cover_image": "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80", "description": "Проєкт з обмеженим публічним доступом.", "is_featured": false, "completed_at": "2024-12-11", "duration_days": 21, "privacy_level": "nda_partial", "private_notes": null, "blurred_images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=30"], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000004", "slug": "office-doors-nda", "style": ["мінімалізм"], "title": "Офісні двері під NDA", "images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80"], "status": "nda", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T10:59:54.554+00:00", "dimensions": "1200 x 2400 мм", "updated_at": "2026-02-28T10:59:54.771462+00:00", "cover_image": "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80", "description": "Проєкт з обмеженим публічним доступом.", "is_featured": false, "completed_at": "2024-12-11", "duration_days": 21, "privacy_level": "nda_partial", "private_notes": null, "blurred_images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=30"], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 10:59:54.771462+00
bd27e427-a7f6-40f7-a96f-288c56dad6f7	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000001	{"id": "10000000-0000-4000-8000-000000000001", "slug": "oak-entrance-door", "style": ["класика"], "title": "Вхідні дубові двері", "images": ["https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T11:00:07.703+00:00", "dimensions": "1100 x 2300 мм", "updated_at": "2026-02-28T11:00:07.65854+00:00", "cover_image": "https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "description": "Вхідний блок з масиву дуба.", "is_featured": true, "completed_at": "2025-11-17", "duration_days": 24, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000001", "slug": "oak-entrance-door", "style": ["класика"], "title": "Вхідні дубові двері", "images": ["https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T11:00:07.703+00:00", "dimensions": "1100 x 2300 мм", "updated_at": "2026-02-28T11:00:07.739284+00:00", "cover_image": "https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "description": "Вхідний блок з масиву дуба.", "is_featured": true, "completed_at": "2025-11-17", "duration_days": 24, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 11:00:07.739284+00
4018e6b7-9a42-4893-8771-006f05d868ec	\N	system	UPDATE	price_formulas	71000000-0000-4000-8000-000000000001	{"id": "71000000-0000-4000-8000-000000000001", "name": "door_interior_oak", "is_active": true, "created_at": "2026-02-28T10:59:43.559+00:00", "updated_at": "2026-02-28T10:59:43.559+00:00", "description": "Базова формула дверей", "input_schema": [{"key": "width_m", "type": "number", "unit": "m"}, {"key": "height_m", "type": "number", "unit": "m"}], "product_type": "door"}	{"id": "71000000-0000-4000-8000-000000000001", "name": "door_interior_oak", "is_active": true, "created_at": "2026-02-28T10:59:54.554+00:00", "updated_at": "2026-02-28T10:59:55.560759+00:00", "description": "Базова формула дверей", "input_schema": [{"key": "width_m", "type": "number", "unit": "m"}, {"key": "height_m", "type": "number", "unit": "m"}], "product_type": "door"}	\N	\N	2026-02-28 10:59:55.560759+00
86a9ddab-8915-4661-a444-2f8f3af60de2	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000003	{"id": "10000000-0000-4000-8000-000000000003", "slug": "panoramic-pvc-windows", "style": ["модерн"], "title": "Панорамні ПВХ вікна", "images": ["https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "windows", "location": "Дніпро", "materials": ["ПВХ", "скло"], "created_at": "2026-02-28T10:59:54.554+00:00", "dimensions": "2400 x 2100 мм", "updated_at": "2026-02-28T10:59:54.706565+00:00", "cover_image": "https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80", "description": "Енергоефективні віконні системи.", "is_featured": true, "completed_at": "2025-07-21", "duration_days": 12, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000003", "slug": "panoramic-pvc-windows", "style": ["модерн"], "title": "Панорамні ПВХ вікна", "images": ["https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "windows", "location": "Дніпро", "materials": ["ПВХ", "скло"], "created_at": "2026-02-28T11:00:07.703+00:00", "dimensions": "2400 x 2100 мм", "updated_at": "2026-02-28T11:00:07.65854+00:00", "cover_image": "https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80", "description": "Енергоефективні віконні системи.", "is_featured": true, "completed_at": "2025-07-21", "duration_days": 12, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 11:00:07.65854+00
da2770f6-2471-4606-bf19-15312e0956ea	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000004	{"id": "10000000-0000-4000-8000-000000000004", "slug": "office-doors-nda", "style": ["мінімалізм"], "title": "Офісні двері під NDA", "images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80"], "status": "nda", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T10:59:54.554+00:00", "dimensions": "1200 x 2400 мм", "updated_at": "2026-02-28T10:59:54.771462+00:00", "cover_image": "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80", "description": "Проєкт з обмеженим публічним доступом.", "is_featured": false, "completed_at": "2024-12-11", "duration_days": 21, "privacy_level": "nda_partial", "private_notes": null, "blurred_images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=30"], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000004", "slug": "office-doors-nda", "style": ["мінімалізм"], "title": "Офісні двері під NDA", "images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80"], "status": "nda", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T11:00:07.703+00:00", "dimensions": "1200 x 2400 мм", "updated_at": "2026-02-28T11:00:07.65854+00:00", "cover_image": "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80", "description": "Проєкт з обмеженим публічним доступом.", "is_featured": false, "completed_at": "2024-12-11", "duration_days": 21, "privacy_level": "nda_partial", "private_notes": null, "blurred_images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=30"], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 11:00:07.65854+00
f56eda61-1916-4d25-a0e9-23dc07ba2e52	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000001	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "message": "Потрібні вхідні дубові двері.", "created_at": "2026-02-28T10:59:54.554+00:00", "source_page": "/catalog/oak-entrance-door", "service_type": "Двері", "configuration": {"size": "200x90", "color": "natural", "material": "oak", "door_type": "entry", "product_type": "door", "configuration_key": "entry_oak_natural_no-glass_modern_200x90"}, "project_ref_id": "10000000-0000-4000-8000-000000000001", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "message": "Потрібні вхідні дубові двері.", "created_at": "2026-02-28T11:00:07.703+00:00", "source_page": "/catalog/oak-entrance-door", "service_type": "Двері", "configuration": {"size": "200x90", "color": "natural", "material": "oak", "door_type": "entry", "product_type": "door", "configuration_key": "entry_oak_natural_no-glass_modern_200x90"}, "project_ref_id": "10000000-0000-4000-8000-000000000001", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	\N	\N	2026-02-28 11:00:08.208832+00
08967c19-c827-42dc-a336-61d8268c2700	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000002	{"id": "30000000-0000-4000-8000-000000000002", "name": "Анна Коваль", "email": "anna@example.com", "phone": "+380670000003", "status": "in_progress", "message": "Цікавить кухня з ясеня.", "created_at": "2026-02-28T10:59:54.554+00:00", "source_page": "/constructor/door", "service_type": "Меблі", "configuration": null, "project_ref_id": "10000000-0000-4000-8000-000000000002", "chat_session_id": null}	{"id": "30000000-0000-4000-8000-000000000002", "name": "Анна Коваль", "email": "anna@example.com", "phone": "+380670000003", "status": "in_progress", "message": "Цікавить кухня з ясеня.", "created_at": "2026-02-28T11:00:07.703+00:00", "source_page": "/constructor/door", "service_type": "Меблі", "configuration": null, "project_ref_id": "10000000-0000-4000-8000-000000000002", "chat_session_id": null}	\N	\N	2026-02-28 11:00:08.208832+00
85f7befc-f034-40ab-b237-f7c638b0de06	\N	system	UPDATE	price_formulas	71000000-0000-4000-8000-000000000001	{"id": "71000000-0000-4000-8000-000000000001", "name": "door_interior_oak", "is_active": true, "created_at": "2026-02-28T10:59:54.554+00:00", "updated_at": "2026-02-28T10:59:55.560759+00:00", "description": "Базова формула дверей", "input_schema": [{"key": "width_m", "type": "number", "unit": "m"}, {"key": "height_m", "type": "number", "unit": "m"}], "product_type": "door"}	{"id": "71000000-0000-4000-8000-000000000001", "name": "door_interior_oak", "is_active": true, "created_at": "2026-02-28T11:00:07.703+00:00", "updated_at": "2026-02-28T11:00:08.751582+00:00", "description": "Базова формула дверей", "input_schema": [{"key": "width_m", "type": "number", "unit": "m"}, {"key": "height_m", "type": "number", "unit": "m"}], "product_type": "door"}	\N	\N	2026-02-28 11:00:08.751582+00
31e9e5e1-ec84-428c-8ef5-60e2eea941b3	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000004	{"id": "10000000-0000-4000-8000-000000000004", "slug": "office-doors-nda", "style": ["мінімалізм"], "title": "Офісні двері під NDA", "images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80"], "status": "nda", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T11:00:07.703+00:00", "dimensions": "1200 x 2400 мм", "updated_at": "2026-02-28T11:00:07.65854+00:00", "cover_image": "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80", "description": "Проєкт з обмеженим публічним доступом.", "is_featured": false, "completed_at": "2024-12-11", "duration_days": 21, "privacy_level": "nda_partial", "private_notes": null, "blurred_images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=30"], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000004", "slug": "office-doors-nda", "style": ["мінімалізм"], "title": "Офісні двері під NDA", "images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80"], "status": "nda", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T11:00:07.703+00:00", "dimensions": "1200 x 2400 мм", "updated_at": "2026-02-28T11:00:07.95225+00:00", "cover_image": "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80", "description": "Проєкт з обмеженим публічним доступом.", "is_featured": false, "completed_at": "2024-12-11", "duration_days": 21, "privacy_level": "nda_partial", "private_notes": null, "blurred_images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=30"], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 11:00:07.95225+00
ff209e3e-1577-4205-97b2-16cb4e10db86	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000001	{"id": "10000000-0000-4000-8000-000000000001", "slug": "oak-entrance-door", "style": ["класика"], "title": "Вхідні дубові двері", "images": ["https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T11:00:07.703+00:00", "dimensions": "1100 x 2300 мм", "updated_at": "2026-02-28T11:00:07.739284+00:00", "cover_image": "https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "description": "Вхідний блок з масиву дуба.", "is_featured": true, "completed_at": "2025-11-17", "duration_days": 24, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000001", "slug": "oak-entrance-door", "style": ["класика"], "title": "Вхідні дубові двері", "images": ["https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T11:01:44.484+00:00", "dimensions": "1100 x 2300 мм", "updated_at": "2026-02-28T11:01:44.482346+00:00", "cover_image": "https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "description": "Вхідний блок з масиву дуба.", "is_featured": true, "completed_at": "2025-11-17", "duration_days": 24, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 11:01:44.482346+00
19af5224-ee3d-4194-967e-b8c5fb1c55bc	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000002	{"id": "10000000-0000-4000-8000-000000000002", "slug": "ash-kitchen-set", "style": ["мінімалізм"], "title": "Кухня з ясеня", "images": ["https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "furniture", "location": "Львів", "materials": ["ясен", "скло"], "created_at": "2026-02-28T11:00:07.703+00:00", "dimensions": "3.8м + 2.1м", "updated_at": "2026-02-28T11:00:07.828566+00:00", "cover_image": "https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80", "description": "Кухонний комплект під індивідуальні розміри.", "is_featured": true, "completed_at": "2025-09-03", "duration_days": 31, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000002", "slug": "ash-kitchen-set", "style": ["мінімалізм"], "title": "Кухня з ясеня", "images": ["https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "furniture", "location": "Львів", "materials": ["ясен", "скло"], "created_at": "2026-02-28T11:01:44.484+00:00", "dimensions": "3.8м + 2.1м", "updated_at": "2026-02-28T11:01:44.482346+00:00", "cover_image": "https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80", "description": "Кухонний комплект під індивідуальні розміри.", "is_featured": true, "completed_at": "2025-09-03", "duration_days": 31, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 11:01:44.482346+00
e5e62fae-83a1-4f6c-aad3-1b97d3cfc80f	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000003	{"id": "10000000-0000-4000-8000-000000000003", "slug": "panoramic-pvc-windows", "style": ["модерн"], "title": "Панорамні ПВХ вікна", "images": ["https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "windows", "location": "Дніпро", "materials": ["ПВХ", "скло"], "created_at": "2026-02-28T11:00:07.703+00:00", "dimensions": "2400 x 2100 мм", "updated_at": "2026-02-28T11:00:07.892046+00:00", "cover_image": "https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80", "description": "Енергоефективні віконні системи.", "is_featured": true, "completed_at": "2025-07-21", "duration_days": 12, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000003", "slug": "panoramic-pvc-windows", "style": ["модерн"], "title": "Панорамні ПВХ вікна", "images": ["https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "windows", "location": "Дніпро", "materials": ["ПВХ", "скло"], "created_at": "2026-02-28T11:01:44.484+00:00", "dimensions": "2400 x 2100 мм", "updated_at": "2026-02-28T11:01:44.482346+00:00", "cover_image": "https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80", "description": "Енергоефективні віконні системи.", "is_featured": true, "completed_at": "2025-07-21", "duration_days": 12, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 11:01:44.482346+00
972be511-2dd2-45d1-a274-c2495976f087	\N	system	INSERT	price_presets	af8e144e-e3dc-4433-91a1-a00229013ade	\N	{"id": "af8e144e-e3dc-4433-91a1-a00229013ade", "name": "Фанера 18 мм", "unit": "м2", "notes": "Фанера 18 мм", "value": 320.00, "category": "material", "currency": "UAH", "created_at": "2026-03-18T15:26:34.64699+00:00", "updated_at": "2026-03-18T15:26:34.64699+00:00", "variable_key": "plywood_18"}	\N	\N	2026-03-18 15:26:34.64699+00
7d49dce4-bb9a-4ac6-acb6-9ec6ce7b1f65	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000004	{"id": "10000000-0000-4000-8000-000000000004", "slug": "office-doors-nda", "style": ["мінімалізм"], "title": "Офісні двері під NDA", "images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80"], "status": "nda", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T11:00:07.703+00:00", "dimensions": "1200 x 2400 мм", "updated_at": "2026-02-28T11:00:07.95225+00:00", "cover_image": "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80", "description": "Проєкт з обмеженим публічним доступом.", "is_featured": false, "completed_at": "2024-12-11", "duration_days": 21, "privacy_level": "nda_partial", "private_notes": null, "blurred_images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=30"], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000004", "slug": "office-doors-nda", "style": ["мінімалізм"], "title": "Офісні двері під NDA", "images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80"], "status": "nda", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T11:01:44.484+00:00", "dimensions": "1200 x 2400 мм", "updated_at": "2026-02-28T11:01:44.482346+00:00", "cover_image": "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80", "description": "Проєкт з обмеженим публічним доступом.", "is_featured": false, "completed_at": "2024-12-11", "duration_days": 21, "privacy_level": "nda_partial", "private_notes": null, "blurred_images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=30"], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 11:01:44.482346+00
1a03025d-0fcd-4167-8072-a05523f7c536	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000001	{"id": "10000000-0000-4000-8000-000000000001", "slug": "oak-entrance-door", "style": ["класика"], "title": "Вхідні дубові двері", "images": ["https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T11:01:44.484+00:00", "dimensions": "1100 x 2300 мм", "updated_at": "2026-02-28T11:01:44.482346+00:00", "cover_image": "https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "description": "Вхідний блок з масиву дуба.", "is_featured": true, "completed_at": "2025-11-17", "duration_days": 24, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000001", "slug": "oak-entrance-door", "style": ["класика"], "title": "Вхідні дубові двері", "images": ["https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T11:01:44.484+00:00", "dimensions": "1100 x 2300 мм", "updated_at": "2026-02-28T11:01:44.582074+00:00", "cover_image": "https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1400&q=80", "description": "Вхідний блок з масиву дуба.", "is_featured": true, "completed_at": "2025-11-17", "duration_days": 24, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 11:01:44.582074+00
85fa1fa2-5575-472f-98c1-809ab76ff49b	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000002	{"id": "10000000-0000-4000-8000-000000000002", "slug": "ash-kitchen-set", "style": ["мінімалізм"], "title": "Кухня з ясеня", "images": ["https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "furniture", "location": "Львів", "materials": ["ясен", "скло"], "created_at": "2026-02-28T11:01:44.484+00:00", "dimensions": "3.8м + 2.1м", "updated_at": "2026-02-28T11:01:44.482346+00:00", "cover_image": "https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80", "description": "Кухонний комплект під індивідуальні розміри.", "is_featured": true, "completed_at": "2025-09-03", "duration_days": 31, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000002", "slug": "ash-kitchen-set", "style": ["мінімалізм"], "title": "Кухня з ясеня", "images": ["https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "furniture", "location": "Львів", "materials": ["ясен", "скло"], "created_at": "2026-02-28T11:01:44.484+00:00", "dimensions": "3.8м + 2.1м", "updated_at": "2026-02-28T11:01:44.657181+00:00", "cover_image": "https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1400&q=80", "description": "Кухонний комплект під індивідуальні розміри.", "is_featured": true, "completed_at": "2025-09-03", "duration_days": 31, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 11:01:44.657181+00
7076fe7c-d611-45ac-92a9-75defe1188f5	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000003	{"id": "10000000-0000-4000-8000-000000000003", "slug": "panoramic-pvc-windows", "style": ["модерн"], "title": "Панорамні ПВХ вікна", "images": ["https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "windows", "location": "Дніпро", "materials": ["ПВХ", "скло"], "created_at": "2026-02-28T11:01:44.484+00:00", "dimensions": "2400 x 2100 мм", "updated_at": "2026-02-28T11:01:44.482346+00:00", "cover_image": "https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80", "description": "Енергоефективні віконні системи.", "is_featured": true, "completed_at": "2025-07-21", "duration_days": 12, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000003", "slug": "panoramic-pvc-windows", "style": ["модерн"], "title": "Панорамні ПВХ вікна", "images": ["https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80"], "status": "public", "category": "windows", "location": "Дніпро", "materials": ["ПВХ", "скло"], "created_at": "2026-02-28T11:01:44.484+00:00", "dimensions": "2400 x 2100 мм", "updated_at": "2026-02-28T11:01:44.742269+00:00", "cover_image": "https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1400&q=80", "description": "Енергоефективні віконні системи.", "is_featured": true, "completed_at": "2025-07-21", "duration_days": 12, "privacy_level": "public", "private_notes": null, "blurred_images": [], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 11:01:44.742269+00
cdf98845-d488-4007-be8d-b54f4392ed63	\N	system	INSERT	price_presets	7b7cfb5b-530a-4de0-83f2-535dab245270	\N	{"id": "7b7cfb5b-530a-4de0-83f2-535dab245270", "name": "Доставка за км", "unit": "км", "notes": "Логістика за кілометр", "value": 15.00, "category": "overhead", "currency": "UAH", "created_at": "2026-03-18T15:26:34.64699+00:00", "updated_at": "2026-03-18T15:26:34.64699+00:00", "variable_key": "delivery_km"}	\N	\N	2026-03-18 15:26:34.64699+00
92c11d95-1268-40dc-ad25-ee2410fc2484	\N	system	UPDATE	projects	10000000-0000-4000-8000-000000000004	{"id": "10000000-0000-4000-8000-000000000004", "slug": "office-doors-nda", "style": ["мінімалізм"], "title": "Офісні двері під NDA", "images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80"], "status": "nda", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T11:01:44.484+00:00", "dimensions": "1200 x 2400 мм", "updated_at": "2026-02-28T11:01:44.482346+00:00", "cover_image": "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80", "description": "Проєкт з обмеженим публічним доступом.", "is_featured": false, "completed_at": "2024-12-11", "duration_days": 21, "privacy_level": "nda_partial", "private_notes": null, "blurred_images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=30"], "private_location": null, "private_client_name": null}	{"id": "10000000-0000-4000-8000-000000000004", "slug": "office-doors-nda", "style": ["мінімалізм"], "title": "Офісні двері під NDA", "images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80"], "status": "nda", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "created_at": "2026-02-28T11:01:44.484+00:00", "dimensions": "1200 x 2400 мм", "updated_at": "2026-02-28T11:01:44.820407+00:00", "cover_image": "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=80", "description": "Проєкт з обмеженим публічним доступом.", "is_featured": false, "completed_at": "2024-12-11", "duration_days": 21, "privacy_level": "nda_partial", "private_notes": null, "blurred_images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=30"], "private_location": null, "private_client_name": null}	\N	\N	2026-02-28 11:01:44.820407+00
8a655f44-11ac-498d-8478-038ec45d6915	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000001	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "message": "Потрібні вхідні дубові двері.", "created_at": "2026-02-28T11:00:07.703+00:00", "source_page": "/catalog/oak-entrance-door", "service_type": "Двері", "configuration": {"size": "200x90", "color": "natural", "material": "oak", "door_type": "entry", "product_type": "door", "configuration_key": "entry_oak_natural_no-glass_modern_200x90"}, "project_ref_id": "10000000-0000-4000-8000-000000000001", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "message": "Потрібні вхідні дубові двері.", "created_at": "2026-02-28T11:01:44.484+00:00", "source_page": "/catalog/oak-entrance-door", "service_type": "Двері", "configuration": {"size": "200x90", "color": "natural", "material": "oak", "door_type": "entry", "product_type": "door", "configuration_key": "entry_oak_natural_no-glass_modern_200x90"}, "project_ref_id": "10000000-0000-4000-8000-000000000001", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	\N	\N	2026-02-28 11:01:45.130178+00
4be7e45d-6300-440f-b80f-535f4ad32356	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000002	{"id": "30000000-0000-4000-8000-000000000002", "name": "Анна Коваль", "email": "anna@example.com", "phone": "+380670000003", "status": "in_progress", "message": "Цікавить кухня з ясеня.", "created_at": "2026-02-28T11:00:07.703+00:00", "source_page": "/constructor/door", "service_type": "Меблі", "configuration": null, "project_ref_id": "10000000-0000-4000-8000-000000000002", "chat_session_id": null}	{"id": "30000000-0000-4000-8000-000000000002", "name": "Анна Коваль", "email": "anna@example.com", "phone": "+380670000003", "status": "in_progress", "message": "Цікавить кухня з ясеня.", "created_at": "2026-02-28T11:01:44.484+00:00", "source_page": "/constructor/door", "service_type": "Меблі", "configuration": null, "project_ref_id": "10000000-0000-4000-8000-000000000002", "chat_session_id": null}	\N	\N	2026-02-28 11:01:45.130178+00
730d61de-c6d2-4d33-9234-75d4488ee3bb	\N	system	UPDATE	price_formulas	71000000-0000-4000-8000-000000000001	{"id": "71000000-0000-4000-8000-000000000001", "name": "door_interior_oak", "is_active": true, "created_at": "2026-02-28T11:00:07.703+00:00", "updated_at": "2026-02-28T11:00:08.751582+00:00", "description": "Базова формула дверей", "input_schema": [{"key": "width_m", "type": "number", "unit": "m"}, {"key": "height_m", "type": "number", "unit": "m"}], "product_type": "door"}	{"id": "71000000-0000-4000-8000-000000000001", "name": "door_interior_oak", "is_active": true, "created_at": "2026-02-28T11:01:44.484+00:00", "updated_at": "2026-02-28T11:01:45.61537+00:00", "description": "Базова формула дверей", "input_schema": [{"key": "width_m", "type": "number", "unit": "m"}, {"key": "height_m", "type": "number", "unit": "m"}], "product_type": "door"}	\N	\N	2026-02-28 11:01:45.61537+00
2df2a2d5-dad5-4a8d-88af-76f136b8adfc	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000001	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "message": "Потрібні вхідні дубові двері.", "created_at": "2026-02-28T11:01:44.484+00:00", "source_page": "/catalog/oak-entrance-door", "service_type": "Двері", "configuration": {"size": "200x90", "color": "natural", "material": "oak", "door_type": "entry", "product_type": "door", "configuration_key": "entry_oak_natural_no-glass_modern_200x90"}, "project_ref_id": "10000000-0000-4000-8000-000000000001", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "message": "Потрібні вхідні дубові двері.", "created_at": "2026-02-28T11:01:44.484+00:00", "source_page": "/catalog/oak-entrance-door", "service_type": "Двері", "configuration": {"size": "200x90", "color": "natural", "material": "oak", "door_type": "entry", "product_type": "door", "configuration_key": "entry_oak_natural_no-glass_modern_200x90"}, "project_ref_id": "10000000-0000-4000-8000-000000000001", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	\N	\N	2026-02-28 11:01:45.308459+00
d0bd801c-6de5-4ae1-b140-50ea98477ec7	\N	system	UPDATE	price_presets	70000000-0000-4000-8000-000000000001	{"id": "70000000-0000-4000-8000-000000000001", "name": "oak_sheet_per_m2", "unit": "м²", "notes": "Дубовий листовий матеріал", "value": 850.00, "category": "material", "currency": "UAH", "created_at": "2026-02-28T11:00:07.703+00:00", "updated_at": "2026-02-28T11:00:08.694819+00:00"}	{"id": "70000000-0000-4000-8000-000000000001", "name": "oak_sheet_per_m2", "unit": "м²", "notes": "Дубовий листовий матеріал", "value": 850.00, "category": "material", "currency": "UAH", "created_at": "2026-02-28T11:01:44.484+00:00", "updated_at": "2026-02-28T11:01:45.557081+00:00"}	\N	\N	2026-02-28 11:01:45.557081+00
ea447eed-7aec-4de5-bf3d-327d844ffe49	\N	system	UPDATE	orders	f9d2f554-e5b2-4d29-a728-abeb20896673	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "production", "user_id": null, "priority": "urgent", "created_at": "2026-02-28T11:01:44.484+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "updated_at": "2026-02-28T11:01:45.75369+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-03-20", "internal_notes": "Клієнт просить тихий замок."}	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "ready", "user_id": null, "priority": "urgent", "created_at": "2026-02-28T11:01:44.484+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "updated_at": "2026-02-28T11:04:44.769237+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-03-20", "internal_notes": "Клієнт просить тихий замок."}	\N	\N	2026-02-28 11:04:44.769237+00
9209a910-95f6-4b1e-b907-c8416a73a611	\N	system	INSERT	inquiries	15a1e8fa-1eb2-411d-9004-89b25950b496	\N	{"id": "15a1e8fa-1eb2-411d-9004-89b25950b496", "name": "OLEKSANDR TATARYN", "email": "user2@example.com", "phone": "+380670000001", "status": "new", "message": "rtuiolñ.,mbgvyuiolmnbvcdftyuiolm vcdtyuiol,mnbvcdft7ygcftygbjiokmp`lm mkihv6fcfy7ygbvjiokm,l`ñ..´+`´.,lponjuv gyc ftfc vg", "created_at": "2026-02-28T13:50:11.728839+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": null, "project_ref_id": null, "chat_session_id": null}	\N	\N	2026-02-28 13:50:11.728839+00
35ccad83-3f8b-4da8-b051-dc8a88ca9a2d	\N	system	INSERT	orders	ac18e3a4-eed6-418a-9059-dd8bb11acd57	\N	{"id": "ac18e3a4-eed6-418a-9059-dd8bb11acd57", "status": "new", "user_id": "1294efc1-c1fb-4a94-8cdb-e6572001d4fd", "priority": "urgent", "created_at": "2026-02-28T13:51:11.440865+00:00", "inquiry_id": "15a1e8fa-1eb2-411d-9004-89b25950b496", "updated_at": "2026-02-28T13:51:11.440865+00:00", "actual_date": null, "order_number": "SM-2026-002", "expected_date": "2026-03-08", "internal_notes": "hgfjhfghf"}	\N	\N	2026-02-28 13:51:11.440865+00
c6aea679-f6e2-406f-b9e2-4ff61946fd57	\N	system	UPDATE	orders	ac18e3a4-eed6-418a-9059-dd8bb11acd57	{"id": "ac18e3a4-eed6-418a-9059-dd8bb11acd57", "status": "new", "user_id": "1294efc1-c1fb-4a94-8cdb-e6572001d4fd", "priority": "urgent", "created_at": "2026-02-28T13:51:11.440865+00:00", "inquiry_id": "15a1e8fa-1eb2-411d-9004-89b25950b496", "updated_at": "2026-02-28T13:51:11.440865+00:00", "actual_date": null, "order_number": "SM-2026-002", "expected_date": "2026-03-08", "internal_notes": "hgfjhfghf"}	{"id": "ac18e3a4-eed6-418a-9059-dd8bb11acd57", "status": "consulting", "user_id": "1294efc1-c1fb-4a94-8cdb-e6572001d4fd", "priority": "urgent", "created_at": "2026-02-28T13:51:11.440865+00:00", "inquiry_id": "15a1e8fa-1eb2-411d-9004-89b25950b496", "updated_at": "2026-02-28T13:51:18.226225+00:00", "actual_date": null, "order_number": "SM-2026-002", "expected_date": "2026-03-08", "internal_notes": "hgfjhfghf"}	\N	\N	2026-02-28 13:51:18.226225+00
b591c715-cc9e-4fbc-9769-b8db12f73ede	\N	system	UPDATE	inquiries	c3fa1561-bc6a-4295-b245-693cb58f2879	{"id": "c3fa1561-bc6a-4295-b245-693cb58f2879", "name": "Максим", "email": "user2@example.com", "phone": "+380670000001", "status": "archived", "message": "fefe", "created_at": "2026-02-27T09:57:04.660815+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": null, "project_ref_id": null, "chat_session_id": null}	{"id": "c3fa1561-bc6a-4295-b245-693cb58f2879", "name": "Максим", "email": "user2@example.com", "phone": "+380670000001", "status": "in_progress", "message": "fefe", "created_at": "2026-02-27T09:57:04.660815+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": null, "project_ref_id": null, "chat_session_id": null}	\N	\N	2026-02-28 14:42:14.734658+00
197f5171-6d44-4d3c-9bf8-92230c08b082	\N	system	UPDATE	inquiries	5fddbe96-6c58-4d0e-93a2-eb55e0f2029b	{"id": "5fddbe96-6c58-4d0e-93a2-eb55e0f2029b", "name": "Максим", "email": "user2@example.com", "phone": "+380670000001", "status": "new", "message": "fefe", "created_at": "2026-02-27T09:57:06.05306+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": null, "project_ref_id": null, "chat_session_id": null}	{"id": "5fddbe96-6c58-4d0e-93a2-eb55e0f2029b", "name": "Максим", "email": "user2@example.com", "phone": "+380670000001", "status": "in_progress", "message": "fefe", "created_at": "2026-02-27T09:57:06.05306+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": null, "project_ref_id": null, "chat_session_id": null}	\N	\N	2026-02-28 14:42:15.486838+00
7d43e3f5-1c2e-4238-8c56-c985f7c0698d	\N	system	UPDATE	inquiries	c9876585-696f-4680-8fec-0444788dac57	{"id": "c9876585-696f-4680-8fec-0444788dac57", "name": "OLEKSANDR TATARYN", "email": "user1@example.com", "phone": "+380670000001", "status": "new", "message": "мукму вииіуеиваим уікиівам укиуіиапчви иеукі м", "created_at": "2026-02-27T12:15:30.49538+00:00", "source_page": "/contact", "service_type": "Реставрація", "configuration": null, "project_ref_id": null, "chat_session_id": null}	{"id": "c9876585-696f-4680-8fec-0444788dac57", "name": "OLEKSANDR TATARYN", "email": "user1@example.com", "phone": "+380670000001", "status": "in_progress", "message": "мукму вииіуеиваим уікиівам укиуіиапчви иеукі м", "created_at": "2026-02-27T12:15:30.49538+00:00", "source_page": "/contact", "service_type": "Реставрація", "configuration": null, "project_ref_id": null, "chat_session_id": null}	\N	\N	2026-02-28 14:42:16.283244+00
51c67e38-1778-4582-97a5-5136f57bae26	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000001	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "message": "Потрібні вхідні дубові двері.", "created_at": "2026-02-28T11:01:44.484+00:00", "source_page": "/catalog/oak-entrance-door", "service_type": "Двері", "configuration": {"size": "200x90", "color": "natural", "material": "oak", "door_type": "entry", "product_type": "door", "configuration_key": "entry_oak_natural_no-glass_modern_200x90"}, "project_ref_id": "10000000-0000-4000-8000-000000000001", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "message": "Потрібні вхідні дубові двері.", "created_at": "2026-02-28T11:01:44.484+00:00", "source_page": "/catalog/oak-entrance-door", "service_type": "Двері", "configuration": {"size": "200x90", "color": "natural", "material": "oak", "door_type": "entry", "product_type": "door", "configuration_key": "entry_oak_natural_no-glass_modern_200x90"}, "project_ref_id": "10000000-0000-4000-8000-000000000001", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	\N	\N	2026-02-28 14:42:17.321336+00
063afe5f-93b1-4501-a147-b4647b0b09bb	\N	system	UPDATE	inquiries	15a1e8fa-1eb2-411d-9004-89b25950b496	{"id": "15a1e8fa-1eb2-411d-9004-89b25950b496", "name": "OLEKSANDR TATARYN", "email": "user2@example.com", "phone": "+380670000001", "status": "new", "message": "rtuiolñ.,mbgvyuiolmnbvcdftyuiolm vcdtyuiol,mnbvcdft7ygcftygbjiokmp`lm mkihv6fcfy7ygbvjiokm,l`ñ..´+`´.,lponjuv gyc ftfc vg", "created_at": "2026-02-28T13:50:11.728839+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": null, "project_ref_id": null, "chat_session_id": null}	{"id": "15a1e8fa-1eb2-411d-9004-89b25950b496", "name": "OLEKSANDR TATARYN", "email": "user2@example.com", "phone": "+380670000001", "status": "done", "message": "rtuiolñ.,mbgvyuiolmnbvcdftyuiolm vcdtyuiol,mnbvcdft7ygcftygbjiokmp`lm mkihv6fcfy7ygbvjiokm,l`ñ..´+`´.,lponjuv gyc ftfc vg", "created_at": "2026-02-28T13:50:11.728839+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": null, "project_ref_id": null, "chat_session_id": null}	\N	\N	2026-02-28 14:42:18.92309+00
b50dd6bf-5a34-403d-8cc6-bd1213c2f135	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000001	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "message": "Потрібні вхідні дубові двері.", "created_at": "2026-02-28T11:01:44.484+00:00", "source_page": "/catalog/oak-entrance-door", "service_type": "Двері", "configuration": {"size": "200x90", "color": "natural", "material": "oak", "door_type": "entry", "product_type": "door", "configuration_key": "entry_oak_natural_no-glass_modern_200x90"}, "project_ref_id": "10000000-0000-4000-8000-000000000001", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "in_progress", "message": "Потрібні вхідні дубові двері.", "created_at": "2026-02-28T11:01:44.484+00:00", "source_page": "/catalog/oak-entrance-door", "service_type": "Двері", "configuration": {"size": "200x90", "color": "natural", "material": "oak", "door_type": "entry", "product_type": "door", "configuration_key": "entry_oak_natural_no-glass_modern_200x90"}, "project_ref_id": "10000000-0000-4000-8000-000000000001", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	\N	\N	2026-02-28 14:42:28.517383+00
94bab1e1-38d0-47b5-8f56-c81c855493ff	\N	system	UPDATE	inquiries	15a1e8fa-1eb2-411d-9004-89b25950b496	{"id": "15a1e8fa-1eb2-411d-9004-89b25950b496", "name": "OLEKSANDR TATARYN", "email": "user2@example.com", "phone": "+380670000001", "status": "done", "message": "rtuiolñ.,mbgvyuiolmnbvcdftyuiolm vcdtyuiol,mnbvcdft7ygcftygbjiokmp`lm mkihv6fcfy7ygbvjiokm,l`ñ..´+`´.,lponjuv gyc ftfc vg", "created_at": "2026-02-28T13:50:11.728839+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": null, "project_ref_id": null, "chat_session_id": null}	{"id": "15a1e8fa-1eb2-411d-9004-89b25950b496", "name": "OLEKSANDR TATARYN", "email": "user2@example.com", "phone": "+380670000001", "status": "archived", "message": "rtuiolñ.,mbgvyuiolmnbvcdftyuiolm vcdtyuiol,mnbvcdft7ygcftygbjiokmp`lm mkihv6fcfy7ygbvjiokm,l`ñ..´+`´.,lponjuv gyc ftfc vg", "created_at": "2026-02-28T13:50:11.728839+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": null, "project_ref_id": null, "chat_session_id": null}	\N	\N	2026-02-28 14:42:57.767089+00
f4c11d52-4060-4aff-9d4d-00a82ba5dd34	\N	system	UPDATE	orders	f9d2f554-e5b2-4d29-a728-abeb20896673	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "ready", "user_id": null, "priority": "urgent", "created_at": "2026-02-28T11:01:44.484+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "updated_at": "2026-02-28T11:04:44.769237+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-03-20", "internal_notes": "Клієнт просить тихий замок."}	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "completed", "user_id": null, "priority": "urgent", "created_at": "2026-02-28T11:01:44.484+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "updated_at": "2026-03-02T12:24:35.754741+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-03-20", "internal_notes": "Клієнт просить тихий замок."}	\N	\N	2026-03-02 12:24:35.754741+00
c1db6fa1-3239-43d0-ad7e-5b1c4ba796b3	1294efc1-c1fb-4a94-8cdb-e6572001d4fd	admin	INSERT	inquiries	8b078e0b-c984-453d-a018-e6b9db4878cd	\N	{"id": "8b078e0b-c984-453d-a018-e6b9db4878cd", "name": "Oleksandr", "email": "user2@example.com", "phone": "not_provided", "status": "new", "message": "Користувач Oleksandr (user2@example.com) запросив видалення акаунта.", "created_at": "2026-03-02T12:25:51.533779+00:00", "source_page": "/profile", "service_type": "account_deletion_request", "configuration": null, "project_ref_id": null, "chat_session_id": null}	\N	\N	2026-03-02 12:25:51.533779+00
b5f5ee35-6975-4d47-a4ab-322d38960917	\N	system	UPDATE	inquiries	8b078e0b-c984-453d-a018-e6b9db4878cd	{"id": "8b078e0b-c984-453d-a018-e6b9db4878cd", "name": "Oleksandr", "email": "user2@example.com", "phone": "not_provided", "status": "new", "message": "Користувач Oleksandr (user2@example.com) запросив видалення акаунта.", "created_at": "2026-03-02T12:25:51.533779+00:00", "source_page": "/profile", "service_type": "account_deletion_request", "configuration": null, "project_ref_id": null, "chat_session_id": null}	{"id": "8b078e0b-c984-453d-a018-e6b9db4878cd", "name": "Oleksandr", "email": "user2@example.com", "phone": "not_provided", "status": "in_progress", "message": "Користувач Oleksandr (user2@example.com) запросив видалення акаунта.", "created_at": "2026-03-02T12:25:51.533779+00:00", "source_page": "/profile", "service_type": "account_deletion_request", "configuration": null, "project_ref_id": null, "chat_session_id": null}	\N	\N	2026-03-02 12:26:42.279692+00
acd3a54f-a676-4d75-9e65-b494530a2fb7	\N	system	UPDATE	orders	f9d2f554-e5b2-4d29-a728-abeb20896673	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "completed", "user_id": null, "priority": "urgent", "created_at": "2026-02-28T11:01:44.484+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "updated_at": "2026-03-02T12:24:35.754741+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-03-20", "internal_notes": "Клієнт просить тихий замок."}	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "completed", "user_id": null, "priority": "urgent", "created_at": "2026-02-28T11:01:44.484+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "updated_at": "2026-03-10T10:31:18.301153+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-03-20", "internal_notes": "Клієнт просить тихий замок."}	\N	\N	2026-03-10 10:31:18.301153+00
bda5cda3-034e-482c-be3f-d5130c9f460a	\N	system	UPDATE	orders	f9d2f554-e5b2-4d29-a728-abeb20896673	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "completed", "user_id": null, "priority": "urgent", "created_at": "2026-02-28T11:01:44.484+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "updated_at": "2026-03-10T10:31:18.301153+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-03-20", "internal_notes": "Клієнт просить тихий замок."}	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "archived", "user_id": null, "priority": "urgent", "created_at": "2026-02-28T11:01:44.484+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "updated_at": "2026-03-10T10:31:21.753581+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-03-20", "internal_notes": "Клієнт просить тихий замок."}	\N	\N	2026-03-10 10:31:21.753581+00
9c09897f-a000-4fc6-a887-d5db227719c1	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000001	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "in_progress", "message": "Потрібні вхідні дубові двері.", "created_at": "2026-02-28T11:01:44.484+00:00", "source_page": "/catalog/oak-entrance-door", "service_type": "Двері", "configuration": {"size": "200x90", "color": "natural", "material": "oak", "door_type": "entry", "product_type": "door", "configuration_key": "entry_oak_natural_no-glass_modern_200x90"}, "project_ref_id": "10000000-0000-4000-8000-000000000001", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "archived", "message": "Потрібні вхідні дубові двері.", "created_at": "2026-02-28T11:01:44.484+00:00", "source_page": "/catalog/oak-entrance-door", "service_type": "Двері", "configuration": {"size": "200x90", "color": "natural", "material": "oak", "door_type": "entry", "product_type": "door", "configuration_key": "entry_oak_natural_no-glass_modern_200x90"}, "project_ref_id": "10000000-0000-4000-8000-000000000001", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	\N	\N	2026-03-10 10:31:44.781326+00
eb52db34-4851-4569-9b4f-59062cbce2a3	\N	system	INSERT	inquiries	b891c38f-4333-493e-b566-7cced08bca88	\N	{"id": "b891c38f-4333-493e-b566-7cced08bca88", "name": "OLEKSANDR TATARYN", "email": "user2@example.com", "phone": "+380670000001", "status": "new", "message": "ff", "created_at": "2026-03-16T10:47:40.492695+00:00", "source_page": "/", "service_type": "Двері", "configuration": null, "project_ref_id": null, "chat_session_id": null}	\N	\N	2026-03-16 10:47:40.492695+00
92ab4627-1dc5-4180-85cd-0b81ceb247d3	\N	system	UPDATE	inquiries	b891c38f-4333-493e-b566-7cced08bca88	{"id": "b891c38f-4333-493e-b566-7cced08bca88", "name": "OLEKSANDR TATARYN", "email": "user2@example.com", "phone": "+380670000001", "status": "new", "message": "ff", "created_at": "2026-03-16T10:47:40.492695+00:00", "source_page": "/", "service_type": "Двері", "configuration": null, "project_ref_id": null, "chat_session_id": null}	{"id": "b891c38f-4333-493e-b566-7cced08bca88", "name": "OLEKSANDR TATARYN", "email": "user2@example.com", "phone": "+380670000001", "status": "in_progress", "message": "ff", "created_at": "2026-03-16T10:47:40.492695+00:00", "source_page": "/", "service_type": "Двері", "configuration": null, "project_ref_id": null, "chat_session_id": null}	\N	\N	2026-03-16 10:49:17.533445+00
0714b007-10c4-4c69-b57d-52eaef7e35ba	\N	system	INSERT	inquiries	05430004-ebf1-4a70-b36b-915c69d756ff	\N	{"id": "05430004-ebf1-4a70-b36b-915c69d756ff", "name": "OLEKSANDR TATARYN", "email": "user1@example.com", "phone": "+380670000004", "status": "new", "channel": "web_form", "message": "акаквуау", "created_at": "2026-03-18T08:12:00.335352+00:00", "source_page": "/", "service_type": "Двері", "configuration": null, "project_ref_id": null, "chat_session_id": null}	\N	\N	2026-03-18 08:12:00.335352+00
1a5c8b3e-1825-4cc3-b337-e13c24fdeebb	\N	system	UPDATE	inquiries	05430004-ebf1-4a70-b36b-915c69d756ff	{"id": "05430004-ebf1-4a70-b36b-915c69d756ff", "name": "OLEKSANDR TATARYN", "email": "user1@example.com", "phone": "+380670000004", "status": "new", "channel": "web_form", "message": "акаквуау", "created_at": "2026-03-18T08:12:00.335352+00:00", "source_page": "/", "service_type": "Двері", "configuration": null, "project_ref_id": null, "chat_session_id": null}	{"id": "05430004-ebf1-4a70-b36b-915c69d756ff", "name": "OLEKSANDR TATARYN", "email": "user1@example.com", "phone": "+380670000004", "status": "new", "channel": "web_form", "message": "акаквуау", "created_at": "2026-03-18T08:12:00.335352+00:00", "source_page": "/", "service_type": "Двері", "configuration": null, "project_ref_id": null, "chat_session_id": null}	\N	\N	2026-03-18 08:13:06.444544+00
b206634e-09f3-4ebe-a9c2-33b816778ba5	\N	system	UPDATE	inquiries	05430004-ebf1-4a70-b36b-915c69d756ff	{"id": "05430004-ebf1-4a70-b36b-915c69d756ff", "name": "OLEKSANDR TATARYN", "email": "user1@example.com", "phone": "+380670000004", "status": "new", "channel": "web_form", "message": "акаквуау", "created_at": "2026-03-18T08:12:00.335352+00:00", "source_page": "/", "service_type": "Двері", "configuration": null, "project_ref_id": null, "chat_session_id": null}	{"id": "05430004-ebf1-4a70-b36b-915c69d756ff", "name": "OLEKSANDR TATARYN", "email": "user1@example.com", "phone": "+380670000004", "status": "contacted", "channel": "web_form", "message": "акаквуау", "created_at": "2026-03-18T08:12:00.335352+00:00", "source_page": "/", "service_type": "Двері", "configuration": null, "project_ref_id": null, "chat_session_id": null}	\N	\N	2026-03-18 08:22:39.547889+00
7c72baaf-6d43-4f11-96ec-4751e8f799e4	\N	system	UPDATE	price_presets	70000000-0000-4000-8000-000000000001	{"id": "70000000-0000-4000-8000-000000000001", "name": "oak_sheet_per_m2", "unit": "м²", "notes": "Дубовий листовий матеріал", "value": 850.00, "category": "material", "currency": "UAH", "created_at": "2026-02-28T11:01:44.484+00:00", "updated_at": "2026-02-28T11:01:45.557081+00:00", "variable_key": null}	{"id": "70000000-0000-4000-8000-000000000001", "name": "oak_sheet_per_m2", "unit": "м²", "notes": "Дубовий листовий матеріал", "value": 850.00, "category": "material", "currency": "UAH", "created_at": "2026-02-28T11:01:44.484+00:00", "updated_at": "2026-03-18T15:26:34.64699+00:00", "variable_key": "oak_sheet_per_m2"}	\N	\N	2026-03-18 15:26:34.64699+00
f0c7caa3-5f5e-46e4-ae5d-f600d4e32abf	\N	system	INSERT	price_presets	b9a8194e-8fec-4de1-b6c2-a4e7f347ed8c	\N	{"id": "b9a8194e-8fec-4de1-b6c2-a4e7f347ed8c", "name": "Монтаж вікна", "unit": "шт", "notes": "Встановлення одного вікна", "value": 2200.00, "category": "labor", "currency": "UAH", "created_at": "2026-03-18T15:26:34.64699+00:00", "updated_at": "2026-03-18T15:26:34.64699+00:00", "variable_key": "install_window"}	\N	\N	2026-03-18 15:26:34.64699+00
73483739-66df-4539-8049-527ecbf42789	\N	system	INSERT	price_presets	4717b8f3-1508-4ea9-9312-01d1705d5b75	\N	{"id": "4717b8f3-1508-4ea9-9312-01d1705d5b75", "name": "Скло матове 4 мм", "unit": "м2", "notes": "Матовe скло 4 мм", "value": 650.00, "category": "material", "currency": "UAH", "created_at": "2026-03-18T15:26:34.64699+00:00", "updated_at": "2026-03-18T15:26:34.64699+00:00", "variable_key": "glass_frosted"}	\N	\N	2026-03-18 15:26:34.64699+00
6e131c05-009e-4f65-86c3-a86039d20bcb	\N	system	INSERT	price_presets	db977989-ed92-4ff6-b9e1-6f12dae5fd92	\N	{"id": "db977989-ed92-4ff6-b9e1-6f12dae5fd92", "name": "Фурнітура стандарт", "unit": "комплект", "notes": "Петлі, ручка, замок", "value": 1800.00, "category": "material", "currency": "UAH", "created_at": "2026-03-18T15:26:34.64699+00:00", "updated_at": "2026-03-18T15:26:34.64699+00:00", "variable_key": "hardware_std"}	\N	\N	2026-03-18 15:26:34.64699+00
7bf0c1bb-5d77-4089-aeaf-1a99178228df	\N	system	INSERT	price_presets	e84cc067-ad39-43ee-af8a-e2ad7ead1a33	\N	{"id": "e84cc067-ad39-43ee-af8a-e2ad7ead1a33", "name": "Сосна (дошка)", "unit": "м2", "notes": "Ціна за м2 соснової дошки", "value": 450.00, "category": "material", "currency": "UAH", "created_at": "2026-03-18T15:26:34.64699+00:00", "updated_at": "2026-03-18T15:26:34.64699+00:00", "variable_key": "pine_board"}	\N	\N	2026-03-18 15:26:34.64699+00
824586aa-989e-451c-8f21-3d4149f23d65	\N	system	INSERT	price_presets	64e9eed0-23e8-483f-9238-479eb1a65e42	\N	{"id": "64e9eed0-23e8-483f-9238-479eb1a65e42", "name": "Цех за день", "unit": "день", "notes": "Амортизація цеху за день", "value": 800.00, "category": "overhead", "currency": "UAH", "created_at": "2026-03-18T15:26:34.64699+00:00", "updated_at": "2026-03-18T15:26:34.64699+00:00", "variable_key": "workshop_day"}	\N	\N	2026-03-18 15:26:34.64699+00
3c3349d1-0df3-4a36-878a-3f42ede6e27c	\N	system	INSERT	price_presets	e4ed5026-7bc7-487b-a10b-d98fc7ef3ac3	\N	{"id": "e4ed5026-7bc7-487b-a10b-d98fc7ef3ac3", "name": "МДФ 16 мм", "unit": "м2", "notes": "Лист МДФ 16 мм", "value": 280.00, "category": "material", "currency": "UAH", "created_at": "2026-03-18T15:26:34.64699+00:00", "updated_at": "2026-03-18T15:26:34.64699+00:00", "variable_key": "mdf_16"}	\N	\N	2026-03-18 15:26:34.64699+00
0ea24b3e-24fa-4647-a8e3-1cd37fe7b6e7	\N	system	INSERT	price_presets	35007068-9034-4ffe-87cf-4fc69ff0f220	\N	{"id": "35007068-9034-4ffe-87cf-4fc69ff0f220", "name": "Лак матовий", "unit": "м2", "notes": "Лакування у 2 шари", "value": 85.00, "category": "consumable", "currency": "UAH", "created_at": "2026-03-18T15:26:34.64699+00:00", "updated_at": "2026-03-18T15:26:34.64699+00:00", "variable_key": "varnish_matte"}	\N	\N	2026-03-18 15:26:34.64699+00
207cddfa-a54f-45b5-a7a1-5695e721dd66	\N	system	INSERT	price_presets	a56c5c63-3107-4411-a741-463f94daaada	\N	{"id": "a56c5c63-3107-4411-a741-463f94daaada", "name": "Столяр година", "unit": "год", "notes": "Ставка столяра за годину", "value": 250.00, "category": "labor", "currency": "UAH", "created_at": "2026-03-18T15:26:34.64699+00:00", "updated_at": "2026-03-18T15:26:34.64699+00:00", "variable_key": "carpenter_hour"}	\N	\N	2026-03-18 15:26:34.64699+00
62dd4ee8-a494-4675-a1a9-7245b38b3dc7	\N	system	INSERT	price_presets	baad56c7-803d-4870-b7cf-5aa456dc9df4	\N	{"id": "baad56c7-803d-4870-b7cf-5aa456dc9df4", "name": "Фурнітура преміум", "unit": "комплект", "notes": "Преміум комплект фурнітури", "value": 4500.00, "category": "material", "currency": "UAH", "created_at": "2026-03-18T15:26:34.64699+00:00", "updated_at": "2026-03-18T15:26:34.64699+00:00", "variable_key": "hardware_premium"}	\N	\N	2026-03-18 15:26:34.64699+00
dda5c6cc-829f-43cd-9d61-9fca626997a6	\N	system	INSERT	price_presets	03c90c18-38ca-4b37-8675-6fbc1d8d2379	\N	{"id": "03c90c18-38ca-4b37-8675-6fbc1d8d2379", "name": "Фарба біла", "unit": "м2", "notes": "Акрилова фарба", "value": 120.00, "category": "consumable", "currency": "UAH", "created_at": "2026-03-18T15:26:34.64699+00:00", "updated_at": "2026-03-18T15:26:34.64699+00:00", "variable_key": "paint_white"}	\N	\N	2026-03-18 15:26:34.64699+00
55f0a3ff-ef93-4d1d-b31c-8dbe0e88bc94	\N	system	INSERT	price_presets	559b246c-f11f-4f01-8532-14c9072587c5	\N	{"id": "559b246c-f11f-4f01-8532-14c9072587c5", "name": "Монтаж дверей", "unit": "шт", "notes": "Встановлення одних дверей", "value": 1500.00, "category": "labor", "currency": "UAH", "created_at": "2026-03-18T15:26:34.64699+00:00", "updated_at": "2026-03-18T15:26:34.64699+00:00", "variable_key": "install_door"}	\N	\N	2026-03-18 15:26:34.64699+00
a0c5357d-8951-4f36-ab36-31b9af9f97fa	\N	system	INSERT	price_presets	e008de1d-8c13-43d8-a5c7-9d2f67709735	\N	{"id": "e008de1d-8c13-43d8-a5c7-9d2f67709735", "name": "Ясен (дошка)", "unit": "м2", "notes": "Ціна за м2 ясеневої дошки", "value": 900.00, "category": "material", "currency": "UAH", "created_at": "2026-03-18T15:26:34.64699+00:00", "updated_at": "2026-03-18T15:26:34.64699+00:00", "variable_key": "ash_board"}	\N	\N	2026-03-18 15:26:34.64699+00
2c0da300-080d-4ed5-ab32-5ee72fe76925	\N	system	UPDATE	inquiries	05430004-ebf1-4a70-b36b-915c69d756ff	{"id": "05430004-ebf1-4a70-b36b-915c69d756ff", "name": "OLEKSANDR TATARYN", "email": "user1@example.com", "phone": "+380670000004", "status": "contacted", "channel": "web_form", "message": "акаквуау", "created_at": "2026-03-18T08:12:00.335352+00:00", "source_page": "/", "service_type": "Двері", "configuration": null, "project_ref_id": null, "chat_session_id": null}	{"id": "05430004-ebf1-4a70-b36b-915c69d756ff", "name": "OLEKSANDR TATARYN", "email": "user1@example.com", "phone": "+380670000004", "status": "quoted", "channel": "web_form", "message": "акаквуау", "created_at": "2026-03-18T08:12:00.335352+00:00", "source_page": "/", "service_type": "Двері", "configuration": null, "project_ref_id": null, "chat_session_id": null}	\N	\N	2026-03-18 15:56:56.256915+00
b57b5b3e-d1c5-4141-9a8c-f60c3cd3a02d	\N	system	UPDATE	inquiries	05430004-ebf1-4a70-b36b-915c69d756ff	{"id": "05430004-ebf1-4a70-b36b-915c69d756ff", "name": "OLEKSANDR TATARYN", "email": "user1@example.com", "phone": "+380670000004", "status": "quoted", "channel": "web_form", "message": "акаквуау", "created_at": "2026-03-18T08:12:00.335352+00:00", "source_page": "/", "service_type": "Двері", "configuration": null, "project_ref_id": null, "chat_session_id": null}	{"id": "05430004-ebf1-4a70-b36b-915c69d756ff", "name": "OLEKSANDR TATARYN", "email": "user1@example.com", "phone": "+380670000004", "status": "lost", "channel": "web_form", "message": "акаквуау", "created_at": "2026-03-18T08:12:00.335352+00:00", "source_page": "/", "service_type": "Двері", "configuration": null, "project_ref_id": null, "chat_session_id": null}	\N	\N	2026-03-18 15:57:09.585832+00
17a7a957-f41a-4e82-b790-67cb4148ec87	\N	system	UPDATE	orders	f9d2f554-e5b2-4d29-a728-abeb20896673	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "archived", "user_id": null, "priority": "urgent", "created_at": "2026-02-28T11:01:44.484+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "product_id": null, "project_id": null, "updated_at": "2026-03-10T10:31:21.753581+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-03-20", "internal_notes": "Клієнт просить тихий замок."}	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "archived", "user_id": null, "priority": "urgent", "created_at": "2026-02-28T11:01:44.484+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "product_id": null, "project_id": "10000000-0000-4000-8000-000000000001", "updated_at": "2026-03-18T15:58:43.105077+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-03-20", "internal_notes": "Клієнт просить тихий замок."}	\N	\N	2026-03-18 15:58:43.105077+00
705be566-8769-4284-871a-f6d7a2a50824	\N	system	UPDATE	price_presets	99c5d22c-1aa7-489b-a961-facb07700a07	{"id": "99c5d22c-1aa7-489b-a961-facb07700a07", "name": "Дуб (дошка)", "unit": "м2", "notes": "Ціна за м2 дубової дошки", "value": 1200.00, "category": "material", "currency": "UAH", "created_at": "2026-03-18T15:26:34.64699+00:00", "updated_at": "2026-03-18T15:26:34.64699+00:00", "variable_key": "oak_board"}	{"id": "99c5d22c-1aa7-489b-a961-facb07700a07", "name": "Дуб (дошка)", "unit": "м2", "notes": "Ціна за м2 дубової дошки", "value": 1200.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:29.659655+00:00", "variable_key": "oak_board"}	\N	\N	2026-03-19 10:42:29.659655+00
88760209-76ec-4ea7-b92c-4d281d3b3c24	\N	system	UPDATE	price_presets	e008de1d-8c13-43d8-a5c7-9d2f67709735	{"id": "e008de1d-8c13-43d8-a5c7-9d2f67709735", "name": "Ясен (дошка)", "unit": "м2", "notes": "Ціна за м2 ясеневої дошки", "value": 900.00, "category": "material", "currency": "UAH", "created_at": "2026-03-18T15:26:34.64699+00:00", "updated_at": "2026-03-18T15:26:34.64699+00:00", "variable_key": "ash_board"}	{"id": "e008de1d-8c13-43d8-a5c7-9d2f67709735", "name": "Ясен (дошка)", "unit": "м2", "notes": "Ціна за м2 ясеневої дошки", "value": 900.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:29.659655+00:00", "variable_key": "ash_board"}	\N	\N	2026-03-19 10:42:29.659655+00
49d4300f-5ffb-4439-8d1a-4f82576f7102	\N	system	UPDATE	price_presets	e84cc067-ad39-43ee-af8a-e2ad7ead1a33	{"id": "e84cc067-ad39-43ee-af8a-e2ad7ead1a33", "name": "Сосна (дошка)", "unit": "м2", "notes": "Ціна за м2 соснової дошки", "value": 450.00, "category": "material", "currency": "UAH", "created_at": "2026-03-18T15:26:34.64699+00:00", "updated_at": "2026-03-18T15:26:34.64699+00:00", "variable_key": "pine_board"}	{"id": "e84cc067-ad39-43ee-af8a-e2ad7ead1a33", "name": "Сосна (дошка)", "unit": "м2", "notes": "Ціна за м2 соснової дошки", "value": 450.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:29.659655+00:00", "variable_key": "pine_board"}	\N	\N	2026-03-19 10:42:29.659655+00
b4d2d960-8cb5-47a3-9ca1-17eaa15c7410	\N	system	UPDATE	price_presets	e4ed5026-7bc7-487b-a10b-d98fc7ef3ac3	{"id": "e4ed5026-7bc7-487b-a10b-d98fc7ef3ac3", "name": "МДФ 16 мм", "unit": "м2", "notes": "Лист МДФ 16 мм", "value": 280.00, "category": "material", "currency": "UAH", "created_at": "2026-03-18T15:26:34.64699+00:00", "updated_at": "2026-03-18T15:26:34.64699+00:00", "variable_key": "mdf_16"}	{"id": "e4ed5026-7bc7-487b-a10b-d98fc7ef3ac3", "name": "МДФ 16 мм", "unit": "м2", "notes": "Лист МДФ 16 мм", "value": 280.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:29.659655+00:00", "variable_key": "mdf_16"}	\N	\N	2026-03-19 10:42:29.659655+00
40ea44ac-c1e7-43b3-9b56-7a1f4f253a4b	\N	system	UPDATE	price_presets	af8e144e-e3dc-4433-91a1-a00229013ade	{"id": "af8e144e-e3dc-4433-91a1-a00229013ade", "name": "Фанера 18 мм", "unit": "м2", "notes": "Фанера 18 мм", "value": 320.00, "category": "material", "currency": "UAH", "created_at": "2026-03-18T15:26:34.64699+00:00", "updated_at": "2026-03-18T15:26:34.64699+00:00", "variable_key": "plywood_18"}	{"id": "af8e144e-e3dc-4433-91a1-a00229013ade", "name": "Фанера 18 мм", "unit": "м2", "notes": "Фанера 18 мм", "value": 320.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:29.659655+00:00", "variable_key": "plywood_18"}	\N	\N	2026-03-19 10:42:29.659655+00
f591b636-539e-4a40-9760-d1e524f83c05	\N	system	UPDATE	price_presets	35007068-9034-4ffe-87cf-4fc69ff0f220	{"id": "35007068-9034-4ffe-87cf-4fc69ff0f220", "name": "Лак матовий", "unit": "м2", "notes": "Лакування у 2 шари", "value": 85.00, "category": "consumable", "currency": "UAH", "created_at": "2026-03-18T15:26:34.64699+00:00", "updated_at": "2026-03-18T15:26:34.64699+00:00", "variable_key": "varnish_matte"}	{"id": "35007068-9034-4ffe-87cf-4fc69ff0f220", "name": "Лак матовий", "unit": "м2", "notes": "Лакування у 2 шари", "value": 85.00, "category": "consumable", "currency": "UAH", "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:29.659655+00:00", "variable_key": "varnish_matte"}	\N	\N	2026-03-19 10:42:29.659655+00
e6bf6e78-af1e-4a20-8eda-817b24e2029b	\N	system	UPDATE	price_presets	03c90c18-38ca-4b37-8675-6fbc1d8d2379	{"id": "03c90c18-38ca-4b37-8675-6fbc1d8d2379", "name": "Фарба біла", "unit": "м2", "notes": "Акрилова фарба", "value": 120.00, "category": "consumable", "currency": "UAH", "created_at": "2026-03-18T15:26:34.64699+00:00", "updated_at": "2026-03-18T15:26:34.64699+00:00", "variable_key": "paint_white"}	{"id": "03c90c18-38ca-4b37-8675-6fbc1d8d2379", "name": "Фарба біла", "unit": "м2", "notes": "Акрилова фарба", "value": 120.00, "category": "consumable", "currency": "UAH", "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:29.659655+00:00", "variable_key": "paint_white"}	\N	\N	2026-03-19 10:42:29.659655+00
baaffdf9-8edf-49da-a9e6-62aaf1e3df08	\N	system	UPDATE	price_presets	db977989-ed92-4ff6-b9e1-6f12dae5fd92	{"id": "db977989-ed92-4ff6-b9e1-6f12dae5fd92", "name": "Фурнітура стандарт", "unit": "комплект", "notes": "Петлі, ручка, замок", "value": 1800.00, "category": "material", "currency": "UAH", "created_at": "2026-03-18T15:26:34.64699+00:00", "updated_at": "2026-03-18T15:26:34.64699+00:00", "variable_key": "hardware_std"}	{"id": "db977989-ed92-4ff6-b9e1-6f12dae5fd92", "name": "Фурнітура стандарт", "unit": "комплект", "notes": "Петлі, ручка, замок", "value": 1800.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:29.659655+00:00", "variable_key": "hardware_std"}	\N	\N	2026-03-19 10:42:29.659655+00
d53acc01-df70-4028-92aa-fc7390a235e8	\N	system	UPDATE	price_presets	baad56c7-803d-4870-b7cf-5aa456dc9df4	{"id": "baad56c7-803d-4870-b7cf-5aa456dc9df4", "name": "Фурнітура преміум", "unit": "комплект", "notes": "Преміум комплект фурнітури", "value": 4500.00, "category": "material", "currency": "UAH", "created_at": "2026-03-18T15:26:34.64699+00:00", "updated_at": "2026-03-18T15:26:34.64699+00:00", "variable_key": "hardware_premium"}	{"id": "baad56c7-803d-4870-b7cf-5aa456dc9df4", "name": "Фурнітура преміум", "unit": "комплект", "notes": "Преміальний комплект фурнітури", "value": 4500.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:29.659655+00:00", "variable_key": "hardware_premium"}	\N	\N	2026-03-19 10:42:29.659655+00
68dbb64a-c913-48ec-832a-78e43dd400f4	\N	system	UPDATE	price_presets	4717b8f3-1508-4ea9-9312-01d1705d5b75	{"id": "4717b8f3-1508-4ea9-9312-01d1705d5b75", "name": "Скло матове 4 мм", "unit": "м2", "notes": "Матовe скло 4 мм", "value": 650.00, "category": "material", "currency": "UAH", "created_at": "2026-03-18T15:26:34.64699+00:00", "updated_at": "2026-03-18T15:26:34.64699+00:00", "variable_key": "glass_frosted"}	{"id": "4717b8f3-1508-4ea9-9312-01d1705d5b75", "name": "Скло матове 4 мм", "unit": "м2", "notes": "Матовe скло 4 мм", "value": 650.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:29.659655+00:00", "variable_key": "glass_frosted"}	\N	\N	2026-03-19 10:42:29.659655+00
db2088a9-1e46-44a5-b168-29c05158d964	\N	system	UPDATE	price_presets	559b246c-f11f-4f01-8532-14c9072587c5	{"id": "559b246c-f11f-4f01-8532-14c9072587c5", "name": "Монтаж дверей", "unit": "шт", "notes": "Встановлення одних дверей", "value": 1500.00, "category": "labor", "currency": "UAH", "created_at": "2026-03-18T15:26:34.64699+00:00", "updated_at": "2026-03-18T15:26:34.64699+00:00", "variable_key": "install_door"}	{"id": "559b246c-f11f-4f01-8532-14c9072587c5", "name": "Монтаж дверей", "unit": "шт", "notes": "Встановлення одного дверного блоку", "value": 1500.00, "category": "labor", "currency": "UAH", "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:29.659655+00:00", "variable_key": "install_door"}	\N	\N	2026-03-19 10:42:29.659655+00
9b837e6e-524e-4221-b9ae-21443b3bae7f	\N	system	UPDATE	price_presets	b9a8194e-8fec-4de1-b6c2-a4e7f347ed8c	{"id": "b9a8194e-8fec-4de1-b6c2-a4e7f347ed8c", "name": "Монтаж вікна", "unit": "шт", "notes": "Встановлення одного вікна", "value": 2200.00, "category": "labor", "currency": "UAH", "created_at": "2026-03-18T15:26:34.64699+00:00", "updated_at": "2026-03-18T15:26:34.64699+00:00", "variable_key": "install_window"}	{"id": "b9a8194e-8fec-4de1-b6c2-a4e7f347ed8c", "name": "Монтаж вікна", "unit": "шт", "notes": "Встановлення одного вікна", "value": 2200.00, "category": "labor", "currency": "UAH", "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:29.659655+00:00", "variable_key": "install_window"}	\N	\N	2026-03-19 10:42:29.659655+00
2cfaff51-d253-42eb-aa28-3e6817933dcd	\N	system	UPDATE	price_presets	a56c5c63-3107-4411-a741-463f94daaada	{"id": "a56c5c63-3107-4411-a741-463f94daaada", "name": "Столяр година", "unit": "год", "notes": "Ставка столяра за годину", "value": 250.00, "category": "labor", "currency": "UAH", "created_at": "2026-03-18T15:26:34.64699+00:00", "updated_at": "2026-03-18T15:26:34.64699+00:00", "variable_key": "carpenter_hour"}	{"id": "a56c5c63-3107-4411-a741-463f94daaada", "name": "Столяр година", "unit": "год", "notes": "Погодинна ставка майстра", "value": 250.00, "category": "labor", "currency": "UAH", "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:29.659655+00:00", "variable_key": "carpenter_hour"}	\N	\N	2026-03-19 10:42:29.659655+00
77962dcb-03e6-404f-9d2a-20720cc19340	\N	system	UPDATE	price_presets	64e9eed0-23e8-483f-9238-479eb1a65e42	{"id": "64e9eed0-23e8-483f-9238-479eb1a65e42", "name": "Цех за день", "unit": "день", "notes": "Амортизація цеху за день", "value": 800.00, "category": "overhead", "currency": "UAH", "created_at": "2026-03-18T15:26:34.64699+00:00", "updated_at": "2026-03-18T15:26:34.64699+00:00", "variable_key": "workshop_day"}	{"id": "64e9eed0-23e8-483f-9238-479eb1a65e42", "name": "Цех за день", "unit": "день", "notes": "Амортизація цеху за день", "value": 800.00, "category": "overhead", "currency": "UAH", "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:29.659655+00:00", "variable_key": "workshop_day"}	\N	\N	2026-03-19 10:42:29.659655+00
00506d49-ba27-4536-9ab0-6b3f0516e410	\N	system	UPDATE	price_presets	7b7cfb5b-530a-4de0-83f2-535dab245270	{"id": "7b7cfb5b-530a-4de0-83f2-535dab245270", "name": "Доставка за км", "unit": "км", "notes": "Логістика за кілометр", "value": 15.00, "category": "overhead", "currency": "UAH", "created_at": "2026-03-18T15:26:34.64699+00:00", "updated_at": "2026-03-18T15:26:34.64699+00:00", "variable_key": "delivery_km"}	{"id": "7b7cfb5b-530a-4de0-83f2-535dab245270", "name": "Доставка за км", "unit": "км", "notes": "Логістика за кілометр", "value": 15.00, "category": "overhead", "currency": "UAH", "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:29.659655+00:00", "variable_key": "delivery_km"}	\N	\N	2026-03-19 10:42:29.659655+00
dbc9b2c7-b61a-4a84-8c68-e6a4b9ecdd7c	\N	system	INSERT	price_formulas	72e9e72d-9788-486a-840a-bd7d7f1377db	\N	{"id": "72e9e72d-9788-486a-840a-bd7d7f1377db", "name": "door_entry_oak_v1", "is_active": true, "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:28.953+00:00", "description": "Базова формула для вхідних дубових дверей з опціональним склінням.", "user_inputs": [], "input_schema": [{"key": "width_m", "max": 1.5, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 0.9}, {"key": "height_m", "max": 2.8, "min": 1.8, "type": "number", "unit": "м", "label": "Висота", "default_value": 2.1}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "has_glass", "type": "boolean", "unit": "bool", "label": "Є скло", "default_value": 0}], "product_type": "door"}	\N	\N	2026-03-19 10:42:30.273719+00
23210091-f11e-4c7e-a856-fcb006467b49	\N	system	INSERT	price_formulas	1d5eba06-637d-499f-ab11-9d7f90f1fa08	\N	{"id": "1d5eba06-637d-499f-ab11-9d7f90f1fa08", "name": "kitchen_furniture_ash_v1", "is_active": true, "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:28.953+00:00", "description": "Формула для кухонь та корпусних меблів на базі ясеня й МДФ.", "user_inputs": [], "input_schema": [{"key": "area_m2", "max": 50, "min": 1, "type": "number", "unit": "м2", "label": "Площа фасадів", "default_value": 6}, {"key": "quantity", "max": 50, "min": 1, "type": "number", "unit": "шт", "label": "Кількість модулів", "default_value": 6}, {"key": "has_paint", "type": "boolean", "unit": "bool", "label": "Потрібне фарбування", "default_value": 1}], "product_type": "furniture"}	\N	\N	2026-03-19 10:42:30.273719+00
e86b5aef-0d9d-4091-b7e4-687b6183d625	\N	system	INSERT	price_formulas	be5bbc75-7570-49fe-b715-69d52d6c8485	\N	{"id": "be5bbc75-7570-49fe-b715-69d52d6c8485", "name": "window_pvc_install_v1", "is_active": true, "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:28.953+00:00", "description": "Формула розрахунку ПВХ-вікон з монтажем та логістикою.", "user_inputs": [], "input_schema": [{"key": "width_m", "max": 4, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 1.6}, {"key": "height_m", "max": 3, "min": 0.5, "type": "number", "unit": "м", "label": "Висота", "default_value": 1.4}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "floors", "max": 25, "min": 1, "type": "number", "unit": "пов.", "label": "Поверх", "default_value": 1}], "product_type": "window"}	\N	\N	2026-03-19 10:42:30.273719+00
fc312997-4145-4d4c-a297-c81f3290fd72	\N	system	UPDATE	price_presets	35007068-9034-4ffe-87cf-4fc69ff0f220	{"id": "35007068-9034-4ffe-87cf-4fc69ff0f220", "name": "Лак матовий", "unit": "м2", "notes": "Лакування у 2 шари", "value": 85.00, "category": "consumable", "currency": "UAH", "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:29.659655+00:00", "variable_key": "varnish_matte"}	{"id": "35007068-9034-4ffe-87cf-4fc69ff0f220", "name": "Лак матовий", "unit": "м2", "notes": "Лакування у 2 шари", "value": 85.00, "category": "consumable", "currency": "UAH", "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.315042+00:00", "variable_key": "varnish_matte"}	\N	\N	2026-03-19 10:53:26.315042+00
1fab696b-24d9-4271-b6c1-bd021554b4a3	\N	system	UPDATE	price_presets	03c90c18-38ca-4b37-8675-6fbc1d8d2379	{"id": "03c90c18-38ca-4b37-8675-6fbc1d8d2379", "name": "Фарба біла", "unit": "м2", "notes": "Акрилова фарба", "value": 120.00, "category": "consumable", "currency": "UAH", "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:29.659655+00:00", "variable_key": "paint_white"}	{"id": "03c90c18-38ca-4b37-8675-6fbc1d8d2379", "name": "Фарба біла", "unit": "м2", "notes": "Акрилова фарба", "value": 120.00, "category": "consumable", "currency": "UAH", "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.315042+00:00", "variable_key": "paint_white"}	\N	\N	2026-03-19 10:53:26.315042+00
9901a9e0-c063-46dd-a831-a9392b1c79ec	\N	system	UPDATE	price_formulas	72e9e72d-9788-486a-840a-bd7d7f1377db	{"id": "72e9e72d-9788-486a-840a-bd7d7f1377db", "name": "door_entry_oak_v1", "is_active": true, "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:28.953+00:00", "description": "Базова формула для вхідних дубових дверей з опціональним склінням.", "user_inputs": [], "input_schema": [{"key": "width_m", "max": 1.5, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 0.9}, {"key": "height_m", "max": 2.8, "min": 1.8, "type": "number", "unit": "м", "label": "Висота", "default_value": 2.1}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "has_glass", "type": "boolean", "unit": "bool", "label": "Є скло", "default_value": 0}], "product_type": "door"}	{"id": "72e9e72d-9788-486a-840a-bd7d7f1377db", "name": "door_entry_oak_v1", "is_active": true, "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:30.493744+00:00", "description": "Базова формула для вхідних дубових дверей з опціональним склінням.", "user_inputs": [{"key": "width_m", "max": 1.5, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 0.9}, {"key": "height_m", "max": 2.8, "min": 1.8, "type": "number", "unit": "м", "label": "Висота", "default_value": 2.1}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "has_glass", "type": "boolean", "unit": "bool", "label": "Є скло", "default_value": 0}], "input_schema": [{"key": "width_m", "max": 1.5, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 0.9}, {"key": "height_m", "max": 2.8, "min": 1.8, "type": "number", "unit": "м", "label": "Висота", "default_value": 2.1}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "has_glass", "type": "boolean", "unit": "bool", "label": "Є скло", "default_value": 0}], "product_type": "door"}	\N	\N	2026-03-19 10:42:30.493744+00
80d482cf-538b-4f00-9e99-804f6affbff5	\N	system	UPDATE	price_formulas	1d5eba06-637d-499f-ab11-9d7f90f1fa08	{"id": "1d5eba06-637d-499f-ab11-9d7f90f1fa08", "name": "kitchen_furniture_ash_v1", "is_active": true, "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:28.953+00:00", "description": "Формула для кухонь та корпусних меблів на базі ясеня й МДФ.", "user_inputs": [], "input_schema": [{"key": "area_m2", "max": 50, "min": 1, "type": "number", "unit": "м2", "label": "Площа фасадів", "default_value": 6}, {"key": "quantity", "max": 50, "min": 1, "type": "number", "unit": "шт", "label": "Кількість модулів", "default_value": 6}, {"key": "has_paint", "type": "boolean", "unit": "bool", "label": "Потрібне фарбування", "default_value": 1}], "product_type": "furniture"}	{"id": "1d5eba06-637d-499f-ab11-9d7f90f1fa08", "name": "kitchen_furniture_ash_v1", "is_active": true, "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:30.617642+00:00", "description": "Формула для кухонь та корпусних меблів на базі ясеня й МДФ.", "user_inputs": [{"key": "area_m2", "max": 50, "min": 1, "type": "number", "unit": "м2", "label": "Площа фасадів", "default_value": 6}, {"key": "quantity", "max": 50, "min": 1, "type": "number", "unit": "шт", "label": "Кількість модулів", "default_value": 6}, {"key": "has_paint", "type": "boolean", "unit": "bool", "label": "Потрібне фарбування", "default_value": 1}], "input_schema": [{"key": "area_m2", "max": 50, "min": 1, "type": "number", "unit": "м2", "label": "Площа фасадів", "default_value": 6}, {"key": "quantity", "max": 50, "min": 1, "type": "number", "unit": "шт", "label": "Кількість модулів", "default_value": 6}, {"key": "has_paint", "type": "boolean", "unit": "bool", "label": "Потрібне фарбування", "default_value": 1}], "product_type": "furniture"}	\N	\N	2026-03-19 10:42:30.617642+00
21a6cdd5-6c0c-42e3-afe7-9e3d84727ca3	\N	system	UPDATE	price_formulas	be5bbc75-7570-49fe-b715-69d52d6c8485	{"id": "be5bbc75-7570-49fe-b715-69d52d6c8485", "name": "window_pvc_install_v1", "is_active": true, "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:28.953+00:00", "description": "Формула розрахунку ПВХ-вікон з монтажем та логістикою.", "user_inputs": [], "input_schema": [{"key": "width_m", "max": 4, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 1.6}, {"key": "height_m", "max": 3, "min": 0.5, "type": "number", "unit": "м", "label": "Висота", "default_value": 1.4}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "floors", "max": 25, "min": 1, "type": "number", "unit": "пов.", "label": "Поверх", "default_value": 1}], "product_type": "window"}	{"id": "be5bbc75-7570-49fe-b715-69d52d6c8485", "name": "window_pvc_install_v1", "is_active": true, "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:30.740234+00:00", "description": "Формула розрахунку ПВХ-вікон з монтажем та логістикою.", "user_inputs": [{"key": "width_m", "max": 4, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 1.6}, {"key": "height_m", "max": 3, "min": 0.5, "type": "number", "unit": "м", "label": "Висота", "default_value": 1.4}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "floors", "max": 25, "min": 1, "type": "number", "unit": "пов.", "label": "Поверх", "default_value": 1}], "input_schema": [{"key": "width_m", "max": 4, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 1.6}, {"key": "height_m", "max": 3, "min": 0.5, "type": "number", "unit": "м", "label": "Висота", "default_value": 1.4}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "floors", "max": 25, "min": 1, "type": "number", "unit": "пов.", "label": "Поверх", "default_value": 1}], "product_type": "window"}	\N	\N	2026-03-19 10:42:30.740234+00
cc49d0b1-1cf2-49a5-9b44-13fdb6ddd5d6	\N	system	UPDATE	price_presets	99c5d22c-1aa7-489b-a961-facb07700a07	{"id": "99c5d22c-1aa7-489b-a961-facb07700a07", "name": "Дуб (дошка)", "unit": "м2", "notes": "Ціна за м2 дубової дошки", "value": 1200.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:29.659655+00:00", "variable_key": "oak_board"}	{"id": "99c5d22c-1aa7-489b-a961-facb07700a07", "name": "Дуб (дошка)", "unit": "м2", "notes": "Ціна за м2 дубової дошки", "value": 1200.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.315042+00:00", "variable_key": "oak_board"}	\N	\N	2026-03-19 10:53:26.315042+00
011f92de-50a3-4a94-87de-94ea7c889b1a	\N	system	UPDATE	price_presets	e008de1d-8c13-43d8-a5c7-9d2f67709735	{"id": "e008de1d-8c13-43d8-a5c7-9d2f67709735", "name": "Ясен (дошка)", "unit": "м2", "notes": "Ціна за м2 ясеневої дошки", "value": 900.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:29.659655+00:00", "variable_key": "ash_board"}	{"id": "e008de1d-8c13-43d8-a5c7-9d2f67709735", "name": "Ясен (дошка)", "unit": "м2", "notes": "Ціна за м2 ясеневої дошки", "value": 900.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.315042+00:00", "variable_key": "ash_board"}	\N	\N	2026-03-19 10:53:26.315042+00
1c796471-d49d-41b1-9012-749695ebefd1	\N	system	UPDATE	price_presets	e84cc067-ad39-43ee-af8a-e2ad7ead1a33	{"id": "e84cc067-ad39-43ee-af8a-e2ad7ead1a33", "name": "Сосна (дошка)", "unit": "м2", "notes": "Ціна за м2 соснової дошки", "value": 450.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:29.659655+00:00", "variable_key": "pine_board"}	{"id": "e84cc067-ad39-43ee-af8a-e2ad7ead1a33", "name": "Сосна (дошка)", "unit": "м2", "notes": "Ціна за м2 соснової дошки", "value": 450.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.315042+00:00", "variable_key": "pine_board"}	\N	\N	2026-03-19 10:53:26.315042+00
5a909581-dafb-4b2c-b088-b2a9dffeb87a	\N	system	UPDATE	price_presets	e4ed5026-7bc7-487b-a10b-d98fc7ef3ac3	{"id": "e4ed5026-7bc7-487b-a10b-d98fc7ef3ac3", "name": "МДФ 16 мм", "unit": "м2", "notes": "Лист МДФ 16 мм", "value": 280.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:29.659655+00:00", "variable_key": "mdf_16"}	{"id": "e4ed5026-7bc7-487b-a10b-d98fc7ef3ac3", "name": "МДФ 16 мм", "unit": "м2", "notes": "Лист МДФ 16 мм", "value": 280.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.315042+00:00", "variable_key": "mdf_16"}	\N	\N	2026-03-19 10:53:26.315042+00
46710885-820c-4c8c-96a0-682b106a1639	\N	system	UPDATE	price_presets	af8e144e-e3dc-4433-91a1-a00229013ade	{"id": "af8e144e-e3dc-4433-91a1-a00229013ade", "name": "Фанера 18 мм", "unit": "м2", "notes": "Фанера 18 мм", "value": 320.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:29.659655+00:00", "variable_key": "plywood_18"}	{"id": "af8e144e-e3dc-4433-91a1-a00229013ade", "name": "Фанера 18 мм", "unit": "м2", "notes": "Фанера 18 мм", "value": 320.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.315042+00:00", "variable_key": "plywood_18"}	\N	\N	2026-03-19 10:53:26.315042+00
b728b765-b343-45f2-a4c9-a7a39919a065	\N	system	INSERT	price_presets	f1000000-0000-0000-0000-000000000009	\N	{"id": "f1000000-0000-0000-0000-000000000009", "name": "Фурнітура вікно (комплект)", "unit": "комплект", "notes": "Завіси + ручка поворотно-відкидна", "value": 850.00, "category": "consumable", "currency": "UAH", "created_at": "2026-04-11T08:41:06.956828+00:00", "updated_at": "2026-04-11T08:41:06.956828+00:00", "variable_key": "window_hardware_set"}	\N	\N	2026-04-11 08:41:06.956828+00
fe8d90e2-b0b4-4ff8-b683-3fc56e1f4544	\N	system	UPDATE	price_presets	db977989-ed92-4ff6-b9e1-6f12dae5fd92	{"id": "db977989-ed92-4ff6-b9e1-6f12dae5fd92", "name": "Фурнітура стандарт", "unit": "комплект", "notes": "Петлі, ручка, замок", "value": 1800.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:29.659655+00:00", "variable_key": "hardware_std"}	{"id": "db977989-ed92-4ff6-b9e1-6f12dae5fd92", "name": "Фурнітура стандарт", "unit": "комплект", "notes": "Петлі, ручка, замок", "value": 1800.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.315042+00:00", "variable_key": "hardware_std"}	\N	\N	2026-03-19 10:53:26.315042+00
e92c5e28-b50b-4637-8022-2e31f5625187	\N	system	UPDATE	price_presets	baad56c7-803d-4870-b7cf-5aa456dc9df4	{"id": "baad56c7-803d-4870-b7cf-5aa456dc9df4", "name": "Фурнітура преміум", "unit": "комплект", "notes": "Преміальний комплект фурнітури", "value": 4500.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:29.659655+00:00", "variable_key": "hardware_premium"}	{"id": "baad56c7-803d-4870-b7cf-5aa456dc9df4", "name": "Фурнітура преміум", "unit": "комплект", "notes": "Преміальний комплект фурнітури", "value": 4500.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.315042+00:00", "variable_key": "hardware_premium"}	\N	\N	2026-03-19 10:53:26.315042+00
d5af1f8a-9e34-4572-810b-6330a9bf8ddb	\N	system	UPDATE	price_presets	4717b8f3-1508-4ea9-9312-01d1705d5b75	{"id": "4717b8f3-1508-4ea9-9312-01d1705d5b75", "name": "Скло матове 4 мм", "unit": "м2", "notes": "Матовe скло 4 мм", "value": 650.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:29.659655+00:00", "variable_key": "glass_frosted"}	{"id": "4717b8f3-1508-4ea9-9312-01d1705d5b75", "name": "Скло матове 4 мм", "unit": "м2", "notes": "Матовe скло 4 мм", "value": 650.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.315042+00:00", "variable_key": "glass_frosted"}	\N	\N	2026-03-19 10:53:26.315042+00
0e489271-cf12-40ea-8bad-36ca70a56ecb	\N	system	UPDATE	price_presets	559b246c-f11f-4f01-8532-14c9072587c5	{"id": "559b246c-f11f-4f01-8532-14c9072587c5", "name": "Монтаж дверей", "unit": "шт", "notes": "Встановлення одного дверного блоку", "value": 1500.00, "category": "labor", "currency": "UAH", "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:29.659655+00:00", "variable_key": "install_door"}	{"id": "559b246c-f11f-4f01-8532-14c9072587c5", "name": "Монтаж дверей", "unit": "шт", "notes": "Встановлення одного дверного блоку", "value": 1500.00, "category": "labor", "currency": "UAH", "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.315042+00:00", "variable_key": "install_door"}	\N	\N	2026-03-19 10:53:26.315042+00
914a9e39-6766-4e94-8214-a0895610c4d4	\N	system	UPDATE	price_presets	b9a8194e-8fec-4de1-b6c2-a4e7f347ed8c	{"id": "b9a8194e-8fec-4de1-b6c2-a4e7f347ed8c", "name": "Монтаж вікна", "unit": "шт", "notes": "Встановлення одного вікна", "value": 2200.00, "category": "labor", "currency": "UAH", "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:29.659655+00:00", "variable_key": "install_window"}	{"id": "b9a8194e-8fec-4de1-b6c2-a4e7f347ed8c", "name": "Монтаж вікна", "unit": "шт", "notes": "Встановлення одного вікна", "value": 2200.00, "category": "labor", "currency": "UAH", "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.315042+00:00", "variable_key": "install_window"}	\N	\N	2026-03-19 10:53:26.315042+00
7b6f034f-c811-4aca-9a8b-028cffa4065d	\N	system	UPDATE	price_presets	a56c5c63-3107-4411-a741-463f94daaada	{"id": "a56c5c63-3107-4411-a741-463f94daaada", "name": "Столяр година", "unit": "год", "notes": "Погодинна ставка майстра", "value": 250.00, "category": "labor", "currency": "UAH", "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:29.659655+00:00", "variable_key": "carpenter_hour"}	{"id": "a56c5c63-3107-4411-a741-463f94daaada", "name": "Столяр година", "unit": "год", "notes": "Погодинна ставка майстра", "value": 250.00, "category": "labor", "currency": "UAH", "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.315042+00:00", "variable_key": "carpenter_hour"}	\N	\N	2026-03-19 10:53:26.315042+00
1b835c35-2097-48f8-8bd4-d765d90db6da	\N	system	UPDATE	price_presets	64e9eed0-23e8-483f-9238-479eb1a65e42	{"id": "64e9eed0-23e8-483f-9238-479eb1a65e42", "name": "Цех за день", "unit": "день", "notes": "Амортизація цеху за день", "value": 800.00, "category": "overhead", "currency": "UAH", "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:29.659655+00:00", "variable_key": "workshop_day"}	{"id": "64e9eed0-23e8-483f-9238-479eb1a65e42", "name": "Цех за день", "unit": "день", "notes": "Амортизація цеху за день", "value": 800.00, "category": "overhead", "currency": "UAH", "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.315042+00:00", "variable_key": "workshop_day"}	\N	\N	2026-03-19 10:53:26.315042+00
5625293a-af37-44e1-ac94-a802f920580b	\N	system	UPDATE	price_presets	7b7cfb5b-530a-4de0-83f2-535dab245270	{"id": "7b7cfb5b-530a-4de0-83f2-535dab245270", "name": "Доставка за км", "unit": "км", "notes": "Логістика за кілометр", "value": 15.00, "category": "overhead", "currency": "UAH", "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:29.659655+00:00", "variable_key": "delivery_km"}	{"id": "7b7cfb5b-530a-4de0-83f2-535dab245270", "name": "Доставка за км", "unit": "км", "notes": "Логістика за кілометр", "value": 15.00, "category": "overhead", "currency": "UAH", "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.315042+00:00", "variable_key": "delivery_km"}	\N	\N	2026-03-19 10:53:26.315042+00
1bfedf08-0923-4d58-9c2b-ba176e1afa9e	\N	system	UPDATE	price_formulas	1d5eba06-637d-499f-ab11-9d7f90f1fa08	{"id": "1d5eba06-637d-499f-ab11-9d7f90f1fa08", "name": "kitchen_furniture_ash_v1", "is_active": true, "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.909666+00:00", "description": "Формула для кухонь та корпусних меблів на базі ясеня й МДФ.", "user_inputs": [{"key": "area_m2", "max": 50, "min": 1, "type": "number", "unit": "м2", "label": "Площа фасадів", "default_value": 6}, {"key": "quantity", "max": 50, "min": 1, "type": "number", "unit": "шт", "label": "Кількість модулів", "default_value": 6}, {"key": "has_paint", "type": "boolean", "unit": "bool", "label": "Потрібне фарбування", "default_value": 1}], "input_schema": [{"key": "area_m2", "max": 50, "min": 1, "type": "number", "unit": "м2", "label": "Площа фасадів", "default_value": 6}, {"key": "quantity", "max": 50, "min": 1, "type": "number", "unit": "шт", "label": "Кількість модулів", "default_value": 6}, {"key": "has_paint", "type": "boolean", "unit": "bool", "label": "Потрібне фарбування", "default_value": 1}], "product_type": "furniture"}	{"id": "1d5eba06-637d-499f-ab11-9d7f90f1fa08", "name": "kitchen_furniture_ash_v1", "is_active": true, "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:27.23708+00:00", "description": "Формула для кухонь та корпусних меблів на базі ясеня й МДФ.", "user_inputs": [{"key": "area_m2", "max": 50, "min": 1, "type": "number", "unit": "м2", "label": "Площа фасадів", "default_value": 6}, {"key": "quantity", "max": 50, "min": 1, "type": "number", "unit": "шт", "label": "Кількість модулів", "default_value": 6}, {"key": "has_paint", "type": "boolean", "unit": "bool", "label": "Потрібне фарбування", "default_value": 1}], "input_schema": [{"key": "area_m2", "max": 50, "min": 1, "type": "number", "unit": "м2", "label": "Площа фасадів", "default_value": 6}, {"key": "quantity", "max": 50, "min": 1, "type": "number", "unit": "шт", "label": "Кількість модулів", "default_value": 6}, {"key": "has_paint", "type": "boolean", "unit": "bool", "label": "Потрібне фарбування", "default_value": 1}], "product_type": "furniture"}	\N	\N	2026-03-19 10:53:27.23708+00
c91f7f95-7dec-4a7b-822f-9238a0df8596	\N	system	UPDATE	price_formulas	72e9e72d-9788-486a-840a-bd7d7f1377db	{"id": "72e9e72d-9788-486a-840a-bd7d7f1377db", "name": "door_entry_oak_v1", "is_active": true, "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:30.493744+00:00", "description": "Базова формула для вхідних дубових дверей з опціональним склінням.", "user_inputs": [{"key": "width_m", "max": 1.5, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 0.9}, {"key": "height_m", "max": 2.8, "min": 1.8, "type": "number", "unit": "м", "label": "Висота", "default_value": 2.1}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "has_glass", "type": "boolean", "unit": "bool", "label": "Є скло", "default_value": 0}], "input_schema": [{"key": "width_m", "max": 1.5, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 0.9}, {"key": "height_m", "max": 2.8, "min": 1.8, "type": "number", "unit": "м", "label": "Висота", "default_value": 2.1}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "has_glass", "type": "boolean", "unit": "bool", "label": "Є скло", "default_value": 0}], "product_type": "door"}	{"id": "72e9e72d-9788-486a-840a-bd7d7f1377db", "name": "door_entry_oak_v1", "is_active": true, "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.909666+00:00", "description": "Базова формула для вхідних дубових дверей з опціональним склінням.", "user_inputs": [{"key": "width_m", "max": 1.5, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 0.9}, {"key": "height_m", "max": 2.8, "min": 1.8, "type": "number", "unit": "м", "label": "Висота", "default_value": 2.1}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "has_glass", "type": "boolean", "unit": "bool", "label": "Є скло", "default_value": 0}], "input_schema": [{"key": "width_m", "max": 1.5, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 0.9}, {"key": "height_m", "max": 2.8, "min": 1.8, "type": "number", "unit": "м", "label": "Висота", "default_value": 2.1}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "has_glass", "type": "boolean", "unit": "bool", "label": "Є скло", "default_value": 0}], "product_type": "door"}	\N	\N	2026-03-19 10:53:26.909666+00
0baf5ecc-a83b-46a6-bb93-374b802856c0	\N	system	UPDATE	price_formulas	1d5eba06-637d-499f-ab11-9d7f90f1fa08	{"id": "1d5eba06-637d-499f-ab11-9d7f90f1fa08", "name": "kitchen_furniture_ash_v1", "is_active": true, "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:30.617642+00:00", "description": "Формула для кухонь та корпусних меблів на базі ясеня й МДФ.", "user_inputs": [{"key": "area_m2", "max": 50, "min": 1, "type": "number", "unit": "м2", "label": "Площа фасадів", "default_value": 6}, {"key": "quantity", "max": 50, "min": 1, "type": "number", "unit": "шт", "label": "Кількість модулів", "default_value": 6}, {"key": "has_paint", "type": "boolean", "unit": "bool", "label": "Потрібне фарбування", "default_value": 1}], "input_schema": [{"key": "area_m2", "max": 50, "min": 1, "type": "number", "unit": "м2", "label": "Площа фасадів", "default_value": 6}, {"key": "quantity", "max": 50, "min": 1, "type": "number", "unit": "шт", "label": "Кількість модулів", "default_value": 6}, {"key": "has_paint", "type": "boolean", "unit": "bool", "label": "Потрібне фарбування", "default_value": 1}], "product_type": "furniture"}	{"id": "1d5eba06-637d-499f-ab11-9d7f90f1fa08", "name": "kitchen_furniture_ash_v1", "is_active": true, "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.909666+00:00", "description": "Формула для кухонь та корпусних меблів на базі ясеня й МДФ.", "user_inputs": [{"key": "area_m2", "max": 50, "min": 1, "type": "number", "unit": "м2", "label": "Площа фасадів", "default_value": 6}, {"key": "quantity", "max": 50, "min": 1, "type": "number", "unit": "шт", "label": "Кількість модулів", "default_value": 6}, {"key": "has_paint", "type": "boolean", "unit": "bool", "label": "Потрібне фарбування", "default_value": 1}], "input_schema": [{"key": "area_m2", "max": 50, "min": 1, "type": "number", "unit": "м2", "label": "Площа фасадів", "default_value": 6}, {"key": "quantity", "max": 50, "min": 1, "type": "number", "unit": "шт", "label": "Кількість модулів", "default_value": 6}, {"key": "has_paint", "type": "boolean", "unit": "bool", "label": "Потрібне фарбування", "default_value": 1}], "product_type": "furniture"}	\N	\N	2026-03-19 10:53:26.909666+00
e5b59a0d-efe3-403d-8c22-0771abed1f23	\N	system	UPDATE	price_formulas	be5bbc75-7570-49fe-b715-69d52d6c8485	{"id": "be5bbc75-7570-49fe-b715-69d52d6c8485", "name": "window_pvc_install_v1", "is_active": true, "created_at": "2026-03-19T10:42:28.953+00:00", "updated_at": "2026-03-19T10:42:30.740234+00:00", "description": "Формула розрахунку ПВХ-вікон з монтажем та логістикою.", "user_inputs": [{"key": "width_m", "max": 4, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 1.6}, {"key": "height_m", "max": 3, "min": 0.5, "type": "number", "unit": "м", "label": "Висота", "default_value": 1.4}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "floors", "max": 25, "min": 1, "type": "number", "unit": "пов.", "label": "Поверх", "default_value": 1}], "input_schema": [{"key": "width_m", "max": 4, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 1.6}, {"key": "height_m", "max": 3, "min": 0.5, "type": "number", "unit": "м", "label": "Висота", "default_value": 1.4}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "floors", "max": 25, "min": 1, "type": "number", "unit": "пов.", "label": "Поверх", "default_value": 1}], "product_type": "window"}	{"id": "be5bbc75-7570-49fe-b715-69d52d6c8485", "name": "window_pvc_install_v1", "is_active": true, "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.909666+00:00", "description": "Формула розрахунку ПВХ-вікон з монтажем та логістикою.", "user_inputs": [{"key": "width_m", "max": 4, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 1.6}, {"key": "height_m", "max": 3, "min": 0.5, "type": "number", "unit": "м", "label": "Висота", "default_value": 1.4}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "floors", "max": 25, "min": 1, "type": "number", "unit": "пов.", "label": "Поверх", "default_value": 1}], "input_schema": [{"key": "width_m", "max": 4, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 1.6}, {"key": "height_m", "max": 3, "min": 0.5, "type": "number", "unit": "м", "label": "Висота", "default_value": 1.4}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "floors", "max": 25, "min": 1, "type": "number", "unit": "пов.", "label": "Поверх", "default_value": 1}], "product_type": "window"}	\N	\N	2026-03-19 10:53:26.909666+00
e3ef8b4a-961c-49d1-b06b-ff611e4acdb0	\N	system	UPDATE	price_formulas	72e9e72d-9788-486a-840a-bd7d7f1377db	{"id": "72e9e72d-9788-486a-840a-bd7d7f1377db", "name": "door_entry_oak_v1", "is_active": true, "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.909666+00:00", "description": "Базова формула для вхідних дубових дверей з опціональним склінням.", "user_inputs": [{"key": "width_m", "max": 1.5, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 0.9}, {"key": "height_m", "max": 2.8, "min": 1.8, "type": "number", "unit": "м", "label": "Висота", "default_value": 2.1}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "has_glass", "type": "boolean", "unit": "bool", "label": "Є скло", "default_value": 0}], "input_schema": [{"key": "width_m", "max": 1.5, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 0.9}, {"key": "height_m", "max": 2.8, "min": 1.8, "type": "number", "unit": "м", "label": "Висота", "default_value": 2.1}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "has_glass", "type": "boolean", "unit": "bool", "label": "Є скло", "default_value": 0}], "product_type": "door"}	{"id": "72e9e72d-9788-486a-840a-bd7d7f1377db", "name": "door_entry_oak_v1", "is_active": true, "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:27.122885+00:00", "description": "Базова формула для вхідних дубових дверей з опціональним склінням.", "user_inputs": [{"key": "width_m", "max": 1.5, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 0.9}, {"key": "height_m", "max": 2.8, "min": 1.8, "type": "number", "unit": "м", "label": "Висота", "default_value": 2.1}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "has_glass", "type": "boolean", "unit": "bool", "label": "Є скло", "default_value": 0}], "input_schema": [{"key": "width_m", "max": 1.5, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 0.9}, {"key": "height_m", "max": 2.8, "min": 1.8, "type": "number", "unit": "м", "label": "Висота", "default_value": 2.1}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "has_glass", "type": "boolean", "unit": "bool", "label": "Є скло", "default_value": 0}], "product_type": "door"}	\N	\N	2026-03-19 10:53:27.122885+00
17cc5693-e5af-4946-85f3-b23197f26651	\N	system	UPDATE	price_formulas	be5bbc75-7570-49fe-b715-69d52d6c8485	{"id": "be5bbc75-7570-49fe-b715-69d52d6c8485", "name": "window_pvc_install_v1", "is_active": true, "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.909666+00:00", "description": "Формула розрахунку ПВХ-вікон з монтажем та логістикою.", "user_inputs": [{"key": "width_m", "max": 4, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 1.6}, {"key": "height_m", "max": 3, "min": 0.5, "type": "number", "unit": "м", "label": "Висота", "default_value": 1.4}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "floors", "max": 25, "min": 1, "type": "number", "unit": "пов.", "label": "Поверх", "default_value": 1}], "input_schema": [{"key": "width_m", "max": 4, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 1.6}, {"key": "height_m", "max": 3, "min": 0.5, "type": "number", "unit": "м", "label": "Висота", "default_value": 1.4}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "floors", "max": 25, "min": 1, "type": "number", "unit": "пов.", "label": "Поверх", "default_value": 1}], "product_type": "window"}	{"id": "be5bbc75-7570-49fe-b715-69d52d6c8485", "name": "window_pvc_install_v1", "is_active": true, "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:27.410197+00:00", "description": "Формула розрахунку ПВХ-вікон з монтажем та логістикою.", "user_inputs": [{"key": "width_m", "max": 4, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 1.6}, {"key": "height_m", "max": 3, "min": 0.5, "type": "number", "unit": "м", "label": "Висота", "default_value": 1.4}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "floors", "max": 25, "min": 1, "type": "number", "unit": "пов.", "label": "Поверх", "default_value": 1}], "input_schema": [{"key": "width_m", "max": 4, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 1.6}, {"key": "height_m", "max": 3, "min": 0.5, "type": "number", "unit": "м", "label": "Висота", "default_value": 1.4}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "floors", "max": 25, "min": 1, "type": "number", "unit": "пов.", "label": "Поверх", "default_value": 1}], "product_type": "window"}	\N	\N	2026-03-19 10:53:27.410197+00
39abcfb4-9d5c-49ae-9b17-97b768d9b67d	\N	system	INSERT	inquiries	5b461752-6987-4d00-a8b0-48484272ace7	\N	{"id": "5b461752-6987-4d00-a8b0-48484272ace7", "name": "Олександр", "email": "user2@example.com", "phone": "+380670000001", "status": "new", "channel": "web_form", "message": "Hello! Whatsap?", "created_at": "2026-04-11T08:24:29.423525+00:00", "source_page": "/en/contact", "service_type": "Інше", "configuration": null, "chat_session_id": null}	\N	\N	2026-04-11 08:24:29.423525+00
81b24a79-550a-4ebd-aa2d-13ceb6e5ecf8	\N	system	UPDATE	price_presets	99c5d22c-1aa7-489b-a961-facb07700a07	{"id": "99c5d22c-1aa7-489b-a961-facb07700a07", "name": "Дуб (дошка)", "unit": "м2", "notes": "Ціна за м2 дубової дошки", "value": 1200.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.315042+00:00", "variable_key": "oak_board"}	{"id": "99c5d22c-1aa7-489b-a961-facb07700a07", "name": "Дуб (дошка)", "unit": "м2", "notes": "Ціна за м2 дубової дошки", "value": 1200.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.243714+00:00", "variable_key": "oak_board"}	\N	\N	2026-03-19 10:53:44.243714+00
4790ee8e-c526-4461-9411-9ecd01698cfa	\N	system	UPDATE	price_presets	e008de1d-8c13-43d8-a5c7-9d2f67709735	{"id": "e008de1d-8c13-43d8-a5c7-9d2f67709735", "name": "Ясен (дошка)", "unit": "м2", "notes": "Ціна за м2 ясеневої дошки", "value": 900.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.315042+00:00", "variable_key": "ash_board"}	{"id": "e008de1d-8c13-43d8-a5c7-9d2f67709735", "name": "Ясен (дошка)", "unit": "м2", "notes": "Ціна за м2 ясеневої дошки", "value": 900.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.243714+00:00", "variable_key": "ash_board"}	\N	\N	2026-03-19 10:53:44.243714+00
41289523-e63d-472f-b666-7f48ba23b372	\N	system	UPDATE	price_presets	e84cc067-ad39-43ee-af8a-e2ad7ead1a33	{"id": "e84cc067-ad39-43ee-af8a-e2ad7ead1a33", "name": "Сосна (дошка)", "unit": "м2", "notes": "Ціна за м2 соснової дошки", "value": 450.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.315042+00:00", "variable_key": "pine_board"}	{"id": "e84cc067-ad39-43ee-af8a-e2ad7ead1a33", "name": "Сосна (дошка)", "unit": "м2", "notes": "Ціна за м2 соснової дошки", "value": 450.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.243714+00:00", "variable_key": "pine_board"}	\N	\N	2026-03-19 10:53:44.243714+00
1d768c9b-5457-4a1e-a083-ba181702c02a	\N	system	UPDATE	price_presets	e4ed5026-7bc7-487b-a10b-d98fc7ef3ac3	{"id": "e4ed5026-7bc7-487b-a10b-d98fc7ef3ac3", "name": "МДФ 16 мм", "unit": "м2", "notes": "Лист МДФ 16 мм", "value": 280.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.315042+00:00", "variable_key": "mdf_16"}	{"id": "e4ed5026-7bc7-487b-a10b-d98fc7ef3ac3", "name": "МДФ 16 мм", "unit": "м2", "notes": "Лист МДФ 16 мм", "value": 280.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.243714+00:00", "variable_key": "mdf_16"}	\N	\N	2026-03-19 10:53:44.243714+00
ccbff50d-ec50-4313-96e2-7e85726acb85	\N	system	UPDATE	price_presets	af8e144e-e3dc-4433-91a1-a00229013ade	{"id": "af8e144e-e3dc-4433-91a1-a00229013ade", "name": "Фанера 18 мм", "unit": "м2", "notes": "Фанера 18 мм", "value": 320.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.315042+00:00", "variable_key": "plywood_18"}	{"id": "af8e144e-e3dc-4433-91a1-a00229013ade", "name": "Фанера 18 мм", "unit": "м2", "notes": "Фанера 18 мм", "value": 320.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.243714+00:00", "variable_key": "plywood_18"}	\N	\N	2026-03-19 10:53:44.243714+00
a3c5b109-d3d2-42b6-8649-da5413151917	\N	system	UPDATE	price_presets	35007068-9034-4ffe-87cf-4fc69ff0f220	{"id": "35007068-9034-4ffe-87cf-4fc69ff0f220", "name": "Лак матовий", "unit": "м2", "notes": "Лакування у 2 шари", "value": 85.00, "category": "consumable", "currency": "UAH", "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.315042+00:00", "variable_key": "varnish_matte"}	{"id": "35007068-9034-4ffe-87cf-4fc69ff0f220", "name": "Лак матовий", "unit": "м2", "notes": "Лакування у 2 шари", "value": 85.00, "category": "consumable", "currency": "UAH", "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.243714+00:00", "variable_key": "varnish_matte"}	\N	\N	2026-03-19 10:53:44.243714+00
8fde4a69-7f00-4908-a70f-ed6ce9422302	\N	system	UPDATE	price_presets	03c90c18-38ca-4b37-8675-6fbc1d8d2379	{"id": "03c90c18-38ca-4b37-8675-6fbc1d8d2379", "name": "Фарба біла", "unit": "м2", "notes": "Акрилова фарба", "value": 120.00, "category": "consumable", "currency": "UAH", "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.315042+00:00", "variable_key": "paint_white"}	{"id": "03c90c18-38ca-4b37-8675-6fbc1d8d2379", "name": "Фарба біла", "unit": "м2", "notes": "Акрилова фарба", "value": 120.00, "category": "consumable", "currency": "UAH", "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.243714+00:00", "variable_key": "paint_white"}	\N	\N	2026-03-19 10:53:44.243714+00
0806eb84-c1d3-4789-b4c9-c5a4cf61544c	\N	system	UPDATE	price_presets	db977989-ed92-4ff6-b9e1-6f12dae5fd92	{"id": "db977989-ed92-4ff6-b9e1-6f12dae5fd92", "name": "Фурнітура стандарт", "unit": "комплект", "notes": "Петлі, ручка, замок", "value": 1800.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.315042+00:00", "variable_key": "hardware_std"}	{"id": "db977989-ed92-4ff6-b9e1-6f12dae5fd92", "name": "Фурнітура стандарт", "unit": "комплект", "notes": "Петлі, ручка, замок", "value": 1800.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.243714+00:00", "variable_key": "hardware_std"}	\N	\N	2026-03-19 10:53:44.243714+00
6c8c003d-aecd-4f5a-b32a-0c089b7a89ef	\N	system	UPDATE	price_presets	baad56c7-803d-4870-b7cf-5aa456dc9df4	{"id": "baad56c7-803d-4870-b7cf-5aa456dc9df4", "name": "Фурнітура преміум", "unit": "комплект", "notes": "Преміальний комплект фурнітури", "value": 4500.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.315042+00:00", "variable_key": "hardware_premium"}	{"id": "baad56c7-803d-4870-b7cf-5aa456dc9df4", "name": "Фурнітура преміум", "unit": "комплект", "notes": "Преміальний комплект фурнітури", "value": 4500.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.243714+00:00", "variable_key": "hardware_premium"}	\N	\N	2026-03-19 10:53:44.243714+00
3a774d4f-c347-4b2a-ac54-8ae3e3c8f911	\N	system	UPDATE	price_presets	4717b8f3-1508-4ea9-9312-01d1705d5b75	{"id": "4717b8f3-1508-4ea9-9312-01d1705d5b75", "name": "Скло матове 4 мм", "unit": "м2", "notes": "Матовe скло 4 мм", "value": 650.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.315042+00:00", "variable_key": "glass_frosted"}	{"id": "4717b8f3-1508-4ea9-9312-01d1705d5b75", "name": "Скло матове 4 мм", "unit": "м2", "notes": "Матовe скло 4 мм", "value": 650.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.243714+00:00", "variable_key": "glass_frosted"}	\N	\N	2026-03-19 10:53:44.243714+00
41472269-c846-47b8-aa61-138158f281ed	\N	system	UPDATE	price_presets	559b246c-f11f-4f01-8532-14c9072587c5	{"id": "559b246c-f11f-4f01-8532-14c9072587c5", "name": "Монтаж дверей", "unit": "шт", "notes": "Встановлення одного дверного блоку", "value": 1500.00, "category": "labor", "currency": "UAH", "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.315042+00:00", "variable_key": "install_door"}	{"id": "559b246c-f11f-4f01-8532-14c9072587c5", "name": "Монтаж дверей", "unit": "шт", "notes": "Встановлення одного дверного блоку", "value": 1500.00, "category": "labor", "currency": "UAH", "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.243714+00:00", "variable_key": "install_door"}	\N	\N	2026-03-19 10:53:44.243714+00
0cad9820-151c-4765-ad9b-b1fcc8fd4e0b	\N	system	UPDATE	price_presets	b9a8194e-8fec-4de1-b6c2-a4e7f347ed8c	{"id": "b9a8194e-8fec-4de1-b6c2-a4e7f347ed8c", "name": "Монтаж вікна", "unit": "шт", "notes": "Встановлення одного вікна", "value": 2200.00, "category": "labor", "currency": "UAH", "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.315042+00:00", "variable_key": "install_window"}	{"id": "b9a8194e-8fec-4de1-b6c2-a4e7f347ed8c", "name": "Монтаж вікна", "unit": "шт", "notes": "Встановлення одного вікна", "value": 2200.00, "category": "labor", "currency": "UAH", "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.243714+00:00", "variable_key": "install_window"}	\N	\N	2026-03-19 10:53:44.243714+00
bb35bcc5-f770-4c2d-94f9-659bed23bbe0	\N	system	UPDATE	price_presets	a56c5c63-3107-4411-a741-463f94daaada	{"id": "a56c5c63-3107-4411-a741-463f94daaada", "name": "Столяр година", "unit": "год", "notes": "Погодинна ставка майстра", "value": 250.00, "category": "labor", "currency": "UAH", "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.315042+00:00", "variable_key": "carpenter_hour"}	{"id": "a56c5c63-3107-4411-a741-463f94daaada", "name": "Столяр година", "unit": "год", "notes": "Погодинна ставка майстра", "value": 250.00, "category": "labor", "currency": "UAH", "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.243714+00:00", "variable_key": "carpenter_hour"}	\N	\N	2026-03-19 10:53:44.243714+00
3ebba57f-7428-4ae0-a818-533eb4c4da81	\N	system	UPDATE	price_presets	64e9eed0-23e8-483f-9238-479eb1a65e42	{"id": "64e9eed0-23e8-483f-9238-479eb1a65e42", "name": "Цех за день", "unit": "день", "notes": "Амортизація цеху за день", "value": 800.00, "category": "overhead", "currency": "UAH", "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.315042+00:00", "variable_key": "workshop_day"}	{"id": "64e9eed0-23e8-483f-9238-479eb1a65e42", "name": "Цех за день", "unit": "день", "notes": "Амортизація цеху за день", "value": 800.00, "category": "overhead", "currency": "UAH", "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.243714+00:00", "variable_key": "workshop_day"}	\N	\N	2026-03-19 10:53:44.243714+00
f44f2c97-f9de-4fdf-8b51-6e9d8b551c32	\N	system	UPDATE	price_presets	7b7cfb5b-530a-4de0-83f2-535dab245270	{"id": "7b7cfb5b-530a-4de0-83f2-535dab245270", "name": "Доставка за км", "unit": "км", "notes": "Логістика за кілометр", "value": 15.00, "category": "overhead", "currency": "UAH", "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:26.315042+00:00", "variable_key": "delivery_km"}	{"id": "7b7cfb5b-530a-4de0-83f2-535dab245270", "name": "Доставка за км", "unit": "км", "notes": "Логістика за кілометр", "value": 15.00, "category": "overhead", "currency": "UAH", "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.243714+00:00", "variable_key": "delivery_km"}	\N	\N	2026-03-19 10:53:44.243714+00
51274b81-c832-41c6-8a79-fcdfa246b2b0	\N	system	UPDATE	price_formulas	1d5eba06-637d-499f-ab11-9d7f90f1fa08	{"id": "1d5eba06-637d-499f-ab11-9d7f90f1fa08", "name": "kitchen_furniture_ash_v1", "is_active": true, "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.524711+00:00", "description": "Формула для кухонь та корпусних меблів на базі ясеня й МДФ.", "user_inputs": [{"key": "area_m2", "max": 50, "min": 1, "type": "number", "unit": "м2", "label": "Площа фасадів", "default_value": 6}, {"key": "quantity", "max": 50, "min": 1, "type": "number", "unit": "шт", "label": "Кількість модулів", "default_value": 6}, {"key": "has_paint", "type": "boolean", "unit": "bool", "label": "Потрібне фарбування", "default_value": 1}], "input_schema": [{"key": "area_m2", "max": 50, "min": 1, "type": "number", "unit": "м2", "label": "Площа фасадів", "default_value": 6}, {"key": "quantity", "max": 50, "min": 1, "type": "number", "unit": "шт", "label": "Кількість модулів", "default_value": 6}, {"key": "has_paint", "type": "boolean", "unit": "bool", "label": "Потрібне фарбування", "default_value": 1}], "product_type": "furniture"}	{"id": "1d5eba06-637d-499f-ab11-9d7f90f1fa08", "name": "kitchen_furniture_ash_v1", "is_active": true, "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.710552+00:00", "description": "Формула для кухонь та корпусних меблів на базі ясеня й МДФ.", "user_inputs": [{"key": "area_m2", "max": 50, "min": 1, "type": "number", "unit": "м2", "label": "Площа фасадів", "default_value": 6}, {"key": "quantity", "max": 50, "min": 1, "type": "number", "unit": "шт", "label": "Кількість модулів", "default_value": 6}, {"key": "has_paint", "type": "boolean", "unit": "bool", "label": "Потрібне фарбування", "default_value": 1}], "input_schema": [{"key": "area_m2", "max": 50, "min": 1, "type": "number", "unit": "м2", "label": "Площа фасадів", "default_value": 6}, {"key": "quantity", "max": 50, "min": 1, "type": "number", "unit": "шт", "label": "Кількість модулів", "default_value": 6}, {"key": "has_paint", "type": "boolean", "unit": "bool", "label": "Потрібне фарбування", "default_value": 1}], "product_type": "furniture"}	\N	\N	2026-03-19 10:53:44.710552+00
e246c308-a5da-4684-9af7-cba35c04ed4a	\N	system	UPDATE	projects	030aed74-774b-49cc-b3cb-503f6ba41048	{"id": "030aed74-774b-49cc-b3cb-503f6ba41048", "slug": "kukhnia-z-yasenia-lviv", "style": ["мінімалізм", "теплий сучасний"], "title": "Кухня з ясеня для квартири у Львові", "images": ["https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1600&q=80", "https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=1600&q=80", "https://images.unsplash.com/photo-1616594039964-3ad6f5f1f5f5?auto=format&fit=crop&w=1600&q=80"], "status": "public", "category": "furniture", "location": "Львів", "materials": ["ясен", "МДФ", "скло"], "seo_title": null, "created_at": "2026-03-19T10:53:43.907+00:00", "dimensions": "3.8 м + острів 1.9 м", "sort_order": 0, "updated_at": "2026-03-19T10:53:43.907+00:00", "cover_image": "https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1600&q=80", "description": "Кухонний комплект з натурального ясеня, фарбованими фасадами та вбудованими системами зберігання.", "is_featured": true, "completed_at": "2025-09-03", "duration_days": 31, "privacy_level": "public", "private_notes": null, "blurred_images": [], "seo_description": null, "private_location": null, "private_client_name": null}	{"id": "030aed74-774b-49cc-b3cb-503f6ba41048", "slug": "kukhnia-z-yasenia-lviv", "style": ["мінімалізм", "теплий сучасний"], "title": "Кухня з ясеня для квартири у Львові", "images": ["https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1600&q=80", "https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=1600&q=80", "https://images.unsplash.com/photo-1616594039964-3ad6f5f1f5f5?auto=format&fit=crop&w=1600&q=80"], "status": "public", "category": "furniture", "location": "Львів", "materials": ["ясен", "МДФ", "скло"], "seo_title": "Кухня з ясеня на замовлення у Львові", "created_at": "2026-03-19T10:53:43.907+00:00", "dimensions": "3.8 м + острів 1.9 м", "sort_order": 2, "updated_at": "2026-03-19T10:53:45.514144+00:00", "cover_image": "https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1600&q=80", "description": "Кухонний комплект з натурального ясеня, фарбованими фасадами та вбудованими системами зберігання.", "is_featured": true, "completed_at": "2025-09-03", "duration_days": 31, "privacy_level": "public", "private_notes": null, "blurred_images": [], "seo_description": "Кейс кухні з натурального ясеня з індивідуальним проєктуванням, підбором фурнітури та монтажем.", "private_location": null, "private_client_name": null}	\N	\N	2026-03-19 10:53:45.514144+00
c826ecb8-bb5d-4db3-9caa-e6718a24ac6a	\N	system	UPDATE	price_formulas	72e9e72d-9788-486a-840a-bd7d7f1377db	{"id": "72e9e72d-9788-486a-840a-bd7d7f1377db", "name": "door_entry_oak_v1", "is_active": true, "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:27.122885+00:00", "description": "Базова формула для вхідних дубових дверей з опціональним склінням.", "user_inputs": [{"key": "width_m", "max": 1.5, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 0.9}, {"key": "height_m", "max": 2.8, "min": 1.8, "type": "number", "unit": "м", "label": "Висота", "default_value": 2.1}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "has_glass", "type": "boolean", "unit": "bool", "label": "Є скло", "default_value": 0}], "input_schema": [{"key": "width_m", "max": 1.5, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 0.9}, {"key": "height_m", "max": 2.8, "min": 1.8, "type": "number", "unit": "м", "label": "Висота", "default_value": 2.1}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "has_glass", "type": "boolean", "unit": "bool", "label": "Є скло", "default_value": 0}], "product_type": "door"}	{"id": "72e9e72d-9788-486a-840a-bd7d7f1377db", "name": "door_entry_oak_v1", "is_active": true, "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.524711+00:00", "description": "Базова формула для вхідних дубових дверей з опціональним склінням.", "user_inputs": [{"key": "width_m", "max": 1.5, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 0.9}, {"key": "height_m", "max": 2.8, "min": 1.8, "type": "number", "unit": "м", "label": "Висота", "default_value": 2.1}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "has_glass", "type": "boolean", "unit": "bool", "label": "Є скло", "default_value": 0}], "input_schema": [{"key": "width_m", "max": 1.5, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 0.9}, {"key": "height_m", "max": 2.8, "min": 1.8, "type": "number", "unit": "м", "label": "Висота", "default_value": 2.1}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "has_glass", "type": "boolean", "unit": "bool", "label": "Є скло", "default_value": 0}], "product_type": "door"}	\N	\N	2026-03-19 10:53:44.524711+00
ebcc4fa9-0282-47ef-b856-b173b22aca18	\N	system	UPDATE	price_formulas	1d5eba06-637d-499f-ab11-9d7f90f1fa08	{"id": "1d5eba06-637d-499f-ab11-9d7f90f1fa08", "name": "kitchen_furniture_ash_v1", "is_active": true, "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:27.23708+00:00", "description": "Формула для кухонь та корпусних меблів на базі ясеня й МДФ.", "user_inputs": [{"key": "area_m2", "max": 50, "min": 1, "type": "number", "unit": "м2", "label": "Площа фасадів", "default_value": 6}, {"key": "quantity", "max": 50, "min": 1, "type": "number", "unit": "шт", "label": "Кількість модулів", "default_value": 6}, {"key": "has_paint", "type": "boolean", "unit": "bool", "label": "Потрібне фарбування", "default_value": 1}], "input_schema": [{"key": "area_m2", "max": 50, "min": 1, "type": "number", "unit": "м2", "label": "Площа фасадів", "default_value": 6}, {"key": "quantity", "max": 50, "min": 1, "type": "number", "unit": "шт", "label": "Кількість модулів", "default_value": 6}, {"key": "has_paint", "type": "boolean", "unit": "bool", "label": "Потрібне фарбування", "default_value": 1}], "product_type": "furniture"}	{"id": "1d5eba06-637d-499f-ab11-9d7f90f1fa08", "name": "kitchen_furniture_ash_v1", "is_active": true, "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.524711+00:00", "description": "Формула для кухонь та корпусних меблів на базі ясеня й МДФ.", "user_inputs": [{"key": "area_m2", "max": 50, "min": 1, "type": "number", "unit": "м2", "label": "Площа фасадів", "default_value": 6}, {"key": "quantity", "max": 50, "min": 1, "type": "number", "unit": "шт", "label": "Кількість модулів", "default_value": 6}, {"key": "has_paint", "type": "boolean", "unit": "bool", "label": "Потрібне фарбування", "default_value": 1}], "input_schema": [{"key": "area_m2", "max": 50, "min": 1, "type": "number", "unit": "м2", "label": "Площа фасадів", "default_value": 6}, {"key": "quantity", "max": 50, "min": 1, "type": "number", "unit": "шт", "label": "Кількість модулів", "default_value": 6}, {"key": "has_paint", "type": "boolean", "unit": "bool", "label": "Потрібне фарбування", "default_value": 1}], "product_type": "furniture"}	\N	\N	2026-03-19 10:53:44.524711+00
dda9e371-8eae-4826-9b38-36250508632a	\N	system	UPDATE	price_formulas	be5bbc75-7570-49fe-b715-69d52d6c8485	{"id": "be5bbc75-7570-49fe-b715-69d52d6c8485", "name": "window_pvc_install_v1", "is_active": true, "created_at": "2026-03-19T10:53:25.587+00:00", "updated_at": "2026-03-19T10:53:27.410197+00:00", "description": "Формула розрахунку ПВХ-вікон з монтажем та логістикою.", "user_inputs": [{"key": "width_m", "max": 4, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 1.6}, {"key": "height_m", "max": 3, "min": 0.5, "type": "number", "unit": "м", "label": "Висота", "default_value": 1.4}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "floors", "max": 25, "min": 1, "type": "number", "unit": "пов.", "label": "Поверх", "default_value": 1}], "input_schema": [{"key": "width_m", "max": 4, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 1.6}, {"key": "height_m", "max": 3, "min": 0.5, "type": "number", "unit": "м", "label": "Висота", "default_value": 1.4}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "floors", "max": 25, "min": 1, "type": "number", "unit": "пов.", "label": "Поверх", "default_value": 1}], "product_type": "window"}	{"id": "be5bbc75-7570-49fe-b715-69d52d6c8485", "name": "window_pvc_install_v1", "is_active": true, "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.524711+00:00", "description": "Формула розрахунку ПВХ-вікон з монтажем та логістикою.", "user_inputs": [{"key": "width_m", "max": 4, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 1.6}, {"key": "height_m", "max": 3, "min": 0.5, "type": "number", "unit": "м", "label": "Висота", "default_value": 1.4}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "floors", "max": 25, "min": 1, "type": "number", "unit": "пов.", "label": "Поверх", "default_value": 1}], "input_schema": [{"key": "width_m", "max": 4, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 1.6}, {"key": "height_m", "max": 3, "min": 0.5, "type": "number", "unit": "м", "label": "Висота", "default_value": 1.4}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "floors", "max": 25, "min": 1, "type": "number", "unit": "пов.", "label": "Поверх", "default_value": 1}], "product_type": "window"}	\N	\N	2026-03-19 10:53:44.524711+00
19f9c022-3949-4094-b581-534f8af17a3b	\N	system	INSERT	projects	1fe415e6-12c2-41ae-82aa-c951262f8035	\N	{"id": "1fe415e6-12c2-41ae-82aa-c951262f8035", "slug": "vkhidni-dubovi-dveri-kyiv", "style": ["класика", "сучасна різьба"], "title": "Вхідні дубові двері для приватного будинку", "images": ["https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1600&q=80", "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1600&q=80"], "status": "public", "category": "doors", "location": "Київ", "materials": ["дуб", "метал", "матове скло"], "seo_title": null, "created_at": "2026-03-19T10:53:43.907+00:00", "dimensions": "1100 x 2300 мм", "sort_order": 0, "updated_at": "2026-03-19T10:53:43.907+00:00", "cover_image": "https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1600&q=80", "description": "Індивідуальний комплект вхідних дверей з масиву дуба, прихованим утепленням та преміальною фурнітурою.", "is_featured": true, "completed_at": "2025-11-17", "duration_days": 24, "privacy_level": "public", "private_notes": null, "blurred_images": [], "seo_description": null, "private_location": null, "private_client_name": null}	\N	\N	2026-03-19 10:53:45.270026+00
585278ae-9007-4f24-ba17-52418cd43248	\N	system	INSERT	projects	030aed74-774b-49cc-b3cb-503f6ba41048	\N	{"id": "030aed74-774b-49cc-b3cb-503f6ba41048", "slug": "kukhnia-z-yasenia-lviv", "style": ["мінімалізм", "теплий сучасний"], "title": "Кухня з ясеня для квартири у Львові", "images": ["https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1600&q=80", "https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=1600&q=80", "https://images.unsplash.com/photo-1616594039964-3ad6f5f1f5f5?auto=format&fit=crop&w=1600&q=80"], "status": "public", "category": "furniture", "location": "Львів", "materials": ["ясен", "МДФ", "скло"], "seo_title": null, "created_at": "2026-03-19T10:53:43.907+00:00", "dimensions": "3.8 м + острів 1.9 м", "sort_order": 0, "updated_at": "2026-03-19T10:53:43.907+00:00", "cover_image": "https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1600&q=80", "description": "Кухонний комплект з натурального ясеня, фарбованими фасадами та вбудованими системами зберігання.", "is_featured": true, "completed_at": "2025-09-03", "duration_days": 31, "privacy_level": "public", "private_notes": null, "blurred_images": [], "seo_description": null, "private_location": null, "private_client_name": null}	\N	\N	2026-03-19 10:53:45.270026+00
70bda00a-153d-4642-9d8f-84fad150ff73	\N	system	INSERT	price_presets	f1000000-0000-0000-0000-000000000001	\N	{"id": "f1000000-0000-0000-0000-000000000001", "name": "Дуб масив (1 кв. м)", "unit": "м²", "notes": "Стандартна ціна масиву дуба 1-го сорту", "value": 1800.00, "category": "material", "currency": "UAH", "created_at": "2026-04-11T08:41:06.956828+00:00", "updated_at": "2026-04-11T08:41:06.956828+00:00", "variable_key": "oak_sqm"}	\N	\N	2026-04-11 08:41:06.956828+00
6ddb30c7-712c-4ea4-922b-85760b6fb2ad	\N	system	UPDATE	price_formulas	72e9e72d-9788-486a-840a-bd7d7f1377db	{"id": "72e9e72d-9788-486a-840a-bd7d7f1377db", "name": "door_entry_oak_v1", "is_active": true, "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.524711+00:00", "description": "Базова формула для вхідних дубових дверей з опціональним склінням.", "user_inputs": [{"key": "width_m", "max": 1.5, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 0.9}, {"key": "height_m", "max": 2.8, "min": 1.8, "type": "number", "unit": "м", "label": "Висота", "default_value": 2.1}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "has_glass", "type": "boolean", "unit": "bool", "label": "Є скло", "default_value": 0}], "input_schema": [{"key": "width_m", "max": 1.5, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 0.9}, {"key": "height_m", "max": 2.8, "min": 1.8, "type": "number", "unit": "м", "label": "Висота", "default_value": 2.1}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "has_glass", "type": "boolean", "unit": "bool", "label": "Є скло", "default_value": 0}], "product_type": "door"}	{"id": "72e9e72d-9788-486a-840a-bd7d7f1377db", "name": "door_entry_oak_v1", "is_active": true, "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.6277+00:00", "description": "Базова формула для вхідних дубових дверей з опціональним склінням.", "user_inputs": [{"key": "width_m", "max": 1.5, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 0.9}, {"key": "height_m", "max": 2.8, "min": 1.8, "type": "number", "unit": "м", "label": "Висота", "default_value": 2.1}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "has_glass", "type": "boolean", "unit": "bool", "label": "Є скло", "default_value": 0}], "input_schema": [{"key": "width_m", "max": 1.5, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 0.9}, {"key": "height_m", "max": 2.8, "min": 1.8, "type": "number", "unit": "м", "label": "Висота", "default_value": 2.1}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "has_glass", "type": "boolean", "unit": "bool", "label": "Є скло", "default_value": 0}], "product_type": "door"}	\N	\N	2026-03-19 10:53:44.6277+00
da7d0156-8c5e-4bdb-8c97-6118495fa79c	\N	system	UPDATE	projects	1fe415e6-12c2-41ae-82aa-c951262f8035	{"id": "1fe415e6-12c2-41ae-82aa-c951262f8035", "slug": "vkhidni-dubovi-dveri-kyiv", "style": ["класика", "сучасна різьба"], "title": "Вхідні дубові двері для приватного будинку", "images": ["https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1600&q=80", "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1600&q=80"], "status": "public", "category": "doors", "location": "Київ", "materials": ["дуб", "метал", "матове скло"], "seo_title": null, "created_at": "2026-03-19T10:53:43.907+00:00", "dimensions": "1100 x 2300 мм", "sort_order": 0, "updated_at": "2026-03-19T10:53:43.907+00:00", "cover_image": "https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1600&q=80", "description": "Індивідуальний комплект вхідних дверей з масиву дуба, прихованим утепленням та преміальною фурнітурою.", "is_featured": true, "completed_at": "2025-11-17", "duration_days": 24, "privacy_level": "public", "private_notes": null, "blurred_images": [], "seo_description": null, "private_location": null, "private_client_name": null}	{"id": "1fe415e6-12c2-41ae-82aa-c951262f8035", "slug": "vkhidni-dubovi-dveri-kyiv", "style": ["класика", "сучасна різьба"], "title": "Вхідні дубові двері для приватного будинку", "images": ["https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1600&q=80", "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1600&q=80"], "status": "public", "category": "doors", "location": "Київ", "materials": ["дуб", "метал", "матове скло"], "seo_title": "Вхідні дубові двері на замовлення в Києві", "created_at": "2026-03-19T10:53:43.907+00:00", "dimensions": "1100 x 2300 мм", "sort_order": 1, "updated_at": "2026-03-19T10:53:45.389865+00:00", "cover_image": "https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1600&q=80", "description": "Індивідуальний комплект вхідних дверей з масиву дуба, прихованим утепленням та преміальною фурнітурою.", "is_featured": true, "completed_at": "2025-11-17", "duration_days": 24, "privacy_level": "public", "private_notes": null, "blurred_images": [], "seo_description": "Портфоліо авторських вхідних дверей з масиву дуба: матеріали, стиль, термін виробництва та фінальний результат.", "private_location": null, "private_client_name": null}	\N	\N	2026-03-19 10:53:45.389865+00
6670c36b-4252-43fc-a47f-fb891c347ba1	\N	system	UPDATE	price_formulas	be5bbc75-7570-49fe-b715-69d52d6c8485	{"id": "be5bbc75-7570-49fe-b715-69d52d6c8485", "name": "window_pvc_install_v1", "is_active": true, "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.524711+00:00", "description": "Формула розрахунку ПВХ-вікон з монтажем та логістикою.", "user_inputs": [{"key": "width_m", "max": 4, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 1.6}, {"key": "height_m", "max": 3, "min": 0.5, "type": "number", "unit": "м", "label": "Висота", "default_value": 1.4}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "floors", "max": 25, "min": 1, "type": "number", "unit": "пов.", "label": "Поверх", "default_value": 1}], "input_schema": [{"key": "width_m", "max": 4, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 1.6}, {"key": "height_m", "max": 3, "min": 0.5, "type": "number", "unit": "м", "label": "Висота", "default_value": 1.4}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "floors", "max": 25, "min": 1, "type": "number", "unit": "пов.", "label": "Поверх", "default_value": 1}], "product_type": "window"}	{"id": "be5bbc75-7570-49fe-b715-69d52d6c8485", "name": "window_pvc_install_v1", "is_active": true, "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.803097+00:00", "description": "Формула розрахунку ПВХ-вікон з монтажем та логістикою.", "user_inputs": [{"key": "width_m", "max": 4, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 1.6}, {"key": "height_m", "max": 3, "min": 0.5, "type": "number", "unit": "м", "label": "Висота", "default_value": 1.4}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "floors", "max": 25, "min": 1, "type": "number", "unit": "пов.", "label": "Поверх", "default_value": 1}], "input_schema": [{"key": "width_m", "max": 4, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 1.6}, {"key": "height_m", "max": 3, "min": 0.5, "type": "number", "unit": "м", "label": "Висота", "default_value": 1.4}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "floors", "max": 25, "min": 1, "type": "number", "unit": "пов.", "label": "Поверх", "default_value": 1}], "product_type": "window"}	\N	\N	2026-03-19 10:53:44.803097+00
60a360d2-ae9d-4576-a932-923e701fc793	\N	system	UPDATE	projects	cd11ed93-b54b-4c3e-a70a-f1a7e2d1c089	{"id": "cd11ed93-b54b-4c3e-a70a-f1a7e2d1c089", "slug": "panoramni-vikna-pvh-dnipro", "style": ["сучасний", "мінімалізм"], "title": "Панорамні ПВХ-вікна для тераси", "images": ["https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1600&q=80", "https://images.unsplash.com/photo-1505691938895-1758d7feb511?auto=format&fit=crop&w=1600&q=80"], "status": "public", "category": "windows", "location": "Дніпро", "materials": ["ПВХ", "скло", "метал"], "seo_title": null, "created_at": "2026-03-19T10:53:43.907+00:00", "dimensions": "2400 x 2100 мм", "sort_order": 0, "updated_at": "2026-03-19T10:53:43.907+00:00", "cover_image": "https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1600&q=80", "description": "Енергоефективні віконні блоки з монтажем, теплим склопакетом та акуратною внутрішньою обробкою.", "is_featured": true, "completed_at": "2025-07-21", "duration_days": 12, "privacy_level": "public", "private_notes": null, "blurred_images": [], "seo_description": null, "private_location": null, "private_client_name": null}	{"id": "cd11ed93-b54b-4c3e-a70a-f1a7e2d1c089", "slug": "panoramni-vikna-pvh-dnipro", "style": ["сучасний", "мінімалізм"], "title": "Панорамні ПВХ-вікна для тераси", "images": ["https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1600&q=80", "https://images.unsplash.com/photo-1505691938895-1758d7feb511?auto=format&fit=crop&w=1600&q=80"], "status": "public", "category": "windows", "location": "Дніпро", "materials": ["ПВХ", "скло", "метал"], "seo_title": "Панорамні ПВХ-вікна з монтажем у Дніпрі", "created_at": "2026-03-19T10:53:43.907+00:00", "dimensions": "2400 x 2100 мм", "sort_order": 3, "updated_at": "2026-03-19T10:53:45.589253+00:00", "cover_image": "https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1600&q=80", "description": "Енергоефективні віконні блоки з монтажем, теплим склопакетом та акуратною внутрішньою обробкою.", "is_featured": true, "completed_at": "2025-07-21", "duration_days": 12, "privacy_level": "public", "private_notes": null, "blurred_images": [], "seo_description": "Приклад реалізації панорамних ПВХ-вікон з енергоефективним склопакетом і монтажем під ключ.", "private_location": null, "private_client_name": null}	\N	\N	2026-03-19 10:53:45.589253+00
1da3a0c5-c73b-4722-b2b0-4293691bc48b	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000001	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "archived", "channel": "web_form", "message": "Потрібні вхідні дубові двері.", "created_at": "2026-02-28T11:01:44.484+00:00", "source_page": "/catalog/oak-entrance-door", "service_type": "Двері", "configuration": {"size": "200x90", "color": "natural", "material": "oak", "door_type": "entry", "product_type": "door", "configuration_key": "entry_oak_natural_no-glass_modern_200x90"}, "project_ref_id": "10000000-0000-4000-8000-000000000001", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "channel": "web_form", "message": "Потрібні вхідні дубові двері з теплим порогом та можливістю вставки скла.", "created_at": "2026-03-19T10:53:43.907+00:00", "source_page": "/products/vkhidni-dveri-z-duba-premium", "service_type": "Двері", "configuration": {"size": "200x90", "color": "natural", "material": "oak", "door_type": "entry", "product_type": "door", "configuration_key": "entry_oak_natural_no-glass_modern_200x90"}, "project_ref_id": "1fe415e6-12c2-41ae-82aa-c951262f8035", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	\N	\N	2026-03-19 10:53:47.904444+00
f358e560-425d-4c12-a043-6732f81c5c5e	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000002	{"id": "30000000-0000-4000-8000-000000000002", "name": "Анна Коваль", "email": "anna@example.com", "phone": "+380670000003", "status": "in_progress", "channel": "web_form", "message": "Цікавить кухня з ясеня.", "created_at": "2026-02-28T11:01:44.484+00:00", "source_page": "/constructor/door", "service_type": "Меблі", "configuration": null, "project_ref_id": "10000000-0000-4000-8000-000000000002", "chat_session_id": null}	{"id": "30000000-0000-4000-8000-000000000002", "name": "Анна Коваль", "email": "anna@example.com", "phone": "+380670000003", "status": "quoted", "channel": "web_form", "message": "Цікавить кухня з ясеня та окрема шафа в спальню.", "created_at": "2026-03-19T10:53:43.907+00:00", "source_page": "/services/mebli-na-zamovlennia", "service_type": "Меблі", "configuration": null, "project_ref_id": "030aed74-774b-49cc-b3cb-503f6ba41048", "chat_session_id": null}	\N	\N	2026-03-19 10:53:47.904444+00
75099dcb-89a2-4114-9da1-b36088f1cd18	\N	system	INSERT	inquiries	30000000-0000-4000-8000-000000000003	\N	{"id": "30000000-0000-4000-8000-000000000003", "name": "Віктор Паламарчук", "email": "viktor@example.com", "phone": "+380670000005", "status": "contacted", "channel": "web_form", "message": "Потрібен розрахунок двох ПВХ-вікон для тераси з монтажем на 3 поверсі.", "created_at": "2026-03-19T10:53:43.907+00:00", "source_page": "/services/vikna-pvh", "service_type": "Вікна", "configuration": null, "project_ref_id": "cd11ed93-b54b-4c3e-a70a-f1a7e2d1c089", "chat_session_id": null}	\N	\N	2026-03-19 10:53:47.904444+00
73695ca3-43dc-42d8-961c-d308081fa7a5	\N	system	INSERT	projects	cd11ed93-b54b-4c3e-a70a-f1a7e2d1c089	\N	{"id": "cd11ed93-b54b-4c3e-a70a-f1a7e2d1c089", "slug": "panoramni-vikna-pvh-dnipro", "style": ["сучасний", "мінімалізм"], "title": "Панорамні ПВХ-вікна для тераси", "images": ["https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1600&q=80", "https://images.unsplash.com/photo-1505691938895-1758d7feb511?auto=format&fit=crop&w=1600&q=80"], "status": "public", "category": "windows", "location": "Дніпро", "materials": ["ПВХ", "скло", "метал"], "seo_title": null, "created_at": "2026-03-19T10:53:43.907+00:00", "dimensions": "2400 x 2100 мм", "sort_order": 0, "updated_at": "2026-03-19T10:53:43.907+00:00", "cover_image": "https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1600&q=80", "description": "Енергоефективні віконні блоки з монтажем, теплим склопакетом та акуратною внутрішньою обробкою.", "is_featured": true, "completed_at": "2025-07-21", "duration_days": 12, "privacy_level": "public", "private_notes": null, "blurred_images": [], "seo_description": null, "private_location": null, "private_client_name": null}	\N	\N	2026-03-19 10:53:45.270026+00
6e4b2220-e60b-485f-9bfe-f829f2dec8f2	\N	system	INSERT	projects	a5c6609e-8815-43ec-a503-5a4491a2eab5	\N	{"id": "a5c6609e-8815-43ec-a503-5a4491a2eab5", "slug": "ofisni-dveri-nda", "style": ["мінімалізм"], "title": "Офісні двері під NDA", "images": ["https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1600&q=80"], "status": "nda", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "seo_title": null, "created_at": "2026-03-19T10:53:43.907+00:00", "dimensions": "1200 x 2400 мм", "sort_order": 0, "updated_at": "2026-03-19T10:53:43.907+00:00", "cover_image": "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1600&q=80", "description": "Комплект міжкімнатних дверей для офісного простору з обмеженим публічним доступом до деталей реалізації.", "is_featured": false, "completed_at": "2024-12-11", "duration_days": 21, "privacy_level": "public", "private_notes": null, "blurred_images": [], "seo_description": null, "private_location": null, "private_client_name": null}	\N	\N	2026-03-19 10:53:45.270026+00
85e8f23d-77b3-4e5e-9ea1-c7843c47d3a3	\N	system	UPDATE	projects	a5c6609e-8815-43ec-a503-5a4491a2eab5	{"id": "a5c6609e-8815-43ec-a503-5a4491a2eab5", "slug": "ofisni-dveri-nda", "style": ["мінімалізм"], "title": "Офісні двері під NDA", "images": ["https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1600&q=80"], "status": "nda", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "seo_title": null, "created_at": "2026-03-19T10:53:43.907+00:00", "dimensions": "1200 x 2400 мм", "sort_order": 0, "updated_at": "2026-03-19T10:53:43.907+00:00", "cover_image": "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1600&q=80", "description": "Комплект міжкімнатних дверей для офісного простору з обмеженим публічним доступом до деталей реалізації.", "is_featured": false, "completed_at": "2024-12-11", "duration_days": 21, "privacy_level": "public", "private_notes": null, "blurred_images": [], "seo_description": null, "private_location": null, "private_client_name": null}	{"id": "a5c6609e-8815-43ec-a503-5a4491a2eab5", "slug": "ofisni-dveri-nda", "style": ["мінімалізм"], "title": "Офісні двері під NDA", "images": ["https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1600&q=80"], "status": "nda", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "seo_title": "Офісні двері під NDA", "created_at": "2026-03-19T10:53:43.907+00:00", "dimensions": "1200 x 2400 мм", "sort_order": 4, "updated_at": "2026-03-19T10:53:45.673968+00:00", "cover_image": "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1600&q=80", "description": "Комплект міжкімнатних дверей для офісного простору з обмеженим публічним доступом до деталей реалізації.", "is_featured": false, "completed_at": "2024-12-11", "duration_days": 21, "privacy_level": "nda_partial", "private_notes": "Публічні фото обмежені умовами NDA.", "blurred_images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=30"], "seo_description": "Закритий корпоративний проєкт. Частина деталей та фото приховані відповідно до умов конфіденційності.", "private_location": "Київ", "private_client_name": "Конфіденційний клієнт"}	\N	\N	2026-03-19 10:53:45.673968+00
52c60744-7cbe-4b61-82c2-6d12f5472138	\N	system	UPDATE	price_presets	99c5d22c-1aa7-489b-a961-facb07700a07	{"id": "99c5d22c-1aa7-489b-a961-facb07700a07", "name": "Дуб (дошка)", "unit": "м2", "notes": "Ціна за м2 дубової дошки", "value": 1200.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.243714+00:00", "variable_key": "oak_board"}	{"id": "99c5d22c-1aa7-489b-a961-facb07700a07", "name": "Дуб (дошка)", "unit": "м2", "notes": "Ціна за м2 дубової дошки", "value": 1200.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T11:02:02.868+00:00", "updated_at": "2026-03-19T11:02:03.18573+00:00", "variable_key": "oak_board"}	\N	\N	2026-03-19 11:02:03.18573+00
3fa62f4f-f9f0-4ffd-a6e5-caa3dbc5ffe3	\N	system	UPDATE	price_presets	e008de1d-8c13-43d8-a5c7-9d2f67709735	{"id": "e008de1d-8c13-43d8-a5c7-9d2f67709735", "name": "Ясен (дошка)", "unit": "м2", "notes": "Ціна за м2 ясеневої дошки", "value": 900.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.243714+00:00", "variable_key": "ash_board"}	{"id": "e008de1d-8c13-43d8-a5c7-9d2f67709735", "name": "Ясен (дошка)", "unit": "м2", "notes": "Ціна за м2 ясеневої дошки", "value": 900.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T11:02:02.868+00:00", "updated_at": "2026-03-19T11:02:03.18573+00:00", "variable_key": "ash_board"}	\N	\N	2026-03-19 11:02:03.18573+00
99b9e905-e5dc-4afe-a0a8-4e4b01f03ad7	\N	system	UPDATE	price_presets	e84cc067-ad39-43ee-af8a-e2ad7ead1a33	{"id": "e84cc067-ad39-43ee-af8a-e2ad7ead1a33", "name": "Сосна (дошка)", "unit": "м2", "notes": "Ціна за м2 соснової дошки", "value": 450.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.243714+00:00", "variable_key": "pine_board"}	{"id": "e84cc067-ad39-43ee-af8a-e2ad7ead1a33", "name": "Сосна (дошка)", "unit": "м2", "notes": "Ціна за м2 соснової дошки", "value": 450.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T11:02:02.868+00:00", "updated_at": "2026-03-19T11:02:03.18573+00:00", "variable_key": "pine_board"}	\N	\N	2026-03-19 11:02:03.18573+00
34bf3e37-fb96-4617-b9d0-833254e9c936	\N	system	UPDATE	price_presets	e4ed5026-7bc7-487b-a10b-d98fc7ef3ac3	{"id": "e4ed5026-7bc7-487b-a10b-d98fc7ef3ac3", "name": "МДФ 16 мм", "unit": "м2", "notes": "Лист МДФ 16 мм", "value": 280.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.243714+00:00", "variable_key": "mdf_16"}	{"id": "e4ed5026-7bc7-487b-a10b-d98fc7ef3ac3", "name": "МДФ 16 мм", "unit": "м2", "notes": "Лист МДФ 16 мм", "value": 280.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T11:02:02.868+00:00", "updated_at": "2026-03-19T11:02:03.18573+00:00", "variable_key": "mdf_16"}	\N	\N	2026-03-19 11:02:03.18573+00
9936ae48-bbf8-42e2-a823-3ccc619a5af3	\N	system	UPDATE	price_presets	af8e144e-e3dc-4433-91a1-a00229013ade	{"id": "af8e144e-e3dc-4433-91a1-a00229013ade", "name": "Фанера 18 мм", "unit": "м2", "notes": "Фанера 18 мм", "value": 320.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.243714+00:00", "variable_key": "plywood_18"}	{"id": "af8e144e-e3dc-4433-91a1-a00229013ade", "name": "Фанера 18 мм", "unit": "м2", "notes": "Фанера 18 мм", "value": 320.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T11:02:02.868+00:00", "updated_at": "2026-03-19T11:02:03.18573+00:00", "variable_key": "plywood_18"}	\N	\N	2026-03-19 11:02:03.18573+00
0fd16a67-6969-4860-b4dc-7cac86c730a1	\N	system	UPDATE	price_presets	35007068-9034-4ffe-87cf-4fc69ff0f220	{"id": "35007068-9034-4ffe-87cf-4fc69ff0f220", "name": "Лак матовий", "unit": "м2", "notes": "Лакування у 2 шари", "value": 85.00, "category": "consumable", "currency": "UAH", "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.243714+00:00", "variable_key": "varnish_matte"}	{"id": "35007068-9034-4ffe-87cf-4fc69ff0f220", "name": "Лак матовий", "unit": "м2", "notes": "Лакування у 2 шари", "value": 85.00, "category": "consumable", "currency": "UAH", "created_at": "2026-03-19T11:02:02.868+00:00", "updated_at": "2026-03-19T11:02:03.18573+00:00", "variable_key": "varnish_matte"}	\N	\N	2026-03-19 11:02:03.18573+00
7d7a350d-7844-45e7-9815-f62f2119e822	\N	system	UPDATE	price_presets	03c90c18-38ca-4b37-8675-6fbc1d8d2379	{"id": "03c90c18-38ca-4b37-8675-6fbc1d8d2379", "name": "Фарба біла", "unit": "м2", "notes": "Акрилова фарба", "value": 120.00, "category": "consumable", "currency": "UAH", "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.243714+00:00", "variable_key": "paint_white"}	{"id": "03c90c18-38ca-4b37-8675-6fbc1d8d2379", "name": "Фарба біла", "unit": "м2", "notes": "Акрилова фарба", "value": 120.00, "category": "consumable", "currency": "UAH", "created_at": "2026-03-19T11:02:02.868+00:00", "updated_at": "2026-03-19T11:02:03.18573+00:00", "variable_key": "paint_white"}	\N	\N	2026-03-19 11:02:03.18573+00
856a705a-e293-40ea-a810-4ec6113e205a	\N	system	UPDATE	price_presets	db977989-ed92-4ff6-b9e1-6f12dae5fd92	{"id": "db977989-ed92-4ff6-b9e1-6f12dae5fd92", "name": "Фурнітура стандарт", "unit": "комплект", "notes": "Петлі, ручка, замок", "value": 1800.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.243714+00:00", "variable_key": "hardware_std"}	{"id": "db977989-ed92-4ff6-b9e1-6f12dae5fd92", "name": "Фурнітура стандарт", "unit": "комплект", "notes": "Петлі, ручка, замок", "value": 1800.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T11:02:02.868+00:00", "updated_at": "2026-03-19T11:02:03.18573+00:00", "variable_key": "hardware_std"}	\N	\N	2026-03-19 11:02:03.18573+00
270448ed-cd56-4c94-b5f7-c77fb2d9f6e4	\N	system	UPDATE	price_presets	baad56c7-803d-4870-b7cf-5aa456dc9df4	{"id": "baad56c7-803d-4870-b7cf-5aa456dc9df4", "name": "Фурнітура преміум", "unit": "комплект", "notes": "Преміальний комплект фурнітури", "value": 4500.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.243714+00:00", "variable_key": "hardware_premium"}	{"id": "baad56c7-803d-4870-b7cf-5aa456dc9df4", "name": "Фурнітура преміум", "unit": "комплект", "notes": "Преміальний комплект фурнітури", "value": 4500.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T11:02:02.868+00:00", "updated_at": "2026-03-19T11:02:03.18573+00:00", "variable_key": "hardware_premium"}	\N	\N	2026-03-19 11:02:03.18573+00
49fcae13-ca49-4b23-a265-465b3a4a9112	\N	system	UPDATE	price_presets	4717b8f3-1508-4ea9-9312-01d1705d5b75	{"id": "4717b8f3-1508-4ea9-9312-01d1705d5b75", "name": "Скло матове 4 мм", "unit": "м2", "notes": "Матовe скло 4 мм", "value": 650.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.243714+00:00", "variable_key": "glass_frosted"}	{"id": "4717b8f3-1508-4ea9-9312-01d1705d5b75", "name": "Скло матове 4 мм", "unit": "м2", "notes": "Матовe скло 4 мм", "value": 650.00, "category": "material", "currency": "UAH", "created_at": "2026-03-19T11:02:02.868+00:00", "updated_at": "2026-03-19T11:02:03.18573+00:00", "variable_key": "glass_frosted"}	\N	\N	2026-03-19 11:02:03.18573+00
162852f2-be46-497d-bb05-7496f9c00451	\N	system	UPDATE	price_presets	559b246c-f11f-4f01-8532-14c9072587c5	{"id": "559b246c-f11f-4f01-8532-14c9072587c5", "name": "Монтаж дверей", "unit": "шт", "notes": "Встановлення одного дверного блоку", "value": 1500.00, "category": "labor", "currency": "UAH", "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.243714+00:00", "variable_key": "install_door"}	{"id": "559b246c-f11f-4f01-8532-14c9072587c5", "name": "Монтаж дверей", "unit": "шт", "notes": "Встановлення одного дверного блоку", "value": 1500.00, "category": "labor", "currency": "UAH", "created_at": "2026-03-19T11:02:02.868+00:00", "updated_at": "2026-03-19T11:02:03.18573+00:00", "variable_key": "install_door"}	\N	\N	2026-03-19 11:02:03.18573+00
ae52a537-5db9-4ce4-a8a1-94981f02a18e	\N	system	UPDATE	price_presets	b9a8194e-8fec-4de1-b6c2-a4e7f347ed8c	{"id": "b9a8194e-8fec-4de1-b6c2-a4e7f347ed8c", "name": "Монтаж вікна", "unit": "шт", "notes": "Встановлення одного вікна", "value": 2200.00, "category": "labor", "currency": "UAH", "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.243714+00:00", "variable_key": "install_window"}	{"id": "b9a8194e-8fec-4de1-b6c2-a4e7f347ed8c", "name": "Монтаж вікна", "unit": "шт", "notes": "Встановлення одного вікна", "value": 2200.00, "category": "labor", "currency": "UAH", "created_at": "2026-03-19T11:02:02.868+00:00", "updated_at": "2026-03-19T11:02:03.18573+00:00", "variable_key": "install_window"}	\N	\N	2026-03-19 11:02:03.18573+00
d1374e30-4e38-4875-b1de-58c9250902e5	\N	system	UPDATE	price_presets	a56c5c63-3107-4411-a741-463f94daaada	{"id": "a56c5c63-3107-4411-a741-463f94daaada", "name": "Столяр година", "unit": "год", "notes": "Погодинна ставка майстра", "value": 250.00, "category": "labor", "currency": "UAH", "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.243714+00:00", "variable_key": "carpenter_hour"}	{"id": "a56c5c63-3107-4411-a741-463f94daaada", "name": "Столяр година", "unit": "год", "notes": "Погодинна ставка майстра", "value": 250.00, "category": "labor", "currency": "UAH", "created_at": "2026-03-19T11:02:02.868+00:00", "updated_at": "2026-03-19T11:02:03.18573+00:00", "variable_key": "carpenter_hour"}	\N	\N	2026-03-19 11:02:03.18573+00
3852d1dc-d37d-48a9-8d17-c396afa6f051	\N	system	UPDATE	price_presets	64e9eed0-23e8-483f-9238-479eb1a65e42	{"id": "64e9eed0-23e8-483f-9238-479eb1a65e42", "name": "Цех за день", "unit": "день", "notes": "Амортизація цеху за день", "value": 800.00, "category": "overhead", "currency": "UAH", "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.243714+00:00", "variable_key": "workshop_day"}	{"id": "64e9eed0-23e8-483f-9238-479eb1a65e42", "name": "Цех за день", "unit": "день", "notes": "Амортизація цеху за день", "value": 800.00, "category": "overhead", "currency": "UAH", "created_at": "2026-03-19T11:02:02.868+00:00", "updated_at": "2026-03-19T11:02:03.18573+00:00", "variable_key": "workshop_day"}	\N	\N	2026-03-19 11:02:03.18573+00
8fba564a-f423-4009-89ee-36d8ef3f8d6e	\N	system	INSERT	price_presets	f1000000-0000-0000-0000-000000000002	\N	{"id": "f1000000-0000-0000-0000-000000000002", "name": "Ясен масив (1 кв. м)", "unit": "м²", "notes": "Стандартна ціна масиву ясена 1-го сорту", "value": 1400.00, "category": "material", "currency": "UAH", "created_at": "2026-04-11T08:41:06.956828+00:00", "updated_at": "2026-04-11T08:41:06.956828+00:00", "variable_key": "ash_sqm"}	\N	\N	2026-04-11 08:41:06.956828+00
1186b7e5-174d-4983-8ce9-a99c6ea35682	\N	system	UPDATE	price_presets	7b7cfb5b-530a-4de0-83f2-535dab245270	{"id": "7b7cfb5b-530a-4de0-83f2-535dab245270", "name": "Доставка за км", "unit": "км", "notes": "Логістика за кілометр", "value": 15.00, "category": "overhead", "currency": "UAH", "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.243714+00:00", "variable_key": "delivery_km"}	{"id": "7b7cfb5b-530a-4de0-83f2-535dab245270", "name": "Доставка за км", "unit": "км", "notes": "Логістика за кілометр", "value": 15.00, "category": "overhead", "currency": "UAH", "created_at": "2026-03-19T11:02:02.868+00:00", "updated_at": "2026-03-19T11:02:03.18573+00:00", "variable_key": "delivery_km"}	\N	\N	2026-03-19 11:02:03.18573+00
f9a485c1-f2d9-456a-aa14-d7af122032f3	\N	system	UPDATE	price_formulas	72e9e72d-9788-486a-840a-bd7d7f1377db	{"id": "72e9e72d-9788-486a-840a-bd7d7f1377db", "name": "door_entry_oak_v1", "is_active": true, "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.6277+00:00", "description": "Базова формула для вхідних дубових дверей з опціональним склінням.", "user_inputs": [{"key": "width_m", "max": 1.5, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 0.9}, {"key": "height_m", "max": 2.8, "min": 1.8, "type": "number", "unit": "м", "label": "Висота", "default_value": 2.1}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "has_glass", "type": "boolean", "unit": "bool", "label": "Є скло", "default_value": 0}], "input_schema": [{"key": "width_m", "max": 1.5, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 0.9}, {"key": "height_m", "max": 2.8, "min": 1.8, "type": "number", "unit": "м", "label": "Висота", "default_value": 2.1}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "has_glass", "type": "boolean", "unit": "bool", "label": "Є скло", "default_value": 0}], "product_type": "door"}	{"id": "72e9e72d-9788-486a-840a-bd7d7f1377db", "name": "door_entry_oak_v1", "is_active": true, "created_at": "2026-03-19T11:02:02.868+00:00", "updated_at": "2026-03-19T11:02:03.427996+00:00", "description": "Базова формула для вхідних дубових дверей з опціональним склінням.", "user_inputs": [{"key": "width_m", "max": 1.5, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 0.9}, {"key": "height_m", "max": 2.8, "min": 1.8, "type": "number", "unit": "м", "label": "Висота", "default_value": 2.1}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "has_glass", "type": "boolean", "unit": "bool", "label": "Є скло", "default_value": 0}], "input_schema": [{"key": "width_m", "max": 1.5, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 0.9}, {"key": "height_m", "max": 2.8, "min": 1.8, "type": "number", "unit": "м", "label": "Висота", "default_value": 2.1}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "has_glass", "type": "boolean", "unit": "bool", "label": "Є скло", "default_value": 0}], "product_type": "door"}	\N	\N	2026-03-19 11:02:03.427996+00
f79e7cfe-5212-47ec-bc02-b8df53d058a7	\N	system	UPDATE	price_formulas	1d5eba06-637d-499f-ab11-9d7f90f1fa08	{"id": "1d5eba06-637d-499f-ab11-9d7f90f1fa08", "name": "kitchen_furniture_ash_v1", "is_active": true, "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.710552+00:00", "description": "Формула для кухонь та корпусних меблів на базі ясеня й МДФ.", "user_inputs": [{"key": "area_m2", "max": 50, "min": 1, "type": "number", "unit": "м2", "label": "Площа фасадів", "default_value": 6}, {"key": "quantity", "max": 50, "min": 1, "type": "number", "unit": "шт", "label": "Кількість модулів", "default_value": 6}, {"key": "has_paint", "type": "boolean", "unit": "bool", "label": "Потрібне фарбування", "default_value": 1}], "input_schema": [{"key": "area_m2", "max": 50, "min": 1, "type": "number", "unit": "м2", "label": "Площа фасадів", "default_value": 6}, {"key": "quantity", "max": 50, "min": 1, "type": "number", "unit": "шт", "label": "Кількість модулів", "default_value": 6}, {"key": "has_paint", "type": "boolean", "unit": "bool", "label": "Потрібне фарбування", "default_value": 1}], "product_type": "furniture"}	{"id": "1d5eba06-637d-499f-ab11-9d7f90f1fa08", "name": "kitchen_furniture_ash_v1", "is_active": true, "created_at": "2026-03-19T11:02:02.868+00:00", "updated_at": "2026-03-19T11:02:03.427996+00:00", "description": "Формула для кухонь та корпусних меблів на базі ясеня й МДФ.", "user_inputs": [{"key": "area_m2", "max": 50, "min": 1, "type": "number", "unit": "м2", "label": "Площа фасадів", "default_value": 6}, {"key": "quantity", "max": 50, "min": 1, "type": "number", "unit": "шт", "label": "Кількість модулів", "default_value": 6}, {"key": "has_paint", "type": "boolean", "unit": "bool", "label": "Потрібне фарбування", "default_value": 1}], "input_schema": [{"key": "area_m2", "max": 50, "min": 1, "type": "number", "unit": "м2", "label": "Площа фасадів", "default_value": 6}, {"key": "quantity", "max": 50, "min": 1, "type": "number", "unit": "шт", "label": "Кількість модулів", "default_value": 6}, {"key": "has_paint", "type": "boolean", "unit": "bool", "label": "Потрібне фарбування", "default_value": 1}], "product_type": "furniture"}	\N	\N	2026-03-19 11:02:03.427996+00
aac3f485-8a09-4ad4-bdc2-6d86b20292f5	\N	system	UPDATE	price_formulas	be5bbc75-7570-49fe-b715-69d52d6c8485	{"id": "be5bbc75-7570-49fe-b715-69d52d6c8485", "name": "window_pvc_install_v1", "is_active": true, "created_at": "2026-03-19T10:53:43.907+00:00", "updated_at": "2026-03-19T10:53:44.803097+00:00", "description": "Формула розрахунку ПВХ-вікон з монтажем та логістикою.", "user_inputs": [{"key": "width_m", "max": 4, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 1.6}, {"key": "height_m", "max": 3, "min": 0.5, "type": "number", "unit": "м", "label": "Висота", "default_value": 1.4}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "floors", "max": 25, "min": 1, "type": "number", "unit": "пов.", "label": "Поверх", "default_value": 1}], "input_schema": [{"key": "width_m", "max": 4, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 1.6}, {"key": "height_m", "max": 3, "min": 0.5, "type": "number", "unit": "м", "label": "Висота", "default_value": 1.4}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "floors", "max": 25, "min": 1, "type": "number", "unit": "пов.", "label": "Поверх", "default_value": 1}], "product_type": "window"}	{"id": "be5bbc75-7570-49fe-b715-69d52d6c8485", "name": "window_pvc_install_v1", "is_active": true, "created_at": "2026-03-19T11:02:02.868+00:00", "updated_at": "2026-03-19T11:02:03.427996+00:00", "description": "Формула розрахунку ПВХ-вікон з монтажем та логістикою.", "user_inputs": [{"key": "width_m", "max": 4, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 1.6}, {"key": "height_m", "max": 3, "min": 0.5, "type": "number", "unit": "м", "label": "Висота", "default_value": 1.4}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "floors", "max": 25, "min": 1, "type": "number", "unit": "пов.", "label": "Поверх", "default_value": 1}], "input_schema": [{"key": "width_m", "max": 4, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 1.6}, {"key": "height_m", "max": 3, "min": 0.5, "type": "number", "unit": "м", "label": "Висота", "default_value": 1.4}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "floors", "max": 25, "min": 1, "type": "number", "unit": "пов.", "label": "Поверх", "default_value": 1}], "product_type": "window"}	\N	\N	2026-03-19 11:02:03.427996+00
1412640b-cc01-4bb1-aaab-0f9faa14e14c	\N	system	UPDATE	price_formulas	72e9e72d-9788-486a-840a-bd7d7f1377db	{"id": "72e9e72d-9788-486a-840a-bd7d7f1377db", "name": "door_entry_oak_v1", "is_active": true, "created_at": "2026-03-19T11:02:02.868+00:00", "updated_at": "2026-03-19T11:02:03.427996+00:00", "description": "Базова формула для вхідних дубових дверей з опціональним склінням.", "user_inputs": [{"key": "width_m", "max": 1.5, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 0.9}, {"key": "height_m", "max": 2.8, "min": 1.8, "type": "number", "unit": "м", "label": "Висота", "default_value": 2.1}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "has_glass", "type": "boolean", "unit": "bool", "label": "Є скло", "default_value": 0}], "input_schema": [{"key": "width_m", "max": 1.5, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 0.9}, {"key": "height_m", "max": 2.8, "min": 1.8, "type": "number", "unit": "м", "label": "Висота", "default_value": 2.1}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "has_glass", "type": "boolean", "unit": "bool", "label": "Є скло", "default_value": 0}], "product_type": "door"}	{"id": "72e9e72d-9788-486a-840a-bd7d7f1377db", "name": "door_entry_oak_v1", "is_active": true, "created_at": "2026-03-19T11:02:02.868+00:00", "updated_at": "2026-03-19T11:02:03.532949+00:00", "description": "Базова формула для вхідних дубових дверей з опціональним склінням.", "user_inputs": [{"key": "width_m", "max": 1.5, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 0.9}, {"key": "height_m", "max": 2.8, "min": 1.8, "type": "number", "unit": "м", "label": "Висота", "default_value": 2.1}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "has_glass", "type": "boolean", "unit": "bool", "label": "Є скло", "default_value": 0}], "input_schema": [{"key": "width_m", "max": 1.5, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 0.9}, {"key": "height_m", "max": 2.8, "min": 1.8, "type": "number", "unit": "м", "label": "Висота", "default_value": 2.1}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "has_glass", "type": "boolean", "unit": "bool", "label": "Є скло", "default_value": 0}], "product_type": "door"}	\N	\N	2026-03-19 11:02:03.532949+00
377656eb-6cbb-4f4d-9da7-12b64c799284	\N	system	UPDATE	projects	1fe415e6-12c2-41ae-82aa-c951262f8035	{"id": "1fe415e6-12c2-41ae-82aa-c951262f8035", "slug": "vkhidni-dubovi-dveri-kyiv", "style": ["класика", "сучасна різьба"], "title": "Вхідні дубові двері для приватного будинку", "images": ["https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1600&q=80", "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1600&q=80"], "status": "public", "category": "doors", "location": "Київ", "materials": ["дуб", "метал", "матове скло"], "seo_title": "Вхідні дубові двері на замовлення в Києві", "created_at": "2026-03-19T10:53:43.907+00:00", "dimensions": "1100 x 2300 мм", "sort_order": 1, "updated_at": "2026-03-19T10:53:45.389865+00:00", "cover_image": "https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1600&q=80", "description": "Індивідуальний комплект вхідних дверей з масиву дуба, прихованим утепленням та преміальною фурнітурою.", "is_featured": true, "completed_at": "2025-11-17", "duration_days": 24, "privacy_level": "public", "private_notes": null, "blurred_images": [], "seo_description": "Портфоліо авторських вхідних дверей з масиву дуба: матеріали, стиль, термін виробництва та фінальний результат.", "private_location": null, "private_client_name": null}	{"id": "1fe415e6-12c2-41ae-82aa-c951262f8035", "slug": "vkhidni-dubovi-dveri-kyiv", "style": ["класика", "сучасна різьба"], "title": "Вхідні дубові двері для приватного будинку", "images": ["https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1600&q=80", "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1600&q=80"], "status": "public", "category": "doors", "location": "Київ", "materials": ["дуб", "метал", "матове скло"], "seo_title": "Вхідні дубові двері на замовлення в Києві", "created_at": "2026-03-19T11:02:02.868+00:00", "dimensions": "1100 x 2300 мм", "sort_order": 1, "updated_at": "2026-03-19T11:02:04.069405+00:00", "cover_image": "https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1600&q=80", "description": "Індивідуальний комплект вхідних дверей з масиву дуба, прихованим утепленням та преміальною фурнітурою.", "is_featured": true, "completed_at": "2025-11-17", "duration_days": 24, "privacy_level": "public", "private_notes": null, "blurred_images": [], "seo_description": "Портфоліо авторських вхідних дверей з масиву дуба: матеріали, стиль, термін виробництва та фінальний результат.", "private_location": null, "private_client_name": null}	\N	\N	2026-03-19 11:02:04.069405+00
53d3219f-7a58-44dc-86a9-8053b1f6b860	\N	system	UPDATE	price_formulas	1d5eba06-637d-499f-ab11-9d7f90f1fa08	{"id": "1d5eba06-637d-499f-ab11-9d7f90f1fa08", "name": "kitchen_furniture_ash_v1", "is_active": true, "created_at": "2026-03-19T11:02:02.868+00:00", "updated_at": "2026-03-19T11:02:03.427996+00:00", "description": "Формула для кухонь та корпусних меблів на базі ясеня й МДФ.", "user_inputs": [{"key": "area_m2", "max": 50, "min": 1, "type": "number", "unit": "м2", "label": "Площа фасадів", "default_value": 6}, {"key": "quantity", "max": 50, "min": 1, "type": "number", "unit": "шт", "label": "Кількість модулів", "default_value": 6}, {"key": "has_paint", "type": "boolean", "unit": "bool", "label": "Потрібне фарбування", "default_value": 1}], "input_schema": [{"key": "area_m2", "max": 50, "min": 1, "type": "number", "unit": "м2", "label": "Площа фасадів", "default_value": 6}, {"key": "quantity", "max": 50, "min": 1, "type": "number", "unit": "шт", "label": "Кількість модулів", "default_value": 6}, {"key": "has_paint", "type": "boolean", "unit": "bool", "label": "Потрібне фарбування", "default_value": 1}], "product_type": "furniture"}	{"id": "1d5eba06-637d-499f-ab11-9d7f90f1fa08", "name": "kitchen_furniture_ash_v1", "is_active": true, "created_at": "2026-03-19T11:02:02.868+00:00", "updated_at": "2026-03-19T11:02:03.618841+00:00", "description": "Формула для кухонь та корпусних меблів на базі ясеня й МДФ.", "user_inputs": [{"key": "area_m2", "max": 50, "min": 1, "type": "number", "unit": "м2", "label": "Площа фасадів", "default_value": 6}, {"key": "quantity", "max": 50, "min": 1, "type": "number", "unit": "шт", "label": "Кількість модулів", "default_value": 6}, {"key": "has_paint", "type": "boolean", "unit": "bool", "label": "Потрібне фарбування", "default_value": 1}], "input_schema": [{"key": "area_m2", "max": 50, "min": 1, "type": "number", "unit": "м2", "label": "Площа фасадів", "default_value": 6}, {"key": "quantity", "max": 50, "min": 1, "type": "number", "unit": "шт", "label": "Кількість модулів", "default_value": 6}, {"key": "has_paint", "type": "boolean", "unit": "bool", "label": "Потрібне фарбування", "default_value": 1}], "product_type": "furniture"}	\N	\N	2026-03-19 11:02:03.618841+00
bc978130-ab9b-44b9-b9b4-3d369767bb51	\N	system	UPDATE	price_formulas	be5bbc75-7570-49fe-b715-69d52d6c8485	{"id": "be5bbc75-7570-49fe-b715-69d52d6c8485", "name": "window_pvc_install_v1", "is_active": true, "created_at": "2026-03-19T11:02:02.868+00:00", "updated_at": "2026-03-19T11:02:03.427996+00:00", "description": "Формула розрахунку ПВХ-вікон з монтажем та логістикою.", "user_inputs": [{"key": "width_m", "max": 4, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 1.6}, {"key": "height_m", "max": 3, "min": 0.5, "type": "number", "unit": "м", "label": "Висота", "default_value": 1.4}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "floors", "max": 25, "min": 1, "type": "number", "unit": "пов.", "label": "Поверх", "default_value": 1}], "input_schema": [{"key": "width_m", "max": 4, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 1.6}, {"key": "height_m", "max": 3, "min": 0.5, "type": "number", "unit": "м", "label": "Висота", "default_value": 1.4}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "floors", "max": 25, "min": 1, "type": "number", "unit": "пов.", "label": "Поверх", "default_value": 1}], "product_type": "window"}	{"id": "be5bbc75-7570-49fe-b715-69d52d6c8485", "name": "window_pvc_install_v1", "is_active": true, "created_at": "2026-03-19T11:02:02.868+00:00", "updated_at": "2026-03-19T11:02:03.694547+00:00", "description": "Формула розрахунку ПВХ-вікон з монтажем та логістикою.", "user_inputs": [{"key": "width_m", "max": 4, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 1.6}, {"key": "height_m", "max": 3, "min": 0.5, "type": "number", "unit": "м", "label": "Висота", "default_value": 1.4}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "floors", "max": 25, "min": 1, "type": "number", "unit": "пов.", "label": "Поверх", "default_value": 1}], "input_schema": [{"key": "width_m", "max": 4, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 1.6}, {"key": "height_m", "max": 3, "min": 0.5, "type": "number", "unit": "м", "label": "Висота", "default_value": 1.4}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "floors", "max": 25, "min": 1, "type": "number", "unit": "пов.", "label": "Поверх", "default_value": 1}], "product_type": "window"}	\N	\N	2026-03-19 11:02:03.694547+00
7c1a7231-7733-4463-9414-9ecc700fc29a	\N	system	UPDATE	projects	030aed74-774b-49cc-b3cb-503f6ba41048	{"id": "030aed74-774b-49cc-b3cb-503f6ba41048", "slug": "kukhnia-z-yasenia-lviv", "style": ["мінімалізм", "теплий сучасний"], "title": "Кухня з ясеня для квартири у Львові", "images": ["https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1600&q=80", "https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=1600&q=80", "https://images.unsplash.com/photo-1616594039964-3ad6f5f1f5f5?auto=format&fit=crop&w=1600&q=80"], "status": "public", "category": "furniture", "location": "Львів", "materials": ["ясен", "МДФ", "скло"], "seo_title": "Кухня з ясеня на замовлення у Львові", "created_at": "2026-03-19T11:02:02.868+00:00", "dimensions": "3.8 м + острів 1.9 м", "sort_order": 2, "updated_at": "2026-03-19T11:02:04.069405+00:00", "cover_image": "https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1600&q=80", "description": "Кухонний комплект з натурального ясеня, фарбованими фасадами та вбудованими системами зберігання.", "is_featured": true, "completed_at": "2025-09-03", "duration_days": 31, "privacy_level": "public", "private_notes": null, "blurred_images": [], "seo_description": "Кейс кухні з натурального ясеня з індивідуальним проєктуванням, підбором фурнітури та монтажем.", "private_location": null, "private_client_name": null}	{"id": "030aed74-774b-49cc-b3cb-503f6ba41048", "slug": "kukhnia-z-yasenia-lviv", "style": ["мінімалізм", "теплий сучасний"], "title": "Кухня з ясеня для квартири у Львові", "images": ["https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1600&q=80", "https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=1600&q=80", "https://images.unsplash.com/photo-1616594039964-3ad6f5f1f5f5?auto=format&fit=crop&w=1600&q=80"], "status": "public", "category": "furniture", "location": "Львів", "materials": ["ясен", "МДФ", "скло"], "seo_title": "Кухня з ясеня на замовлення у Львові", "created_at": "2026-03-19T11:02:02.868+00:00", "dimensions": "3.8 м + острів 1.9 м", "sort_order": 2, "updated_at": "2026-03-19T11:02:04.228085+00:00", "cover_image": "https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1600&q=80", "description": "Кухонний комплект з натурального ясеня, фарбованими фасадами та вбудованими системами зберігання.", "is_featured": true, "completed_at": "2025-09-03", "duration_days": 31, "privacy_level": "public", "private_notes": null, "blurred_images": [], "seo_description": "Кейс кухні з натурального ясеня з індивідуальним проєктуванням, підбором фурнітури та монтажем.", "private_location": null, "private_client_name": null}	\N	\N	2026-03-19 11:02:04.228085+00
c9ed9bed-8eab-4def-bf7f-ae4efff00587	\N	system	UPDATE	projects	cd11ed93-b54b-4c3e-a70a-f1a7e2d1c089	{"id": "cd11ed93-b54b-4c3e-a70a-f1a7e2d1c089", "slug": "panoramni-vikna-pvh-dnipro", "style": ["сучасний", "мінімалізм"], "title": "Панорамні ПВХ-вікна для тераси", "images": ["https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1600&q=80", "https://images.unsplash.com/photo-1505691938895-1758d7feb511?auto=format&fit=crop&w=1600&q=80"], "status": "public", "category": "windows", "location": "Дніпро", "materials": ["ПВХ", "скло", "метал"], "seo_title": "Панорамні ПВХ-вікна з монтажем у Дніпрі", "created_at": "2026-03-19T11:02:02.868+00:00", "dimensions": "2400 x 2100 мм", "sort_order": 3, "updated_at": "2026-03-19T11:02:04.069405+00:00", "cover_image": "https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1600&q=80", "description": "Енергоефективні віконні блоки з монтажем, теплим склопакетом та акуратною внутрішньою обробкою.", "is_featured": true, "completed_at": "2025-07-21", "duration_days": 12, "privacy_level": "public", "private_notes": null, "blurred_images": [], "seo_description": "Приклад реалізації панорамних ПВХ-вікон з енергоефективним склопакетом і монтажем під ключ.", "private_location": null, "private_client_name": null}	{"id": "cd11ed93-b54b-4c3e-a70a-f1a7e2d1c089", "slug": "panoramni-vikna-pvh-dnipro", "style": ["сучасний", "мінімалізм"], "title": "Панорамні ПВХ-вікна для тераси", "images": ["https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1600&q=80", "https://images.unsplash.com/photo-1505691938895-1758d7feb511?auto=format&fit=crop&w=1600&q=80"], "status": "public", "category": "windows", "location": "Дніпро", "materials": ["ПВХ", "скло", "метал"], "seo_title": "Панорамні ПВХ-вікна з монтажем у Дніпрі", "created_at": "2026-03-19T11:02:02.868+00:00", "dimensions": "2400 x 2100 мм", "sort_order": 3, "updated_at": "2026-03-19T11:02:04.296473+00:00", "cover_image": "https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1600&q=80", "description": "Енергоефективні віконні блоки з монтажем, теплим склопакетом та акуратною внутрішньою обробкою.", "is_featured": true, "completed_at": "2025-07-21", "duration_days": 12, "privacy_level": "public", "private_notes": null, "blurred_images": [], "seo_description": "Приклад реалізації панорамних ПВХ-вікон з енергоефективним склопакетом і монтажем під ключ.", "private_location": null, "private_client_name": null}	\N	\N	2026-03-19 11:02:04.296473+00
f98e84d9-6754-41d8-8509-45f0d4a6e1d1	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000001	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "channel": "web_form", "message": "Потрібні вхідні дубові двері з теплим порогом та можливістю вставки скла.", "created_at": "2026-03-19T10:53:43.907+00:00", "source_page": "/products/vkhidni-dveri-z-duba-premium", "service_type": "Двері", "configuration": {"size": "200x90", "color": "natural", "material": "oak", "door_type": "entry", "product_type": "door", "configuration_key": "entry_oak_natural_no-glass_modern_200x90"}, "project_ref_id": "1fe415e6-12c2-41ae-82aa-c951262f8035", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "channel": "web_form", "message": "Потрібні вхідні дубові двері з теплим порогом та можливістю вставки скла.", "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/products/vkhidni-dveri-z-duba-premium", "service_type": "Двері", "configuration": {"size": "200x90", "color": "natural", "material": "oak", "door_type": "entry", "product_type": "door", "configuration_key": "entry_oak_natural_no-glass_modern_200x90"}, "project_ref_id": "1fe415e6-12c2-41ae-82aa-c951262f8035", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	\N	\N	2026-03-19 11:02:06.373806+00
bcfcfc0e-4d75-4e5c-8129-f0d8594dd230	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000002	{"id": "30000000-0000-4000-8000-000000000002", "name": "Анна Коваль", "email": "anna@example.com", "phone": "+380670000003", "status": "quoted", "channel": "web_form", "message": "Цікавить кухня з ясеня та окрема шафа в спальню.", "created_at": "2026-03-19T10:53:43.907+00:00", "source_page": "/services/mebli-na-zamovlennia", "service_type": "Меблі", "configuration": null, "project_ref_id": "030aed74-774b-49cc-b3cb-503f6ba41048", "chat_session_id": null}	{"id": "30000000-0000-4000-8000-000000000002", "name": "Анна Коваль", "email": "anna@example.com", "phone": "+380670000003", "status": "quoted", "channel": "web_form", "message": "Цікавить кухня з ясеня та окрема шафа в спальню.", "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/services/mebli-na-zamovlennia", "service_type": "Меблі", "configuration": null, "project_ref_id": "030aed74-774b-49cc-b3cb-503f6ba41048", "chat_session_id": null}	\N	\N	2026-03-19 11:02:06.373806+00
ab65978c-4477-4539-8ebe-e58ad20faa18	\N	system	UPDATE	projects	030aed74-774b-49cc-b3cb-503f6ba41048	{"id": "030aed74-774b-49cc-b3cb-503f6ba41048", "slug": "kukhnia-z-yasenia-lviv", "style": ["мінімалізм", "теплий сучасний"], "title": "Кухня з ясеня для квартири у Львові", "images": ["https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1600&q=80", "https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=1600&q=80", "https://images.unsplash.com/photo-1616594039964-3ad6f5f1f5f5?auto=format&fit=crop&w=1600&q=80"], "status": "public", "category": "furniture", "location": "Львів", "materials": ["ясен", "МДФ", "скло"], "seo_title": "Кухня з ясеня на замовлення у Львові", "created_at": "2026-03-19T10:53:43.907+00:00", "dimensions": "3.8 м + острів 1.9 м", "sort_order": 2, "updated_at": "2026-03-19T10:53:45.514144+00:00", "cover_image": "https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1600&q=80", "description": "Кухонний комплект з натурального ясеня, фарбованими фасадами та вбудованими системами зберігання.", "is_featured": true, "completed_at": "2025-09-03", "duration_days": 31, "privacy_level": "public", "private_notes": null, "blurred_images": [], "seo_description": "Кейс кухні з натурального ясеня з індивідуальним проєктуванням, підбором фурнітури та монтажем.", "private_location": null, "private_client_name": null}	{"id": "030aed74-774b-49cc-b3cb-503f6ba41048", "slug": "kukhnia-z-yasenia-lviv", "style": ["мінімалізм", "теплий сучасний"], "title": "Кухня з ясеня для квартири у Львові", "images": ["https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1600&q=80", "https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=1600&q=80", "https://images.unsplash.com/photo-1616594039964-3ad6f5f1f5f5?auto=format&fit=crop&w=1600&q=80"], "status": "public", "category": "furniture", "location": "Львів", "materials": ["ясен", "МДФ", "скло"], "seo_title": "Кухня з ясеня на замовлення у Львові", "created_at": "2026-03-19T11:02:02.868+00:00", "dimensions": "3.8 м + острів 1.9 м", "sort_order": 2, "updated_at": "2026-03-19T11:02:04.069405+00:00", "cover_image": "https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1600&q=80", "description": "Кухонний комплект з натурального ясеня, фарбованими фасадами та вбудованими системами зберігання.", "is_featured": true, "completed_at": "2025-09-03", "duration_days": 31, "privacy_level": "public", "private_notes": null, "blurred_images": [], "seo_description": "Кейс кухні з натурального ясеня з індивідуальним проєктуванням, підбором фурнітури та монтажем.", "private_location": null, "private_client_name": null}	\N	\N	2026-03-19 11:02:04.069405+00
abea2f27-1dc3-4d76-b438-d91e245984ab	\N	system	UPDATE	projects	cd11ed93-b54b-4c3e-a70a-f1a7e2d1c089	{"id": "cd11ed93-b54b-4c3e-a70a-f1a7e2d1c089", "slug": "panoramni-vikna-pvh-dnipro", "style": ["сучасний", "мінімалізм"], "title": "Панорамні ПВХ-вікна для тераси", "images": ["https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1600&q=80", "https://images.unsplash.com/photo-1505691938895-1758d7feb511?auto=format&fit=crop&w=1600&q=80"], "status": "public", "category": "windows", "location": "Дніпро", "materials": ["ПВХ", "скло", "метал"], "seo_title": "Панорамні ПВХ-вікна з монтажем у Дніпрі", "created_at": "2026-03-19T10:53:43.907+00:00", "dimensions": "2400 x 2100 мм", "sort_order": 3, "updated_at": "2026-03-19T10:53:45.589253+00:00", "cover_image": "https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1600&q=80", "description": "Енергоефективні віконні блоки з монтажем, теплим склопакетом та акуратною внутрішньою обробкою.", "is_featured": true, "completed_at": "2025-07-21", "duration_days": 12, "privacy_level": "public", "private_notes": null, "blurred_images": [], "seo_description": "Приклад реалізації панорамних ПВХ-вікон з енергоефективним склопакетом і монтажем під ключ.", "private_location": null, "private_client_name": null}	{"id": "cd11ed93-b54b-4c3e-a70a-f1a7e2d1c089", "slug": "panoramni-vikna-pvh-dnipro", "style": ["сучасний", "мінімалізм"], "title": "Панорамні ПВХ-вікна для тераси", "images": ["https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1600&q=80", "https://images.unsplash.com/photo-1505691938895-1758d7feb511?auto=format&fit=crop&w=1600&q=80"], "status": "public", "category": "windows", "location": "Дніпро", "materials": ["ПВХ", "скло", "метал"], "seo_title": "Панорамні ПВХ-вікна з монтажем у Дніпрі", "created_at": "2026-03-19T11:02:02.868+00:00", "dimensions": "2400 x 2100 мм", "sort_order": 3, "updated_at": "2026-03-19T11:02:04.069405+00:00", "cover_image": "https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1600&q=80", "description": "Енергоефективні віконні блоки з монтажем, теплим склопакетом та акуратною внутрішньою обробкою.", "is_featured": true, "completed_at": "2025-07-21", "duration_days": 12, "privacy_level": "public", "private_notes": null, "blurred_images": [], "seo_description": "Приклад реалізації панорамних ПВХ-вікон з енергоефективним склопакетом і монтажем під ключ.", "private_location": null, "private_client_name": null}	\N	\N	2026-03-19 11:02:04.069405+00
d9fa6e0d-6e18-4751-b9b5-c4ccb6d6bb60	\N	system	UPDATE	projects	a5c6609e-8815-43ec-a503-5a4491a2eab5	{"id": "a5c6609e-8815-43ec-a503-5a4491a2eab5", "slug": "ofisni-dveri-nda", "style": ["мінімалізм"], "title": "Офісні двері під NDA", "images": ["https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1600&q=80"], "status": "nda", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "seo_title": "Офісні двері під NDA", "created_at": "2026-03-19T10:53:43.907+00:00", "dimensions": "1200 x 2400 мм", "sort_order": 4, "updated_at": "2026-03-19T10:53:45.673968+00:00", "cover_image": "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1600&q=80", "description": "Комплект міжкімнатних дверей для офісного простору з обмеженим публічним доступом до деталей реалізації.", "is_featured": false, "completed_at": "2024-12-11", "duration_days": 21, "privacy_level": "nda_partial", "private_notes": "Публічні фото обмежені умовами NDA.", "blurred_images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=30"], "seo_description": "Закритий корпоративний проєкт. Частина деталей та фото приховані відповідно до умов конфіденційності.", "private_location": "Київ", "private_client_name": "Конфіденційний клієнт"}	{"id": "a5c6609e-8815-43ec-a503-5a4491a2eab5", "slug": "ofisni-dveri-nda", "style": ["мінімалізм"], "title": "Офісні двері під NDA", "images": ["https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1600&q=80"], "status": "nda", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "seo_title": "Офісні двері під NDA", "created_at": "2026-03-19T11:02:02.868+00:00", "dimensions": "1200 x 2400 мм", "sort_order": 4, "updated_at": "2026-03-19T11:02:04.069405+00:00", "cover_image": "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1600&q=80", "description": "Комплект міжкімнатних дверей для офісного простору з обмеженим публічним доступом до деталей реалізації.", "is_featured": false, "completed_at": "2024-12-11", "duration_days": 21, "privacy_level": "nda_partial", "private_notes": "Публічні фото обмежені умовами NDA.", "blurred_images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=30"], "seo_description": "Закритий корпоративний проєкт. Частина деталей та фото приховані відповідно до умов конфіденційності.", "private_location": "Київ", "private_client_name": "Конфіденційний клієнт"}	\N	\N	2026-03-19 11:02:04.069405+00
37a82924-5c8d-4a05-ad8d-9bf3f4e95a7a	\N	system	UPDATE	projects	a5c6609e-8815-43ec-a503-5a4491a2eab5	{"id": "a5c6609e-8815-43ec-a503-5a4491a2eab5", "slug": "ofisni-dveri-nda", "style": ["мінімалізм"], "title": "Офісні двері під NDA", "images": ["https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1600&q=80"], "status": "nda", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "seo_title": "Офісні двері під NDA", "created_at": "2026-03-19T11:02:02.868+00:00", "dimensions": "1200 x 2400 мм", "sort_order": 4, "updated_at": "2026-03-19T11:02:04.069405+00:00", "cover_image": "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1600&q=80", "description": "Комплект міжкімнатних дверей для офісного простору з обмеженим публічним доступом до деталей реалізації.", "is_featured": false, "completed_at": "2024-12-11", "duration_days": 21, "privacy_level": "nda_partial", "private_notes": "Публічні фото обмежені умовами NDA.", "blurred_images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=30"], "seo_description": "Закритий корпоративний проєкт. Частина деталей та фото приховані відповідно до умов конфіденційності.", "private_location": "Київ", "private_client_name": "Конфіденційний клієнт"}	{"id": "a5c6609e-8815-43ec-a503-5a4491a2eab5", "slug": "ofisni-dveri-nda", "style": ["мінімалізм"], "title": "Офісні двері під NDA", "images": ["https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1600&q=80"], "status": "nda", "category": "doors", "location": "Київ", "materials": ["дуб", "метал"], "seo_title": "Офісні двері під NDA", "created_at": "2026-03-19T11:02:02.868+00:00", "dimensions": "1200 x 2400 мм", "sort_order": 4, "updated_at": "2026-03-19T11:02:04.364021+00:00", "cover_image": "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1600&q=80", "description": "Комплект міжкімнатних дверей для офісного простору з обмеженим публічним доступом до деталей реалізації.", "is_featured": false, "completed_at": "2024-12-11", "duration_days": 21, "privacy_level": "nda_partial", "private_notes": "Публічні фото обмежені умовами NDA.", "blurred_images": ["https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1400&q=30"], "seo_description": "Закритий корпоративний проєкт. Частина деталей та фото приховані відповідно до умов конфіденційності.", "private_location": "Київ", "private_client_name": "Конфіденційний клієнт"}	\N	\N	2026-03-19 11:02:04.364021+00
2c766b69-3361-4adc-9314-c3ef87b72471	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000001	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "channel": "web_form", "message": "Потрібні вхідні дубові двері з теплим порогом та можливістю вставки скла.", "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/products/vkhidni-dveri-z-duba-premium", "service_type": "Двері", "configuration": {"size": "200x90", "color": "natural", "material": "oak", "door_type": "entry", "product_type": "door", "configuration_key": "entry_oak_natural_no-glass_modern_200x90"}, "project_ref_id": "1fe415e6-12c2-41ae-82aa-c951262f8035", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "channel": "ai_chat", "message": "Потрібні вхідні дубові двері з теплим порогом та можливістю вставки скла.", "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/products/vkhidni-dveri-z-duba-premium", "service_type": "Двері", "configuration": {"width_m": 0.9, "height_m": 2.1, "quantity": 1, "has_glass": true, "product_type": "door"}, "project_ref_id": "1fe415e6-12c2-41ae-82aa-c951262f8035", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	\N	\N	2026-03-19 11:02:06.747697+00
c96cc65d-981d-47be-bfb3-ee7c058cb19e	\N	system	UPDATE	orders	f9d2f554-e5b2-4d29-a728-abeb20896673	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "archived", "user_id": null, "priority": "urgent", "created_at": "2026-02-28T11:01:44.484+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "product_id": null, "project_id": "10000000-0000-4000-8000-000000000001", "updated_at": "2026-03-18T15:58:43.105077+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-03-20", "internal_notes": "Клієнт просить тихий замок."}	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "production", "user_id": null, "priority": "urgent", "created_at": "2026-03-19T11:02:02.868+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "product_id": null, "project_id": "10000000-0000-4000-8000-000000000001", "updated_at": "2026-03-19T11:02:07.042806+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-04-10", "internal_notes": "Клієнт просить тихий замок і матове скло."}	\N	\N	2026-03-19 11:02:07.042806+00
3038ecef-0242-4c72-a623-6edf40861012	\N	system	INSERT	price_presets	f1000000-0000-0000-0000-000000000003	\N	{"id": "f1000000-0000-0000-0000-000000000003", "name": "Сосна масив (1 кв. м)", "unit": "м²", "notes": "Стандартна ціна соснового масиву", "value": 850.00, "category": "material", "currency": "UAH", "created_at": "2026-04-11T08:41:06.956828+00:00", "updated_at": "2026-04-11T08:41:06.956828+00:00", "variable_key": "pine_sqm"}	\N	\N	2026-04-11 08:41:06.956828+00
92403440-bd38-4bc7-919d-73b44fbedc63	\N	system	UPDATE	projects	1fe415e6-12c2-41ae-82aa-c951262f8035	{"id": "1fe415e6-12c2-41ae-82aa-c951262f8035", "slug": "vkhidni-dubovi-dveri-kyiv", "style": ["класика", "сучасна різьба"], "title": "Вхідні дубові двері для приватного будинку", "images": ["https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1600&q=80", "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1600&q=80"], "status": "public", "category": "doors", "location": "Київ", "materials": ["дуб", "метал", "матове скло"], "seo_title": "Вхідні дубові двері на замовлення в Києві", "created_at": "2026-03-19T11:02:02.868+00:00", "dimensions": "1100 x 2300 мм", "sort_order": 1, "updated_at": "2026-03-19T11:02:04.069405+00:00", "cover_image": "https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1600&q=80", "description": "Індивідуальний комплект вхідних дверей з масиву дуба, прихованим утепленням та преміальною фурнітурою.", "is_featured": true, "completed_at": "2025-11-17", "duration_days": 24, "privacy_level": "public", "private_notes": null, "blurred_images": [], "seo_description": "Портфоліо авторських вхідних дверей з масиву дуба: матеріали, стиль, термін виробництва та фінальний результат.", "private_location": null, "private_client_name": null}	{"id": "1fe415e6-12c2-41ae-82aa-c951262f8035", "slug": "vkhidni-dubovi-dveri-kyiv", "style": ["класика", "сучасна різьба"], "title": "Вхідні дубові двері для приватного будинку", "images": ["https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1600&q=80", "https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1600&q=80"], "status": "public", "category": "doors", "location": "Київ", "materials": ["дуб", "метал", "матове скло"], "seo_title": "Вхідні дубові двері на замовлення в Києві", "created_at": "2026-03-19T11:02:02.868+00:00", "dimensions": "1100 x 2300 мм", "sort_order": 1, "updated_at": "2026-03-19T11:02:04.146417+00:00", "cover_image": "https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1600&q=80", "description": "Індивідуальний комплект вхідних дверей з масиву дуба, прихованим утепленням та преміальною фурнітурою.", "is_featured": true, "completed_at": "2025-11-17", "duration_days": 24, "privacy_level": "public", "private_notes": null, "blurred_images": [], "seo_description": "Портфоліо авторських вхідних дверей з масиву дуба: матеріали, стиль, термін виробництва та фінальний результат.", "private_location": null, "private_client_name": null}	\N	\N	2026-03-19 11:02:04.146417+00
39766e0f-0437-426b-b929-7b436e785521	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000002	{"id": "30000000-0000-4000-8000-000000000002", "name": "Анна Коваль", "email": "anna@example.com", "phone": "+380670000003", "status": "quoted", "channel": "web_form", "message": "Цікавить кухня з ясеня та окрема шафа в спальню.", "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/services/mebli-na-zamovlennia", "service_type": "Меблі", "configuration": null, "project_ref_id": "030aed74-774b-49cc-b3cb-503f6ba41048", "chat_session_id": null}	{"id": "30000000-0000-4000-8000-000000000002", "name": "Анна Коваль", "email": "anna@example.com", "phone": "+380670000003", "status": "quoted", "channel": "phone", "message": "Цікавить кухня з ясеня та окрема шафа в спальню.", "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/services/mebli-na-zamovlennia", "service_type": "Меблі", "configuration": {"area_m2": 7.2, "quantity": 8, "has_paint": true, "product_type": "furniture"}, "project_ref_id": "030aed74-774b-49cc-b3cb-503f6ba41048", "chat_session_id": null}	\N	\N	2026-03-19 11:02:06.82418+00
ae488ab5-5ce6-419b-884a-54e2557e94b6	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000003	{"id": "30000000-0000-4000-8000-000000000003", "name": "Віктор Паламарчук", "email": "viktor@example.com", "phone": "+380670000005", "status": "contacted", "channel": "web_form", "message": "Потрібен розрахунок двох ПВХ-вікон для тераси з монтажем на 3 поверсі.", "created_at": "2026-03-19T10:53:43.907+00:00", "source_page": "/services/vikna-pvh", "service_type": "Вікна", "configuration": null, "project_ref_id": "cd11ed93-b54b-4c3e-a70a-f1a7e2d1c089", "chat_session_id": null}	{"id": "30000000-0000-4000-8000-000000000003", "name": "Віктор Паламарчук", "email": "viktor@example.com", "phone": "+380670000005", "status": "contacted", "channel": "web_form", "message": "Потрібен розрахунок двох ПВХ-вікон для тераси з монтажем на 3 поверсі.", "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/services/vikna-pvh", "service_type": "Вікна", "configuration": null, "project_ref_id": "cd11ed93-b54b-4c3e-a70a-f1a7e2d1c089", "chat_session_id": null}	\N	\N	2026-03-19 11:02:06.373806+00
e8bed06b-0894-4be0-875e-6c3d94bbe28a	\N	system	UPDATE	orders	ac18e3a4-eed6-418a-9059-dd8bb11acd57	{"id": "ac18e3a4-eed6-418a-9059-dd8bb11acd57", "status": "design", "user_id": null, "priority": "normal", "created_at": "2026-03-19T11:02:02.868+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000002", "product_id": null, "project_id": null, "updated_at": "2026-03-19T11:02:07.042806+00:00", "actual_date": null, "order_number": "SM-2026-002", "expected_date": "2026-04-24", "internal_notes": "Потрібно узгодити наповнення пенала та острів."}	{"id": "ac18e3a4-eed6-418a-9059-dd8bb11acd57", "status": "design", "user_id": null, "priority": "normal", "created_at": "2026-03-19T11:02:02.868+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000002", "product_id": "29b0aef4-1b15-41ed-a6ff-df4d6423103f", "project_id": "030aed74-774b-49cc-b3cb-503f6ba41048", "updated_at": "2026-03-19T11:02:07.266609+00:00", "actual_date": null, "order_number": "SM-2026-002", "expected_date": "2026-04-24", "internal_notes": "Потрібно узгодити наповнення пенала та острів."}	\N	\N	2026-03-19 11:02:07.266609+00
aec9638f-623d-4b15-bb7b-35eaf6571eee	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000003	{"id": "30000000-0000-4000-8000-000000000003", "name": "Віктор Паламарчук", "email": "viktor@example.com", "phone": "+380670000005", "status": "contacted", "channel": "web_form", "message": "Потрібен розрахунок двох ПВХ-вікон для тераси з монтажем на 3 поверсі.", "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/services/vikna-pvh", "service_type": "Вікна", "configuration": null, "project_ref_id": "cd11ed93-b54b-4c3e-a70a-f1a7e2d1c089", "chat_session_id": null}	{"id": "30000000-0000-4000-8000-000000000003", "name": "Віктор Паламарчук", "email": "viktor@example.com", "phone": "+380670000005", "status": "contacted", "channel": "web_form", "message": "Потрібен розрахунок двох ПВХ-вікон для тераси з монтажем на 3 поверсі.", "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/services/vikna-pvh", "service_type": "Вікна", "configuration": {"floors": 3, "width_m": 1.8, "height_m": 1.5, "quantity": 2, "product_type": "window"}, "project_ref_id": "cd11ed93-b54b-4c3e-a70a-f1a7e2d1c089", "chat_session_id": null}	\N	\N	2026-03-19 11:02:06.890603+00
5c84ec8f-0a8e-42c4-94dc-0809200ba2f2	\N	system	UPDATE	orders	f9d2f554-e5b2-4d29-a728-abeb20896673	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "production", "user_id": null, "priority": "urgent", "created_at": "2026-03-19T11:02:02.868+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "product_id": null, "project_id": "10000000-0000-4000-8000-000000000001", "updated_at": "2026-03-19T11:02:07.042806+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-04-10", "internal_notes": "Клієнт просить тихий замок і матове скло."}	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "production", "user_id": null, "priority": "urgent", "created_at": "2026-03-19T11:02:02.868+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "product_id": "a37ec2e6-3d62-4aee-91a4-404e84d05bbb", "project_id": "1fe415e6-12c2-41ae-82aa-c951262f8035", "updated_at": "2026-03-19T11:02:07.195674+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-04-10", "internal_notes": "Клієнт просить тихий замок і матове скло."}	\N	\N	2026-03-19 11:02:07.195674+00
9c0eb6bb-d43a-43d4-9e4a-2ef04f876a1c	\N	system	UPDATE	orders	ac18e3a4-eed6-418a-9059-dd8bb11acd57	{"id": "ac18e3a4-eed6-418a-9059-dd8bb11acd57", "status": "consulting", "user_id": "1294efc1-c1fb-4a94-8cdb-e6572001d4fd", "priority": "urgent", "created_at": "2026-02-28T13:51:11.440865+00:00", "inquiry_id": "15a1e8fa-1eb2-411d-9004-89b25950b496", "product_id": null, "project_id": null, "updated_at": "2026-02-28T13:51:18.226225+00:00", "actual_date": null, "order_number": "SM-2026-002", "expected_date": "2026-03-08", "internal_notes": "hgfjhfghf"}	{"id": "ac18e3a4-eed6-418a-9059-dd8bb11acd57", "status": "design", "user_id": null, "priority": "normal", "created_at": "2026-03-19T11:02:02.868+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000002", "product_id": null, "project_id": null, "updated_at": "2026-03-19T11:02:07.042806+00:00", "actual_date": null, "order_number": "SM-2026-002", "expected_date": "2026-04-24", "internal_notes": "Потрібно узгодити наповнення пенала та острів."}	\N	\N	2026-03-19 11:02:07.042806+00
6a44b2e9-717d-45b3-a4f3-06a0d5cb937c	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000001	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "channel": "ai_chat", "message": "Потрібні вхідні дубові двері з теплим порогом та можливістю вставки скла.", "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/products/vkhidni-dveri-z-duba-premium", "service_type": "Двері", "configuration": {"width_m": 0.9, "height_m": 2.1, "quantity": 1, "has_glass": true, "product_type": "door"}, "project_ref_id": "1fe415e6-12c2-41ae-82aa-c951262f8035", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "contacted", "channel": "ai_chat", "message": "Потрібні вхідні дубові двері з теплим порогом та можливістю вставки скла.", "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/products/vkhidni-dveri-z-duba-premium", "service_type": "Двері", "configuration": {"width_m": 0.9, "height_m": 2.1, "quantity": 1, "has_glass": true, "product_type": "door"}, "project_ref_id": "1fe415e6-12c2-41ae-82aa-c951262f8035", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	\N	\N	2026-03-19 11:42:41.389376+00
e2f0d2c8-74eb-4a0d-b34c-f15baf4932c3	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000001	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "contacted", "channel": "ai_chat", "message": "Потрібні вхідні дубові двері з теплим порогом та можливістю вставки скла.", "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/products/vkhidni-dveri-z-duba-premium", "service_type": "Двері", "configuration": {"width_m": 0.9, "height_m": 2.1, "quantity": 1, "has_glass": true, "product_type": "door"}, "project_ref_id": "1fe415e6-12c2-41ae-82aa-c951262f8035", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "channel": "ai_chat", "message": "Потрібні вхідні дубові двері з теплим порогом та можливістю вставки скла.", "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/products/vkhidni-dveri-z-duba-premium", "service_type": "Двері", "configuration": {"width_m": 0.9, "height_m": 2.1, "quantity": 1, "has_glass": true, "product_type": "door"}, "project_ref_id": "1fe415e6-12c2-41ae-82aa-c951262f8035", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	\N	\N	2026-03-19 11:42:45.580801+00
46a064ff-244d-414b-8ffb-a2c22047812d	\N	system	UPDATE	inquiries	b891c38f-4333-493e-b566-7cced08bca88	{"id": "b891c38f-4333-493e-b566-7cced08bca88", "name": "OLEKSANDR TATARYN", "email": "user2@example.com", "phone": "+380670000001", "status": "in_progress", "channel": "web_form", "message": "ff", "created_at": "2026-03-16T10:47:40.492695+00:00", "source_page": "/", "service_type": "Двері", "configuration": null, "project_ref_id": null, "chat_session_id": null}	{"id": "b891c38f-4333-493e-b566-7cced08bca88", "name": "OLEKSANDR TATARYN", "email": "user2@example.com", "phone": "+380670000001", "status": "won", "channel": "web_form", "message": "ff", "created_at": "2026-03-16T10:47:40.492695+00:00", "source_page": "/", "service_type": "Двері", "configuration": null, "project_ref_id": null, "chat_session_id": null}	\N	\N	2026-03-19 22:23:26.75305+00
0abd6f55-fb1c-41c2-a847-5d57b3b63622	\N	system	UPDATE	inquiries	8b078e0b-c984-453d-a018-e6b9db4878cd	{"id": "8b078e0b-c984-453d-a018-e6b9db4878cd", "name": "Oleksandr", "email": "user2@example.com", "phone": "not_provided", "status": "in_progress", "channel": "web_form", "message": "Користувач Oleksandr (user2@example.com) запросив видалення акаунта.", "created_at": "2026-03-02T12:25:51.533779+00:00", "source_page": "/profile", "service_type": "account_deletion_request", "configuration": null, "project_ref_id": null, "chat_session_id": null}	{"id": "8b078e0b-c984-453d-a018-e6b9db4878cd", "name": "Oleksandr", "email": "user2@example.com", "phone": "not_provided", "status": "done", "channel": "web_form", "message": "Користувач Oleksandr (user2@example.com) запросив видалення акаунта.", "created_at": "2026-03-02T12:25:51.533779+00:00", "source_page": "/profile", "service_type": "account_deletion_request", "configuration": null, "project_ref_id": null, "chat_session_id": null}	\N	\N	2026-03-19 22:23:31.631081+00
442f83a6-4bf9-4f2a-8812-fe0df4d211cd	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000001	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "channel": "ai_chat", "message": "Потрібні вхідні дубові двері з теплим порогом та можливістю вставки скла.", "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/products/vkhidni-dveri-z-duba-premium", "service_type": "Двері", "configuration": {"width_m": 0.9, "height_m": 2.1, "quantity": 1, "has_glass": true, "product_type": "door"}, "project_ref_id": "1fe415e6-12c2-41ae-82aa-c951262f8035", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "contacted", "channel": "ai_chat", "message": "Потрібні вхідні дубові двері з теплим порогом та можливістю вставки скла.", "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/products/vkhidni-dveri-z-duba-premium", "service_type": "Двері", "configuration": {"width_m": 0.9, "height_m": 2.1, "quantity": 1, "has_glass": true, "product_type": "door"}, "project_ref_id": "1fe415e6-12c2-41ae-82aa-c951262f8035", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	\N	\N	2026-03-20 11:42:12.503946+00
4173c7a0-2ca0-498b-a030-c30d70a2676d	\N	system	INSERT	price_presets	f1000000-0000-0000-0000-000000000004	\N	{"id": "f1000000-0000-0000-0000-000000000004", "name": "МДФ 18 мм (1 кв. м)", "unit": "м²", "notes": "МДФ плита 18 мм для корпусних виробів", "value": 320.00, "category": "material", "currency": "UAH", "created_at": "2026-04-11T08:41:06.956828+00:00", "updated_at": "2026-04-11T08:41:06.956828+00:00", "variable_key": "mdf_sqm"}	\N	\N	2026-04-11 08:41:06.956828+00
7b12c1ce-bf06-4815-967f-40128b7435e9	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000001	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "contacted", "channel": "ai_chat", "message": "Потрібні вхідні дубові двері з теплим порогом та можливістю вставки скла.", "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/products/vkhidni-dveri-z-duba-premium", "service_type": "Двері", "configuration": {"width_m": 0.9, "height_m": 2.1, "quantity": 1, "has_glass": true, "product_type": "door"}, "project_ref_id": "1fe415e6-12c2-41ae-82aa-c951262f8035", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "channel": "ai_chat", "message": "Потрібні вхідні дубові двері з теплим порогом та можливістю вставки скла.", "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/products/vkhidni-dveri-z-duba-premium", "service_type": "Двері", "configuration": {"width_m": 0.9, "height_m": 2.1, "quantity": 1, "has_glass": true, "product_type": "door"}, "project_ref_id": "1fe415e6-12c2-41ae-82aa-c951262f8035", "chat_session_id": "40000000-0000-4000-8000-000000000001"}	\N	\N	2026-03-20 11:42:25.357187+00
787e2d54-75ae-458b-82ad-cf1dd2f64553	\N	system	UPDATE	orders	f9d2f554-e5b2-4d29-a728-abeb20896673	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "production", "user_id": null, "priority": "urgent", "created_at": "2026-03-19T11:02:02.868+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "product_id": "a37ec2e6-3d62-4aee-91a4-404e84d05bbb", "updated_at": "2026-03-19T11:02:07.195674+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-04-10", "internal_notes": "Клієнт просить тихий замок і матове скло."}	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "completed", "user_id": null, "priority": "urgent", "created_at": "2026-03-19T11:02:02.868+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "product_id": "a37ec2e6-3d62-4aee-91a4-404e84d05bbb", "updated_at": "2026-03-24T09:42:43.695005+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-04-10", "internal_notes": "Клієнт просить тихий замок і матове скло."}	\N	\N	2026-03-24 09:42:43.695005+00
4d97fb1e-6c78-4cf0-9d66-c88055174c86	\N	system	UPDATE	orders	ac18e3a4-eed6-418a-9059-dd8bb11acd57	{"id": "ac18e3a4-eed6-418a-9059-dd8bb11acd57", "status": "design", "user_id": null, "priority": "normal", "created_at": "2026-03-19T11:02:02.868+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000002", "product_id": "29b0aef4-1b15-41ed-a6ff-df4d6423103f", "updated_at": "2026-03-19T11:02:07.266609+00:00", "actual_date": null, "order_number": "SM-2026-002", "expected_date": "2026-04-24", "internal_notes": "Потрібно узгодити наповнення пенала та острів."}	{"id": "ac18e3a4-eed6-418a-9059-dd8bb11acd57", "status": "completed", "user_id": null, "priority": "normal", "created_at": "2026-03-19T11:02:02.868+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000002", "product_id": "29b0aef4-1b15-41ed-a6ff-df4d6423103f", "updated_at": "2026-03-24T09:42:48.711952+00:00", "actual_date": null, "order_number": "SM-2026-002", "expected_date": "2026-04-24", "internal_notes": "Потрібно узгодити наповнення пенала та острів."}	\N	\N	2026-03-24 09:42:48.711952+00
498d15c6-45da-48b5-94e5-646d0e0a87c8	\N	system	INSERT	inquiries	e25be60f-32ca-4cdf-a0b1-389c469b3669	\N	{"id": "e25be60f-32ca-4cdf-a0b1-389c469b3669", "name": "fr", "email": "user2@example.com", "phone": null, "status": "new", "channel": "web_form", "message": null, "created_at": "2026-03-25T11:03:16.574185+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": {"selections": {"size": "800x2000", "wood": "pine", "finish": "natural_oil", "hardware": "black"}, "product_slug": "вхідні-двері-з-масиву-дуба-premium", "product_title": "Вхідні двері з масиву дуба Premium", "product_category": "doors", "saved_configuration_id": "65c84a02-2e9e-4e91-9f63-96e5ab053e29"}, "chat_session_id": null}	\N	\N	2026-03-25 11:03:16.574185+00
4eb3b3ec-627b-42fc-96db-8ac20785d493	\N	system	UPDATE	orders	ac18e3a4-eed6-418a-9059-dd8bb11acd57	{"id": "ac18e3a4-eed6-418a-9059-dd8bb11acd57", "status": "completed", "user_id": null, "priority": "normal", "created_at": "2026-03-19T11:02:02.868+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000002", "product_id": "29b0aef4-1b15-41ed-a6ff-df4d6423103f", "updated_at": "2026-03-24T09:42:48.711952+00:00", "actual_date": null, "order_number": "SM-2026-002", "expected_date": "2026-04-24", "internal_notes": "Потрібно узгодити наповнення пенала та острів."}	{"id": "ac18e3a4-eed6-418a-9059-dd8bb11acd57", "status": "production", "user_id": null, "priority": "normal", "created_at": "2026-03-19T11:02:02.868+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000002", "product_id": "29b0aef4-1b15-41ed-a6ff-df4d6423103f", "updated_at": "2026-04-06T13:28:11.975287+00:00", "actual_date": null, "order_number": "SM-2026-002", "expected_date": "2026-04-24", "internal_notes": "Потрібно узгодити наповнення пенала та острів."}	\N	\N	2026-04-06 13:28:11.975287+00
9443a076-54e3-403f-b36c-d54b94bcadcb	\N	system	UPDATE	inquiries	e25be60f-32ca-4cdf-a0b1-389c469b3669	{"id": "e25be60f-32ca-4cdf-a0b1-389c469b3669", "name": "fr", "email": "user2@example.com", "phone": null, "status": "new", "channel": "web_form", "message": null, "created_at": "2026-03-25T11:03:16.574185+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": {"selections": {"size": "800x2000", "wood": "pine", "finish": "natural_oil", "hardware": "black"}, "product_slug": "вхідні-двері-з-масиву-дуба-premium", "product_title": "Вхідні двері з масиву дуба Premium", "product_category": "doors", "saved_configuration_id": "65c84a02-2e9e-4e91-9f63-96e5ab053e29"}, "chat_session_id": null}	{"id": "e25be60f-32ca-4cdf-a0b1-389c469b3669", "name": "fr", "email": "user2@example.com", "phone": null, "status": "contacted", "channel": "web_form", "message": null, "created_at": "2026-03-25T11:03:16.574185+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": {"selections": {"size": "800x2000", "wood": "pine", "finish": "natural_oil", "hardware": "black"}, "product_slug": "вхідні-двері-з-масиву-дуба-premium", "product_title": "Вхідні двері з масиву дуба Premium", "product_category": "doors", "saved_configuration_id": "65c84a02-2e9e-4e91-9f63-96e5ab053e29"}, "chat_session_id": null}	\N	\N	2026-04-06 13:28:44.879991+00
dc1ce33b-a1ac-47a3-939b-b3ddd6687cfd	\N	system	INSERT	price_presets	f1000000-0000-0000-0000-000000000005	\N	{"id": "f1000000-0000-0000-0000-000000000005", "name": "Склопакет стандарт (1 кв. м)", "unit": "м²", "notes": "Двокамерний склопакет 32 мм", "value": 950.00, "category": "material", "currency": "UAH", "created_at": "2026-04-11T08:41:06.956828+00:00", "updated_at": "2026-04-11T08:41:06.956828+00:00", "variable_key": "glass_sqm"}	\N	\N	2026-04-11 08:41:06.956828+00
e35aa9ed-2ebe-45d2-82f6-85431f85b45d	\N	system	INSERT	price_presets	f1000000-0000-0000-0000-000000000006	\N	{"id": "f1000000-0000-0000-0000-000000000006", "name": "Масло захисне (1 л)", "unit": "л", "notes": "Олія-віск для обробки деревини, витрата ~0.1 л/м²", "value": 420.00, "category": "consumable", "currency": "UAH", "created_at": "2026-04-11T08:41:06.956828+00:00", "updated_at": "2026-04-11T08:41:06.956828+00:00", "variable_key": "oil_liter"}	\N	\N	2026-04-11 08:41:06.956828+00
46131507-fa02-420d-b55a-cbf8f6a180a4	\N	system	UPDATE	inquiries	e25be60f-32ca-4cdf-a0b1-389c469b3669	{"id": "e25be60f-32ca-4cdf-a0b1-389c469b3669", "name": "fr", "email": "user2@example.com", "phone": null, "status": "contacted", "channel": "web_form", "message": null, "created_at": "2026-03-25T11:03:16.574185+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": {"selections": {"size": "800x2000", "wood": "pine", "finish": "natural_oil", "hardware": "black"}, "product_slug": "вхідні-двері-з-масиву-дуба-premium", "product_title": "Вхідні двері з масиву дуба Premium", "product_category": "doors", "saved_configuration_id": "65c84a02-2e9e-4e91-9f63-96e5ab053e29"}, "chat_session_id": null}	{"id": "e25be60f-32ca-4cdf-a0b1-389c469b3669", "name": "fr", "email": "user2@example.com", "phone": null, "status": "new", "channel": "web_form", "message": null, "created_at": "2026-03-25T11:03:16.574185+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": {"selections": {"size": "800x2000", "wood": "pine", "finish": "natural_oil", "hardware": "black"}, "product_slug": "вхідні-двері-з-масиву-дуба-premium", "product_title": "Вхідні двері з масиву дуба Premium", "product_category": "doors", "saved_configuration_id": "65c84a02-2e9e-4e91-9f63-96e5ab053e29"}, "chat_session_id": null}	\N	\N	2026-04-06 13:28:46.816795+00
c219ead5-907c-4d59-8e9e-8c8c963d10b1	\N	system	UPDATE	inquiries	e25be60f-32ca-4cdf-a0b1-389c469b3669	{"id": "e25be60f-32ca-4cdf-a0b1-389c469b3669", "name": "fr", "email": "user2@example.com", "phone": null, "status": "new", "channel": "web_form", "message": null, "created_at": "2026-03-25T11:03:16.574185+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": {"selections": {"size": "800x2000", "wood": "pine", "finish": "natural_oil", "hardware": "black"}, "product_slug": "вхідні-двері-з-масиву-дуба-premium", "product_title": "Вхідні двері з масиву дуба Premium", "product_category": "doors", "saved_configuration_id": "65c84a02-2e9e-4e91-9f63-96e5ab053e29"}, "chat_session_id": null}	{"id": "e25be60f-32ca-4cdf-a0b1-389c469b3669", "name": "fr", "email": "user2@example.com", "phone": null, "status": "contacted", "channel": "web_form", "message": null, "created_at": "2026-03-25T11:03:16.574185+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": {"selections": {"size": "800x2000", "wood": "pine", "finish": "natural_oil", "hardware": "black"}, "product_slug": "вхідні-двері-з-масиву-дуба-premium", "product_title": "Вхідні двері з масиву дуба Premium", "product_category": "doors", "saved_configuration_id": "65c84a02-2e9e-4e91-9f63-96e5ab053e29"}, "chat_session_id": null}	\N	\N	2026-04-08 07:01:09.900009+00
c7e97850-751a-4777-8f89-141d2bfe6269	\N	system	UPDATE	inquiries	e25be60f-32ca-4cdf-a0b1-389c469b3669	{"id": "e25be60f-32ca-4cdf-a0b1-389c469b3669", "name": "fr", "email": "user2@example.com", "phone": null, "status": "contacted", "channel": "web_form", "message": null, "created_at": "2026-03-25T11:03:16.574185+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": {"selections": {"size": "800x2000", "wood": "pine", "finish": "natural_oil", "hardware": "black"}, "product_slug": "вхідні-двері-з-масиву-дуба-premium", "product_title": "Вхідні двері з масиву дуба Premium", "product_category": "doors", "saved_configuration_id": "65c84a02-2e9e-4e91-9f63-96e5ab053e29"}, "chat_session_id": null}	{"id": "e25be60f-32ca-4cdf-a0b1-389c469b3669", "name": "fr", "email": "user2@example.com", "phone": null, "status": "new", "channel": "web_form", "message": null, "created_at": "2026-03-25T11:03:16.574185+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": {"selections": {"size": "800x2000", "wood": "pine", "finish": "natural_oil", "hardware": "black"}, "product_slug": "вхідні-двері-з-масиву-дуба-premium", "product_title": "Вхідні двері з масиву дуба Premium", "product_category": "doors", "saved_configuration_id": "65c84a02-2e9e-4e91-9f63-96e5ab053e29"}, "chat_session_id": null}	\N	\N	2026-04-08 07:01:10.704114+00
cc145f97-6dfd-42d6-afc3-d7e4c99f62a1	\N	system	UPDATE	inquiries	e25be60f-32ca-4cdf-a0b1-389c469b3669	{"id": "e25be60f-32ca-4cdf-a0b1-389c469b3669", "name": "fr", "email": "user2@example.com", "phone": null, "status": "new", "channel": "web_form", "message": null, "created_at": "2026-03-25T11:03:16.574185+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": {"selections": {"size": "800x2000", "wood": "pine", "finish": "natural_oil", "hardware": "black"}, "product_slug": "вхідні-двері-з-масиву-дуба-premium", "product_title": "Вхідні двері з масиву дуба Premium", "product_category": "doors", "saved_configuration_id": "65c84a02-2e9e-4e91-9f63-96e5ab053e29"}, "chat_session_id": null}	{"id": "e25be60f-32ca-4cdf-a0b1-389c469b3669", "name": "fr", "email": "user2@example.com", "phone": null, "status": "contacted", "channel": "web_form", "message": null, "created_at": "2026-03-25T11:03:16.574185+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": {"selections": {"size": "800x2000", "wood": "pine", "finish": "natural_oil", "hardware": "black"}, "product_slug": "вхідні-двері-з-масиву-дуба-premium", "product_title": "Вхідні двері з масиву дуба Premium", "product_category": "doors", "saved_configuration_id": "65c84a02-2e9e-4e91-9f63-96e5ab053e29"}, "chat_session_id": null}	\N	\N	2026-04-08 07:01:11.275189+00
4cc22cfc-ca10-4a57-a007-ffa336c93a5e	\N	system	UPDATE	inquiries	e25be60f-32ca-4cdf-a0b1-389c469b3669	{"id": "e25be60f-32ca-4cdf-a0b1-389c469b3669", "name": "fr", "email": "user2@example.com", "phone": null, "status": "contacted", "channel": "web_form", "message": null, "created_at": "2026-03-25T11:03:16.574185+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": {"selections": {"size": "800x2000", "wood": "pine", "finish": "natural_oil", "hardware": "black"}, "product_slug": "вхідні-двері-з-масиву-дуба-premium", "product_title": "Вхідні двері з масиву дуба Premium", "product_category": "doors", "saved_configuration_id": "65c84a02-2e9e-4e91-9f63-96e5ab053e29"}, "chat_session_id": null}	{"id": "e25be60f-32ca-4cdf-a0b1-389c469b3669", "name": "fr", "email": "user2@example.com", "phone": null, "status": "quoted", "channel": "web_form", "message": null, "created_at": "2026-03-25T11:03:16.574185+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": {"selections": {"size": "800x2000", "wood": "pine", "finish": "natural_oil", "hardware": "black"}, "product_slug": "вхідні-двері-з-масиву-дуба-premium", "product_title": "Вхідні двері з масиву дуба Premium", "product_category": "doors", "saved_configuration_id": "65c84a02-2e9e-4e91-9f63-96e5ab053e29"}, "chat_session_id": null}	\N	\N	2026-04-08 07:01:12.370794+00
3439309c-cf15-431b-b75a-47b45e9d9769	\N	system	INSERT	price_presets	f1000000-0000-0000-0000-000000000007	\N	{"id": "f1000000-0000-0000-0000-000000000007", "name": "Лак акриловий (1 л)", "unit": "л", "notes": "Водорозчинний акриловий лак, витрата ~0.12 л/м²", "value": 380.00, "category": "consumable", "currency": "UAH", "created_at": "2026-04-11T08:41:06.956828+00:00", "updated_at": "2026-04-11T08:41:06.956828+00:00", "variable_key": "lacquer_liter"}	\N	\N	2026-04-11 08:41:06.956828+00
6ed0a1c0-1146-4d9c-a08d-2b91c27b55d1	\N	system	UPDATE	orders	f9d2f554-e5b2-4d29-a728-abeb20896673	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "completed", "user_id": null, "priority": "urgent", "created_at": "2026-03-19T11:02:02.868+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "product_id": "a37ec2e6-3d62-4aee-91a4-404e84d05bbb", "updated_at": "2026-03-24T09:42:43.695005+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-04-10", "internal_notes": "Клієнт просить тихий замок і матове скло."}	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "new", "user_id": null, "priority": "urgent", "created_at": "2026-03-19T11:02:02.868+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "product_id": "a37ec2e6-3d62-4aee-91a4-404e84d05bbb", "updated_at": "2026-04-10T14:38:12.884517+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-04-10", "internal_notes": "Клієнт просить тихий замок і матове скло."}	\N	\N	2026-04-10 14:38:12.884517+00
724c134f-baa7-4976-b4e9-a6cc7025fbea	\N	system	UPDATE	orders	f9d2f554-e5b2-4d29-a728-abeb20896673	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "new", "user_id": null, "priority": "urgent", "created_at": "2026-03-19T11:02:02.868+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "product_id": "a37ec2e6-3d62-4aee-91a4-404e84d05bbb", "updated_at": "2026-04-10T14:38:12.884517+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-04-10", "internal_notes": "Клієнт просить тихий замок і матове скло."}	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "consulting", "user_id": null, "priority": "urgent", "created_at": "2026-03-19T11:02:02.868+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "product_id": "a37ec2e6-3d62-4aee-91a4-404e84d05bbb", "updated_at": "2026-04-10T14:38:13.584515+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-04-10", "internal_notes": "Клієнт просить тихий замок і матове скло."}	\N	\N	2026-04-10 14:38:13.584515+00
617d63fe-b36a-481d-a2e4-3b43c2ffd611	\N	system	UPDATE	orders	f9d2f554-e5b2-4d29-a728-abeb20896673	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "consulting", "user_id": null, "priority": "urgent", "created_at": "2026-03-19T11:02:02.868+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "product_id": "a37ec2e6-3d62-4aee-91a4-404e84d05bbb", "updated_at": "2026-04-10T14:38:13.584515+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-04-10", "internal_notes": "Клієнт просить тихий замок і матове скло."}	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "design", "user_id": null, "priority": "urgent", "created_at": "2026-03-19T11:02:02.868+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "product_id": "a37ec2e6-3d62-4aee-91a4-404e84d05bbb", "updated_at": "2026-04-10T14:38:14.161121+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-04-10", "internal_notes": "Клієнт просить тихий замок і матове скло."}	\N	\N	2026-04-10 14:38:14.161121+00
dad3f792-f737-425f-bb0a-9128fdc25dc9	\N	system	UPDATE	orders	f9d2f554-e5b2-4d29-a728-abeb20896673	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "design", "user_id": null, "priority": "urgent", "created_at": "2026-03-19T11:02:02.868+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "product_id": "a37ec2e6-3d62-4aee-91a4-404e84d05bbb", "updated_at": "2026-04-10T14:38:14.161121+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-04-10", "internal_notes": "Клієнт просить тихий замок і матове скло."}	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "approved", "user_id": null, "priority": "urgent", "created_at": "2026-03-19T11:02:02.868+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "product_id": "a37ec2e6-3d62-4aee-91a4-404e84d05bbb", "updated_at": "2026-04-10T14:38:15.53416+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-04-10", "internal_notes": "Клієнт просить тихий замок і матове скло."}	\N	\N	2026-04-10 14:38:15.53416+00
dda055af-6b7e-4225-a1a2-93bde2596338	\N	system	UPDATE	orders	f9d2f554-e5b2-4d29-a728-abeb20896673	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "approved", "user_id": null, "priority": "urgent", "created_at": "2026-03-19T11:02:02.868+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "product_id": "a37ec2e6-3d62-4aee-91a4-404e84d05bbb", "updated_at": "2026-04-10T14:38:15.53416+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-04-10", "internal_notes": "Клієнт просить тихий замок і матове скло."}	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "production", "user_id": null, "priority": "urgent", "created_at": "2026-03-19T11:02:02.868+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "product_id": "a37ec2e6-3d62-4aee-91a4-404e84d05bbb", "updated_at": "2026-04-10T14:38:17.744113+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-04-10", "internal_notes": "Клієнт просить тихий замок і матове скло."}	\N	\N	2026-04-10 14:38:17.744113+00
fe881c11-6f8f-4dc0-91f1-39f635e951c6	\N	system	UPDATE	orders	f9d2f554-e5b2-4d29-a728-abeb20896673	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "production", "user_id": null, "priority": "urgent", "created_at": "2026-03-19T11:02:02.868+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "product_id": "a37ec2e6-3d62-4aee-91a4-404e84d05bbb", "updated_at": "2026-04-10T14:38:17.744113+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-04-10", "internal_notes": "Клієнт просить тихий замок і матове скло."}	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "ready", "user_id": null, "priority": "urgent", "created_at": "2026-03-19T11:02:02.868+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "product_id": "a37ec2e6-3d62-4aee-91a4-404e84d05bbb", "updated_at": "2026-04-10T14:38:19.782017+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-04-10", "internal_notes": "Клієнт просить тихий замок і матове скло."}	\N	\N	2026-04-10 14:38:19.782017+00
a5ea93d5-0fcc-444d-b97e-b354eaf0fbc6	\N	system	UPDATE	orders	f9d2f554-e5b2-4d29-a728-abeb20896673	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "ready", "user_id": null, "priority": "urgent", "created_at": "2026-03-19T11:02:02.868+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "product_id": "a37ec2e6-3d62-4aee-91a4-404e84d05bbb", "updated_at": "2026-04-10T14:38:19.782017+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-04-10", "internal_notes": "Клієнт просить тихий замок і матове скло."}	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "installation", "user_id": null, "priority": "urgent", "created_at": "2026-03-19T11:02:02.868+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "product_id": "a37ec2e6-3d62-4aee-91a4-404e84d05bbb", "updated_at": "2026-04-10T14:38:21.349324+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-04-10", "internal_notes": "Клієнт просить тихий замок і матове скло."}	\N	\N	2026-04-10 14:38:21.349324+00
7e19eaf3-8761-4cec-b20e-a9f5584cf2e1	\N	system	INSERT	price_presets	f1000000-0000-0000-0000-000000000008	\N	{"id": "f1000000-0000-0000-0000-000000000008", "name": "Фурнітура двері (комплект)", "unit": "комплект", "notes": "Петлі 3 шт + ручка + замок", "value": 1200.00, "category": "consumable", "currency": "UAH", "created_at": "2026-04-11T08:41:06.956828+00:00", "updated_at": "2026-04-11T08:41:06.956828+00:00", "variable_key": "door_hardware_set"}	\N	\N	2026-04-11 08:41:06.956828+00
c328828c-9a05-4fca-87ec-ca6aab0abc20	\N	system	UPDATE	orders	f9d2f554-e5b2-4d29-a728-abeb20896673	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "installation", "user_id": null, "priority": "urgent", "created_at": "2026-03-19T11:02:02.868+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "product_id": "a37ec2e6-3d62-4aee-91a4-404e84d05bbb", "updated_at": "2026-04-10T14:38:21.349324+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-04-10", "internal_notes": "Клієнт просить тихий замок і матове скло."}	{"id": "f9d2f554-e5b2-4d29-a728-abeb20896673", "status": "completed", "user_id": null, "priority": "urgent", "created_at": "2026-03-19T11:02:02.868+00:00", "inquiry_id": "30000000-0000-4000-8000-000000000001", "product_id": "a37ec2e6-3d62-4aee-91a4-404e84d05bbb", "updated_at": "2026-04-10T14:38:22.854869+00:00", "actual_date": null, "order_number": "SM-2026-001", "expected_date": "2026-04-10", "internal_notes": "Клієнт просить тихий замок і матове скло."}	\N	\N	2026-04-10 14:38:22.854869+00
dd2729c3-9a33-4e87-ae47-2d245b490ee1	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000001	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "channel": "ai_chat", "message": "Потрібні вхідні дубові двері з теплим порогом та можливістю вставки скла.", "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/products/vkhidni-dveri-z-duba-premium", "service_type": "Двері", "configuration": {"width_m": 0.9, "height_m": 2.1, "quantity": 1, "has_glass": true, "product_type": "door"}, "chat_session_id": "40000000-0000-4000-8000-000000000001"}	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "contacted", "channel": "ai_chat", "message": "Потрібні вхідні дубові двері з теплим порогом та можливістю вставки скла.", "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/products/vkhidni-dveri-z-duba-premium", "service_type": "Двері", "configuration": {"width_m": 0.9, "height_m": 2.1, "quantity": 1, "has_glass": true, "product_type": "door"}, "chat_session_id": "40000000-0000-4000-8000-000000000001"}	\N	\N	2026-04-10 14:38:54.601173+00
05144774-1f11-4fbb-b124-0942517f6373	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000003	{"id": "30000000-0000-4000-8000-000000000003", "name": "Віктор Паламарчук", "email": "viktor@example.com", "phone": "+380670000005", "status": "contacted", "channel": "web_form", "message": "Потрібен розрахунок двох ПВХ-вікон для тераси з монтажем на 3 поверсі.", "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/services/vikna-pvh", "service_type": "Вікна", "configuration": {"floors": 3, "width_m": 1.8, "height_m": 1.5, "quantity": 2, "product_type": "window"}, "chat_session_id": null}	{"id": "30000000-0000-4000-8000-000000000003", "name": "Віктор Паламарчук", "email": "viktor@example.com", "phone": "+380670000005", "status": "new", "channel": "web_form", "message": "Потрібен розрахунок двох ПВХ-вікон для тераси з монтажем на 3 поверсі.", "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/services/vikna-pvh", "service_type": "Вікна", "configuration": {"floors": 3, "width_m": 1.8, "height_m": 1.5, "quantity": 2, "product_type": "window"}, "chat_session_id": null}	\N	\N	2026-04-10 14:38:57.6559+00
df4974cb-ff2d-4c08-b982-d7cb09ef10e4	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000003	{"id": "30000000-0000-4000-8000-000000000003", "name": "Віктор Паламарчук", "email": "viktor@example.com", "phone": "+380670000005", "status": "new", "channel": "web_form", "message": "Потрібен розрахунок двох ПВХ-вікон для тераси з монтажем на 3 поверсі.", "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/services/vikna-pvh", "service_type": "Вікна", "configuration": {"floors": 3, "width_m": 1.8, "height_m": 1.5, "quantity": 2, "product_type": "window"}, "chat_session_id": null}	{"id": "30000000-0000-4000-8000-000000000003", "name": "Віктор Паламарчук", "email": "viktor@example.com", "phone": "+380670000005", "status": "contacted", "channel": "web_form", "message": "Потрібен розрахунок двох ПВХ-вікон для тераси з монтажем на 3 поверсі.", "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/services/vikna-pvh", "service_type": "Вікна", "configuration": {"floors": 3, "width_m": 1.8, "height_m": 1.5, "quantity": 2, "product_type": "window"}, "chat_session_id": null}	\N	\N	2026-04-10 15:45:42.577313+00
45cfeb81-3746-42e6-b56b-5ca0ae087743	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000001	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "contacted", "channel": "ai_chat", "message": "Потрібні вхідні дубові двері з теплим порогом та можливістю вставки скла.", "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/products/vkhidni-dveri-z-duba-premium", "service_type": "Двері", "configuration": {"width_m": 0.9, "height_m": 2.1, "quantity": 1, "has_glass": true, "product_type": "door"}, "chat_session_id": "40000000-0000-4000-8000-000000000001"}	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "channel": "ai_chat", "message": "Потрібні вхідні дубові двері з теплим порогом та можливістю вставки скла.", "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/products/vkhidni-dveri-z-duba-premium", "service_type": "Двері", "configuration": {"width_m": 0.9, "height_m": 2.1, "quantity": 1, "has_glass": true, "product_type": "door"}, "chat_session_id": "40000000-0000-4000-8000-000000000001"}	\N	\N	2026-04-10 15:45:43.410111+00
933c5601-a25d-41bf-90ed-0102eb7e4c8a	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000002	{"id": "30000000-0000-4000-8000-000000000002", "name": "Анна Коваль", "email": "anna@example.com", "phone": "+380670000003", "status": "quoted", "channel": "phone", "message": "Цікавить кухня з ясеня та окрема шафа в спальню.", "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/services/mebli-na-zamovlennia", "service_type": "Меблі", "configuration": {"area_m2": 7.2, "quantity": 8, "has_paint": true, "product_type": "furniture"}, "chat_session_id": null}	{"id": "30000000-0000-4000-8000-000000000002", "name": "Анна Коваль", "email": "anna@example.com", "phone": "+380670000003", "status": "new", "channel": "phone", "message": "Цікавить кухня з ясеня та окрема шафа в спальню.", "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/services/mebli-na-zamovlennia", "service_type": "Меблі", "configuration": {"area_m2": 7.2, "quantity": 8, "has_paint": true, "product_type": "furniture"}, "chat_session_id": null}	\N	\N	2026-04-10 15:45:44.068737+00
5c62c399-462f-4e70-8f15-737203b6bd64	\N	system	INSERT	price_presets	f1000000-0000-0000-0000-000000000010	\N	{"id": "f1000000-0000-0000-0000-000000000010", "name": "Столярні роботи (1 год)", "unit": "год", "notes": "Стандартна ставка столяра", "value": 450.00, "category": "labor", "currency": "UAH", "created_at": "2026-04-11T08:41:06.956828+00:00", "updated_at": "2026-04-11T08:41:06.956828+00:00", "variable_key": "labor_hour"}	\N	\N	2026-04-11 08:41:06.956828+00
90c967da-2ea5-452b-9806-924967a7a0dc	\N	system	INSERT	price_presets	f1000000-0000-0000-0000-000000000011	\N	{"id": "f1000000-0000-0000-0000-000000000011", "name": "Монтаж дверей (1 отвір)", "unit": "шт", "notes": "Встановлення дверного блоку, включно з коробкою", "value": 1800.00, "category": "labor", "currency": "UAH", "created_at": "2026-04-11T08:41:06.956828+00:00", "updated_at": "2026-04-11T08:41:06.956828+00:00", "variable_key": "door_install"}	\N	\N	2026-04-11 08:41:06.956828+00
f1163bdc-d709-4855-bc63-c3b501bd58d2	\N	system	INSERT	price_presets	f1000000-0000-0000-0000-000000000012	\N	{"id": "f1000000-0000-0000-0000-000000000012", "name": "Монтаж вікна (1 отвір)", "unit": "шт", "notes": "Встановлення вікна з відкосами", "value": 2200.00, "category": "labor", "currency": "UAH", "created_at": "2026-04-11T08:41:06.956828+00:00", "updated_at": "2026-04-11T08:41:06.956828+00:00", "variable_key": "window_install"}	\N	\N	2026-04-11 08:41:06.956828+00
bb7b7341-883d-415f-9a5a-f045d30b90df	\N	system	INSERT	price_presets	f1000000-0000-0000-0000-000000000013	\N	{"id": "f1000000-0000-0000-0000-000000000013", "name": "Виїзд і замір", "unit": "виїзд", "notes": "Безкоштовно у межах Київської обл.", "value": 0.00, "category": "labor", "currency": "UAH", "created_at": "2026-04-11T08:41:06.956828+00:00", "updated_at": "2026-04-11T08:41:06.956828+00:00", "variable_key": "measurement_visit"}	\N	\N	2026-04-11 08:41:06.956828+00
1fe40d78-d1dc-444c-a683-5f7ae19e105e	\N	system	INSERT	price_presets	f1000000-0000-0000-0000-000000000014	\N	{"id": "f1000000-0000-0000-0000-000000000014", "name": "Маржа майстерні", "unit": "%", "notes": "Відсоток маржинальності (від собівартості)", "value": 25.00, "category": "overhead", "currency": "UAH", "created_at": "2026-04-11T08:41:06.956828+00:00", "updated_at": "2026-04-11T08:41:06.956828+00:00", "variable_key": "margin_pct"}	\N	\N	2026-04-11 08:41:06.956828+00
5efd1090-83d5-462e-b288-b6eaa044295a	\N	system	INSERT	price_presets	f1000000-0000-0000-0000-000000000015	\N	{"id": "f1000000-0000-0000-0000-000000000015", "name": "ПДВ", "unit": "%", "notes": "Якщо виставляємо рахунок з ПДВ", "value": 20.00, "category": "overhead", "currency": "UAH", "created_at": "2026-04-11T08:41:06.956828+00:00", "updated_at": "2026-04-11T08:41:06.956828+00:00", "variable_key": "vat_pct"}	\N	\N	2026-04-11 08:41:06.956828+00
9e3c0267-42d6-44c7-994c-b5fcf2af48eb	\N	system	INSERT	inquiries	0937434c-08cc-44db-a885-3df85211b031	\N	{"id": "0937434c-08cc-44db-a885-3df85211b031", "name": "Oleksandr", "email": null, "phone": "+380670000001", "status": "new", "channel": "web_form", "message": "вуву", "created_at": "2026-04-13T07:56:46.537491+00:00", "source_page": "chat", "service_type": "Інше", "configuration": null, "chat_session_id": null}	\N	\N	2026-04-13 07:56:46.537491+00
29eac297-355e-4da5-aea0-b5059a93d687	\N	system	INSERT	inquiries	37729cba-34fe-4926-8f4d-85f3d7a4f41f	\N	{"id": "37729cba-34fe-4926-8f4d-85f3d7a4f41f", "name": "Oleksandr", "email": null, "phone": "+380670000001", "status": "new", "channel": "web_form", "message": "Доров\\r\\n\\r\\n[Контекст чату]\\r\\nКлієнт: Що ти думаєш за сиуацію в світі?\\r\\n---\\r\\nКлієнт: Що ти думаєш за сиуацію в світі?\\r\\n---\\r\\nАсистент: На жаль, я не можу коментувати ситуацію в світі, оскільки моя спеціалізація полягає в наданні інформації про продукцію та послуги нашої майстерні. Якщо у вас є питання щодо наших виробів чи послуг, я з радістю на них відповім! 👉 [Залишити заявку](/contact)", "created_at": "2026-04-15T14:22:22.163973+00:00", "source_page": "chat", "service_type": "Інше", "configuration": null, "chat_session_id": null}	\N	\N	2026-04-15 14:22:22.163973+00
da2ec041-5ef2-49da-a738-d58d02813656	\N	system	INSERT	inquiries	7eda9305-8fd5-4f42-91c5-a36d7026d20e	\N	{"id": "7eda9305-8fd5-4f42-91c5-a36d7026d20e", "name": "OLEKSANDR TATARYN", "email": "user2@example.com", "phone": "+380670000006", "status": "new", "channel": "web_form", "message": "ауауауауа", "created_at": "2026-04-17T08:47:02.800655+00:00", "source_page": "/en/contact", "service_type": "Двері", "configuration": null, "chat_session_id": null}	\N	\N	2026-04-17 08:47:02.800655+00
39284fa5-83fb-4b77-aa65-257cc6bb8e87	\N	system	INSERT	inquiries	95f8fe9c-5e4a-497d-83d3-33e1cc3dc689	\N	{"id": "95f8fe9c-5e4a-497d-83d3-33e1cc3dc689", "name": "OLEKSANDR TATARYN", "email": "user2@example.com", "phone": "+380670000006", "status": "new", "channel": "web_form", "message": "ауауауауа", "created_at": "2026-04-17T08:47:04.369206+00:00", "source_page": "/en/contact", "service_type": "Двері", "configuration": null, "chat_session_id": null}	\N	\N	2026-04-17 08:47:04.369206+00
ffdbd2f9-b268-4c94-b702-1b7ff6454534	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000001	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "channel": "ai_chat", "message": "Потрібні вхідні дубові двері з теплим порогом та можливістю вставки скла.", "contact_id": null, "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/products/vkhidni-dveri-z-duba-premium", "service_type": "Двері", "configuration": {"width_m": 0.9, "height_m": 2.1, "quantity": 1, "has_glass": true, "product_type": "door"}}	{"id": "30000000-0000-4000-8000-000000000001", "name": "Ігор Шевчук", "email": "igor@example.com", "phone": "+380670000002", "status": "new", "channel": "ai_chat", "message": "Потрібні вхідні дубові двері з теплим порогом та можливістю вставки скла.", "contact_id": "3e8fae6c-f95c-4e07-8a14-4556e894ef8a", "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/products/vkhidni-dveri-z-duba-premium", "service_type": "Двері", "configuration": {"width_m": 0.9, "height_m": 2.1, "quantity": 1, "has_glass": true, "product_type": "door"}}	\N	\N	2026-04-20 20:30:12.076521+00
177cb915-bc14-47cf-89ee-826dff331456	\N	system	UPDATE	inquiries	b891c38f-4333-493e-b566-7cced08bca88	{"id": "b891c38f-4333-493e-b566-7cced08bca88", "name": "OLEKSANDR TATARYN", "email": "user2@example.com", "phone": "+380670000001", "status": "won", "channel": "web_form", "message": "ff", "contact_id": null, "created_at": "2026-03-16T10:47:40.492695+00:00", "source_page": "/", "service_type": "Двері", "configuration": null}	{"id": "b891c38f-4333-493e-b566-7cced08bca88", "name": "OLEKSANDR TATARYN", "email": "user2@example.com", "phone": "+380670000001", "status": "won", "channel": "web_form", "message": "ff", "contact_id": "9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a", "created_at": "2026-03-16T10:47:40.492695+00:00", "source_page": "/", "service_type": "Двері", "configuration": null}	\N	\N	2026-04-20 20:30:12.076521+00
8e9d3c8d-7e2e-419c-a664-6b8896619b6c	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000003	{"id": "30000000-0000-4000-8000-000000000003", "name": "Віктор Паламарчук", "email": "viktor@example.com", "phone": "+380670000005", "status": "contacted", "channel": "web_form", "message": "Потрібен розрахунок двох ПВХ-вікон для тераси з монтажем на 3 поверсі.", "contact_id": null, "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/services/vikna-pvh", "service_type": "Вікна", "configuration": {"floors": 3, "width_m": 1.8, "height_m": 1.5, "quantity": 2, "product_type": "window"}}	{"id": "30000000-0000-4000-8000-000000000003", "name": "Віктор Паламарчук", "email": "viktor@example.com", "phone": "+380670000005", "status": "contacted", "channel": "web_form", "message": "Потрібен розрахунок двох ПВХ-вікон для тераси з монтажем на 3 поверсі.", "contact_id": "ffa1915c-198d-421c-8cde-a99d893d8c49", "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/services/vikna-pvh", "service_type": "Вікна", "configuration": {"floors": 3, "width_m": 1.8, "height_m": 1.5, "quantity": 2, "product_type": "window"}}	\N	\N	2026-04-20 20:30:12.076521+00
a8eea28d-7874-49ea-bf28-c9630c81cdb5	\N	system	UPDATE	inquiries	30000000-0000-4000-8000-000000000002	{"id": "30000000-0000-4000-8000-000000000002", "name": "Анна Коваль", "email": "anna@example.com", "phone": "+380670000003", "status": "new", "channel": "phone", "message": "Цікавить кухня з ясеня та окрема шафа в спальню.", "contact_id": null, "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/services/mebli-na-zamovlennia", "service_type": "Меблі", "configuration": {"area_m2": 7.2, "quantity": 8, "has_paint": true, "product_type": "furniture"}}	{"id": "30000000-0000-4000-8000-000000000002", "name": "Анна Коваль", "email": "anna@example.com", "phone": "+380670000003", "status": "new", "channel": "phone", "message": "Цікавить кухня з ясеня та окрема шафа в спальню.", "contact_id": "502848fe-02a6-4805-9ced-1796ea43879a", "created_at": "2026-03-19T11:02:02.868+00:00", "source_page": "/services/mebli-na-zamovlennia", "service_type": "Меблі", "configuration": {"area_m2": 7.2, "quantity": 8, "has_paint": true, "product_type": "furniture"}}	\N	\N	2026-04-20 20:30:12.076521+00
b27ef1be-2cf6-47e7-abc8-c894697f7fde	\N	system	UPDATE	inquiries	95f8fe9c-5e4a-497d-83d3-33e1cc3dc689	{"id": "95f8fe9c-5e4a-497d-83d3-33e1cc3dc689", "name": "OLEKSANDR TATARYN", "email": "user2@example.com", "phone": "+380670000006", "status": "new", "channel": "web_form", "message": "ауауауауа", "contact_id": null, "created_at": "2026-04-17T08:47:04.369206+00:00", "source_page": "/en/contact", "service_type": "Двері", "configuration": null}	{"id": "95f8fe9c-5e4a-497d-83d3-33e1cc3dc689", "name": "OLEKSANDR TATARYN", "email": "user2@example.com", "phone": "+380670000006", "status": "new", "channel": "web_form", "message": "ауауауауа", "contact_id": "9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a", "created_at": "2026-04-17T08:47:04.369206+00:00", "source_page": "/en/contact", "service_type": "Двері", "configuration": null}	\N	\N	2026-04-20 20:30:12.076521+00
4ce597c7-ea26-401a-9a50-b6b1ea1bf950	\N	system	UPDATE	inquiries	7eda9305-8fd5-4f42-91c5-a36d7026d20e	{"id": "7eda9305-8fd5-4f42-91c5-a36d7026d20e", "name": "OLEKSANDR TATARYN", "email": "user2@example.com", "phone": "+380670000006", "status": "new", "channel": "web_form", "message": "ауауауауа", "contact_id": null, "created_at": "2026-04-17T08:47:02.800655+00:00", "source_page": "/en/contact", "service_type": "Двері", "configuration": null}	{"id": "7eda9305-8fd5-4f42-91c5-a36d7026d20e", "name": "OLEKSANDR TATARYN", "email": "user2@example.com", "phone": "+380670000006", "status": "new", "channel": "web_form", "message": "ауауауауа", "contact_id": "9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a", "created_at": "2026-04-17T08:47:02.800655+00:00", "source_page": "/en/contact", "service_type": "Двері", "configuration": null}	\N	\N	2026-04-20 20:30:12.076521+00
cd9afc75-1274-44e9-a94e-69dc52a108a2	\N	system	UPDATE	inquiries	5b461752-6987-4d00-a8b0-48484272ace7	{"id": "5b461752-6987-4d00-a8b0-48484272ace7", "name": "Олександр", "email": "user2@example.com", "phone": "+380670000001", "status": "new", "channel": "web_form", "message": "Hello! Whatsap?", "contact_id": null, "created_at": "2026-04-11T08:24:29.423525+00:00", "source_page": "/en/contact", "service_type": "Інше", "configuration": null}	{"id": "5b461752-6987-4d00-a8b0-48484272ace7", "name": "Олександр", "email": "user2@example.com", "phone": "+380670000001", "status": "new", "channel": "web_form", "message": "Hello! Whatsap?", "contact_id": "9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a", "created_at": "2026-04-11T08:24:29.423525+00:00", "source_page": "/en/contact", "service_type": "Інше", "configuration": null}	\N	\N	2026-04-20 20:30:12.076521+00
92e1fd35-2b5f-4f73-a158-1bf1e6a57d7d	\N	system	UPDATE	inquiries	e25be60f-32ca-4cdf-a0b1-389c469b3669	{"id": "e25be60f-32ca-4cdf-a0b1-389c469b3669", "name": "fr", "email": "user2@example.com", "phone": null, "status": "quoted", "channel": "web_form", "message": null, "contact_id": null, "created_at": "2026-03-25T11:03:16.574185+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": {"selections": {"size": "800x2000", "wood": "pine", "finish": "natural_oil", "hardware": "black"}, "product_slug": "вхідні-двері-з-масиву-дуба-premium", "product_title": "Вхідні двері з масиву дуба Premium", "product_category": "doors", "saved_configuration_id": "65c84a02-2e9e-4e91-9f63-96e5ab053e29"}}	{"id": "e25be60f-32ca-4cdf-a0b1-389c469b3669", "name": "fr", "email": "user2@example.com", "phone": null, "status": "quoted", "channel": "web_form", "message": null, "contact_id": "9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a", "created_at": "2026-03-25T11:03:16.574185+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": {"selections": {"size": "800x2000", "wood": "pine", "finish": "natural_oil", "hardware": "black"}, "product_slug": "вхідні-двері-з-масиву-дуба-premium", "product_title": "Вхідні двері з масиву дуба Premium", "product_category": "doors", "saved_configuration_id": "65c84a02-2e9e-4e91-9f63-96e5ab053e29"}}	\N	\N	2026-04-20 20:30:12.076521+00
22ab6f91-5dcb-48c1-877f-3f604cd60eba	\N	system	UPDATE	inquiries	8b078e0b-c984-453d-a018-e6b9db4878cd	{"id": "8b078e0b-c984-453d-a018-e6b9db4878cd", "name": "Oleksandr", "email": "user2@example.com", "phone": "not_provided", "status": "done", "channel": "web_form", "message": "Користувач Oleksandr (user2@example.com) запросив видалення акаунта.", "contact_id": null, "created_at": "2026-03-02T12:25:51.533779+00:00", "source_page": "/profile", "service_type": "account_deletion_request", "configuration": null}	{"id": "8b078e0b-c984-453d-a018-e6b9db4878cd", "name": "Oleksandr", "email": "user2@example.com", "phone": "not_provided", "status": "done", "channel": "web_form", "message": "Користувач Oleksandr (user2@example.com) запросив видалення акаунта.", "contact_id": "9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a", "created_at": "2026-03-02T12:25:51.533779+00:00", "source_page": "/profile", "service_type": "account_deletion_request", "configuration": null}	\N	\N	2026-04-20 20:30:12.076521+00
96912488-8a21-467f-a3ea-cadf050cbd12	\N	system	UPDATE	inquiries	15a1e8fa-1eb2-411d-9004-89b25950b496	{"id": "15a1e8fa-1eb2-411d-9004-89b25950b496", "name": "OLEKSANDR TATARYN", "email": "user2@example.com", "phone": "+380670000001", "status": "archived", "channel": "web_form", "message": "rtuiolñ.,mbgvyuiolmnbvcdftyuiolm vcdtyuiol,mnbvcdft7ygcftygbjiokmp`lm mkihv6fcfy7ygbvjiokm,l`ñ..´+`´.,lponjuv gyc ftfc vg", "contact_id": null, "created_at": "2026-02-28T13:50:11.728839+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": null}	{"id": "15a1e8fa-1eb2-411d-9004-89b25950b496", "name": "OLEKSANDR TATARYN", "email": "user2@example.com", "phone": "+380670000001", "status": "archived", "channel": "web_form", "message": "rtuiolñ.,mbgvyuiolmnbvcdftyuiolm vcdtyuiol,mnbvcdft7ygcftygbjiokmp`lm mkihv6fcfy7ygbvjiokm,l`ñ..´+`´.,lponjuv gyc ftfc vg", "contact_id": "9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a", "created_at": "2026-02-28T13:50:11.728839+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": null}	\N	\N	2026-04-20 20:30:12.076521+00
a5623e7b-3940-4c10-b580-344f0c49272b	\N	system	UPDATE	inquiries	5fddbe96-6c58-4d0e-93a2-eb55e0f2029b	{"id": "5fddbe96-6c58-4d0e-93a2-eb55e0f2029b", "name": "Максим", "email": "user2@example.com", "phone": "+380670000001", "status": "in_progress", "channel": "web_form", "message": "fefe", "contact_id": null, "created_at": "2026-02-27T09:57:06.05306+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": null}	{"id": "5fddbe96-6c58-4d0e-93a2-eb55e0f2029b", "name": "Максим", "email": "user2@example.com", "phone": "+380670000001", "status": "in_progress", "channel": "web_form", "message": "fefe", "contact_id": "9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a", "created_at": "2026-02-27T09:57:06.05306+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": null}	\N	\N	2026-04-20 20:30:12.076521+00
cbf740b1-5350-4c19-a20b-b0f66c9321a6	\N	system	UPDATE	inquiries	c3fa1561-bc6a-4295-b245-693cb58f2879	{"id": "c3fa1561-bc6a-4295-b245-693cb58f2879", "name": "Максим", "email": "user2@example.com", "phone": "+380670000001", "status": "in_progress", "channel": "web_form", "message": "fefe", "contact_id": null, "created_at": "2026-02-27T09:57:04.660815+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": null}	{"id": "c3fa1561-bc6a-4295-b245-693cb58f2879", "name": "Максим", "email": "user2@example.com", "phone": "+380670000001", "status": "in_progress", "channel": "web_form", "message": "fefe", "contact_id": "9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a", "created_at": "2026-02-27T09:57:04.660815+00:00", "source_page": "/contact", "service_type": "Двері", "configuration": null}	\N	\N	2026-04-20 20:30:12.076521+00
bd8eb690-55ff-43b4-9845-e940ad8283cc	\N	system	UPDATE	inquiries	c9876585-696f-4680-8fec-0444788dac57	{"id": "c9876585-696f-4680-8fec-0444788dac57", "name": "OLEKSANDR TATARYN", "email": "user1@example.com", "phone": "+380670000001", "status": "in_progress", "channel": "web_form", "message": "мукму вииіуеиваим уікиівам укиуіиапчви иеукі м", "contact_id": null, "created_at": "2026-02-27T12:15:30.49538+00:00", "source_page": "/contact", "service_type": "Реставрація", "configuration": null}	{"id": "c9876585-696f-4680-8fec-0444788dac57", "name": "OLEKSANDR TATARYN", "email": "user1@example.com", "phone": "+380670000001", "status": "in_progress", "channel": "web_form", "message": "мукму вииіуеиваим уікиівам укиуіиапчви иеукі м", "contact_id": "9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a", "created_at": "2026-02-27T12:15:30.49538+00:00", "source_page": "/contact", "service_type": "Реставрація", "configuration": null}	\N	\N	2026-04-20 20:30:12.076521+00
699303d0-e91b-45bd-960b-555324aa2a95	\N	system	UPDATE	inquiries	0937434c-08cc-44db-a885-3df85211b031	{"id": "0937434c-08cc-44db-a885-3df85211b031", "name": "Oleksandr", "email": null, "phone": "+380670000001", "status": "new", "channel": "web_form", "message": "вуву", "contact_id": null, "created_at": "2026-04-13T07:56:46.537491+00:00", "source_page": "chat", "service_type": "Інше", "configuration": null}	{"id": "0937434c-08cc-44db-a885-3df85211b031", "name": "Oleksandr", "email": null, "phone": "+380670000001", "status": "new", "channel": "web_form", "message": "вуву", "contact_id": "9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a", "created_at": "2026-04-13T07:56:46.537491+00:00", "source_page": "chat", "service_type": "Інше", "configuration": null}	\N	\N	2026-04-20 20:30:12.076521+00
40845c53-cecc-4c57-9578-504f6b706fca	\N	system	UPDATE	inquiries	37729cba-34fe-4926-8f4d-85f3d7a4f41f	{"id": "37729cba-34fe-4926-8f4d-85f3d7a4f41f", "name": "Oleksandr", "email": null, "phone": "+380670000001", "status": "new", "channel": "web_form", "message": "Доров\\r\\n\\r\\n[Контекст чату]\\r\\nКлієнт: Що ти думаєш за сиуацію в світі?\\r\\n---\\r\\nКлієнт: Що ти думаєш за сиуацію в світі?\\r\\n---\\r\\nАсистент: На жаль, я не можу коментувати ситуацію в світі, оскільки моя спеціалізація полягає в наданні інформації про продукцію та послуги нашої майстерні. Якщо у вас є питання щодо наших виробів чи послуг, я з радістю на них відповім! 👉 [Залишити заявку](/contact)", "contact_id": null, "created_at": "2026-04-15T14:22:22.163973+00:00", "source_page": "chat", "service_type": "Інше", "configuration": null}	{"id": "37729cba-34fe-4926-8f4d-85f3d7a4f41f", "name": "Oleksandr", "email": null, "phone": "+380670000001", "status": "new", "channel": "web_form", "message": "Доров\\r\\n\\r\\n[Контекст чату]\\r\\nКлієнт: Що ти думаєш за сиуацію в світі?\\r\\n---\\r\\nКлієнт: Що ти думаєш за сиуацію в світі?\\r\\n---\\r\\nАсистент: На жаль, я не можу коментувати ситуацію в світі, оскільки моя спеціалізація полягає в наданні інформації про продукцію та послуги нашої майстерні. Якщо у вас є питання щодо наших виробів чи послуг, я з радістю на них відповім! 👉 [Залишити заявку](/contact)", "contact_id": "9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a", "created_at": "2026-04-15T14:22:22.163973+00:00", "source_page": "chat", "service_type": "Інше", "configuration": null}	\N	\N	2026-04-20 20:30:12.076521+00
0f94dcdc-7c9e-4239-893f-974f30ea10de	\N	system	UPDATE	inquiries	05430004-ebf1-4a70-b36b-915c69d756ff	{"id": "05430004-ebf1-4a70-b36b-915c69d756ff", "name": "OLEKSANDR TATARYN", "email": "user1@example.com", "phone": "+380670000004", "status": "lost", "channel": "web_form", "message": "акаквуау", "contact_id": null, "created_at": "2026-03-18T08:12:00.335352+00:00", "source_page": "/", "service_type": "Двері", "configuration": null}	{"id": "05430004-ebf1-4a70-b36b-915c69d756ff", "name": "OLEKSANDR TATARYN", "email": "user1@example.com", "phone": "+380670000004", "status": "lost", "channel": "web_form", "message": "акаквуау", "contact_id": "4dfc1d9f-6920-493d-84bf-b2e75383f03e", "created_at": "2026-03-18T08:12:00.335352+00:00", "source_page": "/", "service_type": "Двері", "configuration": null}	\N	\N	2026-04-20 20:58:49.430937+00
ae99d52f-3d2b-4f87-b97e-d07d5d94949a	197bbb2c-8ee8-40bf-94c0-6309f0afae43	admin	INSERT	services	15e53b0b-b747-490d-8bfe-224968338b79	\N	{"id": "15e53b0b-b747-490d-8bfe-224968338b79", "icon": null, "slug": "dekoratyvni-kolodyazi", "title": "Декоративні колодязі", "gallery": [], "tagline": "Стильний акцент для подвір’я з індивідуальним характером", "category": "production", "features": [{"title": "Індивідуальний дизайн", "description": "Створюємо декоративні колодязі за вашими побажаннями з урахуванням стилю будинку та ландшафту."}], "title_en": null, "is_active": false, "seo_title": "Декоративні колодязі для вашого подвір'я", "price_from": null, "price_unit": "грн", "sort_order": 0, "tagline_en": null, "cover_image": "https://gwgbwjvenoezifzpuafw.supabase.co/storage/v1/object/public/service-images/services/1776965242914-aj0xy8b36jt.webp", "description": "Декоративні колодязі — це стильний елемент благоустрою, який додає затишку та завершеності прибудинковій території. Ми виготовляємо декоративні колодязі під індивідуальні розміри та дизайн, з урахуванням стилю будинку, саду або тераси.\\r\\n\\r\\nМожливі варіанти виконання: класичні дерев’яні колодязі, сучасні мінімалістичні моделі, декоративні колодязі з дахом, з імітацією журавля, з клумбою або декоративним відром. Конструкції можуть використовуватись як декоративна накладка на справжній колодязь, як клумба або як окремий дизайнерський елемент.\\r\\n\\r\\nМи використовуємо якісну деревину, вологостійкі покриття та надійну фурнітуру, що забезпечує довговічність виробу навіть при зовнішньому використанні. Можливе фарбування у будь-який колір, брашування, штучне старіння або сучасне гладке покриття.", "features_en": [], "is_featured": false, "seo_title_en": null, "process_steps": [{"step": 1, "title": "Консультація", "description": "Обговорюємо ваші побажання, стиль та місце встановлення декоративного колодязя."}], "description_en": null, "seo_description": "Стильні декоративні колодязі для саду та подвір'я. Індивідуальні розміри, якісні матеріали, різноманітні дизайни. Замовляйте у нас!", "duration_days_to": null, "process_steps_en": [], "short_description": "Декоративні колодязі для саду та подвір’я — естетичний елемент ландшафтного дизайну. Виготовляємо під замовлення з дерева та комбінованих матеріалів у класичному або сучасному стилі.", "duration_days_from": null, "seo_description_en": null, "short_description_en": null}	\N	\N	2026-04-23 17:28:42.161794+00
5969c16b-48cd-47cf-9ac8-ae7e1118182b	197bbb2c-8ee8-40bf-94c0-6309f0afae43	admin	UPDATE	services	15e53b0b-b747-490d-8bfe-224968338b79	\N	{"is_featured": true}	\N	\N	2026-04-23 17:29:25.322019+00
718e66b4-2297-4290-aebc-f2116ed92714	197bbb2c-8ee8-40bf-94c0-6309f0afae43	admin	UPDATE	services	15e53b0b-b747-490d-8bfe-224968338b79	\N	{"id": "15e53b0b-b747-490d-8bfe-224968338b79", "icon": null, "slug": "dekoratyvni-kolodyazi", "title": "Декоративні колодязі", "gallery": [], "tagline": "Стильний акцент для подвір’я з індивідуальним характером", "category": "production", "features": [{"title": "Індивідуальний дизайн", "description": "Створюємо декоративні колодязі за вашими побажаннями з урахуванням стилю будинку та ландшафту."}], "title_en": null, "is_active": true, "seo_title": "Декоративні колодязі для вашого подвір'я", "price_from": null, "price_unit": "грн", "sort_order": 0, "tagline_en": null, "cover_image": "https://gwgbwjvenoezifzpuafw.supabase.co/storage/v1/object/public/service-images/services/1776965242914-aj0xy8b36jt.webp", "description": "Декоративні колодязі — це стильний елемент благоустрою, який додає затишку та завершеності прибудинковій території. Ми виготовляємо декоративні колодязі під індивідуальні розміри та дизайн, з урахуванням стилю будинку, саду або тераси.\\r\\n\\r\\nМожливі варіанти виконання: класичні дерев’яні колодязі, сучасні мінімалістичні моделі, декоративні колодязі з дахом, з імітацією журавля, з клумбою або декоративним відром. Конструкції можуть використовуватись як декоративна накладка на справжній колодязь, як клумба або як окремий дизайнерський елемент.\\r\\n\\r\\nМи використовуємо якісну деревину, вологостійкі покриття та надійну фурнітуру, що забезпечує довговічність виробу навіть при зовнішньому використанні. Можливе фарбування у будь-який колір, брашування, штучне старіння або сучасне гладке покриття.", "features_en": [], "is_featured": true, "seo_title_en": null, "process_steps": [{"step": 1, "title": "Консультація", "description": "Обговорюємо ваші побажання, стиль та місце встановлення декоративного колодязя."}], "description_en": null, "seo_description": "Стильні декоративні колодязі для саду та подвір'я. Індивідуальні розміри, якісні матеріали, різноманітні дизайни. Замовляйте у нас!", "duration_days_to": null, "process_steps_en": [], "short_description": "Декоративні колодязі для саду та подвір’я — естетичний елемент ландшафтного дизайну. Виготовляємо під замовлення з дерева та комбінованих матеріалів у класичному або сучасному стилі.", "duration_days_from": null, "seo_description_en": null, "short_description_en": null}	\N	\N	2026-04-23 17:29:55.118114+00
1c68acb1-4aa5-49a7-babb-3de8584ab1ce	197bbb2c-8ee8-40bf-94c0-6309f0afae43	admin	UPDATE	services	15e53b0b-b747-490d-8bfe-224968338b79	\N	{"id": "15e53b0b-b747-490d-8bfe-224968338b79", "icon": null, "slug": "dekoratyvni-kolodyazi", "title": "Декоративні колодязі", "gallery": [], "tagline": "Стильний акцент для подвір’я з індивідуальним характером", "category": "production", "features": [{"title": "Індивідуальний дизайн", "description": "Створюємо декоративні колодязі за вашими побажаннями з урахуванням стилю будинку та ландшафту."}], "title_en": "Decorative wells", "is_active": false, "seo_title": "Декоративні колодязі для вашого подвір'я", "price_from": null, "price_unit": "грн", "sort_order": 0, "tagline_en": "A stylish accent for the yard with a unique character", "cover_image": "https://gwgbwjvenoezifzpuafw.supabase.co/storage/v1/object/public/service-images/services/1776965242914-aj0xy8b36jt.webp", "description": "Декоративні колодязі — це стильний елемент благоустрою, який додає затишку та завершеності прибудинковій території. Ми виготовляємо декоративні колодязі під індивідуальні розміри та дизайн, з урахуванням стилю будинку, саду або тераси.\\r\\n\\r\\nМожливі варіанти виконання: класичні дерев’яні колодязі, сучасні мінімалістичні моделі, декоративні колодязі з дахом, з імітацією журавля, з клумбою або декоративним відром. Конструкції можуть використовуватись як декоративна накладка на справжній колодязь, як клумба або як окремий дизайнерський елемент.\\r\\n\\r\\nМи використовуємо якісну деревину, вологостійкі покриття та надійну фурнітуру, що забезпечує довговічність виробу навіть при зовнішньому використанні. Можливе фарбування у будь-який колір, брашування, штучне старіння або сучасне гладке покриття.", "features_en": [], "is_featured": true, "seo_title_en": "Decorative wells for your yard", "process_steps": [{"step": 1, "title": "Консультація", "description": "Обговорюємо ваші побажання, стиль та місце встановлення декоративного колодязя."}], "description_en": "Decorative wells are a stylish element of landscaping that adds coziness and completeness to the yard area. We manufacture decorative wells to individual sizes and designs, taking into account the style of the house, garden, or terrace.\\r\\n\\r\\nPossible execution options include: classic wooden wells, modern minimalist models, decorative wells with a roof, with a crane imitation, with a flower bed, or a decorative bucket. The structures can be used as a decorative overlay on a real well, as a flower bed, or as a separate design element.\\r\\n\\r\\nWe use high-quality wood, moisture-resistant coatings, and reliable hardware, ensuring the durability of the product even with outdoor use. Painting in any color, brushing, artificial aging, or modern smooth coating is possible.", "seo_description": "Стильні декоративні колодязі для саду та подвір'я. Індивідуальні розміри, якісні матеріали, різноманітні дизайни. Замовляйте у нас!", "duration_days_to": null, "process_steps_en": [], "short_description": "Декоративні колодязі для саду та подвір’я — естетичний елемент ландшафтного дизайну. Виготовляємо під замовлення з дерева та комбінованих матеріалів у класичному або сучасному стилі.", "duration_days_from": null, "seo_description_en": "Stylish decorative wells for the garden and yard. Custom sizes, quality materials, various designs. Order from us!", "short_description_en": "Decorative wells for gardens and yards are an aesthetic element of landscape design. We manufacture them to order from wood and combined materials in classic or modern style."}	\N	\N	2026-04-23 17:30:09.030705+00
bee483bb-ef9d-490d-a7bb-a035812c7431	197bbb2c-8ee8-40bf-94c0-6309f0afae43	admin	UPDATE	services	15e53b0b-b747-490d-8bfe-224968338b79	\N	{"id": "15e53b0b-b747-490d-8bfe-224968338b79", "icon": null, "slug": "dekoratyvni-kolodyazi", "title": "Декоративні колодязі", "gallery": [], "tagline": "Стильний акцент для подвір’я з індивідуальним характером", "category": "production", "features": [{"title": "Індивідуальний дизайн", "description": "Створюємо декоративні колодязі за вашими побажаннями з урахуванням стилю будинку та ландшафту."}], "title_en": "Decorative wells", "is_active": true, "seo_title": "Декоративні колодязі для вашого подвір'я", "price_from": null, "price_unit": "грн", "sort_order": 0, "tagline_en": "A stylish accent for the yard with a unique character", "cover_image": "https://gwgbwjvenoezifzpuafw.supabase.co/storage/v1/object/public/service-images/services/1776965242914-aj0xy8b36jt.webp", "description": "Декоративні колодязі — це стильний елемент благоустрою, який додає затишку та завершеності прибудинковій території. Ми виготовляємо декоративні колодязі під індивідуальні розміри та дизайн, з урахуванням стилю будинку, саду або тераси.\\r\\n\\r\\nМожливі варіанти виконання: класичні дерев’яні колодязі, сучасні мінімалістичні моделі, декоративні колодязі з дахом, з імітацією журавля, з клумбою або декоративним відром. Конструкції можуть використовуватись як декоративна накладка на справжній колодязь, як клумба або як окремий дизайнерський елемент.\\r\\n\\r\\nМи використовуємо якісну деревину, вологостійкі покриття та надійну фурнітуру, що забезпечує довговічність виробу навіть при зовнішньому використанні. Можливе фарбування у будь-який колір, брашування, штучне старіння або сучасне гладке покриття.", "features_en": [], "is_featured": true, "seo_title_en": "Decorative wells for your yard", "process_steps": [{"step": 1, "title": "Консультація", "description": "Обговорюємо ваші побажання, стиль та місце встановлення декоративного колодязя."}], "description_en": "Decorative wells are a stylish element of landscaping that adds coziness and completeness to the yard area. We manufacture decorative wells to individual sizes and designs, taking into account the style of the house, garden, or terrace.\\r\\n\\r\\nPossible execution options include: classic wooden wells, modern minimalist models, decorative wells with a roof, with a crane imitation, with a flower bed, or a decorative bucket. The structures can be used as a decorative overlay on a real well, as a flower bed, or as a separate design element.\\r\\n\\r\\nWe use high-quality wood, moisture-resistant coatings, and reliable hardware, ensuring the durability of the product even with outdoor use. Painting in any color, brushing, artificial aging, or modern smooth coating is possible.", "seo_description": "Стильні декоративні колодязі для саду та подвір'я. Індивідуальні розміри, якісні матеріали, різноманітні дизайни. Замовляйте у нас!", "duration_days_to": null, "process_steps_en": [], "short_description": "Декоративні колодязі для саду та подвір’я — естетичний елемент ландшафтного дизайну. Виготовляємо під замовлення з дерева та комбінованих матеріалів у класичному або сучасному стилі.", "duration_days_from": null, "seo_description_en": "Stylish decorative wells for the garden and yard. Custom sizes, quality materials, various designs. Order from us!", "short_description_en": "Decorative wells for gardens and yards are an aesthetic element of landscape design. We manufacture them to order from wood and combined materials in classic or modern style."}	\N	\N	2026-04-23 17:30:40.100841+00
8fb4e0d8-3b85-418b-8d4f-7a5e13086498	197bbb2c-8ee8-40bf-94c0-6309f0afae43	admin	UPDATE	services	15e53b0b-b747-490d-8bfe-224968338b79	\N	{"is_active": false}	\N	\N	2026-04-23 17:30:55.349849+00
c4f82e0d-8de4-4f89-a91f-dc11205c74a7	197bbb2c-8ee8-40bf-94c0-6309f0afae43	admin	UPDATE	services	15e53b0b-b747-490d-8bfe-224968338b79	\N	{"is_active": true}	\N	\N	2026-04-23 17:30:58.249279+00
\.


--
-- Data for Name: blog_categories; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.blog_categories (id, slug, label_uk, label_en, sort_order, is_active, created_at, updated_at) FROM stdin;
26bdacc2-f728-417a-8888-55b8634b2679	cases	cases	\N	0	t	2026-04-20 20:58:49.430937+00	2026-04-26 10:15:50.414884+00
059ffdfa-e0d3-45d4-9c5d-35e4431cb08f	culture	culture	\N	0	t	2026-04-20 20:58:49.430937+00	2026-04-26 10:15:50.548256+00
e5ebad02-73c1-4488-92df-aa74ee5dacec	design	design	\N	0	t	2026-04-20 20:58:49.430937+00	2026-04-26 10:15:50.689413+00
4749e340-92a6-4f6e-a2cf-9b3080889abd	materials	materials	\N	0	t	2026-04-20 20:58:49.430937+00	2026-04-26 10:15:50.825873+00
b95c5c9c-fc75-40c4-8947-84ee012360b6	news	news	\N	0	t	2026-04-20 20:58:49.430937+00	2026-04-26 10:15:50.957811+00
8bc87005-8983-405f-a43b-3b124100bcdb	tips	tips	\N	0	t	2026-04-20 20:58:49.430937+00	2026-04-26 10:15:51.092705+00
d85b16e3-2973-40c1-be78-f51c23604f8d	Догляд	Догляд	\N	0	t	2026-04-20 20:58:49.430937+00	2026-04-26 10:15:51.218208+00
fdcbc625-a1e2-43c0-8d30-5e60bc4060b2	Матеріали	Матеріали	\N	0	t	2026-04-20 20:58:49.430937+00	2026-04-26 10:15:51.335571+00
\.


--
-- Data for Name: blog_posts; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.blog_posts (id, title, slug, excerpt, content, cover_image, category, tags, reading_time_min, is_published, published_at, seo_title, seo_description, created_at, updated_at, author_name, author_avatar, is_featured, views_count, likes_count, related_service_id, related_product_id, title_en, excerpt_en, content_en, seo_title_en, seo_description_en, author_name_en) FROM stdin;
50000000-0000-4000-8000-000000000002	5 правил догляду за дерев'яними меблями	five-rules-for-wood-furniture-care	Прості кроки, які продовжують термін служби меблів.	<p>Регулярний догляд продовжує життя меблів.</p>	https://images.unsplash.com/photo-1616486338812-3dadae4b4ace?auto=format&fit=crop&w=1400&q=80	Догляд	{меблі,догляд}	3	t	2026-01-15 10:00:00+00	5 правил догляду за меблями	Поради майстерні для щоденного догляду.	2026-02-28 11:01:44.484+00	2026-05-02 09:48:42.85265+00	Команда Світлиці	\N	f	22	0	\N	\N	5 Rules for Caring for Wooden Furniture	Simple steps that extend the lifespan of your furniture.	<p>Regular care prolongs the life of your furniture.</p>	5 Rules for Furniture Care	Workshop tips for daily maintenance.	\N
7d00d833-1a99-4056-8641-0ee4b65a2199	Теплий мінімалізм: як поєднати дерево і світлі фасади	teplyi-minimalizm-derevo-i-svitli-fasady	Розбираємо прийом, який допомагає зробити меблі сучасними, але не холодними.	<h1>Теплий мінімалізм працює тоді, коли фактура дерева не змагається з простотою геометрії, а підсилює її.</h1><p>У практиці це означає менше декоративних елементів, більше уваги до пропорцій, тонів та стику матеріалів.</p><p>Ясен і дуб у поєднанні зі світлими площинами створюють інтер'єр, який старіє повільно і не набридає.</p>	https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=1600&q=80	design	{}	1	t	2026-02-18 09:00:00+00	Теплий мінімалізм у меблях	Як поєднати дерево та світлі фасади у сучасному інтер'єрі.	2026-03-19 11:02:02.868+00	2026-05-02 09:48:48.007373+00	Команда Світлиці	\N	f	144	11	c9f1dc4c-9b72-4b96-ab93-c51d384f3653	\N	Warm Minimalism: How to Combine Wood and Light Facades	Exploring a technique that helps make furniture modern yet inviting.	<h1>Warm minimalism works when the texture of wood complements the simplicity of geometry rather than competing with it.</h1><p>In practice, this means fewer decorative elements and more focus on proportions, tones, and the junction of materials.</p><p>Ash and oak combined with light surfaces create an interior that ages gracefully and remains timeless.</p>	Warm Minimalism in Furniture	How to combine wood and light facades in a modern interior.	\N
c83690c1-72e5-46a9-bfa0-7fc312aeb7bd	Чому реставрація дерева інколи цінніша за заміну	chomu-restavratsiia-dereva-tsinnisha-za-zaminu	Розповідаємо, коли старі двері чи меблі мають сенс відновлювати, а не виготовляти заново.	<h1>Не кожен виріб варто списувати після перших втрат фінішу або деформацій.</h1><ol><li><p>Якщо основа жив<s>а, а пред</s>мет має історію, реставрація дозволяє зберегти характер речі та часто виявл<code>яється чесніши</code>м рі<a target="_blank" rel="noopener noreferrer nofollow" class="text-[var(--color-primary)] underline" href="акак">шенням, ніж повна заміна.</a></p></li><li><p><a target="_blank" rel="noopener noreferrer nofollow" class="text-[var(--color-primary)] underline" href="акак">Саме тому перед стартом ми зав</a>жди робимо діагностику і чесно кажемо, який шлях виправданий.чв</p></li></ol><h1>свавац</h1><ol><li><p><strong>цауца</strong></p></li></ol><p></p>	\N	culture	{реставрація,культура,дерево}	1	f	\N	Реставрація дерева: цінність відновлення	Дізнайтеся, чому реставрація старих меблів та дверей може бути кращим вибором, ніж їх заміна.	2026-03-19 11:02:02.868+00	2026-05-02 09:48:51.39209+00	Команда Світлиці	\N	f	105	10	a5a4eadb-e2fb-48a8-990f-add8820e8af5	\N	Why Wood Restoration is Sometimes More Valuable than Replacement	We explain when old doors or furniture are worth restoring rather than making anew.	<h1>Not every item should be discarded after the first signs of finish loss or deformation.</h1><ol><li><p>If the base is alive and the item has a history, restoration allows you to preserve its character and often proves to be a more honest solution than a complete replacement.</p></li><li><p><a target="_blank" rel="noopener noreferrer nofollow" class="text-[var(--color-primary)] underline" href="акак">That’s why before we start, we always conduct a diagnosis and honestly tell you which path is justified.</a></p></li></ol><h1>свавац</h1><ol><li><p><strong>цауца</strong></p></li></ol><p></p>	Wood Restoration: The Value of Renewal	Discover why restoring old furniture and doors can be a better choice than replacing them.	\N
bd6840cc-9c95-4478-ae93-d197c01e49cf	5 помилок у плануванні кухні на замовлення	5-pomylok-u-planuvanni-kukhni-na-zamovlennia	Що варто продумати до старту проєктування, щоб кухня працювала на щодень, а не лише на рендері.	<p>Найчастіші проблеми починаються не у виробництві, а на етапі планування сценаріїв користування кухнею.</p><p>Недостатньо просто визначити стиль. Важливо розуміти, як ви готуєте, що і де зберігаєте, чи потрібен високий пенал, острів або окрема зона техніки.</p><p>Гарна кухня починається з правильних запитань, а не з каталогу фасадів.</p>	https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1600&q=80	tips	{кухня,меблі,планування}	5	f	\N	5 помилок у плануванні кухні на замовлення	Поради, які допоможуть уникнути типових помилок при замовленні кухні.	2026-03-19 11:02:02.868+00	2026-05-02 09:48:53.686274+00	Марина С.	https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=800&q=80	t	211	24	c9f1dc4c-9b72-4b96-ab93-c51d384f3653	29b0aef4-1b15-41ed-a6ff-df4d6423103f	5 Mistakes in Custom Kitchen Planning	What to consider before starting the design process so that the kitchen functions well every day, not just in renderings.	<p>The most common problems arise not during production, but at the stage of planning kitchen usage scenarios.</p><p>It's not enough to just define a style. It's important to understand how you cook, what and where you store, whether you need a tall cabinet, an island, or a separate appliance zone.</p><p>A great kitchen starts with the right questions, not just a catalog of facades.</p>	5 Mistakes in Custom Kitchen Planning	Tips to help avoid common mistakes when ordering a kitchen.	\N
50f2f8f4-e5d9-484d-b878-fb9cc19c8d50	Кейс: дубові двері для приватного будинку	keis-dubovi-dveri-dlia-pryvatnoho-budynku	Що враховували у проєкті, де двері мали бути теплими, важкими та виразними зовні.	<p>У цьому кейсі ключовим було поєднати масивність, теплоізоляцію та зовнішню виразність дверного блоку.</p><p>Ми посилили конструкцію металевим каркасом, підібрали фурнітуру під вагу полотна та заклали запас під майбутню експлуатацію.</p><p>Візуально двері залишилися дуже стриманими, але саме в деталях читається рівень роботи.</p>	https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1600&q=80	cases	{кейс,двері,портфоліо}	3	t	2026-04-26 10:14:52.778932+00	Кейс дубових вхідних дверей	Короткий розбір реалізації вхідних дубових дверей для приватного будинку.	2026-03-19 11:02:02.868+00	2026-05-02 09:48:57.863381+00	Андрій К.	https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=800&q=80	f	109	9	384c556f-e7f5-4fad-98ad-ecbd64da7292	a37ec2e6-3d62-4aee-91a4-404e84d05bbb	Case Study: Oak Doors for a Private Home	What we considered in the project where the doors needed to be warm, heavy, and visually striking.	<p>In this case, the key was to combine massiveness, thermal insulation, and the visual expressiveness of the door unit.</p><p>We reinforced the structure with a metal frame, selected hardware to match the weight of the panel, and accounted for future use.</p><p>Visually, the doors remained very understated, but the level of craftsmanship is evident in the details.</p>	Case Study of Oak Entrance Doors	A brief analysis of the implementation of oak entrance doors for a private home.	\N
42263773-0a6d-4ab1-bd1f-7a33d881fecc	Декоративні колодязі в ландшафтному дизайні: ідеї, стилі та застосування	dekoratyvni-kolodyazi-v-landshaftnomu-dyzayni-ideyi-styli-ta-zastosuvannya	Декоративний колодязь — стильний елемент для саду або подвір’я. Розповідаємо, які бувають варіанти, з чого виготовляються та як правильно вписати їх у ландшафтний дизайн.	<p>Декоративні колодязі — це популярний елемент ландшафтного дизайну, який додає подвір’ю затишку, характеру та завершеності. Вони можуть виконувати як чисто декоративну функцію, так і бути практичним рішенням — наприклад, накривати справжній колодязь або використовуватися як клумба.</p><h2>Де використовують декоративні колодязі</h2><p>Найчастіше декоративні колодязі встановлюють:</p><ul><li><p>у приватних дворах</p></li><li><p>на дачних ділянках</p></li><li><p>у саду або біля тераси</p></li><li><p>біля альтанок</p></li><li><p>біля декоративних клумб</p></li><li><p>як центральний елемент подвір’я</p></li></ul><p>Такий елемент добре поєднується з дерев’яними парканами, кам’яними доріжками та зеленими насадженнями.</p><h2>Популярні стилі декоративних колодязів</h2><p>Існує кілька основних стилів виконання декоративних колодязів:</p><p><strong>Класичний стиль</strong><br>Традиційна форма з дахом, декоративним відром та дерев’яною конструкцією. Ідеально підходить для заміських будинків.</p><p><strong>Сучасний стиль</strong><br>Мінімалістичні форми, прямі лінії та стримані кольори. Добре вписується в сучасний ландшафт.</p><p><strong>Сільський стиль</strong><br>Штучно зістарене дерево, груба фактура та природні кольори. Створює атмосферу традиційного подвір’я.</p><p><strong>Комбінований стиль</strong><br>Поєднання дерева, металу та декоративних елементів для унікального вигляду.</p><h2>Функціональні можливості</h2><p>Декоративний колодязь може виконувати різні функції:</p><ul><li><p>накриття для справжнього колодязя</p></li><li><p>декоративна клумба</p></li><li><p>підставка для вазонів</p></li><li><p>садовий декор</p></li><li><p>маскування технічних елементів</p></li></ul><h2>Матеріали виготовлення</h2><p>Найчастіше декоративні колодязі виготовляють з:</p><ul><li><p>натурального дерева</p></li><li><p>МДФ для декоративних моделей</p></li><li><p>комбінованих матеріалів</p></li><li><p>дерева з металевими елементами</p></li></ul><p>Для зовнішнього використання конструкції обробляються спеціальними захисними покриттями від вологи та сонця.</p><h2>Як вибрати декоративний колодязь</h2><p>При виборі варто врахувати:</p><ul><li><p>розмір ділянки</p></li><li><p>стиль будинку</p></li><li><p>місце встановлення</p></li><li><p>функціональність</p></li><li><p>матеріали</p></li><li><p>колір</p></li></ul><p>Правильно підібраний декоративний колодязь стане акцентом території та гармонійно доповнить загальний дизайн подвір’я.</p>	https://gwgbwjvenoezifzpuafw.supabase.co/storage/v1/object/public/blog-images/blog/covers/1776972181906-dyviahgu4ko.webp	cases	{портфоліо}	2	t	2026-04-23 19:23:07.900805+00	Декоративні колодязі в ландшафтному дизайні	Декоративні колодязі — стильний елемент для вашого саду. Досліджуйте ідеї, стилі та застосування для ландшафтного дизайну.	2026-04-23 19:22:45.059848+00	2026-05-03 21:35:30.801646+00	Команда Світлиці	\N	t	11	1	15e53b0b-b747-490d-8bfe-224968338b79	\N	Decorative Wells in Landscape Design: Ideas, Styles, and Applications	A decorative well is a stylish element for your garden or yard. We share the various options, materials, and how to seamlessly integrate them into landscape design.	<p>Decorative wells are a popular element of landscape design that adds coziness, character, and completeness to your yard. They can serve purely decorative purposes or be practical solutions — for example, covering a real well or being used as a flower bed.</p><h2>Where Decorative Wells Are Used</h2><p>Decorative wells are most commonly installed:</p><ul><li><p>in private yards</p></li><li><p>on summer cottages</p></li><li><p>in gardens or near terraces</p></li><li><p>by gazebos</p></li><li><p>near decorative flower beds</p></li><li><p>as a central element of the yard</p></li></ul><p>This element pairs well with wooden fences, stone pathways, and green plantings.</p><h2>Popular Styles of Decorative Wells</h2><p>There are several main styles of decorative wells:</p><p><strong>Classic Style</strong><br>A traditional shape with a roof, decorative bucket, and wooden structure. Perfect for country houses.</p><p><strong>Modern Style</strong><br>Minimalist forms, straight lines, and subdued colors. Fits well into a contemporary landscape.</p><p><strong>Cottage Style</strong><br>Artificially aged wood, rough texture, and natural colors. Creates the atmosphere of a traditional yard.</p><p><strong>Combined Style</strong><br>A blend of wood, metal, and decorative elements for a unique look.</p><h2>Functional Possibilities</h2><p>A decorative well can serve various functions:</p><ul><li><p>covering a real well</p></li><li><p>decorative flower bed</p></li><li><p>plant stand</p></li><li><p>garden decor</p></li><li><p>masking technical elements</p></li></ul><h2>Materials Used</h2><p>Decorative wells are most often made from:</p><ul><li><p>natural wood</p></li><li><p>MDF for decorative models</p></li><li><p>composite materials</p></li><li><p>wood with metal elements</p></li></ul><p>For outdoor use, the structures are treated with special protective coatings against moisture and sunlight.</p><h2>How to Choose a Decorative Well</h2><p>When choosing, consider:</p><ul><li><p>the size of the area</p></li><li><p>the style of the house</p></li><li><p>the installation location</p></li><li><p>functionality</p></li><li><p>materials</p></li><li><p>color</p></li></ul><p>A well-chosen decorative well will become a focal point of the area and harmoniously complement the overall design of the yard.</p>	Decorative Wells in Landscape Design	Decorative wells are a stylish element for your garden. Explore ideas, styles, and applications for landscape design.	\N
ccf22c6f-50cd-4592-93f9-d1299b026fd4	Як вибрати деревину для вхідних дверей	yak-vybraty-derevynu-dlia-vkhidnykh-dverei	Порівнюємо дуб, ясен і сосну для різних задач, бюджетів та умов експлуатації.	<p>Матеріал дверей впливає не лише на зовнішній вигляд, а й на стабільність геометрії, вагу конструкції та довговічність фінішу.</p><p>Для вхідних дверей найчастіше радимо дуб: він добре працює при активному навантаженні, має виразну текстуру та дозволяє робити складні профілі.</p><p>Ясен виглядає легше в інтер'єрі, а сосна більше підходить для бюджетних або дачних сценаріїв.</p><ul><li>Дуб — для надійності та преміального вигляду.</li><li>Ясен — для легших сучасних рішень.</li><li>Сосна — для економного проєкту.</li></ul>	https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1600&q=80	materials	{двері,деревина,дуб}	1	t	2026-04-26 10:14:45.949647+00	Як вибрати деревину для вхідних дверей	Практичний гайд по вибору дуба, ясеня чи сосни для дверей на замовлення.	2026-03-19 11:02:02.868+00	2026-05-02 09:49:09.370012+00	Команда Світлиці	\N	t	189	16	384c556f-e7f5-4fad-98ad-ecbd64da7292	a37ec2e6-3d62-4aee-91a4-404e84d05bbb	How to Choose Wood for Entrance Doors	We compare oak, ash, and pine for different tasks, budgets, and usage conditions.	<p>The material of the doors affects not only the appearance but also the stability of geometry, the weight of the structure, and the durability of the finish.</p><p>For entrance doors, we most often recommend oak: it performs well under active load, has a distinctive texture, and allows for intricate profiles.</p><p>Ash looks lighter in the interior, while pine is more suitable for budget or cottage scenarios.</p><ul><li>Oak — for reliability and a premium look.</li><li>Ash — for lighter modern solutions.</li><li>Pine — for an economical project.</li></ul>	How to Choose Wood for Entrance Doors	A practical guide to selecting oak, ash, or pine for custom doors.	\N
4869911c-3626-4a02-baae-13fabd6bf573	У майстерні запрацювала нова зона фінішного покриття	nova-zona-finishnoho-pokryttia-v-maisterni	Пояснюємо, як це скорочує час між шліфуванням, фарбуванням і фінальною перевіркою.	<p>Ми оновили внутрішню організацію цеху, щоб пришвидшити фінішні роботи без втрати якості.</p><p>Окрема зона дає стабільніший результат по лакуванню, чистіший контроль між етапами та менше ризиків повторної доробки.</p><p>Для клієнта це означає більш прогнозований графік і кращий фініш поверхні.</p>	https://images.unsplash.com/photo-1452457750107-c7d7f65d8a3f?auto=format&fit=crop&w=1600&q=80	news	{майстерня,новини,виробництво}	2	f	\N	Нова зона фінішного покриття в майстерні	Що змінилося у виробництві та як це впливає на якість готових виробів.	2026-03-19 11:02:02.868+00	2026-05-02 09:49:11.451896+00	Команда Світлиці	\N	f	71	5	a5a4eadb-e2fb-48a8-990f-add8820e8af5	\N	A New Finishing Area Has Opened in the Workshop	We explain how this reduces the time between sanding, painting, and final inspection.	<p>We have updated the internal organization of the workshop to speed up the finishing processes without compromising quality.</p><p>A separate area provides more consistent results in lacquering, cleaner control between stages, and reduced risks of rework.</p><p>For the client, this means a more predictable schedule and a better surface finish.</p>	New Finishing Area in the Workshop	What has changed in production and how it affects the quality of finished products.	\N
\.


--
-- Data for Name: certificates; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.certificates (id, title, issuer, issued_year, description, image_url, sort_order, is_published, created_at, updated_at, title_en, description_en, issuer_en, seo_title, seo_description, seo_title_en, seo_description_en) FROM stdin;
8f28b2c9-0a93-4d82-b4d2-b411c5a41d3f	Сертифікат на столярні вироби з натурального дерева	Власне виробництво столярної майстерні	2020	Сертифікат підтверджує виготовлення виробів із натуральної деревини з дотриманням столярних технологій та стандартів якості.	https://images.prom.ua/6837328286_w640_h640_sertifikatsiya-sistemy-upravleniya.jpg	0	t	2026-04-10 10:38:40.036034+00	2026-05-02 09:49:57.73751+00	Certificate for Custom Wood Products	This certificate confirms the creation of products made from natural wood, adhering to woodworking technologies and quality standards.	In-house production of Svitlytsya Maystra	\N	\N	\N	\N
e1000000-0000-0000-0000-000000000001	Сертифікат майстра деревообробки	Асоціація деревообробників України	2016	Кваліфікаційний сертифікат столяра-майстра 5-го розряду.	https://gwgbwjvenoezifzpuafw.supabase.co/storage/v1/object/public/certificate-images/certificates/1777233138145-78r8hrczzx.jpg	1	t	2026-04-11 08:41:06.956828+00	2026-05-02 09:49:58.753667+00	Woodworking Master Certificate	Qualification certificate for a 5th grade carpenter-master.	Ukrainian Woodworkers Association	\N	\N	\N	\N
e1000000-0000-0000-0000-000000000002	ISO 9001 — Система управління якістю	Bureau Veritas	2021	Сертифікація виробничих процесів майстерні за міжнародним стандартом якості.	https://gwgbwjvenoezifzpuafw.supabase.co/storage/v1/object/public/certificate-images/certificates/1777233189875-0g7z5a5rzluu.png	2	t	2026-04-11 08:41:06.956828+00	2026-05-02 09:50:00.318806+00	ISO 9001 — Quality Management System	Certification of the workshop's production processes according to international quality standards.	Bureau Veritas	\N	\N	\N	\N
e1000000-0000-0000-0000-000000000003	Еко-деревина — сертифікат FSC	Forest Stewardship Council	2022	Підтверджує використання деревини з відповідально керованих лісів.	https://gwgbwjvenoezifzpuafw.supabase.co/storage/v1/object/public/certificate-images/certificates/1777233217564-dpiqp7fx7zh.jpg	3	t	2026-04-11 08:41:06.956828+00	2026-05-02 09:50:01.223018+00	Eco-Wood — FSC Certificate	Confirms the use of wood from responsibly managed forests.	Forest Stewardship Council	\N	\N	\N	\N
\.


--
-- Data for Name: client_invitations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.client_invitations (id, inquiry_id, email, status, invited_by, created_at, expires_at, accepted_at, token_hash) FROM stdin;
\.


--
-- Data for Name: company_info; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.company_info (id, name, tagline, description, founded_year, email, phone, phone_secondary, address, city, country, working_hours, logo_url, og_image_url, social_facebook, social_instagram, social_youtube, social_tiktok, updated_at) FROM stdin;
697a769d-5801-4eda-a392-98d29a704e25	Світлиця Майстра	Авторські двері, меблі та вікна з дерева і ПВХ	Майстерня, що працює на стику ремесла, функції та сучасної архітектури. Ми виготовляємо двері, меблі, вікна та беремося за реставрацію речей, які мають цінність.	2015	user3@example.com	+380 (67) 000-00-00	+380 (50) 000-00-00	вул. Сонячна, 22	Київ	Україна	Пн-Пт 9:00-18:00	\N	https://images.unsplash.com/photo-1452457750107-c7d7f65d8a3f?auto=format&fit=crop&w=1600&q=80	https://facebook.com/svitlytsya	https://instagram.com/svitlytsya	\N	\N	2026-03-19 11:02:02.868+00
1921dce8-1ec2-4450-abb1-748e86bab9c5	Світлиця Майстра	Дерево, що живе у вашому домі	Майстерня «Світлиця» — це ручне виробництво дверей, меблів і дерев'яних виробів на замовлення у Києві. Більше 10 років ми перетворюємо дерево на функціональне та красиве рішення для кожного простору.	2014	user3@example.com	+380 (67) 000-00-00	+380 (50) 000-00-00	вул. Деревообробна, 12	Київ	Україна	Пн–Пт: 09:00–18:00, Сб: 10:00–15:00	\N	\N	https://facebook.com/svitlytsya	https://instagram.com/svitlytsya	\N	\N	2026-04-11 08:41:06.956828+00
\.


--
-- Data for Name: contacts; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.contacts (id, name, phone, email, source, notes, linked_user_id, created_at, last_activity_at) FROM stdin;
9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a	Максим	+380670000001	user2@example.com	web_form	\N	\N	2026-02-27 09:57:04.660815+00	2026-03-18 08:12:00.335352+00
4dfc1d9f-6920-493d-84bf-b2e75383f03e	OLEKSANDR TATARYN	+380670000004	user1@example.com	web_form	Auto-created from inquiry 05430004-ebf1-4a70-b36b-915c69d756ff	\N	2026-04-20 20:58:49.430937+00	2026-04-20 20:58:49.430937+00
502848fe-02a6-4805-9ced-1796ea43879a	Анна Коваль	+380670000003	anna@example.com	phone	\N	\N	2026-03-19 11:02:02.868+00	2026-04-23 07:23:02.77+00
3e8fae6c-f95c-4e07-8a14-4556e894ef8a	Ігор Шевчук	+380670000002	igor@example.com	ai_chat	\N	\N	2026-03-19 11:02:02.868+00	2026-04-23 07:23:06.751+00
ffa1915c-198d-421c-8cde-a99d893d8c49	Віктор Паламарчук	+380670000005	viktor@example.com	web_form	\N	\N	2026-03-19 11:02:02.868+00	2026-04-27 10:37:04.901+00
\.


--
-- Data for Name: deal_messages; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.deal_messages (id, deal_id, sender_type, sender_id, channel, content, is_read, created_at) FROM stdin;
\.


--
-- Data for Name: deal_stage_history; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.deal_stage_history (id, deal_id, from_stage, to_stage, comment, created_by, created_at) FROM stdin;
d576760c-de93-4e95-bc4b-7da493db2968	241fc299-2678-44d2-81f3-cba097b3f3e5	lead	contacted	\N	\N	2026-04-13 10:55:55.878492+00
4372c578-8d83-48b2-933e-1cb91162c591	241fc299-2678-44d2-81f3-cba097b3f3e5	contacted	quoted	\N	\N	2026-04-13 10:55:58.151748+00
fe3ab178-43e0-4010-8152-b0bf30fdcfa9	241fc299-2678-44d2-81f3-cba097b3f3e5	quoted	lead	\N	\N	2026-04-13 10:56:02.879455+00
127c5826-6756-435d-b053-e912afcae789	241fc299-2678-44d2-81f3-cba097b3f3e5	lead	contacted	\N	\N	2026-04-23 07:23:02.701688+00
51e80038-78be-4870-9860-d495716b86c1	e330ad3e-a98c-4658-ac3a-95040fb68167	lead	quoted	\N	\N	2026-04-23 07:23:05.024193+00
a7cf79ef-0c19-43db-9b64-1665053723a6	e330ad3e-a98c-4658-ac3a-95040fb68167	quoted	lead	\N	\N	2026-04-23 07:23:06.691954+00
2b3309e2-20b8-41ce-86b4-3b5b4cf0aeb0	4724038d-d725-4f57-8983-d0ea73737f25	contacted	lead	\N	\N	2026-04-23 07:23:08.622363+00
9e44f571-aeeb-45ce-af53-b7e35c722ff8	4724038d-d725-4f57-8983-d0ea73737f25	lead	contacted	\N	\N	2026-04-27 06:56:36.282138+00
4ae80c73-b27d-45ae-a471-a9c95226494b	4724038d-d725-4f57-8983-d0ea73737f25	contacted	lead	\N	\N	2026-04-27 06:56:37.747937+00
1b5e286c-73af-481c-9ef4-3d10230d8a14	4724038d-d725-4f57-8983-d0ea73737f25	lead	contacted	\N	\N	2026-04-27 10:37:02.458086+00
9da4f126-a8be-4a71-8d2d-5e9627eb3b8a	4724038d-d725-4f57-8983-d0ea73737f25	contacted	quoted	\N	\N	2026-04-27 10:37:04.827684+00
\.


--
-- Data for Name: deals; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.deals (id, contact_id, title, service_type, stage, priority, value, expected_date, internal_notes, inquiry_id, order_id, created_at, updated_at) FROM stdin;
0539c41b-9e83-4ff3-a99d-684bd266d665	9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a	Двері	Двері	consulting	normal	\N	\N	fefe	5fddbe96-6c58-4d0e-93a2-eb55e0f2029b	\N	2026-02-27 09:57:06.05306+00	2026-02-27 09:57:06.05306+00
db4abf12-ebba-4b74-abbb-e40b41bd4c8c	9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a	Двері	Двері	consulting	normal	\N	\N	fefe	c3fa1561-bc6a-4295-b245-693cb58f2879	\N	2026-02-27 09:57:04.660815+00	2026-02-27 09:57:04.660815+00
e3262749-052b-4af9-9e4d-18b121b273da	502848fe-02a6-4805-9ced-1796ea43879a	SM-2026-002	\N	production	normal	\N	2026-04-24	Потрібно узгодити наповнення пенала та острів.	\N	ac18e3a4-eed6-418a-9059-dd8bb11acd57	2026-03-19 11:02:02.868+00	2026-04-06 13:28:11.975287+00
123bf3dd-1f45-416d-8bf9-5f650a67b103	3e8fae6c-f95c-4e07-8a14-4556e894ef8a	SM-2026-001	\N	completed	urgent	\N	2026-04-10	Клієнт просить тихий замок і матове скло.	\N	f9d2f554-e5b2-4d29-a728-abeb20896673	2026-03-19 11:02:02.868+00	2026-04-10 14:38:22.854869+00
a2538dbf-44c5-482d-ac38-ee2334e6809a	9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a	account_deletion_request	account_deletion_request	completed	normal	\N	\N	Користувач Oleksandr (user2@example.com) запросив видалення акаунта.	8b078e0b-c984-453d-a018-e6b9db4878cd	\N	2026-03-02 12:25:51.533779+00	2026-04-20 09:55:53.084017+00
5a351edb-691d-41c7-98ea-066fc241ca3f	9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a	Двері	Двері	quoted	normal	\N	\N	\N	e25be60f-32ca-4cdf-a0b1-389c469b3669	\N	2026-03-25 11:03:16.574185+00	2026-04-20 09:55:53.084017+00
74f238f2-9a4c-46a6-8d3f-478634cfbda1	9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a	Двері	Двері	completed	normal	\N	\N	ff	b891c38f-4333-493e-b566-7cced08bca88	\N	2026-03-16 10:47:40.492695+00	2026-04-20 09:55:53.084017+00
2b672043-03cd-4bbf-a92d-c87376aa756f	9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a	Двері	Двері	archived	normal	\N	\N	rtuiolñ.,mbgvyuiolmnbvcdftyuiolm vcdtyuiol,mnbvcdft7ygcftygbjiokmp`lm mkihv6fcfy7ygbvjiokm,l`ñ..´+`´.,lponjuv gyc ftfc vg	15a1e8fa-1eb2-411d-9004-89b25950b496	\N	2026-02-28 13:50:11.728839+00	2026-04-20 09:55:53.084017+00
9be682b2-d9f6-4e70-8147-18ad423e9ca5	9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a	Реставрація	Реставрація	consulting	normal	\N	\N	мукму вииіуеиваим уікиівам укиуіиапчви иеукі м	c9876585-696f-4680-8fec-0444788dac57	\N	2026-02-27 12:15:30.49538+00	2026-04-20 09:55:53.084017+00
055ba503-8b5c-450e-8853-1ce625e5e4b3	9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a	Двері	Двері	completed	normal	\N	\N	ff	b891c38f-4333-493e-b566-7cced08bca88	\N	2026-03-16 10:47:40.492695+00	2026-04-20 09:55:53.084017+00
077513b3-163c-4ef0-b0b7-db084940446f	9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a	Двері	Двері	archived	normal	\N	\N	rtuiolñ.,mbgvyuiolmnbvcdftyuiolm vcdtyuiol,mnbvcdft7ygcftygbjiokmp`lm mkihv6fcfy7ygbvjiokm,l`ñ..´+`´.,lponjuv gyc ftfc vg	15a1e8fa-1eb2-411d-9004-89b25950b496	\N	2026-02-28 13:50:11.728839+00	2026-04-20 09:55:53.084017+00
0a6266e3-05dd-4924-abd7-9e119d9dcd12	9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a	Реставрація	Реставрація	consulting	normal	\N	\N	мукму вииіуеиваим уікиівам укиуіиапчви иеукі м	c9876585-696f-4680-8fec-0444788dac57	\N	2026-02-27 12:15:30.49538+00	2026-04-20 09:55:53.084017+00
a488fb25-d7f4-4654-a612-dff14799137c	9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a	Двері	Двері	lost	normal	\N	\N	акаквуау	05430004-ebf1-4a70-b36b-915c69d756ff	\N	2026-03-18 08:12:00.335352+00	2026-04-20 09:55:53.084017+00
241fc299-2678-44d2-81f3-cba097b3f3e5	502848fe-02a6-4805-9ced-1796ea43879a	Меблі	Меблі	contacted	normal	\N	\N	Цікавить кухня з ясеня та окрема шафа в спальню.	30000000-0000-4000-8000-000000000002	\N	2026-03-19 11:02:02.868+00	2026-04-23 07:23:02.53302+00
e330ad3e-a98c-4658-ac3a-95040fb68167	3e8fae6c-f95c-4e07-8a14-4556e894ef8a	Двері	Двері	lead	normal	\N	\N	Потрібні вхідні дубові двері з теплим порогом та можливістю вставки скла.	30000000-0000-4000-8000-000000000001	\N	2026-03-19 11:02:02.868+00	2026-04-23 07:23:06.57549+00
4724038d-d725-4f57-8983-d0ea73737f25	ffa1915c-198d-421c-8cde-a99d893d8c49	Вікна	Вікна	quoted	normal	\N	\N	Потрібен розрахунок двох ПВХ-вікон для тераси з монтажем на 3 поверсі.	30000000-0000-4000-8000-000000000003	\N	2026-03-19 11:02:02.868+00	2026-04-27 10:37:04.518998+00
\.


--
-- Data for Name: faq_categories; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.faq_categories (id, slug, label_uk, label_en, sort_order, is_active, created_at, updated_at) FROM stdin;
90370801-1ae4-4b3c-8b84-4bf4c96eaca8	process	process	\N	1	t	2026-04-20 20:58:49.430937+00	2026-04-26 09:38:41.745157+00
4fdc6441-0236-4aea-9f8b-64cc25e7d67e	payment	payment	\N	2	t	2026-04-20 20:58:49.430937+00	2026-04-26 09:38:41.746055+00
60b66693-93a5-4af4-a0b8-6e5c92f6405a	delivery	delivery	\N	0	t	2026-04-20 20:58:49.430937+00	2026-04-26 09:38:41.750926+00
6fd7bdd3-379e-4386-8e68-5fb8bd680ead	general	general	\N	5	t	2026-04-20 20:58:49.430937+00	2026-04-26 09:38:41.754037+00
71afae2d-458e-4e97-b7b3-ebdc0a5d5d88	warranty	warranty	\N	6	t	2026-04-20 20:58:49.430937+00	2026-04-26 09:38:41.755612+00
31d52711-1b37-49b8-9dea-0f5cb834acec	materials	materials	\N	7	t	2026-04-20 20:58:49.430937+00	2026-04-26 09:38:41.762308+00
109d52af-9b71-4809-928f-9f4ce96225e0	production	production	\N	4	t	2026-04-20 20:58:49.430937+00	2026-04-26 09:38:41.766405+00
21a75e5f-fc0a-46f6-99a7-90c082be26b4	pricing	pricing	\N	8	t	2026-04-20 20:58:49.430937+00	2026-04-26 09:38:41.949332+00
5be600f6-e9b4-44dc-9de2-ce6b812164c0	restoration	restoration	\N	3	t	2026-04-20 20:58:49.430937+00	2026-04-26 09:38:41.962984+00
\.


--
-- Data for Name: faq_items; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.faq_items (id, question, answer, category, sort_order, is_published, created_at, updated_at, question_en, answer_en) FROM stdin;
7765f0f0-27bd-4412-8ec2-adef2e1b6e00	Чи можна замовити виріб за власним ескізом або дизайн-проєктом?	Так, ми працюємо з власними ескізами клієнта, дизайн-проєктами та технічними кресленнями. Якщо у вас є ідея, але немає готового проєкту — наш майстер допоможе її оформити під час безкоштовної консультації.	general	60	t	2026-04-04 20:00:45.792844+00	2026-05-02 09:49:24.694996+00	Can I order a product based on my own sketch or design project?	Yes, we work with clients' own sketches, design projects, and technical drawings. If you have an idea but no finished project, our master will help you develop it during a free consultation.
4d6622d6-6839-47e0-bb64-c09cfc369efd	З яких порід дерева ви виготовляєте вироби?	Ми працюємо переважно з дубом, ясенем, сосною та буком. Для окремих проєктів використовуємо горіх, вишню та екзотичні породи. Вибір матеріалу залежить від призначення виробу, бажаного стилю та бюджету.	production	10	t	2026-04-04 20:00:45.792844+00	2026-05-02 09:49:26.370599+00	What types of wood do you use for your products?	We primarily work with oak, ash, pine, and beech. For specific projects, we also use walnut, cherry, and exotic woods. The choice of material depends on the intended use of the product, the desired style, and the budget.
86742de6-d71f-4cef-9194-225ab3893269	Чи є у вас шоурум або можна приїхати подивитися на роботи?	У нас є майстерня в Слобідці Тернопільської області, де можна побачити зразки робіт та поспілкуватися з майстром особисто. Для візиту рекомендуємо попередньо домовитися про час телефоном або через форму на сайті.	general	70	t	2026-04-04 20:00:45.792844+00	2026-05-02 09:49:27.595211+00	Do you have a showroom or can I come to see your works?	We have a workshop in Slobidka, Ternopil region, where you can see samples of our work and talk to the craftsman in person. We recommend arranging a time for your visit in advance by phone or through the form on our website.
cc1aa172-3b8e-416f-b958-85b7d99fa19d	Скільки часу займає виготовлення замовлення?	Терміни виготовлення залежать від складності виробу. Прості вироби (наприклад, одне вікно або полиця) — від 2 до 4 тижнів. Складні проєкти (комплектна обстановка кімнати, нестандартні двері) — від 6 до 12 тижнів. Точний термін узгоджується при оформленні замовлення.	production	80	t	2026-04-04 20:00:45.792844+00	2026-05-02 09:49:29.215738+00	How long does it take to complete an order?	The production time depends on the complexity of the item. Simple products (for example, a single window or shelf) take from 2 to 4 weeks. Complex projects (a complete room setup, custom doors) take from 6 to 12 weeks. The exact timeline is agreed upon when placing the order.
99ead4b8-a2f3-4c83-9948-322c44bdd6a3	Чи використовуєте ви екологічно чисті матеріали та лаки?	Так, ми використовуємо лише сертифіковані оздоблювальні матеріали провідних європейських виробників — олії, воски та лаки на водній основі без токсичних розчинників. Деревина проходить природне висушування та обробку антисептиком.	production	130	t	2026-04-04 20:00:45.792844+00	2026-05-02 09:49:30.342157+00	Do you use eco-friendly materials and finishes?	Yes, we only use certified finishing materials from leading European manufacturers — oils, waxes, and water-based varnishes without toxic solvents. The wood undergoes natural drying and is treated with antiseptic.
bd2b7db6-d278-43da-988c-820f354516d3	Як розпочати співпрацю з майстернею?	Найпростіше — заповнити форму на сайті або зателефонувати нам. Після цього ми призначаємо безкоштовну консультацію, уточнюємо деталі проєкту, виміри та матеріали, і готуємо індивідуальний розрахунок вартості.	general	150	t	2026-04-04 20:00:45.792844+00	2026-05-02 09:49:31.507271+00	How to start working with the workshop?	The easiest way is to fill out the form on our website or give us a call. After that, we schedule a free consultation, clarify the project details, measurements, and materials, and prepare a personalized cost estimate.
59ce56a7-40ac-417d-985a-8e295a745684	Чи можна поєднати дерево з іншими матеріалами (металом, склом, каменем)?	Так, ми регулярно виконуємо комбіновані проєкти: двері з ковальськими вставками, меблі зі скляними фасадами, столи з кам'яними стільницями. Для таких виробів ми координуємо роботу з перевіреними партнерами.	production	170	t	2026-04-04 20:00:45.792844+00	2026-05-02 09:49:32.542454+00	Can wood be combined with other materials (metal, glass, stone)?	Yes, we regularly undertake combined projects: doors with wrought iron inserts, furniture with glass facades, tables with stone countertops. For such products, we coordinate work with trusted partners.
6199baf0-1165-4070-9519-0725818cc63c	Чи працюєте ви з юридичними особами та будівельними компаніями?	Так, ми співпрацюємо з дизайн-студіями, забудовниками та будівельними компаніями. Можемо надати всі необхідні документи для бухгалтерії та укласти договір на виконання робіт.	general	180	t	2026-04-04 20:00:45.792844+00	2026-05-02 09:49:33.631977+00	Do you work with legal entities and construction companies?	Yes, we collaborate with design studios, developers, and construction companies. We can provide all necessary documents for accounting and enter into a contract for the execution of work.
1cb4d4db-7fb6-4044-9cad-02353887b863	Що робити, якщо виріб пошкоджено під час доставки?	У разі пошкодження під час доставки необхідно зафіксувати це у присутності кур'єра, сфотографувати та повідомити нас у день отримання. Ми вирішимо питання ремонту або заміни за наш рахунок.	warranty	50	t	2026-04-04 20:00:45.792844+00	2026-05-02 09:49:36.082191+00	What should I do if the product is damaged during delivery?	In case of damage during delivery, it is necessary to document this in the presence of the courier, take photos, and inform us on the day of receipt. We will address the issue of repair or replacement at our expense.
5636a13c-1b65-4559-9ff9-3c59cf396b79	Яка схема оплати для великих замовлень?	Для великих проєктів ми працюємо за поетапною схемою: 50% передоплата при підписанні договору, 30% — після виготовлення та погодження виробу, 20% — після монтажу та здачі об'єкта. Умови можуть коригуватися індивідуально.	payment	90	t	2026-04-04 20:00:45.792844+00	2026-05-02 09:49:37.230738+00	What is the payment scheme for large orders?	For large projects, we operate on a phased payment scheme: 50% upfront upon signing the contract, 30% after the product is manufactured and approved, and 20% after installation and handover of the project. Terms can be adjusted individually.
c2bd3199-0976-42a6-a8b2-aa4df8f2629e	Яка гарантія на вироби майстерні?	На всі вироби ми надаємо гарантію 3 роки. Гарантія покриває виробничі дефекти, деформацію деревини та проблеми з фурнітурою. Природне розсихання та пошкодження через неналежний догляд у гарантійний випадок не входять.	warranty	30	t	2026-04-04 20:00:45.792844+00	2026-05-02 09:49:38.295639+00	What is the warranty on the workshop's products?	We provide a 3-year warranty on all products. The warranty covers manufacturing defects, wood deformation, and hardware issues. Natural drying and damage due to improper care are not included in the warranty.
c9652aef-30dd-41d4-9371-19c1fe65504b	Які способи оплати ви приймаєте?	Ми приймаєте оплату банківським переказом (на рахунок ФОП), готівкою при отриманні, а також онлайн-оплату карткою. Для юридичних осіб виставляємо рахунок-фактуру.	payment	40	t	2026-04-04 20:00:45.792844+00	2026-05-02 09:49:39.557442+00	What payment methods do you accept?	We accept payment via bank transfer (to the individual entrepreneur's account), cash upon receipt, and online payment by card. For legal entities, we issue an invoice.
e1f03820-c779-4bbb-ba43-d6a03870eb4c	Чи є у вас розстрочка або оплата частинами?	Для великих замовлень ми можемо погодити індивідуальний графік платежів без переплати. Партнерська розстрочка через банківські програми також доступна — уточніть при оформленні замовлення.	payment	110	t	2026-04-04 20:00:45.792844+00	2026-05-02 09:49:41.837502+00	Do you offer installment plans or partial payments?	For large orders, we can agree on an individual payment schedule without any extra fees. Partner installment plans through banking programs are also available — please inquire when placing your order.
f7cc4f6f-5f4b-4b2e-9a5d-7c1c21e385d5	Як упаковуються вироби для транспортування?	Усі вироби ретельно упаковуються у захисну плівку, поролон та дерев'яні рами. Для крихких або складних конструкцій виготовляємо індивідуальну тару. Страхування вантажу доступне за запитом.	delivery	140	t	2026-04-04 20:00:45.792844+00	2026-05-02 09:49:43.76803+00	How are the products packaged for transportation?	All products are carefully packaged in protective film, foam, and wooden frames. For fragile or complex constructions, we create custom packaging. Cargo insurance is available upon request.
2999ce05-2936-4e73-a7e6-3ac86251f06a	Чи займаєтеся ви реставрацією старих меблів та дверей?	Так, реставрація — один з наших напрямків. Ми відновлюємо антикварні меблі, старовинні двері та інші дерев'яні вироби: шліфування, заміна пошкоджених елементів, оновлення покриття. Оцінка стану й вартості реставрації — безкоштовно.	production	190	t	2026-04-04 20:00:45.792844+00	2026-05-02 09:49:44.914152+00	Do you restore old furniture and doors?	Yes, restoration is one of our specialties. We restore antique furniture, vintage doors, and other wooden items: sanding, replacing damaged elements, and updating finishes. Assessment of the condition and cost of restoration is free of charge.
3223b389-b8c5-4cfe-8195-8f6e98741baf	У які регіони України ви здійснюєте доставку?	Ми доставляємо вироби по всій Україні. Для виробів, що потребують монтажу, наш майстер виїжджає особисто. Дрібніші вироби відправляємо перевіреними транспортними компаніями з надійним пакуванням.	delivery	20	t	2026-04-04 20:00:45.792844+00	2026-05-02 09:49:53.372344+00	Which regions of Ukraine do you deliver to?	We deliver our products throughout Ukraine. For items that require assembly, our craftsman will come personally. Smaller items are shipped via trusted transport companies with reliable packaging.
2b7c82fb-f0fd-41dc-99c4-69b190d75ce5	Чи повертають кошти, якщо я відмовлюся від замовлення?	Після підписання договору та внесення передоплати скасування замовлення можливе лише до початку виробництва — у такому разі ми повертаємо передоплату за вирахуванням витрат на матеріали та проєктування. Після початку виготовлення повернення коштів не передбачено.	payment	160	t	2026-04-04 20:00:45.792844+00	2026-05-02 09:49:54.788796+00	Will I get a refund if I cancel my order?	After signing the contract and making the deposit, cancellation of the order is only possible before production begins — in this case, we will refund the deposit minus the costs for materials and design. Once production has started, refunds are not available.
d1000000-0000-0000-0000-000000000008	Як оформити замовлення?	Залиште заявку на сайті або зателефонуйте. Погоджуємо деталі, виїжджаємо на замір, підписуємо договір і отримуємо аванс 50%. Решту — після прийому роботи.	general	8	t	2026-04-11 08:41:06.956828+00	2026-05-02 09:49:56.176415+00	How to place an order?	Leave a request on the website or call us. We will agree on the details, come for measurements, sign the contract, and receive a 50% advance. The rest is due after the work is accepted.
d1000000-0000-0000-0000-000000000001	Скільки коштують двері на замовлення?	Ціна залежить від породи дерева, розмірів і складності конструкції. Прості міжкімнатні двері з ясена починаються від 8 500 грн, вхідні з дуба — від 18 000 грн. Точний розрахунок — після заміру.	pricing	1	t	2026-04-11 08:41:06.956828+00	2026-05-02 09:49:23.540265+00	How much do custom doors cost?	The price depends on the type of wood, dimensions, and complexity of the design. Simple interior doors made of ash start from 8,500 UAH, while entrance doors made of oak start from 18,000 UAH. A precise calculation will be provided after measuring.
d1000000-0000-0000-0000-000000000004	Яке дерево краще для дверей — дуб чи ясен?	Дуб міцніший і тяжчий, краще підходить для вхідних дверей і там, де важлива тривалість. Ясен легший і трохи гнучкіший — ідеальний для міжкімнатних. Обидва матеріали якісні, різниця — у характері та ціні.	materials	4	t	2026-04-11 08:41:06.956828+00	2026-05-02 09:49:47.483039+00	Which wood is better for doors — oak or ash?	Oak is stronger and heavier, making it more suitable for entrance doors and where durability is important. Ash is lighter and slightly more flexible — ideal for interior doors. Both materials are of high quality; the difference lies in their character and price.
d1000000-0000-0000-0000-000000000005	Чи надаєте гарантію?	Так. На усі вироби гарантія 24 місяці від дня монтажу. Гарантія покриває дефекти виробництва та матеріалів. Монтаж виконуємо власними майстрами — так контролюємо якість на всіх етапах.	warranty	5	t	2026-04-11 08:41:06.956828+00	2026-05-02 09:49:48.756708+00	Do you provide a warranty?	Yes. We offer a 24-month warranty on all products from the date of installation. The warranty covers defects in workmanship and materials. Our own craftsmen carry out the installation — this allows us to control quality at every stage.
d1000000-0000-0000-0000-000000000006	Чи можна замовити нестандартний розмір?	Так, це наша перевага. Ми не обмежені стандартами масового виробництва — виготовляємо під будь-який розмір прольоту, нестандартну висоту стелі або арковий отвір.	general	6	t	2026-04-11 08:41:06.956828+00	2026-05-02 09:49:49.766897+00	Can I order a custom size?	Yes, this is our advantage. We are not limited by mass production standards — we create for any span size, non-standard ceiling height, or arched opening.
d1000000-0000-0000-0000-000000000007	Чи займаєтесь реставрацією чужої роботи?	Так. Якщо виріб фізично можна відновити — беремось. Спершу оглядаємо і даємо чесну оцінку: іноді простіше замовити нові двері, ніж реставрувати пошкоджені. Це скажемо одразу.	restoration	7	t	2026-04-11 08:41:06.956828+00	2026-05-02 09:49:51.023307+00	Do you restore other people's work?	Yes. If the item can be physically restored, we will take it on. First, we assess it and provide an honest evaluation: sometimes it's easier to order new doors than to restore damaged ones. We'll let you know right away.
1ebdd502-0b8d-46cb-ad29-e8653827d4f0	Чим займається майстерня Svitlytsya?	Майстерня Svitlytsya — це сімейне виробництво дерев'яних виробів ручної роботи з 1998 року. Ми виготовляємо авторські двері, меблі та вікна з натурального дерева на замовлення. Кожен виріб проектується індивідуально під простір і побажання клієнта.	general	0	t	2026-04-04 20:00:45.792844+00	2026-05-02 09:49:52.384616+00	What does the Svitlytsya Maystra workshop do?	Svitlytsya Maystra is a family-owned workshop specializing in handcrafted wooden products since 1998. We create custom-designed doors, furniture, and windows from natural wood. Each piece is individually crafted to fit the space and meet the client's wishes.
d1000000-0000-0000-0000-000000000002	Як довго виготовляються вироби?	Терміни залежать від складності: двері — 10–25 робочих днів, меблі — 14–35 днів, вікна — 7–18 днів. Реставрація — від 3 днів. Точний термін погоджуємо під час замовлення.	process	2	t	2026-04-11 08:41:06.956828+00	2026-05-02 09:49:34.931622+00	How long does it take to create the products?	The timelines depend on the complexity: doors — 10–25 working days, furniture — 14–35 days, windows — 7–18 days. Restoration — from 3 days. We confirm the exact timeline during the order process.
98e7009c-12a2-4c06-aa0c-bb2a09ee36b6	Чи займаєтеся ви монтажем та встановленням виробів?	Так, ми пропонуємо повний цикл: виготовлення, доставка та монтаж. Встановлення дверей, вікон та великогабаритних меблів проводять наші майстри. Вартість монтажу розраховується окремо залежно від складності та відстані.	delivery	100	t	2026-04-04 20:00:45.792844+00	2026-05-02 09:49:40.66571+00	Do you handle the installation of your products?	Yes, we offer a complete cycle: manufacturing, delivery, and installation. Our craftsmen install doors, windows, and large furniture. The installation cost is calculated separately based on complexity and distance.
81d66a3e-fb51-421b-ab35-b68cb0a5510a	Чи надаєте ви послуги з обслуговування та ремонту після закінчення гарантії?	Так, після закінчення гарантійного терміну ми пропонуємо платне технічне обслуговування: підрегулювання фурнітури, оновлення покриття, ремонт пошкоджених елементів. Зверніться до нас — розрахуємо вартість робіт.	warranty	120	t	2026-04-04 20:00:45.792844+00	2026-05-02 09:49:42.884775+00	Do you provide maintenance and repair services after the warranty period?	Yes, after the warranty period, we offer paid maintenance services: adjusting hardware, updating finishes, and repairing damaged elements. Contact us — we will calculate the cost of the work.
d1000000-0000-0000-0000-000000000003	Чи виїжджаєте на замір?	Так, виїзд на замір безкоштовний у межах Києва та Київської області. Для інших регіонів — домовляємось окремо. Замір необхідний для точного виготовлення.	process	3	t	2026-04-11 08:41:06.956828+00	2026-05-02 09:49:46.21674+00	Do you provide measurement services?	Yes, we offer free measurement services within Kyiv and the Kyiv region. For other areas, we can arrange separately. Accurate measurements are essential for precise manufacturing.
\.


--
-- Data for Name: formula_components; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.formula_components (id, formula_id, type, label, preset_id, expression, condition, sort_order, created_at, updated_at, notes, is_discount) FROM stdin;
72000000-0000-4000-8000-000000000013	be5bbc75-7570-49fe-b715-69d52d6c8485	material	Склопакет	4717b8f3-1508-4ea9-9312-01d1705d5b75	width_m * height_m * quantity * 0.9 * preset_value	\N	0	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.988209+00	Умовна база для склопакета.	f
72000000-0000-4000-8000-000000000014	be5bbc75-7570-49fe-b715-69d52d6c8485	labor	Монтаж	b9a8194e-8fec-4de1-b6c2-a4e7f347ed8c	quantity * preset_value	\N	1	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.988209+00	Монтаж одного віконного блоку.	f
72000000-0000-4000-8000-000000000015	be5bbc75-7570-49fe-b715-69d52d6c8485	overhead	Логістика	7b7cfb5b-530a-4de0-83f2-535dab245270	20 * preset_value	\N	2	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.988209+00	Усереднений виїзд по місту та передмістю.	f
72000000-0000-4000-8000-000000000001	72e9e72d-9788-486a-840a-bd7d7f1377db	material	Дубова основа	99c5d22c-1aa7-489b-a961-facb07700a07	width_m * height_m * quantity * 1.15 * preset_value	\N	0	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.835205+00	Запас на обрізки та технологічний відхід.	f
72000000-0000-4000-8000-000000000002	72e9e72d-9788-486a-840a-bd7d7f1377db	consumable	Лакування	35007068-9034-4ffe-87cf-4fc69ff0f220	width_m * height_m * quantity * preset_value	\N	1	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.835205+00	Матовий лак у два шари.	f
72000000-0000-4000-8000-000000000003	72e9e72d-9788-486a-840a-bd7d7f1377db	material	Скління	4717b8f3-1508-4ea9-9312-01d1705d5b75	width_m * height_m * 0.22 * quantity * preset_value	has_glass == true	2	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.835205+00	Додається лише якщо клієнт обрав скління.	f
72000000-0000-4000-8000-000000000004	72e9e72d-9788-486a-840a-bd7d7f1377db	material	Фурнітура	baad56c7-803d-4870-b7cf-5aa456dc9df4	quantity * preset_value	\N	3	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.835205+00	Преміальний комплект ручки, замка та петель.	f
72000000-0000-4000-8000-000000000005	72e9e72d-9788-486a-840a-bd7d7f1377db	labor	Монтаж	559b246c-f11f-4f01-8532-14c9072587c5	quantity * preset_value	\N	4	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.835205+00	Встановлення одного дверного блоку.	f
72000000-0000-4000-8000-000000000006	72e9e72d-9788-486a-840a-bd7d7f1377db	overhead	Цехові витрати	64e9eed0-23e8-483f-9238-479eb1a65e42	quantity * 0.5 * preset_value	\N	5	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.835205+00	Базова частка виробничих накладних.	f
72000000-0000-4000-8000-000000000007	1d5eba06-637d-499f-ab11-9d7f90f1fa08	material	Ясеневі фасади	e008de1d-8c13-43d8-a5c7-9d2f67709735	area_m2 * 1.18 * preset_value	\N	0	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.910891+00	Фасади та видимі площини.	f
72000000-0000-4000-8000-000000000008	1d5eba06-637d-499f-ab11-9d7f90f1fa08	material	Корпуси МДФ	e4ed5026-7bc7-487b-a10b-d98fc7ef3ac3	area_m2 * 0.85 * preset_value	\N	1	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.910891+00	Корпусні елементи для базової комплектації.	f
72000000-0000-4000-8000-000000000009	1d5eba06-637d-499f-ab11-9d7f90f1fa08	consumable	Фарбування фасадів	03c90c18-38ca-4b37-8675-6fbc1d8d2379	area_m2 * preset_value	has_paint == true	2	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.910891+00	Додається лише для фарбованих фасадів.	f
72000000-0000-4000-8000-000000000010	1d5eba06-637d-499f-ab11-9d7f90f1fa08	material	Фурнітура	db977989-ed92-4ff6-b9e1-6f12dae5fd92	quantity * preset_value	\N	3	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.910891+00	Напрямні, завіси та базові механізми.	f
72000000-0000-4000-8000-000000000011	1d5eba06-637d-499f-ab11-9d7f90f1fa08	labor	Робота столяра	a56c5c63-3107-4411-a741-463f94daaada	area_m2 * 3.5 * preset_value	\N	4	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.910891+00	Орієнтовна трудомісткість по фасадах і складанню.	f
72000000-0000-4000-8000-000000000012	1d5eba06-637d-499f-ab11-9d7f90f1fa08	margin	Знижка на комплект	\N	quantity >= 8 ? 2500 : 0	quantity >= 8	5	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.910891+00	Невелика знижка для великої конфігурації.	t
72000000-0000-4000-8000-000000000016	be5bbc75-7570-49fe-b715-69d52d6c8485	overhead	Підйом на поверх	\N	(floors - 2) * 250 * quantity	floors > 2	3	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.988209+00	Додається для поверхів вище другого.	f
\.


--
-- Data for Name: inquiries; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.inquiries (id, name, phone, email, service_type, message, source_page, status, created_at, configuration, channel, contact_id) FROM stdin;
05430004-ebf1-4a70-b36b-915c69d756ff	OLEKSANDR TATARYN	+380670000004	user1@example.com	Двері	акаквуау	/	lost	2026-03-18 08:12:00.335352+00	\N	web_form	4dfc1d9f-6920-493d-84bf-b2e75383f03e
30000000-0000-4000-8000-000000000001	Ігор Шевчук	+380670000002	igor@example.com	Двері	Потрібні вхідні дубові двері з теплим порогом та можливістю вставки скла.	/products/vkhidni-dveri-z-duba-premium	new	2026-03-19 11:02:02.868+00	{"width_m": 0.9, "height_m": 2.1, "quantity": 1, "has_glass": true, "product_type": "door"}	ai_chat	3e8fae6c-f95c-4e07-8a14-4556e894ef8a
30000000-0000-4000-8000-000000000003	Віктор Паламарчук	+380670000005	viktor@example.com	Вікна	Потрібен розрахунок двох ПВХ-вікон для тераси з монтажем на 3 поверсі.	/services/vikna-pvh	contacted	2026-03-19 11:02:02.868+00	{"floors": 3, "width_m": 1.8, "height_m": 1.5, "quantity": 2, "product_type": "window"}	web_form	ffa1915c-198d-421c-8cde-a99d893d8c49
30000000-0000-4000-8000-000000000002	Анна Коваль	+380670000003	anna@example.com	Меблі	Цікавить кухня з ясеня та окрема шафа в спальню.	/services/mebli-na-zamovlennia	new	2026-03-19 11:02:02.868+00	{"area_m2": 7.2, "quantity": 8, "has_paint": true, "product_type": "furniture"}	phone	502848fe-02a6-4805-9ced-1796ea43879a
95f8fe9c-5e4a-497d-83d3-33e1cc3dc689	OLEKSANDR TATARYN	+380670000006	user2@example.com	Двері	ауауауауа	/en/contact	new	2026-04-17 08:47:04.369206+00	\N	web_form	9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a
7eda9305-8fd5-4f42-91c5-a36d7026d20e	OLEKSANDR TATARYN	+380670000006	user2@example.com	Двері	ауауауауа	/en/contact	new	2026-04-17 08:47:02.800655+00	\N	web_form	9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a
5b461752-6987-4d00-a8b0-48484272ace7	Олександр	+380670000001	user2@example.com	Інше	Hello! Whatsap?	/en/contact	new	2026-04-11 08:24:29.423525+00	\N	web_form	9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a
e25be60f-32ca-4cdf-a0b1-389c469b3669	fr	\N	user2@example.com	Двері	\N	/contact	quoted	2026-03-25 11:03:16.574185+00	{"selections": {"size": "800x2000", "wood": "pine", "finish": "natural_oil", "hardware": "black"}, "product_slug": "вхідні-двері-з-масиву-дуба-premium", "product_title": "Вхідні двері з масиву дуба Premium", "product_category": "doors", "saved_configuration_id": "65c84a02-2e9e-4e91-9f63-96e5ab053e29"}	web_form	9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a
8b078e0b-c984-453d-a018-e6b9db4878cd	Oleksandr	not_provided	user2@example.com	account_deletion_request	Користувач Oleksandr (user2@example.com) запросив видалення акаунта.	/profile	done	2026-03-02 12:25:51.533779+00	\N	web_form	9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a
b891c38f-4333-493e-b566-7cced08bca88	OLEKSANDR TATARYN	+380670000001	user2@example.com	Двері	ff	/	won	2026-03-16 10:47:40.492695+00	\N	web_form	9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a
15a1e8fa-1eb2-411d-9004-89b25950b496	OLEKSANDR TATARYN	+380670000001	user2@example.com	Двері	rtuiolñ.,mbgvyuiolmnbvcdftyuiolm vcdtyuiol,mnbvcdft7ygcftygbjiokmp`lm mkihv6fcfy7ygbvjiokm,l`ñ..´+`´.,lponjuv gyc ftfc vg	/contact	archived	2026-02-28 13:50:11.728839+00	\N	web_form	9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a
5fddbe96-6c58-4d0e-93a2-eb55e0f2029b	Максим	+380670000001	user2@example.com	Двері	fefe	/contact	in_progress	2026-02-27 09:57:06.05306+00	\N	web_form	9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a
0937434c-08cc-44db-a885-3df85211b031	Oleksandr	+380670000001	\N	Інше	вуву	chat	new	2026-04-13 07:56:46.537491+00	\N	web_form	9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a
c3fa1561-bc6a-4295-b245-693cb58f2879	Максим	+380670000001	user2@example.com	Двері	fefe	/contact	in_progress	2026-02-27 09:57:04.660815+00	\N	web_form	9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a
c9876585-696f-4680-8fec-0444788dac57	OLEKSANDR TATARYN	+380670000001	user1@example.com	Реставрація	мукму вииіуеиваим уікиівам укиуіиапчви иеукі м	/contact	in_progress	2026-02-27 12:15:30.49538+00	\N	web_form	9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a
37729cba-34fe-4926-8f4d-85f3d7a4f41f	Oleksandr	+380670000001	\N	Інше	Доров\r\n\r\n[Контекст чату]\r\nКлієнт: Що ти думаєш за сиуацію в світі?\r\n---\r\nКлієнт: Що ти думаєш за сиуацію в світі?\r\n---\r\nАсистент: На жаль, я не можу коментувати ситуацію в світі, оскільки моя спеціалізація полягає в наданні інформації про продукцію та послуги нашої майстерні. Якщо у вас є питання щодо наших виробів чи послуг, я з радістю на них відповім! 👉 [Залишити заявку](/contact)	chat	new	2026-04-15 14:22:22.163973+00	\N	web_form	9c7d3c56-e92f-40d4-9e6a-8b0a75dafb7a
\.


--
-- Data for Name: materials; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.materials (slug, label_uk, label_en, sort_order, is_active, created_at, updated_at) FROM stdin;
Ялиця	Ялиця	\N	0	t	2026-04-20 20:58:49.430937+00	2026-04-20 20:58:49.430937+00
ясен	ясен	\N	0	t	2026-04-20 20:58:49.430937+00	2026-04-20 20:58:49.430937+00
Метал	Метал	\N	0	t	2026-04-20 20:58:49.430937+00	2026-04-20 20:58:49.430937+00
дуб	дуб	\N	0	t	2026-04-20 20:58:49.430937+00	2026-04-20 20:58:49.430937+00
дерево	дерево	\N	0	t	2026-04-20 20:58:49.430937+00	2026-04-20 20:58:49.430937+00
Дуб	Дуб	\N	0	t	2026-04-20 20:58:49.430937+00	2026-04-20 20:58:49.430937+00
метал	метал	\N	0	t	2026-04-20 20:58:49.430937+00	2026-04-20 20:58:49.430937+00
алюміній	алюміній	\N	0	t	2026-04-20 20:58:49.430937+00	2026-04-20 20:58:49.430937+00
Ясен	Ясен	\N	0	t	2026-04-20 20:58:49.430937+00	2026-04-20 20:58:49.430937+00
сосна	сосна	\N	0	t	2026-04-20 20:58:49.430937+00	2026-04-20 20:58:49.430937+00
ПВХ	ПВХ	PVC	0	t	2026-04-20 20:58:49.430937+00	2026-04-20 20:58:49.430937+00
МДФ	МДФ	MDF	0	t	2026-04-20 20:58:49.430937+00	2026-04-20 20:58:49.430937+00
Сосна	Сосна	Pine	0	t	2026-04-20 20:58:49.430937+00	2026-04-20 20:58:49.430937+00
скло	скло	glass	0	t	2026-04-20 20:58:49.430937+00	2026-04-20 20:58:49.430937+00
\.


--
-- Data for Name: newsletter_subscribers; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.newsletter_subscribers (id, email, name, status, source, subscribed_at, unsubscribed_at) FROM stdin;
a49bbf06-500b-48af-b2be-22df8e805612	user2@example.com	\N	active	website	2026-04-04 21:32:51.475848+00	\N
a35c1222-fb2d-4dd9-85d1-9df6993e06fd	user4@example.com	\N	active	website	2026-04-10 15:18:03.967+00	\N
\.


--
-- Data for Name: order_messages; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.order_messages (id, order_id, sender_type, sender_id, content, attachment_url, is_read, created_at) FROM stdin;
82000000-0000-4000-8000-000000000001	f9d2f554-e5b2-4d29-a728-abeb20896673	admin	\N	Креслення погоджено, запускаємо двері у виробництво.	\N	t	2026-03-19 11:02:02.868+00
82000000-0000-4000-8000-000000000002	f9d2f554-e5b2-4d29-a728-abeb20896673	client	\N	Підтверджую матове скло й темний фініш.	\N	t	2026-03-19 11:02:02.868+00
82000000-0000-4000-8000-000000000003	ac18e3a4-eed6-418a-9059-dd8bb11acd57	admin	\N	Підготували перший варіант планування кухні та шафи, чекаємо на коментарі.	\N	f	2026-03-19 11:02:02.868+00
\.


--
-- Data for Name: order_status_history; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.order_status_history (id, order_id, from_status, to_status, comment, is_visible_to_client, created_by, created_at) FROM stdin;
83000000-0000-4000-8000-000000000001	f9d2f554-e5b2-4d29-a728-abeb20896673	\N	new	Замовлення створено з заявки.	t	\N	2026-03-19 11:02:02.868+00
83000000-0000-4000-8000-000000000002	f9d2f554-e5b2-4d29-a728-abeb20896673	new	consulting	Погоджуємо матеріал, скління та фурнітуру.	t	\N	2026-03-19 11:02:02.868+00
83000000-0000-4000-8000-000000000003	f9d2f554-e5b2-4d29-a728-abeb20896673	consulting	production	Запущено в цех після затвердження креслень.	t	\N	2026-03-19 11:02:02.868+00
83000000-0000-4000-8000-000000000004	ac18e3a4-eed6-418a-9059-dd8bb11acd57	\N	new	Отримали запит від клієнта.	t	\N	2026-03-19 11:02:02.868+00
83000000-0000-4000-8000-000000000005	ac18e3a4-eed6-418a-9059-dd8bb11acd57	new	design	Готуємо планування кухні та схему наповнення.	t	\N	2026-03-19 11:02:02.868+00
0187f3c2-932e-4d85-a7c7-61bbf052b8ed	f9d2f554-e5b2-4d29-a728-abeb20896673	production	completed	\N	t	\N	2026-03-24 09:42:43.695005+00
fe222c5c-c1dd-47e2-b71d-9d1cc96e5a8d	ac18e3a4-eed6-418a-9059-dd8bb11acd57	design	completed	\N	t	\N	2026-03-24 09:42:48.711952+00
42ff9f7e-910f-4f51-b317-f5b7e9d75137	ac18e3a4-eed6-418a-9059-dd8bb11acd57	completed	production	\N	t	\N	2026-04-06 13:28:11.975287+00
d7b913bb-37e0-432c-bb99-cdd48ff63ec9	f9d2f554-e5b2-4d29-a728-abeb20896673	completed	new	\N	t	\N	2026-04-10 14:38:12.884517+00
10536f77-081e-451b-ac81-8cca935726aa	f9d2f554-e5b2-4d29-a728-abeb20896673	new	consulting	\N	t	\N	2026-04-10 14:38:13.584515+00
57fb794a-83af-4401-83c3-139ea3af0ca6	f9d2f554-e5b2-4d29-a728-abeb20896673	consulting	design	\N	t	\N	2026-04-10 14:38:14.161121+00
1103b0bc-1b2d-4c46-bb30-605d4dd505f1	f9d2f554-e5b2-4d29-a728-abeb20896673	design	approved	\N	t	\N	2026-04-10 14:38:15.53416+00
e5e63954-542b-4c7e-8cef-2fbda481b1f9	f9d2f554-e5b2-4d29-a728-abeb20896673	approved	production	\N	t	\N	2026-04-10 14:38:17.744113+00
70757f01-8dee-40ee-bbc6-0887c91179cf	f9d2f554-e5b2-4d29-a728-abeb20896673	production	ready	\N	t	\N	2026-04-10 14:38:19.782017+00
c349e99c-1ca9-4aa4-b136-230a87135001	f9d2f554-e5b2-4d29-a728-abeb20896673	ready	installation	\N	t	\N	2026-04-10 14:38:21.349324+00
291802f5-b5c1-4ae4-b2c7-f0abad4ddeb5	f9d2f554-e5b2-4d29-a728-abeb20896673	installation	completed	\N	t	\N	2026-04-10 14:38:22.854869+00
\.


--
-- Data for Name: orders; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.orders (id, order_number, inquiry_id, user_id, status, expected_date, actual_date, internal_notes, priority, created_at, updated_at, product_id) FROM stdin;
ac18e3a4-eed6-418a-9059-dd8bb11acd57	SM-2026-002	30000000-0000-4000-8000-000000000002	\N	production	2026-04-24	\N	Потрібно узгодити наповнення пенала та острів.	normal	2026-03-19 11:02:02.868+00	2026-04-06 13:28:11.975287+00	29b0aef4-1b15-41ed-a6ff-df4d6423103f
f9d2f554-e5b2-4d29-a728-abeb20896673	SM-2026-001	30000000-0000-4000-8000-000000000001	\N	completed	2026-04-10	\N	Клієнт просить тихий замок і матове скло.	urgent	2026-03-19 11:02:02.868+00	2026-04-10 14:38:22.854869+00	a37ec2e6-3d62-4aee-91a4-404e84d05bbb
\.


--
-- Data for Name: price_formulas; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.price_formulas (id, name, product_type, description, is_active, created_at, updated_at, user_inputs) FROM stdin;
72e9e72d-9788-486a-840a-bd7d7f1377db	door_entry_oak_v1	door	Базова формула для вхідних дубових дверей з опціональним склінням.	t	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.532949+00	[{"key": "width_m", "max": 1.5, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 0.9}, {"key": "height_m", "max": 2.8, "min": 1.8, "type": "number", "unit": "м", "label": "Висота", "default_value": 2.1}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "has_glass", "type": "boolean", "unit": "bool", "label": "Є скло", "default_value": 0}]
1d5eba06-637d-499f-ab11-9d7f90f1fa08	kitchen_furniture_ash_v1	furniture	Формула для кухонь та корпусних меблів на базі ясеня й МДФ.	t	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.618841+00	[{"key": "area_m2", "max": 50, "min": 1, "type": "number", "unit": "м2", "label": "Площа фасадів", "default_value": 6}, {"key": "quantity", "max": 50, "min": 1, "type": "number", "unit": "шт", "label": "Кількість модулів", "default_value": 6}, {"key": "has_paint", "type": "boolean", "unit": "bool", "label": "Потрібне фарбування", "default_value": 1}]
71000000-0000-4000-8000-000000000001	door_interior_oak	door	Базова формула дверей	t	2026-02-28 11:01:44.484+00	2026-02-28 11:01:45.61537+00	[]
be5bbc75-7570-49fe-b715-69d52d6c8485	window_pvc_install_v1	window	Формула розрахунку ПВХ-вікон з монтажем та логістикою.	t	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.694547+00	[{"key": "width_m", "max": 4, "min": 0.5, "type": "number", "unit": "м", "label": "Ширина", "default_value": 1.6}, {"key": "height_m", "max": 3, "min": 0.5, "type": "number", "unit": "м", "label": "Висота", "default_value": 1.4}, {"key": "quantity", "max": 20, "min": 1, "type": "number", "unit": "шт", "label": "Кількість", "default_value": 1}, {"key": "floors", "max": 25, "min": 1, "type": "number", "unit": "пов.", "label": "Поверх", "default_value": 1}]
\.


--
-- Data for Name: price_presets; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.price_presets (id, name, category, unit, value, currency, notes, created_at, updated_at, variable_key) FROM stdin;
70000000-0000-4000-8000-000000000001	oak_sheet_per_m2	material	м²	850.00	UAH	Дубовий листовий матеріал	2026-02-28 11:01:44.484+00	2026-03-18 15:26:34.64699+00	oak_sheet_per_m2
99c5d22c-1aa7-489b-a961-facb07700a07	Дуб (дошка)	material	м2	1200.00	UAH	Ціна за м2 дубової дошки	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.18573+00	oak_board
e008de1d-8c13-43d8-a5c7-9d2f67709735	Ясен (дошка)	material	м2	900.00	UAH	Ціна за м2 ясеневої дошки	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.18573+00	ash_board
e84cc067-ad39-43ee-af8a-e2ad7ead1a33	Сосна (дошка)	material	м2	450.00	UAH	Ціна за м2 соснової дошки	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.18573+00	pine_board
e4ed5026-7bc7-487b-a10b-d98fc7ef3ac3	МДФ 16 мм	material	м2	280.00	UAH	Лист МДФ 16 мм	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.18573+00	mdf_16
af8e144e-e3dc-4433-91a1-a00229013ade	Фанера 18 мм	material	м2	320.00	UAH	Фанера 18 мм	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.18573+00	plywood_18
35007068-9034-4ffe-87cf-4fc69ff0f220	Лак матовий	consumable	м2	85.00	UAH	Лакування у 2 шари	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.18573+00	varnish_matte
03c90c18-38ca-4b37-8675-6fbc1d8d2379	Фарба біла	consumable	м2	120.00	UAH	Акрилова фарба	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.18573+00	paint_white
db977989-ed92-4ff6-b9e1-6f12dae5fd92	Фурнітура стандарт	material	комплект	1800.00	UAH	Петлі, ручка, замок	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.18573+00	hardware_std
baad56c7-803d-4870-b7cf-5aa456dc9df4	Фурнітура преміум	material	комплект	4500.00	UAH	Преміальний комплект фурнітури	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.18573+00	hardware_premium
4717b8f3-1508-4ea9-9312-01d1705d5b75	Скло матове 4 мм	material	м2	650.00	UAH	Матовe скло 4 мм	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.18573+00	glass_frosted
559b246c-f11f-4f01-8532-14c9072587c5	Монтаж дверей	labor	шт	1500.00	UAH	Встановлення одного дверного блоку	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.18573+00	install_door
b9a8194e-8fec-4de1-b6c2-a4e7f347ed8c	Монтаж вікна	labor	шт	2200.00	UAH	Встановлення одного вікна	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.18573+00	install_window
a56c5c63-3107-4411-a741-463f94daaada	Столяр година	labor	год	250.00	UAH	Погодинна ставка майстра	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.18573+00	carpenter_hour
64e9eed0-23e8-483f-9238-479eb1a65e42	Цех за день	overhead	день	800.00	UAH	Амортизація цеху за день	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.18573+00	workshop_day
7b7cfb5b-530a-4de0-83f2-535dab245270	Доставка за км	overhead	км	15.00	UAH	Логістика за кілометр	2026-03-19 11:02:02.868+00	2026-03-19 11:02:03.18573+00	delivery_km
f1000000-0000-0000-0000-000000000001	Дуб масив (1 кв. м)	material	м²	1800.00	UAH	Стандартна ціна масиву дуба 1-го сорту	2026-04-11 08:41:06.956828+00	2026-04-11 08:41:06.956828+00	oak_sqm
f1000000-0000-0000-0000-000000000002	Ясен масив (1 кв. м)	material	м²	1400.00	UAH	Стандартна ціна масиву ясена 1-го сорту	2026-04-11 08:41:06.956828+00	2026-04-11 08:41:06.956828+00	ash_sqm
f1000000-0000-0000-0000-000000000003	Сосна масив (1 кв. м)	material	м²	850.00	UAH	Стандартна ціна соснового масиву	2026-04-11 08:41:06.956828+00	2026-04-11 08:41:06.956828+00	pine_sqm
f1000000-0000-0000-0000-000000000004	МДФ 18 мм (1 кв. м)	material	м²	320.00	UAH	МДФ плита 18 мм для корпусних виробів	2026-04-11 08:41:06.956828+00	2026-04-11 08:41:06.956828+00	mdf_sqm
f1000000-0000-0000-0000-000000000005	Склопакет стандарт (1 кв. м)	material	м²	950.00	UAH	Двокамерний склопакет 32 мм	2026-04-11 08:41:06.956828+00	2026-04-11 08:41:06.956828+00	glass_sqm
f1000000-0000-0000-0000-000000000006	Масло захисне (1 л)	consumable	л	420.00	UAH	Олія-віск для обробки деревини, витрата ~0.1 л/м²	2026-04-11 08:41:06.956828+00	2026-04-11 08:41:06.956828+00	oil_liter
f1000000-0000-0000-0000-000000000007	Лак акриловий (1 л)	consumable	л	380.00	UAH	Водорозчинний акриловий лак, витрата ~0.12 л/м²	2026-04-11 08:41:06.956828+00	2026-04-11 08:41:06.956828+00	lacquer_liter
f1000000-0000-0000-0000-000000000008	Фурнітура двері (комплект)	consumable	комплект	1200.00	UAH	Петлі 3 шт + ручка + замок	2026-04-11 08:41:06.956828+00	2026-04-11 08:41:06.956828+00	door_hardware_set
f1000000-0000-0000-0000-000000000009	Фурнітура вікно (комплект)	consumable	комплект	850.00	UAH	Завіси + ручка поворотно-відкидна	2026-04-11 08:41:06.956828+00	2026-04-11 08:41:06.956828+00	window_hardware_set
f1000000-0000-0000-0000-000000000010	Столярні роботи (1 год)	labor	год	450.00	UAH	Стандартна ставка столяра	2026-04-11 08:41:06.956828+00	2026-04-11 08:41:06.956828+00	labor_hour
f1000000-0000-0000-0000-000000000011	Монтаж дверей (1 отвір)	labor	шт	1800.00	UAH	Встановлення дверного блоку, включно з коробкою	2026-04-11 08:41:06.956828+00	2026-04-11 08:41:06.956828+00	door_install
f1000000-0000-0000-0000-000000000012	Монтаж вікна (1 отвір)	labor	шт	2200.00	UAH	Встановлення вікна з відкосами	2026-04-11 08:41:06.956828+00	2026-04-11 08:41:06.956828+00	window_install
f1000000-0000-0000-0000-000000000013	Виїзд і замір	labor	виїзд	0.00	UAH	Безкоштовно у межах Київської обл.	2026-04-11 08:41:06.956828+00	2026-04-11 08:41:06.956828+00	measurement_visit
f1000000-0000-0000-0000-000000000014	Маржа майстерні	overhead	%	25.00	UAH	Відсоток маржинальності (від собівартості)	2026-04-11 08:41:06.956828+00	2026-04-11 08:41:06.956828+00	margin_pct
f1000000-0000-0000-0000-000000000015	ПДВ	overhead	%	20.00	UAH	Якщо виставляємо рахунок з ПДВ	2026-04-11 08:41:06.956828+00	2026-04-11 08:41:06.956828+00	vat_pct
\.


--
-- Data for Name: product_categories; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.product_categories (id, slug, label_uk, label_en, sort_order, is_active, created_at, updated_at) FROM stdin;
60347f8c-51d6-427e-8b40-1236cf5d8b6b	doors	doors	\N	0	t	2026-04-20 20:58:49.430937+00	2026-05-04 07:45:03.919097+00
b61c7df3-d4c2-4669-9c1c-38bea9374bf8	windows	windows	\N	0	t	2026-04-20 20:58:49.430937+00	2026-05-04 07:45:04.041853+00
99e04043-3e65-47c9-806f-3c1b1c0ff31e	furniture	furniture	\N	0	t	2026-04-20 20:58:49.430937+00	2026-05-04 07:45:04.176276+00
a3ab5163-fbb1-47e4-ad1c-ac12ccd7b441	Двір	Двір	Courtyard	0	t	2026-04-26 19:37:06.471641+00	2026-05-04 07:45:04.299322+00
\.


--
-- Data for Name: product_materials; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.product_materials (product_id, material_slug) FROM stdin;
b1000000-0000-0000-0000-000000000005	Дуб
b1000000-0000-0000-0000-000000000006	Сосна
b1000000-0000-0000-0000-000000000006	Ялиця
880483de-7eb2-42b5-9a0f-8314c9fb9f68	дуб
880483de-7eb2-42b5-9a0f-8314c9fb9f68	скло
880483de-7eb2-42b5-9a0f-8314c9fb9f68	дерево
880483de-7eb2-42b5-9a0f-8314c9fb9f68	ПВХ
29b0aef4-1b15-41ed-a6ff-df4d6423103f	ясен
29b0aef4-1b15-41ed-a6ff-df4d6423103f	МДФ
17d8c8a1-3339-45e4-9e37-e24948e3b18e	ПВХ
17d8c8a1-3339-45e4-9e37-e24948e3b18e	скло
17d8c8a1-3339-45e4-9e37-e24948e3b18e	метал
a37ec2e6-3d62-4aee-91a4-404e84d05bbb	дуб
a37ec2e6-3d62-4aee-91a4-404e84d05bbb	метал
a37ec2e6-3d62-4aee-91a4-404e84d05bbb	скло
b1000000-0000-0000-0000-000000000001	Дуб
b1000000-0000-0000-0000-000000000003	Сосна
b1000000-0000-0000-0000-000000000003	Метал
d1e0ff2a-75fa-48b3-8c3d-2c67df3c5114	ПВХ
d1e0ff2a-75fa-48b3-8c3d-2c67df3c5114	МДФ
e09c6dd8-ca1f-4407-943c-b8c8cee5a3c3	Сосна
\.


--
-- Data for Name: product_styles; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.product_styles (product_id, style_slug) FROM stdin;
b1000000-0000-0000-0000-000000000005	Класичний
b1000000-0000-0000-0000-000000000005	Кабінетний
b1000000-0000-0000-0000-000000000006	Класичний
880483de-7eb2-42b5-9a0f-8314c9fb9f68	модерн
880483de-7eb2-42b5-9a0f-8314c9fb9f68	мінімалізм
29b0aef4-1b15-41ed-a6ff-df4d6423103f	мінімалізм
29b0aef4-1b15-41ed-a6ff-df4d6423103f	теплий сучасний
17d8c8a1-3339-45e4-9e37-e24948e3b18e	сучасний
a37ec2e6-3d62-4aee-91a4-404e84d05bbb	сучасна класика
b1000000-0000-0000-0000-000000000001	Класичний
b1000000-0000-0000-0000-000000000001	Мінімалізм
b1000000-0000-0000-0000-000000000003	Лофт
b1000000-0000-0000-0000-000000000003	Індустріальний
d1e0ff2a-75fa-48b3-8c3d-2c67df3c5114	Мінімалізм
d1e0ff2a-75fa-48b3-8c3d-2c67df3c5114	сучасний
d1e0ff2a-75fa-48b3-8c3d-2c67df3c5114	сучасна класика
d1e0ff2a-75fa-48b3-8c3d-2c67df3c5114	теплий сучасний
e09c6dd8-ca1f-4407-943c-b8c8cee5a3c3	Класичний
e09c6dd8-ca1f-4407-943c-b8c8cee5a3c3	Теплий
\.


--
-- Data for Name: products; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.products (id, title, slug, description, short_description, category, materials, style, cover_image, images, price_from, formula_id, status, sort_order, is_featured, seo_title, seo_description, created_at, updated_at, priority, model_3d_url, usdz_url, title_en, description_en, short_description_en, seo_title_en, seo_description_en) FROM stdin;
b1000000-0000-0000-0000-000000000005	Стелаж «Бібліотека»	stelazh-biblioteka	Відкритий стелаж із масиву дуба у стилі кабінетної бібліотеки. Розміри: В2200 × Ш1400 × Г350 мм. Кріплення до стіни включено.	Дубовий стелаж у стилі класичної бібліотеки	furniture	{Дуб}	{Класичний,Кабінетний}	https://images.unsplash.com/photo-1593062096033-9a26b09da705?auto=format&fit=crop&w=800&q=80	{}	9800.00	\N	active	5	f	\N	\N	2026-04-11 08:41:06.956828+00	2026-05-02 09:47:59.006719+00	6	\N	\N	Library Shelf	Open shelf made of solid oak in the style of a study library. Dimensions: H2200 × W1400 × D350 mm. Wall mounting included.	Oak shelf in the classic library style	\N	\N
b1000000-0000-0000-0000-000000000006	Євровікно дерев'яне	evrovikno-dereviiane	Дерев'яне євровікно зі склопакетом 32 мм. Рама з клеєного бруса хвойних порід, обробка акриловим лаком. Будь-які розміри.	Євровікно з клеєного бруса зі склопакетом	windows	{Сосна,Ялиця}	{Класичний}	https://images.unsplash.com/photo-1503594384566-461fe158e797?auto=format&fit=crop&w=800&q=80	{}	7200.00	\N	active	6	f	\N	\N	2026-04-11 08:41:06.956828+00	2026-05-02 09:48:00.737972+00	7	\N	\N	Euro Window Wooden	Wooden euro window with a 32 mm double-glazed unit. Frame made of glued laminated timber from coniferous species, finished with acrylic lacquer. Any sizes available.	Euro window made of glued laminated timber with double glazing	\N	\N
880483de-7eb2-42b5-9a0f-8314c9fb9f68	Міжкімнатні двері Modern Oak	міжкімнатні-двері-modern-oak	Сучасні міжкімнатні двері з натурального дубового шпону. Відмінно підходять для квартир і будинків у стилі мінімалізм або скандинавський. Висока шумоізоляція та довговічність.	Стильні дубові двері з хорошою шумоізоляцією.	doors	{дуб,скло,дерево,ПВХ}	{модерн,мінімалізм}	https://gwgbwjvenoezifzpuafw.supabase.co/storage/v1/object/public/product-images/products/1777231717773-xaexanfd1a.webp	{https://gwgbwjvenoezifzpuafw.supabase.co/storage/v1/object/public/product-images/products/1777231717773-xaexanfd1a.webp}	\N	71000000-0000-4000-8000-000000000001	active	5	t	Міжкімнатні двері Modern Oak	Сучасні міжкімнатні двері з дубового шпону, ідеальні для мінімалізму та скандинавського стилю. Висока шумоізоляція та довговічність.	2026-03-18 13:31:12.763532+00	2026-05-02 09:48:02.463596+00	2	\N	\N	Modern Oak Interior Doors	Contemporary interior doors made from natural oak veneer. Perfect for apartments and homes in minimalist or Scandinavian styles. High sound insulation and durability.	Stylish oak doors with excellent sound insulation.	Modern Oak Interior Doors	Contemporary interior doors made from oak veneer, ideal for minimalist and Scandinavian styles. High sound insulation and durability.
29b0aef4-1b15-41ed-a6ff-df4d6423103f	Кухня з ясеня Linea	kukhnia-z-yasenia-linea	Кухня на замовлення з натурального ясеня, фарбованими фасадами, інтегрованими ручками та островом.	Фасади з ясеня, корпуси з МДФ та фурнітура під щоденне навантаження.	furniture	{ясен,МДФ}	{мінімалізм,"теплий сучасний"}	https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1600&q=80	{https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1600&q=80,https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=1600&q=80}	54000.00	1d5eba06-637d-499f-ab11-9d7f90f1fa08	active	2	t	Кухня з ясеня на замовлення	Індивідуальна кухня з ясеня з розрахунком, виробництвом і монтажем.	2026-03-19 11:02:02.868+00	2026-05-02 09:48:05.092331+00	8	\N	\N	Ash Kitchen Linea	Custom kitchen made from natural ash, featuring painted fronts, integrated handles, and an island.	Ash fronts, MDF bodies, and hardware designed for daily use.	Custom Ash Kitchen	Bespoke ash kitchen with design, manufacturing, and installation.
17d8c8a1-3339-45e4-9e37-e24948e3b18e	ПВХ-вікно Komfort	vikno-pvh-komfort	ПВХ-вікно з енергоефективним склопакетом, якісною фурнітурою та професійним монтажем.	Надійна конфігурація для квартир і будинків з монтажем під ключ.	windows	{ПВХ,скло,метал}	{сучасний}	https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1600&q=80	{https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1600&q=80,https://images.unsplash.com/photo-1505691938895-1758d7feb511?auto=format&fit=crop&w=1600&q=80}	16000.00	be5bbc75-7570-49fe-b715-69d52d6c8485	active	4	t	ПВХ-вікно Komfort	ПВХ-вікно з підбором профілю, виготовленням та монтажем.	2026-03-19 11:02:02.868+00	2026-05-02 09:48:07.016911+00	8	\N	\N	PVC Window Komfort	PVC window with an energy-efficient glazing unit, high-quality fittings, and professional installation.	Reliable configuration for apartments and houses with turnkey installation.	PVC Window Komfort	PVC window with profile selection, manufacturing, and installation.
a37ec2e6-3d62-4aee-91a4-404e84d05bbb	Вхідні двері з масиву дуба Premium	вхідні-двері-з-масиву-дуба-premium	Масивні вхідні двері з дуба з утепленням, металевим підсиленням та опцією декоративного скління.	Дуб, преміальна фурнітура, індивідуальні розміри та кілька сценаріїв оздоблення.	doors	{дуб,метал,скло}	{"сучасна класика"}	https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1600&q=80	{https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1600&q=80,https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1600&q=80}	28000.00	72e9e72d-9788-486a-840a-bd7d7f1377db	active	1	t	Вхідні двері з масиву дуба Premium	Вхідні двері з масиву дуба Premium з утепленням та металевим підсиленням. Ідеальний вибір для вашого дому.	2026-03-19 11:02:02.868+00	2026-05-02 09:48:08.696513+00	10	https://gwgbwjvenoezifzpuafw.supabase.co/storage/v1/object/public/product-models/models/1774436503174-house_door.glb	https://gwgbwjvenoezifzpuafw.supabase.co/storage/v1/object/public/product-models/models/1774350721011-Door.usdz	Premium Solid Oak Entrance Door	Solid oak entrance doors with insulation, metal reinforcement, and an option for decorative glazing.	Oak, premium hardware, custom sizes, and various finishing options.	Premium Solid Oak Entrance Door	Premium solid oak entrance doors with insulation and metal reinforcement. The perfect choice for your home.
b1000000-0000-0000-0000-000000000001	Дверна коробка масив дуба	dverna-korobka-masiv-duba	Масивна дверна коробка з дуба — основа для надійних дверей. Виготовляємо під будь-який розмір прольоту. Обробка маслом або лаком.	Коробка з масиву дуба під нестандартний розмір	doors	{Дуб}	{Класичний,Мінімалізм}	https://images.unsplash.com/photo-1558618666-fcd25c85cd64?auto=format&fit=crop&w=800&q=80	{}	4200.00	\N	active	1	t	\N	\N	2026-04-11 08:41:06.956828+00	2026-05-02 09:48:11.610746+00	8	\N	\N	Solid Oak Door Frame	A solid oak door frame is the foundation for reliable doors. We manufacture it to fit any opening size. Finished with oil or varnish.	Solid oak frame for custom sizes	\N	\N
b1000000-0000-0000-0000-000000000003	Кухонний острів «Лофт»	kukhonnyi-ostriv-loft	Кухонний острів із масиву сосни в стилі лофт. Стільниця 1600×900 мм, нижня полиця з металевими прутами, ніжки зі сталевого профілю.	Острів із сосни та металу для кухні в стилі лофт	furniture	{Сосна,Метал}	{Лофт,Індустріальний}	https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?auto=format&fit=crop&w=800&q=80	{}	14500.00	\N	active	3	t	\N	\N	2026-04-11 08:41:06.956828+00	2026-05-02 09:48:13.236509+00	8	\N	\N	Loft Kitchen Island	A kitchen island made of solid pine in a loft style. Countertop dimensions 1600×900 mm, lower shelf with metal rods, legs made of steel profile.	Pine and metal island for a loft-style kitchen	\N	\N
d1e0ff2a-75fa-48b3-8c3d-2c67df3c5114	Двері міжкімнатні Classic Minimal 3P White	classic-minimal-3p-white	Міжкімнатні двері Classic Minimal 3P White — універсальна модель у стриманому сучасно-класичному стилі з трьома фрезерованими фільонками. Лаконічна геометрія та матове біле покриття дозволяють легко інтегрувати двері як у сучасні, так і в класичні інтер’єри. Полотно має чіткі пропорції, рівні фаски та акуратну декоративну рамку, що додає об’єму без перевантаження дизайну.\r\n\r\nКонструкція виконана з міцного каркасу з заповненням МДФ, що забезпечує стабільність форми, хорошу шумоізоляцію та довговічність. Фарбоване покриття стійке до подряпин та легко очищується. Двері підходять для квартир, будинків, офісів та комерційних приміщень.\r\n\r\nОсобливості:\r\n\r\nКласичний дизайн із сучасною геометрією\r\nТри фрезеровані декоративні панелі\r\nМатовий білий універсальний колір\r\nСтійке до зношування покриття\r\nХороша шумоізоляція\r\nПідходять для правого та лівого відкривання\r\nСумісні з прихованими або класичними коробками\r\n\r\nПереваги:\r\n\r\nПідходять під більшість інтер'єрів\r\nВізуально збільшують простір\r\nНе виходять з моди\r\nЛегкий догляд\r\nНадійна конструкція	Білі міжкімнатні двері у сучасно-класичному стилі з трьома фільонками. Мінімалістичний дизайн, міцна конструкція МДФ та універсальність для будь-якого інтер’єру.	doors	{ПВХ,МДФ}	{Мінімалізм,сучасний,"сучасна класика","теплий сучасний"}	https://gwgbwjvenoezifzpuafw.supabase.co/storage/v1/object/public/product-images/products/1776929102865-s903lldfm2i.webp	{https://gwgbwjvenoezifzpuafw.supabase.co/storage/v1/object/public/product-images/products/1776929102865-s903lldfm2i.webp,https://gwgbwjvenoezifzpuafw.supabase.co/storage/v1/object/public/product-images/products/1776929216561-jg9v3zjxfr8.jpg}	\N	\N	active	0	t	Двері міжкімнатні Classic Minimal 3P White	Міжкімнатні двері Classic Minimal 3P White з трьома фрезерованими панелями, стійким покриттям та хорошою шумоізоляцією. Підходять для будь-якого інтер'єру.	2026-04-23 07:47:51.839286+00	2026-05-02 09:48:18.234123+00	10	https://gwgbwjvenoezifzpuafw.supabase.co/storage/v1/object/public/product-models/models/1776929758033-door.glb	\N	Classic Minimal 3P White Interior Doors	The Classic Minimal 3P White interior doors are a versatile model in a restrained modern-classic style featuring three carved panels. Their sleek geometry and matte white finish allow for easy integration into both modern and classic interiors. The door leaf boasts clear proportions, even bevels, and a neat decorative frame that adds volume without overwhelming the design.\n\nThe construction is made from a sturdy frame filled with MDF, ensuring shape stability, good sound insulation, and durability. The painted surface is scratch-resistant and easy to clean. These doors are suitable for apartments, houses, offices, and commercial spaces.\n\n**Features:**\n\n- Classic design with modern geometry\n- Three carved decorative panels\n- Matte white universal color\n- Wear-resistant finish\n- Good sound insulation\n- Suitable for right and left opening\n- Compatible with concealed or classic frames\n\n**Advantages:**\n\n- Fits most interiors\n- Visually expands space\n- Timeless design\n- Easy maintenance\n- Reliable construction	White interior doors in a modern-classic style with three panels. Minimalist design, sturdy MDF construction, and versatility for any interior.	Classic Minimal 3P White Interior Doors	Classic Minimal 3P White interior doors with three carved panels, durable finish, and good sound insulation. Suitable for any interior.
e09c6dd8-ca1f-4407-943c-b8c8cee5a3c3	Колодязь декоративний сосновий	колодязь-декоративний-сосновий	Декоративний сосновий колодязь — стильний елемент ландшафтного дизайну для саду, подвір’я або тераси. Виготовлений з натуральної сосни, виріб поєднує естетичний вигляд із практичністю: може використовуватися як декоративна прикраса, кашпо для квітів або для маскування технічних елементів ділянки. Натуральна текстура дерева додає затишку та гармонійно вписується в будь-який екстер’єр.\r\n\r\nМіцна конструкція забезпечує довговічність використання на відкритому повітрі, а класичний дизайн з дахом і декоративним відром створює атмосферу традиційного дерев’яного колодязя. Підходить для встановлення в саду, біля будинку, на дачі або біля альтанки. Виріб виготовлений з екологічно чистих матеріалів і може додатково оброблятися захисним покриттям для підвищення стійкості до погодних умов.	Декоративний колодязь із натуральної сосни для саду та подвір’я. Слугує стильним елементом ландшафтного дизайну, підходить для квітів або як декоративна прикраса ділянки. Міцна дерев’яна конструкція, природний вигляд і гармонійне поєднання з будь-яким екстер’єром.	furniture	{Сосна}	{Класичний,Теплий}	https://gwgbwjvenoezifzpuafw.supabase.co/storage/v1/object/public/product-images/products/1777232005539-9xclz8s4qzi.webp	{https://gwgbwjvenoezifzpuafw.supabase.co/storage/v1/object/public/product-images/products/1777232005539-9xclz8s4qzi.webp}	6000.00	\N	active	0	t	Колодязь декоративний сосновий	Ознайомтеся з декоративним колодязем з сосни. Індивідуальне виготовлення та високоякісні матеріали для вашого простору.	2026-04-26 19:35:58.540685+00	2026-05-04 07:45:03.77258+00	10	https://gwgbwjvenoezifzpuafw.supabase.co/storage/v1/object/public/product-models/models/1777234211170-3d-model-1.glb	\N	Decorative Pine Well	The decorative pine well is a stylish element of landscape design for your garden, yard, or terrace. Made from natural pine, this product combines aesthetic appeal with practicality: it can be used as a decorative ornament, a flower pot, or to conceal technical elements of the area. The natural texture of the wood adds warmth and harmoniously fits into any exterior.\r\n\r\nIts sturdy construction ensures durability for outdoor use, while the classic design featuring a roof and decorative bucket creates the atmosphere of a traditional wooden well. It is suitable for installation in a garden, near a house, at a summer cottage, or by a gazebo. The product is made from eco-friendly materials and can be additionally treated with a protective coating to enhance weather resistance.	A decorative well made of natural pine for gardens and yards. Serves as a stylish element of landscape design, suitable for flowers or as a decorative ornament for the area. Sturdy wooden construction, natural appearance, and harmonious integration with any exterior.	Decorative Pine Well	Discover the decorative pine well. Custom-made and high-quality materials for your space.
\.


--
-- Data for Name: rate_limit_events; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.rate_limit_events (key, created_at) FROM stdin;
\.


--
-- Data for Name: saved_configurations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.saved_configurations (id, session_id, user_id, product_type, configuration, name, created_at) FROM stdin;
7242849b-2c82-44ba-a0e8-07fb61503a26	a8cb4b88-e4fb-4822-92ec-dc45cc2be2b8	\N	door	{"selections": {"size": "600x2000", "wood": "oak", "finish": "natural_oil", "hardware": "chrome"}, "product_slug": "vkhidni-dveri-z-duba-premium", "product_title": "Вхідні двері з масиву дуба Premium", "product_category": "doors"}	Вхідні двері з масиву дуба Premium configuration	2026-03-23 22:32:14.606781+00
65c84a02-2e9e-4e91-9f63-96e5ab053e29	a8cb4b88-e4fb-4822-92ec-dc45cc2be2b8	\N	door	{"selections": {"size": "800x2000", "wood": "pine", "finish": "natural_oil", "hardware": "black"}, "product_slug": "вхідні-двері-з-масиву-дуба-premium", "product_title": "Вхідні двері з масиву дуба Premium", "product_category": "doors"}	Вхідні двері з масиву дуба Premium configuration	2026-03-25 11:02:53.038642+00
\.


--
-- Data for Name: service_categories; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.service_categories (id, slug, label_uk, label_en, sort_order, is_active, created_at, updated_at) FROM stdin;
247ec3ff-c068-4900-bada-5c76906bf249	production	production	\N	0	t	2026-04-20 20:29:55.259163+00	2026-04-23 17:30:39.102352+00
2cfc29ad-fa73-4ba9-b52f-8f7bd45c034e	installation	installation	\N	0	t	2026-04-20 20:29:55.259163+00	2026-04-23 17:30:39.502241+00
352b0c2b-52ed-4df8-8ebd-5027d0b7d53f	restoration	restoration	\N	0	t	2026-04-20 20:29:55.259163+00	2026-04-23 17:30:39.673298+00
\.


--
-- Data for Name: services; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.services (id, title, slug, short_description, description, process_steps, cover_image, sort_order, created_at, updated_at, tagline, icon, gallery, category, features, price_from, price_unit, duration_days_from, duration_days_to, is_active, is_featured, seo_title, seo_description, title_en, tagline_en, short_description_en, description_en, seo_title_en, seo_description_en, features_en, process_steps_en, price_unit_en) FROM stdin;
f4cda4da-e4e3-4e86-8eef-dde438662231	Реставрація	restoration	Відновлення дерев'яних виробів.	Реставрація дверей, рам і меблів.	["Оцінка", "Тест", "Реставрація", "Фініш"]	https://images.unsplash.com/photo-1594736797933-d0401ba2fe65?auto=format&fit=crop&w=1200&q=80	4	2026-02-28 11:01:44.484+00	2026-05-02 09:48:25.303911+00	\N	\N	{}	production	[]	\N	грн	\N	\N	t	f	\N	\N	Restoration	\N	Restoration of wooden products.	Restoration of doors, frames, and furniture.	\N	\N	\N	\N	\N
aed6640c-d453-4514-b879-e871d6bce40b	Двері на замовлення	custom-doors	Вхідні та міжкімнатні двері.	Виготовлення дверей під ваші розміри.	[{"step": 1, "title": "Запит", "description": ""}, {"step": 2, "title": "Замір", "description": ""}, {"step": 3, "title": "Проєкт", "description": ""}, {"step": 4, "title": "Виробництво", "description": ""}, {"step": 5, "title": "Монтаж", "description": ""}]	https://images.unsplash.com/photo-1556020685-ae41abfc9365?auto=format&fit=crop&w=1200&q=80	1	2026-02-28 11:01:44.484+00	2026-05-02 09:48:26.448296+00	\N	\N	{}	production	[]	\N	грн	\N	\N	t	t	Двері на замовлення - індивідуальний підхід	Виготовлення вхідних та міжкімнатних дверей під ваші розміри. Замовте двері, що ідеально підійдуть для вашого інтер'єру.	Custom Doors	\N	Entrance and interior doors.	Manufacturing doors to your specifications.	Custom Doors - Personalized Approach	Manufacturing entrance and interior doors to your specifications. Order doors that perfectly fit your interior.	\N	\N	\N
31560a1f-76a1-4dfa-82a2-d0265c21803b	Меблі на замовлення	custom-furniture	Кухні, шафи, гардероби.	Корпусні меблі за індивідуальними параметрами.	["Запит", "Обміри", "Проєкт", "Виготовлення", "Монтаж"]	https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=1200&q=80	2	2026-02-28 11:01:44.484+00	2026-05-02 09:48:27.482976+00	\N	\N	{}	production	[]	\N	грн	\N	\N	t	f	\N	\N	Custom Furniture	\N	Kitchens, cabinets, wardrobes.	Case furniture made to individual specifications.	\N	\N	\N	\N	\N
d414ce39-7bb9-4806-99d5-6c6c0b183e01	Вікна ПВХ	pvc-windows	Енергоефективні віконні системи.	Підбір профілю, виготовлення та монтаж.	["Огляд", "Підбір", "Виготовлення", "Монтаж"]	https://images.unsplash.com/photo-1505691938895-1758d7feb511?auto=format&fit=crop&w=1200&q=80	3	2026-02-28 11:01:44.484+00	2026-05-02 09:48:24.5722+00	\N	\N	{}	production	[]	\N	грн	\N	\N	t	f	\N	\N	PVC Windows	\N	Energy-efficient window systems.	Profile selection, manufacturing, and installation.	\N	\N	\N	\N	\N
c9f1dc4c-9b72-4b96-ab93-c51d384f3653	Меблі на замовлення	mebli-na-zamovlennia	Кухні, шафи, гардеробні й корпусні рішення під конкретний сценарій життя.	Створюємо меблі, які працюють не лише візуально, а й функціонально: від планування наповнення до монтажу на об'єкті.	[{"step": 1, "title": "Планування", "description": "Збираємо референси та побутові сценарії користування."}, {"step": 2, "title": "Ескізи", "description": "Пропонуємо конфігурацію, матеріали та фурнітуру."}, {"step": 3, "title": "Цех", "description": "Виготовляємо корпуси, фасади та тестуємо вузли."}, {"step": 4, "title": "Монтаж", "description": "Збираємо меблі на об'єкті та фінально регулюємо фасади."}]	https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1600&q=80	2	2026-03-19 11:02:02.868+00	2026-05-02 09:48:29.360469+00	Система зберігання, яка працює на щодень	🪑	{https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1600&q=80,https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=1600&q=80,https://images.unsplash.com/photo-1616594039964-3ad6f5f1f5f5?auto=format&fit=crop&w=1600&q=80}	production	[{"title": "Під ваш сценарій життя", "description": "Ергономіка, логіка зберігання та доступ до кожної зони."}, {"title": "Гнучка комплектація", "description": "Фурнітура, підсвітка, фарбування, шпон і системи відкривання."}, {"title": "Акуратний монтаж", "description": "Доставка, збірка, регулювання та фінальна перевірка."}]	42000.00	грн	20	45	t	t	Меблі на замовлення для кухні, шаф та гардеробних	Індивідуальні меблі на замовлення з дерева та МДФ з проєктуванням і монтажем.	Custom Furniture	A storage system that works for you every day	Kitchens, cabinets, wardrobes, and custom solutions tailored to your lifestyle.	We create furniture that is not only visually appealing but also functional: from planning the layout to installation on-site.	Custom Furniture for Kitchens, Cabinets, and Wardrobes	Bespoke wooden and MDF furniture with design and installation services.	\N	\N	\N
a5a4eadb-e2fb-48a8-990f-add8820e8af5	Реставрація виробів	restavratsiia-derevianykh-vyrobiv	Делікатне відновлення дверей, рам, меблів та декоративних елементів.	Працюємо з цінними або емоційно важливими речами: від консервації та очищення до повного відновлення покриття.	[{"step": 1, "title": "Діагностика", "description": "Фіксуємо стан деревини, покриття та втрати."}, {"step": 2, "title": "Проби", "description": "Підбираємо метод очищення та колір майбутнього фінішу."}, {"step": 3, "title": "Відновлення", "description": "Ремонтуємо основу, шпонуємо й відновлюємо деталі."}, {"step": 4, "title": "Фініш", "description": "Наносимо захист і передаємо виріб замовнику."}]	https://images.unsplash.com/photo-1594736797933-d0401ba2fe65?auto=format&fit=crop&w=1600&q=80	4	2026-03-19 11:02:02.868+00	2026-05-02 09:48:30.817414+00	Зберігаємо те, що має історію	🛠️	{https://images.unsplash.com/photo-1594736797933-d0401ba2fe65?auto=format&fit=crop&w=1600&q=80,https://images.unsplash.com/photo-1452457750107-c7d7f65d8a3f?auto=format&fit=crop&w=1600&q=80}	restoration	[{"title": "Делікатний підхід", "description": "Працюємо з цінними та антикварними виробами без поспіху."}, {"title": "Проби до старту", "description": "Погоджуємо текстуру, тон і фініш до початку основних робіт."}, {"title": "Повний цикл", "description": "Від консервації до фінішного покриття та монтажу назад."}]	12000.00	грн	10	28	t	f	Реставрація дерев'яних дверей, меблів та рам	Професійна реставрація виробів з дерева з відновленням конструкції та покриття.	Restoration of Products	Preserving What Has a Story	Delicate restoration of doors, frames, furniture, and decorative elements.	We work with valuable or emotionally significant items: from conservation and cleaning to complete restoration of finishes.	Restoration of Wooden Doors, Furniture, and Frames	Professional restoration of wooden products with reconstruction and finish restoration.	\N	\N	\N
384c556f-e7f5-4fad-98ad-ecbd64da7292	Авторські двері	dveri-na-zamovlennia	Вхідні та міжкімнатні двері з натурального дерева під ваші розміри.	Проєктуємо і виготовляємо двері, які працюють як архітектурний акцент: матеріал, конструкція, покриття і фурнітура підбираються під конкретний простір.	[{"step": 1, "title": "Бриф", "description": "Обговорюємо задачу, стиль інтер'єру та бюджет."}, {"step": 2, "title": "Заміри", "description": "Фіксуємо проріз, вузли монтажу та технічні обмеження."}, {"step": 3, "title": "Виробництво", "description": "Готуємо креслення, погоджуємо зразки та запускаємо в цех."}, {"step": 4, "title": "Монтаж", "description": "Доставляємо, встановлюємо й здаємо готовий виріб."}]	https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1600&q=80	1	2026-03-19 11:02:02.868+00	2026-05-02 09:48:34.301136+00	Двері, що говорять про вас	🚪	{https://images.unsplash.com/photo-1505692952047-1a78307da8f2?auto=format&fit=crop&w=1600&q=80,https://images.unsplash.com/photo-1523413651479-597eb2da0ad6?auto=format&fit=crop&w=1600&q=80}	production	[{"title": "Індивідуальні розміри", "description": "Від нестандартних прорізів до прихованих коробів."}, {"title": "Матеріали преміумкласу", "description": "Дуб, ясен, МДФ, скло та металеві підсилення."}, {"title": "Монтаж під ключ", "description": "Контроль геометрії, регулювання та фінішне приймання."}]	28000.00	грн	18	35	f	t	Авторські двері на замовлення	Виготовлення вхідних та міжкімнатних дверей на замовлення з натурального дерева.	Custom Doors	Doors that speak about you	Entrance and interior doors made of natural wood to your specifications.	We design and manufacture doors that serve as architectural accents: materials, construction, finishes, and hardware are tailored to fit your specific space.	Custom Doors Made to Order	Manufacturing of entrance and interior doors made to order from natural wood.	\N	\N	\N
a1000000-0000-0000-0000-000000000003	Вікна та рами	vikna-ta-ramy	Дерев'яні вікна та рами з масиву для будинків та апартаментів.	Виготовляємо дерев'яні вікна за індивідуальними розмірами: спарені рами, євровікна з подвійним склопакетом, реставрація старих рам. Натуральне дерево тримає тепло краще за пластик.	[{"step": 1, "title": "Огляд і замір", "description": "Фіксуємо розміри прорізів і стан рам."}, {"step": 2, "title": "Виробництво", "description": "Виготовляємо рами у майстерні."}, {"step": 3, "title": "Засклення", "description": "Встановлюємо склопакети."}, {"step": 4, "title": "Монтаж", "description": "Встановлюємо вікна та регулюємо петлі."}]	https://images.unsplash.com/photo-1503594384566-461fe158e797?auto=format&fit=crop&w=1200&q=80	3	2026-04-11 08:41:06.956828+00	2026-05-02 09:48:35.672798+00	Тепло та натуральність у кожному прорізі	🪟	{}	production	[{"title": "Масив без компромісів", "description": "Тільки натуральне дерево — ніякого ПВХ."}, {"title": "Подвійний склопакет", "description": "Сучасне скло в традиційній дерев'яній рамі."}, {"title": "Обробка і фарбування", "description": "Захищаємо деревину від вологи та УФ."}, {"title": "Реставрація старих вікон", "description": "Відновлюємо існуючі рами замість заміни."}]	6000.00	грн	7	18	t	f	\N	\N	Windows and Frames	Warmth and Naturalness in Every Opening	Solid wood windows and frames for houses and apartments.	We create wooden windows tailored to individual dimensions: paired frames, euro windows with double glazing, restoration of old frames. Natural wood retains heat better than plastic.	\N	\N	\N	\N	\N
d9a1e8fa-8a91-4b9b-b3b4-04ae94fa7645	Вікна ПВХ	vikna-pvh	Теплі ПВХ-вікна з підбором профілю, виготовленням і монтажем.	Допомагаємо підібрати конфігурацію вікна під шум, клімат, монтажний вузол та архітектуру фасаду.	[{"step": 1, "title": "Огляд", "description": "Оцінюємо прорізи, відкривання та умови монтажу."}, {"step": 2, "title": "Комплектація", "description": "Підбираємо профіль, склопакет і фурнітуру."}, {"step": 3, "title": "Виготовлення", "description": "Запускаємо замовлення та контролюємо терміни."}, {"step": 4, "title": "Монтаж", "description": "Монтуємо, герметизуємо й перевіряємо роботу стулок."}]	https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1600&q=80	3	2026-03-19 11:02:02.868+00	2026-05-02 09:48:32.393889+00	Тепло, тиша і точний монтаж	🪟	{https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1600&q=80,https://images.unsplash.com/photo-1505691938895-1758d7feb511?auto=format&fit=crop&w=1600&q=80}	installation	[{"title": "Підбір під об'єкт", "description": "Рішення для квартири, будинку, офісу та великих прорізів."}, {"title": "Енергоефективність", "description": "Оптимальні склопакети для тепла, шуму та інсоляції."}, {"title": "Сервіс після монтажу", "description": "Регулювання та консультація з догляду після встановлення."}]	16000.00	грн	7	16	t	f	ПВХ-вікна з виготовленням і монтажем	Підбір, розрахунок, виготовлення та монтаж ПВХ-вікон під ключ.	PVC Windows	Warmth, Silence, and Precise Installation	Warm PVC windows with profile selection, manufacturing, and installation.	We help you choose the window configuration based on noise, climate, installation details, and facade architecture.	PVC Windows with Manufacturing and Installation	Selection, calculation, manufacturing, and turnkey installation of PVC windows.	\N	\N	\N
a1000000-0000-0000-0000-000000000004	Реставрація	restavratsiia	Відновлення меблів, дверей і рам — повертаємо вигляд і міцність.	Реставруємо антикварні меблі, старі двері та вікна: зачиняємо тріщини, замінюємо пошкоджені елементи, шліфуємо, тонуємо і покриваємо захисним лаком. Предмет знову служить роками.	[{"step": 1, "title": "Оцінка", "description": "Оглядаємо виріб і погоджуємо обсяг та вартість."}, {"step": 2, "title": "Демонтаж фурнітури", "description": "Знімаємо ручки, петлі та замки."}, {"step": 3, "title": "Відновлення", "description": "Ремонт, шліфування, тонування."}, {"step": 4, "title": "Покриття і збирання", "description": "Наносимо фінішний захист, повертаємо фурнітуру."}]	https://images.unsplash.com/photo-1566492031773-4f4e44671857?auto=format&fit=crop&w=1200&q=80	4	2026-04-11 08:41:06.956828+00	2026-05-02 09:48:36.992968+00	Друге життя для дерев'яних виробів	🛠️	{}	restoration	[{"title": "Оцінка стану", "description": "Визначаємо обсяг робіт ще до підписання договору."}, {"title": "Ремонт структури", "description": "Зміцнюємо з'єднання, замінюємо пошкоджені деталі."}, {"title": "Шліфування і тонування", "description": "Видаляємо старе покриття, вирівнюємо поверхню."}, {"title": "Захисне покриття", "description": "Масло або лак — захищаємо результат на роки."}]	2500.00	грн	3	14	t	f	\N	\N	Restoration	A second life for wooden products	Reviving furniture, doors, and frames — restoring appearance and strength.	We restore antique furniture, old doors, and windows: sealing cracks, replacing damaged elements, sanding, toning, and applying protective varnish. The item will serve you for years to come.	\N	\N	\N	\N	\N
15e53b0b-b747-490d-8bfe-224968338b79	Декоративні колодязі	dekoratyvni-kolodyazi	Декоративні колодязі для саду та подвір’я — естетичний елемент ландшафтного дизайну. Виготовляємо під замовлення з дерева та комбінованих матеріалів у класичному або сучасному стилі.	Декоративні колодязі — це стильний елемент благоустрою, який додає затишку та завершеності прибудинковій території. Ми виготовляємо декоративні колодязі під індивідуальні розміри та дизайн, з урахуванням стилю будинку, саду або тераси.\r\n\r\nМожливі варіанти виконання: класичні дерев’яні колодязі, сучасні мінімалістичні моделі, декоративні колодязі з дахом, з імітацією журавля, з клумбою або декоративним відром. Конструкції можуть використовуватись як декоративна накладка на справжній колодязь, як клумба або як окремий дизайнерський елемент.\r\n\r\nМи використовуємо якісну деревину, вологостійкі покриття та надійну фурнітуру, що забезпечує довговічність виробу навіть при зовнішньому використанні. Можливе фарбування у будь-який колір, брашування, штучне старіння або сучасне гладке покриття.	[{"step": 1, "title": "Консультація", "description": "Обговорюємо ваші побажання, стиль та місце встановлення декоративного колодязя."}]	https://gwgbwjvenoezifzpuafw.supabase.co/storage/v1/object/public/service-images/services/1776965242914-aj0xy8b36jt.webp	0	2026-04-23 17:28:41.857986+00	2026-05-02 09:48:40.4698+00	Стильний акцент для подвір’я з індивідуальним характером	\N	{}	production	[{"title": "Індивідуальний дизайн", "description": "Створюємо декоративні колодязі за вашими побажаннями з урахуванням стилю будинку та ландшафту."}]	\N	грн	\N	\N	t	t	Декоративні колодязі для вашого подвір'я	Стильні декоративні колодязі для саду та подвір'я. Індивідуальні розміри, якісні матеріали, різноманітні дизайни. Замовляйте у нас!	Decorative Wells	A stylish accent for your yard with a unique character	Decorative wells for gardens and yards — an aesthetic element of landscape design. We create custom pieces from wood and combined materials in classic or modern styles.	Decorative wells are a stylish element of landscaping that adds coziness and completeness to your outdoor space. We manufacture decorative wells tailored to individual sizes and designs, considering the style of your house, garden, or terrace.\r\n\r\nAvailable options include: classic wooden wells, modern minimalist models, decorative wells with roofs, crane imitations, flower beds, or decorative buckets. The structures can be used as a decorative cover for a real well, as a flower bed, or as a standalone design element.\r\n\r\nWe use high-quality wood, moisture-resistant coatings, and reliable hardware, ensuring the durability of the product even with outdoor use. Painting in any color, brushing, artificial aging, or modern smooth finishes are possible.	Decorative Wells for Your Yard	Stylish decorative wells for gardens and yards. Custom sizes, quality materials, diverse designs. Order from us!	[]	[]	\N
\.


--
-- Data for Name: site_settings; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.site_settings (key, value, description, created_at, updated_at) FROM stdin;
contacts	{"email": "user3@example.com", "hours": "Пн-Пт: 09:00-18:00", "phone": "+380 (67) 000-00-00", "address": "вул. Сонячна, 22, Київ, Україна"}	Контакти	2026-03-19 11:02:02.868+00	2026-03-19 11:02:05.604055+00
seo_home	{"title": "Світлиця Майстра — двері, меблі та вікна на замовлення", "description": "Сімейна майстерня, що створює авторські двері, меблі та вікна з акцентом на матеріал, функцію і довговічність."}	SEO головної	2026-03-19 11:02:02.868+00	2026-03-19 11:02:05.604055+00
ai_chat_system_prompt	"Ти цифровий помічник майстерні. Відповідай українською, допомагай підібрати послугу та збирай дані для заявки без вигаданих обіцянок."	Prompt для AI чату	2026-03-19 11:02:02.868+00	2026-03-19 11:02:05.604055+00
hero	{"title": "Живе дерево у вашому домі", "subtitle": "Двері, меблі та дерев'яні вироби ручної роботи на замовлення", "cta_primary": "Залишити заявку", "cta_secondary": "Наші роботи"}	Головний екран (hero)	2026-04-11 08:41:06.956828+00	2026-04-11 08:41:06.956828+00
seo	{"og_image": "", "site_name": "Світлиця Майстра", "default_title": "Світлиця — вироби з дерева на замовлення", "default_description": "Двері, меблі та реставрація з натурального дерева. Виготовляємо на замовлення у Києві."}	SEO налаштування	2026-04-11 08:41:06.956828+00	2026-04-11 08:41:06.956828+00
admin_notification_settings	{"settings": {"deadline": {"push": true, "email": true, "sound": true}, "new_comment": {"push": true, "email": true, "sound": true}, "new_inquiry": {"push": true, "email": true, "sound": true}, "new_message": {"push": true, "email": true, "sound": true}, "status_change": {"push": true, "email": true, "sound": true}}, "emailAddress": "user1@example.com"}	Admin notifications channels preferences	2026-03-01 11:08:03.984135+00	2026-03-01 11:15:42.559431+00
\.


--
-- Data for Name: styles; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.styles (slug, label_uk, label_en, sort_order, is_active, created_at, updated_at) FROM stdin;
модерн	модерн	\N	0	t	2026-04-20 20:58:49.430937+00	2026-04-20 20:58:49.430937+00
Індустріальний	Індустріальний	\N	0	t	2026-04-20 20:58:49.430937+00	2026-04-20 20:58:49.430937+00
Лофт	Лофт	\N	0	t	2026-04-20 20:58:49.430937+00	2026-04-20 20:58:49.430937+00
Кабінетний	Кабінетний	\N	0	t	2026-04-20 20:58:49.430937+00	2026-04-20 20:58:49.430937+00
Скандинавський	Скандинавський	\N	0	t	2026-04-20 20:58:49.430937+00	2026-04-20 20:58:49.430937+00
скандинавський	скандинавський	\N	0	t	2026-04-20 20:58:49.430937+00	2026-04-20 20:58:49.430937+00
класика	класика	\N	0	t	2026-04-20 20:58:49.430937+00	2026-04-20 20:58:49.430937+00
лофт	лофт	\N	0	t	2026-04-20 20:58:49.430937+00	2026-04-20 20:58:49.430937+00
Мінімалізм	Мінімалізм	Minimalism	0	t	2026-04-20 20:58:49.430937+00	2026-04-20 20:58:49.430937+00
сучасний	сучасний	modern	0	t	2026-04-20 20:58:49.430937+00	2026-04-20 20:58:49.430937+00
сучасна класика	сучасна класика	modern classic	0	t	2026-04-20 20:58:49.430937+00	2026-04-20 20:58:49.430937+00
теплий сучасний	теплий сучасний	warm modern	0	t	2026-04-20 20:58:49.430937+00	2026-04-20 20:58:49.430937+00
Класичний	Класичний	Classic	0	t	2026-04-20 20:58:49.430937+00	2026-04-20 20:58:49.430937+00
Теплий	Теплий	Warm	0	t	2026-04-26 19:35:58.540685+00	2026-04-26 19:35:58.540685+00
мінімалізм	мінімалізм	minimalism	0	t	2026-04-20 20:58:49.430937+00	2026-04-20 20:58:49.430937+00
\.


--
-- Data for Name: support_chats; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.support_chats (id, user_id, order_id, subject, channel, status, preferred_contact, created_at, updated_at, last_message_at, resolved_at) FROM stdin;
a0b9537e-3ab9-4884-8845-589e61abe748	1294efc1-c1fb-4a94-8cdb-e6572001d4fd	\N	Тест	internal	resolved	\N	2026-03-16 20:49:30.952664+00	2026-04-10 21:43:38.719708+00	2026-03-16 20:50:45.416+00	2026-04-10 21:43:38.316+00
\.


--
-- Data for Name: support_messages; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.support_messages (id, chat_id, sender_type, sender_id, content, is_read, created_at) FROM stdin;
7201f57b-0732-441d-a3d2-0f884c31a39b	a0b9537e-3ab9-4884-8845-589e61abe748	client	1294efc1-c1fb-4a94-8cdb-e6572001d4fd	Тест Тест	t	2026-03-16 20:49:31.042639+00
677d17fe-9152-4714-974f-c333d919cdd3	a0b9537e-3ab9-4884-8845-589e61abe748	client	1294efc1-c1fb-4a94-8cdb-e6572001d4fd	Вау	t	2026-03-16 20:49:52.201074+00
98f065b1-a4a4-4820-bab8-3039eb1acc1c	a0b9537e-3ab9-4884-8845-589e61abe748	client	1294efc1-c1fb-4a94-8cdb-e6572001d4fd	Вау	t	2026-03-16 20:49:52.805616+00
e3179346-8136-4013-8fcd-04034653f11a	a0b9537e-3ab9-4884-8845-589e61abe748	admin	197bbb2c-8ee8-40bf-94c0-6309f0afae43	пкепк	t	2026-03-16 20:50:45.616045+00
\.


--
-- Data for Name: team_members; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.team_members (id, name, name_en, role, role_en, bio, bio_en, photo_url, sort_order, is_visible, created_at, updated_at) FROM stdin;
8f89e5ce-6b32-412d-a043-34241dc94ece	Марина С.	\N	Керівниця проєктів	\N	\N	\N	https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=800&q=80	0	t	2026-04-20 14:00:34.918647+00	2026-04-20 14:00:34.918647+00
0009758d-7adf-4557-97b0-65148d67a346	Андрій К.	\N	Головний майстер	\N	\N	\N	https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=800&q=80	1	t	2026-04-20 14:00:34.918647+00	2026-04-20 14:00:34.918647+00
2184477a-40b9-4b48-8f58-d1ea69f46863	Михайло Коваль	\N	Головний майстер	\N	\N	\N	\N	2	t	2026-04-20 14:00:34.918647+00	2026-04-20 14:00:34.918647+00
71e197af-671d-4418-9655-3231e34175c4	Оксана Литвин	\N	Дизайнер	\N	\N	\N	\N	3	t	2026-04-20 14:00:34.918647+00	2026-04-20 14:00:34.918647+00
099da079-1810-49ea-b5f2-c206556fc1d8	Василь Гончар	\N	Майстер-столяр	\N	\N	\N	\N	4	t	2026-04-20 14:00:34.918647+00	2026-04-20 14:00:34.918647+00
\.


--
-- Data for Name: testimonials; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.testimonials (id, author_name, author_location, content, rating, is_visible, created_at, content_en, product_id, author_location_en) FROM stdin;
20000000-0000-4000-8000-000000000001	Олена К.	Київ	Двері вийшли саме такими, як ми хотіли: важкі, теплі й дуже акуратні в деталях.	5	t	2026-03-19 11:02:02.868+00	The doors turned out exactly as we wanted: heavy, warm, and very neat in the details.	\N	\N
20000000-0000-4000-8000-000000000002	Сергій М.	Львів	Команда допомогла з ергономікою кухні, і тепер нею реально зручно користуватися щодня.	5	t	2026-03-19 11:02:02.868+00	The team helped with the kitchen's ergonomics, and now it's truly comfortable to use every day.	\N	\N
20000000-0000-4000-8000-000000000003	Ірина П.	Дніпро	Після монтажу вікон стало значно тихіше, а оздоблення зробили дуже чисто.	4	t	2026-03-19 11:02:02.868+00	After the installation, it became significantly quieter, and the finishing was done very neatly.	\N	\N
c1000000-0000-0000-0000-000000000001	Олена К.	Київ	Замовляли міжкімнатні двері для нової квартири. Усе зробили точно в строк, якість відмінна — рівні стики, петлі не скриплять. Майстер при монтажі пояснив усе доступно. Рекомендую.	5	t	2026-04-11 08:41:06.956828+00	We ordered interior doors for our new apartment. Everything was done right on time, the quality is excellent — the joints are even, and the hinges don't squeak. The craftsman explained everything clearly during the installation. I recommend them.	\N	\N
c1000000-0000-0000-0000-000000000002	Андрій В.	Бровари	Замовив кухонний острів. Хлопці самі запропонували рішення, яке ми навіть не розглядали — вийшло набагато функціональніше. Якість дерева чудова, полотно рівне.	5	t	2026-04-11 08:41:06.956828+00	I ordered a kitchen island. The guys suggested a solution that we hadn't even considered — it turned out to be much more functional. The quality of the wood is excellent, and the surface is smooth.	\N	\N
c1000000-0000-0000-0000-000000000003	Наталія Р.	Київ	Реставрували стару шафу-антикваріат. Боялась, що результат буде «як нова» у поганому сенсі — але зберегли характер і патину, просто зміцнили і вкрили маслом. Дуже задоволена.	5	t	2026-04-11 08:41:06.956828+00	We restored an old antique wardrobe. I was afraid the result would be "like new" in a bad way — but they preserved the character and patina, just reinforced it and covered it with oil. I am very satisfied.	\N	\N
c1000000-0000-0000-0000-000000000004	Максим Г.	Вишгород	Замовляв вбудовану шафу до стелі. Вимірювали двічі, щоб врахувати нерівності стін — і підійшло ідеально. Монтаж за один день, прибрали за собою. Все культурно і якісно.	5	t	2026-04-11 08:41:06.956828+00	I ordered a built-in wardrobe to the ceiling. They measured twice to account for the uneven walls — and it fit perfectly. Installation took just one day, and they cleaned up after themselves. Everything was done with care and quality.	\N	\N
c1000000-0000-0000-0000-000000000005	Ірина С.	Київ	Брали дубовий стелаж для домашньої бібліотеки. Довго шукала щось з масиву і не пластику — тут все серйозно, дерево живе. Вже рік стоїть, нічого не розхиталось.	5	t	2026-04-11 08:41:06.956828+00	We purchased an oak shelf for our home library. I searched for a long time for something made of solid wood, not plastic — here, everything is serious; the wood is alive. It's been a year, and nothing has wobbled.	\N	\N
c1000000-0000-0000-0000-000000000006	Сергій М.	Ірпінь	Дерев'яні вікна на заміну старих. Монтаж чистий, нічого не пошкодили на укосах. Тягу взимку перевірив — нема. Дерево дихає, у кімнаті приємніший мікроклімат.	4	t	2026-04-11 08:41:06.956828+00	Wooden windows to replace the old ones. The installation was clean, nothing was damaged on the reveals. I checked the draft in winter — none. The wood breathes, creating a more pleasant microclimate in the room.	\N	\N
\.


--
-- Data for Name: user_profiles; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.user_profiles (id, display_name, avatar_url, bio, account_types, email_preferences, created_at, last_seen_at) FROM stdin;
1294efc1-c1fb-4a94-8cdb-e6572001d4fd	sashatataryn09	\N	\N	{}	{}	2026-02-28 10:25:35.256268+00	2026-02-28 10:25:35.256268+00
48d80079-6c68-4792-9d85-c8f4fee7f1fe	oleksandr.tataryn.dev	\N	\N	{}	{}	2026-04-21 10:00:12.886597+00	2026-04-21 10:00:12.886597+00
\.


--
-- Data for Name: wishlist_items; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.wishlist_items (id, user_id, product_id, created_at) FROM stdin;
a7ee55c5-aa8d-496c-ac96-02869d3a92ce	197bbb2c-8ee8-40bf-94c0-6309f0afae43	e09c6dd8-ca1f-4407-943c-b8c8cee5a3c3	2026-05-04 07:46:33.285689+00
a9eceb5b-09e1-47ab-b75c-1d5db25c974d	197bbb2c-8ee8-40bf-94c0-6309f0afae43	29b0aef4-1b15-41ed-a6ff-df4d6423103f	2026-05-04 07:46:37.800878+00
80e3bf6d-ab4d-45a5-b87b-785559dbe351	1294efc1-c1fb-4a94-8cdb-e6572001d4fd	a37ec2e6-3d62-4aee-91a4-404e84d05bbb	2026-04-11 08:50:07.049795+00
227a6739-9de0-4906-93a2-710a0cf7e95c	1294efc1-c1fb-4a94-8cdb-e6572001d4fd	b1000000-0000-0000-0000-000000000001	2026-04-11 08:50:05.474542+00
8faa6f90-3070-4596-b0e7-a27beb9e8643	1294efc1-c1fb-4a94-8cdb-e6572001d4fd	29b0aef4-1b15-41ed-a6ff-df4d6423103f	2026-04-11 08:50:08.32469+00
\.


--
-- Name: invoice_number_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.invoice_number_seq', 1, false);


--
-- Name: order_number_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.order_number_seq', 2, true);


--
-- Name: audit_log audit_log_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_log
    ADD CONSTRAINT audit_log_pkey PRIMARY KEY (id);


--
-- Name: blog_categories blog_categories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.blog_categories
    ADD CONSTRAINT blog_categories_pkey PRIMARY KEY (id);


--
-- Name: blog_categories blog_categories_slug_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.blog_categories
    ADD CONSTRAINT blog_categories_slug_key UNIQUE (slug);


--
-- Name: blog_posts blog_posts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.blog_posts
    ADD CONSTRAINT blog_posts_pkey PRIMARY KEY (id);


--
-- Name: blog_posts blog_posts_slug_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.blog_posts
    ADD CONSTRAINT blog_posts_slug_key UNIQUE (slug);


--
-- Name: certificates certificates_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.certificates
    ADD CONSTRAINT certificates_pkey PRIMARY KEY (id);


--
-- Name: client_invitations client_invitations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.client_invitations
    ADD CONSTRAINT client_invitations_pkey PRIMARY KEY (id);


--
-- Name: client_invitations client_invitations_status_valid; Type: CHECK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE public.client_invitations
    ADD CONSTRAINT client_invitations_status_valid CHECK ((status = ANY (ARRAY['pending'::text, 'accepted'::text, 'expired'::text, 'revoked'::text]))) NOT VALID;


--
-- Name: company_info company_info_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_info
    ADD CONSTRAINT company_info_pkey PRIMARY KEY (id);


--
-- Name: contacts contacts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.contacts
    ADD CONSTRAINT contacts_pkey PRIMARY KEY (id);


--
-- Name: deal_messages deal_messages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deal_messages
    ADD CONSTRAINT deal_messages_pkey PRIMARY KEY (id);


--
-- Name: deal_stage_history deal_stage_history_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deal_stage_history
    ADD CONSTRAINT deal_stage_history_pkey PRIMARY KEY (id);


--
-- Name: deals deals_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deals
    ADD CONSTRAINT deals_pkey PRIMARY KEY (id);


--
-- Name: deals deals_value_nonneg; Type: CHECK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE public.deals
    ADD CONSTRAINT deals_value_nonneg CHECK (((value IS NULL) OR (value >= (0)::numeric))) NOT VALID;


--
-- Name: faq_categories faq_categories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.faq_categories
    ADD CONSTRAINT faq_categories_pkey PRIMARY KEY (id);


--
-- Name: faq_categories faq_categories_slug_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.faq_categories
    ADD CONSTRAINT faq_categories_slug_key UNIQUE (slug);


--
-- Name: faq_items faq_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.faq_items
    ADD CONSTRAINT faq_items_pkey PRIMARY KEY (id);


--
-- Name: formula_components formula_components_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.formula_components
    ADD CONSTRAINT formula_components_pkey PRIMARY KEY (id);


--
-- Name: inquiries inquiries_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inquiries
    ADD CONSTRAINT inquiries_pkey PRIMARY KEY (id);


--
-- Name: materials materials_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.materials
    ADD CONSTRAINT materials_pkey PRIMARY KEY (slug);


--
-- Name: newsletter_subscribers newsletter_email_shape; Type: CHECK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE public.newsletter_subscribers
    ADD CONSTRAINT newsletter_email_shape CHECK ((email ~* '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$'::text)) NOT VALID;


--
-- Name: newsletter_subscribers newsletter_subscribers_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.newsletter_subscribers
    ADD CONSTRAINT newsletter_subscribers_email_key UNIQUE (email);


--
-- Name: newsletter_subscribers newsletter_subscribers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.newsletter_subscribers
    ADD CONSTRAINT newsletter_subscribers_pkey PRIMARY KEY (id);


--
-- Name: order_messages order_messages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_messages
    ADD CONSTRAINT order_messages_pkey PRIMARY KEY (id);


--
-- Name: order_status_history order_status_history_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_status_history
    ADD CONSTRAINT order_status_history_pkey PRIMARY KEY (id);


--
-- Name: orders orders_order_number_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key UNIQUE (order_number);


--
-- Name: orders orders_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (id);


--
-- Name: price_formulas price_formulas_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.price_formulas
    ADD CONSTRAINT price_formulas_name_key UNIQUE (name);


--
-- Name: price_formulas price_formulas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.price_formulas
    ADD CONSTRAINT price_formulas_pkey PRIMARY KEY (id);


--
-- Name: price_presets price_presets_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.price_presets
    ADD CONSTRAINT price_presets_name_key UNIQUE (name);


--
-- Name: price_presets price_presets_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.price_presets
    ADD CONSTRAINT price_presets_pkey PRIMARY KEY (id);


--
-- Name: product_categories product_categories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_categories
    ADD CONSTRAINT product_categories_pkey PRIMARY KEY (id);


--
-- Name: product_categories product_categories_slug_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_categories
    ADD CONSTRAINT product_categories_slug_key UNIQUE (slug);


--
-- Name: product_materials product_materials_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_materials
    ADD CONSTRAINT product_materials_pkey PRIMARY KEY (product_id, material_slug);


--
-- Name: product_styles product_styles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_styles
    ADD CONSTRAINT product_styles_pkey PRIMARY KEY (product_id, style_slug);


--
-- Name: products products_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (id);


--
-- Name: products products_price_from_nonneg; Type: CHECK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE public.products
    ADD CONSTRAINT products_price_from_nonneg CHECK (((price_from IS NULL) OR (price_from >= (0)::numeric))) NOT VALID;


--
-- Name: products products_slug_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key UNIQUE (slug);


--
-- Name: rate_limit_events rate_limit_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rate_limit_events
    ADD CONSTRAINT rate_limit_events_pkey PRIMARY KEY (key, created_at);


--
-- Name: saved_configurations saved_configurations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.saved_configurations
    ADD CONSTRAINT saved_configurations_pkey PRIMARY KEY (id);


--
-- Name: service_categories service_categories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.service_categories
    ADD CONSTRAINT service_categories_pkey PRIMARY KEY (id);


--
-- Name: service_categories service_categories_slug_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.service_categories
    ADD CONSTRAINT service_categories_slug_key UNIQUE (slug);


--
-- Name: services services_duration_from_positive; Type: CHECK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE public.services
    ADD CONSTRAINT services_duration_from_positive CHECK (((duration_days_from IS NULL) OR (duration_days_from > 0))) NOT VALID;


--
-- Name: services services_duration_to_gte_from; Type: CHECK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE public.services
    ADD CONSTRAINT services_duration_to_gte_from CHECK (((duration_days_to IS NULL) OR (duration_days_from IS NULL) OR (duration_days_to >= duration_days_from))) NOT VALID;


--
-- Name: services services_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.services
    ADD CONSTRAINT services_pkey PRIMARY KEY (id);


--
-- Name: services services_slug_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.services
    ADD CONSTRAINT services_slug_key UNIQUE (slug);


--
-- Name: site_settings site_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.site_settings
    ADD CONSTRAINT site_settings_pkey PRIMARY KEY (key);


--
-- Name: styles styles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styles
    ADD CONSTRAINT styles_pkey PRIMARY KEY (slug);


--
-- Name: support_chats support_chats_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_chats
    ADD CONSTRAINT support_chats_pkey PRIMARY KEY (id);


--
-- Name: support_messages support_messages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_messages
    ADD CONSTRAINT support_messages_pkey PRIMARY KEY (id);


--
-- Name: team_members team_members_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.team_members
    ADD CONSTRAINT team_members_pkey PRIMARY KEY (id);


--
-- Name: testimonials testimonials_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.testimonials
    ADD CONSTRAINT testimonials_pkey PRIMARY KEY (id);


--
-- Name: user_profiles user_profiles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_profiles
    ADD CONSTRAINT user_profiles_pkey PRIMARY KEY (id);


--
-- Name: wishlist_items wishlist_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wishlist_items
    ADD CONSTRAINT wishlist_items_pkey PRIMARY KEY (id);


--
-- Name: wishlist_items wishlist_items_user_id_product_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wishlist_items
    ADD CONSTRAINT wishlist_items_user_id_product_id_key UNIQUE (user_id, product_id);


--
-- Name: blog_posts_category_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX blog_posts_category_idx ON public.blog_posts USING btree (category);


--
-- Name: contacts_activity_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX contacts_activity_idx ON public.contacts USING btree (last_activity_at DESC);


--
-- Name: contacts_email_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX contacts_email_idx ON public.contacts USING btree (email);


--
-- Name: contacts_phone_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX contacts_phone_idx ON public.contacts USING btree (phone);


--
-- Name: contacts_user_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX contacts_user_idx ON public.contacts USING btree (linked_user_id);


--
-- Name: deal_messages_deal_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX deal_messages_deal_idx ON public.deal_messages USING btree (deal_id, created_at);


--
-- Name: deal_messages_unread_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX deal_messages_unread_idx ON public.deal_messages USING btree (is_read, sender_type);


--
-- Name: deal_stage_history_deal_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX deal_stage_history_deal_idx ON public.deal_stage_history USING btree (deal_id, created_at);


--
-- Name: deals_contact_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX deals_contact_idx ON public.deals USING btree (contact_id);


--
-- Name: deals_inquiry_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX deals_inquiry_idx ON public.deals USING btree (inquiry_id);


--
-- Name: deals_order_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX deals_order_idx ON public.deals USING btree (order_id);


--
-- Name: deals_stage_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX deals_stage_idx ON public.deals USING btree (stage);


--
-- Name: deals_updated_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX deals_updated_idx ON public.deals USING btree (updated_at DESC);


--
-- Name: faq_items_category_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX faq_items_category_idx ON public.faq_items USING btree (category);


--
-- Name: faq_items_category_sort_order_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX faq_items_category_sort_order_idx ON public.faq_items USING btree (category, sort_order);


--
-- Name: idx_audit_log_actor_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_audit_log_actor_created ON public.audit_log USING btree (actor_id, created_at DESC);


--
-- Name: idx_audit_log_actor_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_audit_log_actor_id ON public.audit_log USING btree (actor_id);


--
-- Name: idx_audit_log_record_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_audit_log_record_id ON public.audit_log USING btree (record_id);


--
-- Name: idx_audit_log_table_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_audit_log_table_created ON public.audit_log USING btree (table_name, created_at DESC);


--
-- Name: idx_blog_posts_category; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_blog_posts_category ON public.blog_posts USING btree (category, is_published, published_at DESC);


--
-- Name: idx_blog_posts_category_published; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_blog_posts_category_published ON public.blog_posts USING btree (category, is_published);


--
-- Name: idx_blog_posts_featured; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_blog_posts_featured ON public.blog_posts USING btree (is_featured, published_at DESC);


--
-- Name: idx_blog_posts_fts; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_blog_posts_fts ON public.blog_posts USING gin (to_tsvector('simple'::regconfig, ((((COALESCE(title, ''::text) || ' '::text) || COALESCE(excerpt, ''::text)) || ' '::text) || COALESCE(content, ''::text))));


--
-- Name: idx_blog_posts_published; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_blog_posts_published ON public.blog_posts USING btree (is_published, published_at DESC) WHERE (is_published = true);


--
-- Name: idx_blog_posts_published_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_blog_posts_published_at ON public.blog_posts USING btree (is_published, published_at DESC);


--
-- Name: idx_blog_posts_related_product; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_blog_posts_related_product ON public.blog_posts USING btree (related_product_id);


--
-- Name: idx_blog_posts_related_service; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_blog_posts_related_service ON public.blog_posts USING btree (related_service_id);


--
-- Name: idx_blog_posts_slug; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_blog_posts_slug ON public.blog_posts USING btree (slug);


--
-- Name: idx_blog_posts_tags_gin; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_blog_posts_tags_gin ON public.blog_posts USING gin (tags);


--
-- Name: idx_blog_posts_updated_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_blog_posts_updated_at ON public.blog_posts USING btree (updated_at DESC);


--
-- Name: idx_certificates_published; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_certificates_published ON public.certificates USING btree (sort_order) WHERE (is_published = true);


--
-- Name: idx_client_invitations_email; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_client_invitations_email ON public.client_invitations USING btree (email);


--
-- Name: idx_client_invitations_inquiry; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_client_invitations_inquiry ON public.client_invitations USING btree (inquiry_id);


--
-- Name: idx_client_invitations_invited_by; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_client_invitations_invited_by ON public.client_invitations USING btree (invited_by);


--
-- Name: idx_contacts_linked_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_contacts_linked_user ON public.contacts USING btree (linked_user_id);


--
-- Name: idx_deal_messages_deal; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_deal_messages_deal ON public.deal_messages USING btree (deal_id);


--
-- Name: idx_deal_messages_sender; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_deal_messages_sender ON public.deal_messages USING btree (sender_id);


--
-- Name: idx_deal_messages_unread; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_deal_messages_unread ON public.deal_messages USING btree (deal_id) WHERE (is_read = false);


--
-- Name: idx_deal_stage_history_created_by; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_deal_stage_history_created_by ON public.deal_stage_history USING btree (created_by);


--
-- Name: idx_deal_stage_history_deal; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_deal_stage_history_deal ON public.deal_stage_history USING btree (deal_id);


--
-- Name: idx_deals_contact; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_deals_contact ON public.deals USING btree (contact_id);


--
-- Name: idx_deals_inquiry; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_deals_inquiry ON public.deals USING btree (inquiry_id);


--
-- Name: idx_deals_order; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_deals_order ON public.deals USING btree (order_id);


--
-- Name: idx_deals_stage_updated; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_deals_stage_updated ON public.deals USING btree (stage, updated_at DESC);


--
-- Name: idx_faq_items_published; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_faq_items_published ON public.faq_items USING btree (category, sort_order) WHERE (is_published = true);


--
-- Name: idx_formula_components_formula; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_formula_components_formula ON public.formula_components USING btree (formula_id);


--
-- Name: idx_formula_components_formula_order; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_formula_components_formula_order ON public.formula_components USING btree (formula_id, sort_order);


--
-- Name: idx_formula_components_preset; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_formula_components_preset ON public.formula_components USING btree (preset_id);


--
-- Name: idx_inquiries_contact_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_inquiries_contact_id ON public.inquiries USING btree (contact_id);


--
-- Name: idx_inquiries_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_inquiries_created_at ON public.inquiries USING btree (created_at DESC);


--
-- Name: idx_inquiries_email; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_inquiries_email ON public.inquiries USING btree (email) WHERE (email IS NOT NULL);


--
-- Name: idx_inquiries_phone; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_inquiries_phone ON public.inquiries USING btree (phone) WHERE (phone IS NOT NULL);


--
-- Name: idx_inquiries_status_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_inquiries_status_created ON public.inquiries USING btree (status, created_at DESC);


--
-- Name: idx_newsletter_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_newsletter_active ON public.newsletter_subscribers USING btree (subscribed_at DESC) WHERE (status = 'active'::text);


--
-- Name: idx_order_messages_order; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_order_messages_order ON public.order_messages USING btree (order_id);


--
-- Name: idx_order_messages_order_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_order_messages_order_created ON public.order_messages USING btree (order_id, created_at);


--
-- Name: idx_order_messages_sender; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_order_messages_sender ON public.order_messages USING btree (sender_id);


--
-- Name: idx_order_messages_unread; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_order_messages_unread ON public.order_messages USING btree (order_id) WHERE (is_read = false);


--
-- Name: idx_order_status_history_created_by; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_order_status_history_created_by ON public.order_status_history USING btree (created_by);


--
-- Name: idx_order_status_history_order; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_order_status_history_order ON public.order_status_history USING btree (order_id, created_at);


--
-- Name: idx_orders_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_orders_created_at ON public.orders USING btree (created_at DESC);


--
-- Name: idx_orders_inquiry; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_orders_inquiry ON public.orders USING btree (inquiry_id);


--
-- Name: idx_orders_priority; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_orders_priority ON public.orders USING btree (priority, created_at DESC);


--
-- Name: idx_orders_product; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_orders_product ON public.orders USING btree (product_id) WHERE (product_id IS NOT NULL);


--
-- Name: idx_orders_status_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_orders_status_created ON public.orders USING btree (status, created_at DESC);


--
-- Name: idx_orders_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_orders_user ON public.orders USING btree (user_id);


--
-- Name: idx_orders_user_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_orders_user_status ON public.orders USING btree (user_id, status, created_at DESC);


--
-- Name: idx_price_formulas_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_price_formulas_active ON public.price_formulas USING btree (product_type, is_active);


--
-- Name: idx_price_presets_category; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_price_presets_category ON public.price_presets USING btree (category);


--
-- Name: idx_price_presets_variable_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX idx_price_presets_variable_key ON public.price_presets USING btree (variable_key);


--
-- Name: idx_products_active_sort; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_products_active_sort ON public.products USING btree (sort_order, priority) WHERE (status = 'active'::public.product_status);


--
-- Name: idx_products_category; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_products_category ON public.products USING btree (category, status, sort_order);


--
-- Name: idx_products_category_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_products_category_status ON public.products USING btree (category, status);


--
-- Name: idx_products_featured; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_products_featured ON public.products USING btree (is_featured) WHERE (is_featured = true);


--
-- Name: idx_products_formula; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_products_formula ON public.products USING btree (formula_id);


--
-- Name: idx_products_images_gin; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_products_images_gin ON public.products USING gin (images);


--
-- Name: idx_products_materials_gin; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_products_materials_gin ON public.products USING gin (materials);


--
-- Name: idx_products_priority; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_products_priority ON public.products USING btree (priority DESC, created_at DESC);


--
-- Name: idx_products_sort; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_products_sort ON public.products USING btree (sort_order);


--
-- Name: idx_products_style_gin; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_products_style_gin ON public.products USING gin (style);


--
-- Name: idx_rate_limit_events_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_rate_limit_events_created_at ON public.rate_limit_events USING btree (created_at);


--
-- Name: idx_saved_configurations_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_saved_configurations_user ON public.saved_configurations USING btree (user_id);


--
-- Name: idx_services_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_services_active ON public.services USING btree (sort_order) WHERE (is_active = true);


--
-- Name: idx_services_active_sort; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_services_active_sort ON public.services USING btree (is_active, sort_order);


--
-- Name: idx_services_category; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_services_category ON public.services USING btree (category);


--
-- Name: idx_services_featured_sort; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_services_featured_sort ON public.services USING btree (is_featured, sort_order);


--
-- Name: idx_services_gallery_gin; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_services_gallery_gin ON public.services USING gin (gallery);


--
-- Name: idx_services_sort; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_services_sort ON public.services USING btree (sort_order);


--
-- Name: idx_support_chats_order; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_support_chats_order ON public.support_chats USING btree (order_id);


--
-- Name: idx_support_chats_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_support_chats_status ON public.support_chats USING btree (status, last_message_at DESC);


--
-- Name: idx_support_chats_status_last_msg; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_support_chats_status_last_msg ON public.support_chats USING btree (status, last_message_at DESC);


--
-- Name: idx_support_chats_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_support_chats_user ON public.support_chats USING btree (user_id, status);


--
-- Name: idx_support_chats_user_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_support_chats_user_status ON public.support_chats USING btree (user_id, status, last_message_at DESC);


--
-- Name: idx_support_messages_chat; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_support_messages_chat ON public.support_messages USING btree (chat_id, created_at);


--
-- Name: idx_support_messages_sender; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_support_messages_sender ON public.support_messages USING btree (sender_id);


--
-- Name: idx_support_messages_unread; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_support_messages_unread ON public.support_messages USING btree (chat_id, is_read) WHERE (is_read = false);


--
-- Name: idx_testimonials_product; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_testimonials_product ON public.testimonials USING btree (product_id);


--
-- Name: idx_testimonials_visible; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_testimonials_visible ON public.testimonials USING btree (is_visible);


--
-- Name: idx_user_profiles_account_types_gin; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_user_profiles_account_types_gin ON public.user_profiles USING gin (account_types);


--
-- Name: idx_user_profiles_last_seen; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_user_profiles_last_seen ON public.user_profiles USING btree (last_seen_at DESC);


--
-- Name: idx_wishlist_items_product; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_wishlist_items_product ON public.wishlist_items USING btree (product_id);


--
-- Name: idx_wishlist_items_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_wishlist_items_user ON public.wishlist_items USING btree (user_id);


--
-- Name: inquiries_contact_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX inquiries_contact_id_idx ON public.inquiries USING btree (contact_id);


--
-- Name: newsletter_subscribers_status_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX newsletter_subscribers_status_idx ON public.newsletter_subscribers USING btree (status);


--
-- Name: newsletter_subscribers_subscribed_at_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX newsletter_subscribers_subscribed_at_idx ON public.newsletter_subscribers USING btree (subscribed_at DESC);


--
-- Name: product_materials_material_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX product_materials_material_idx ON public.product_materials USING btree (material_slug);


--
-- Name: product_styles_style_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX product_styles_style_idx ON public.product_styles USING btree (style_slug);


--
-- Name: products_category_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX products_category_idx ON public.products USING btree (category);


--
-- Name: services_active_sort_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX services_active_sort_idx ON public.services USING btree (is_active, sort_order);


--
-- Name: services_category_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX services_category_idx ON public.services USING btree (category);


--
-- Name: uniq_certificates_title_issuer; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uniq_certificates_title_issuer ON public.certificates USING btree (title, issuer);


--
-- Name: uniq_client_invitations_token_hash; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uniq_client_invitations_token_hash ON public.client_invitations USING btree (token_hash);


--
-- Name: uniq_contacts_email_lower; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uniq_contacts_email_lower ON public.contacts USING btree (lower(email)) WHERE (email IS NOT NULL);


--
-- Name: uniq_contacts_phone; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uniq_contacts_phone ON public.contacts USING btree (phone) WHERE (phone IS NOT NULL);


--
-- Name: uniq_wishlist_user_product; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uniq_wishlist_user_product ON public.wishlist_items USING btree (user_id, product_id);


--
-- Name: support_messages after_support_message_insert; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER after_support_message_insert AFTER INSERT ON public.support_messages FOR EACH ROW EXECUTE FUNCTION public.update_support_chat_last_message();


--
-- Name: inquiries audit_inquiries_trigger; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER audit_inquiries_trigger AFTER INSERT OR DELETE OR UPDATE ON public.inquiries FOR EACH ROW EXECUTE FUNCTION public.audit_trigger_function();


--
-- Name: orders audit_orders_trigger; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER audit_orders_trigger AFTER INSERT OR DELETE OR UPDATE ON public.orders FOR EACH ROW EXECUTE FUNCTION public.audit_trigger_function();


--
-- Name: price_formulas audit_price_formulas_trigger; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER audit_price_formulas_trigger AFTER INSERT OR DELETE OR UPDATE ON public.price_formulas FOR EACH ROW EXECUTE FUNCTION public.audit_trigger_function();


--
-- Name: price_presets audit_price_presets_trigger; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER audit_price_presets_trigger AFTER INSERT OR DELETE OR UPDATE ON public.price_presets FOR EACH ROW EXECUTE FUNCTION public.audit_trigger_function();


--
-- Name: blog_posts blog_set_published_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER blog_set_published_at BEFORE INSERT OR UPDATE ON public.blog_posts FOR EACH ROW EXECUTE FUNCTION public.set_blog_post_metadata();


--
-- Name: deals deals_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER deals_updated_at BEFORE UPDATE ON public.deals FOR EACH ROW EXECUTE FUNCTION public.touch_deals_updated_at();


--
-- Name: orders order_status_history_log_insert; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER order_status_history_log_insert AFTER INSERT ON public.orders FOR EACH ROW EXECUTE FUNCTION public.log_order_status_change();


--
-- Name: orders order_status_history_log_update; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER order_status_history_log_update AFTER UPDATE OF status ON public.orders FOR EACH ROW EXECUTE FUNCTION public.log_order_status_change();


--
-- Name: products products_sync_materials_junction; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER products_sync_materials_junction AFTER INSERT OR UPDATE OF materials ON public.products FOR EACH ROW EXECUTE FUNCTION public.sync_product_material_junction();


--
-- Name: products products_sync_styles_junction; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER products_sync_styles_junction AFTER INSERT OR UPDATE OF style ON public.products FOR EACH ROW EXECUTE FUNCTION public.sync_product_style_junction();


--
-- Name: services services_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER services_updated_at BEFORE UPDATE ON public.services FOR EACH ROW EXECUTE FUNCTION public.touch_services_updated_at();


--
-- Name: blog_posts set_blog_posts_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER set_blog_posts_updated_at BEFORE UPDATE ON public.blog_posts FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: formula_components set_formula_components_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER set_formula_components_updated_at BEFORE UPDATE ON public.formula_components FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: orders set_orders_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER set_orders_updated_at BEFORE UPDATE ON public.orders FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: price_formulas set_price_formulas_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER set_price_formulas_updated_at BEFORE UPDATE ON public.price_formulas FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: price_presets set_price_presets_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER set_price_presets_updated_at BEFORE UPDATE ON public.price_presets FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: products set_products_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER set_products_updated_at BEFORE UPDATE ON public.products FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: services set_services_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER set_services_updated_at BEFORE UPDATE ON public.services FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: site_settings set_site_settings_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER set_site_settings_updated_at BEFORE UPDATE ON public.site_settings FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: support_chats set_support_chats_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER set_support_chats_updated_at BEFORE UPDATE ON public.support_chats FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: blog_categories trg_blog_categories_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_blog_categories_updated_at BEFORE UPDATE ON public.blog_categories FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: blog_posts trg_blog_posts_published_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_blog_posts_published_at BEFORE INSERT OR UPDATE OF is_published, published_at ON public.blog_posts FOR EACH ROW EXECUTE FUNCTION public.set_blog_published_at();


--
-- Name: blog_posts trg_blog_posts_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_blog_posts_updated_at BEFORE UPDATE ON public.blog_posts FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: certificates trg_certificates_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_certificates_updated_at BEFORE UPDATE ON public.certificates FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: company_info trg_company_info_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_company_info_updated_at BEFORE UPDATE ON public.company_info FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: deals trg_deals_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_deals_updated_at BEFORE UPDATE ON public.deals FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: faq_categories trg_faq_categories_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_faq_categories_updated_at BEFORE UPDATE ON public.faq_categories FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: faq_items trg_faq_items_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_faq_items_updated_at BEFORE UPDATE ON public.faq_items FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: formula_components trg_formula_components_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_formula_components_updated_at BEFORE UPDATE ON public.formula_components FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: orders trg_orders_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_orders_updated_at BEFORE UPDATE ON public.orders FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: price_formulas trg_price_formulas_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_price_formulas_updated_at BEFORE UPDATE ON public.price_formulas FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: price_presets trg_price_presets_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_price_presets_updated_at BEFORE UPDATE ON public.price_presets FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: product_categories trg_product_categories_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_product_categories_updated_at BEFORE UPDATE ON public.product_categories FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: products trg_products_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_products_updated_at BEFORE UPDATE ON public.products FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: service_categories trg_service_categories_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_service_categories_updated_at BEFORE UPDATE ON public.service_categories FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: services trg_services_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_services_updated_at BEFORE UPDATE ON public.services FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: site_settings trg_site_settings_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_site_settings_updated_at BEFORE UPDATE ON public.site_settings FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: support_chats trg_support_chats_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_support_chats_updated_at BEFORE UPDATE ON public.support_chats FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: team_members trg_team_members_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_team_members_updated_at BEFORE UPDATE ON public.team_members FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: blog_posts trigger_blog_published_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trigger_blog_published_at BEFORE UPDATE ON public.blog_posts FOR EACH ROW EXECUTE FUNCTION public.set_blog_published_at();


--
-- Name: blog_posts trigger_blog_published_at_insert; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trigger_blog_published_at_insert BEFORE INSERT ON public.blog_posts FOR EACH ROW EXECUTE FUNCTION public.set_blog_published_at_on_insert();


--
-- Name: audit_log audit_log_actor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

-- DISABLED-FK: ALTER TABLE ONLY public.audit_log
-- DISABLED-FK:     ADD CONSTRAINT audit_log_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES auth.users(id) ON DELETE SET NULL;


--
-- Name: blog_posts blog_posts_category_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.blog_posts
    ADD CONSTRAINT blog_posts_category_fkey FOREIGN KEY (category) REFERENCES public.blog_categories(slug) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: blog_posts blog_posts_related_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.blog_posts
    ADD CONSTRAINT blog_posts_related_product_id_fkey FOREIGN KEY (related_product_id) REFERENCES public.products(id) ON DELETE SET NULL;


--
-- Name: blog_posts blog_posts_related_service_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.blog_posts
    ADD CONSTRAINT blog_posts_related_service_id_fkey FOREIGN KEY (related_service_id) REFERENCES public.services(id) ON DELETE SET NULL;


--
-- Name: client_invitations client_invitations_inquiry_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.client_invitations
    ADD CONSTRAINT client_invitations_inquiry_id_fkey FOREIGN KEY (inquiry_id) REFERENCES public.inquiries(id) ON DELETE SET NULL;


--
-- Name: client_invitations client_invitations_invited_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

-- DISABLED-FK: ALTER TABLE ONLY public.client_invitations
-- DISABLED-FK:     ADD CONSTRAINT client_invitations_invited_by_fkey FOREIGN KEY (invited_by) REFERENCES auth.users(id) ON DELETE SET NULL;


--
-- Name: contacts contacts_linked_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

-- DISABLED-FK: ALTER TABLE ONLY public.contacts
-- DISABLED-FK:     ADD CONSTRAINT contacts_linked_user_id_fkey FOREIGN KEY (linked_user_id) REFERENCES auth.users(id) ON DELETE SET NULL;


--
-- Name: deal_messages deal_messages_deal_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deal_messages
    ADD CONSTRAINT deal_messages_deal_id_fkey FOREIGN KEY (deal_id) REFERENCES public.deals(id) ON DELETE CASCADE;


--
-- Name: deal_messages deal_messages_sender_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

-- DISABLED-FK: ALTER TABLE ONLY public.deal_messages
-- DISABLED-FK:     ADD CONSTRAINT deal_messages_sender_id_fkey FOREIGN KEY (sender_id) REFERENCES auth.users(id) ON DELETE SET NULL;


--
-- Name: deal_stage_history deal_stage_history_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

-- DISABLED-FK: ALTER TABLE ONLY public.deal_stage_history
-- DISABLED-FK:     ADD CONSTRAINT deal_stage_history_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;


--
-- Name: deal_stage_history deal_stage_history_deal_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deal_stage_history
    ADD CONSTRAINT deal_stage_history_deal_id_fkey FOREIGN KEY (deal_id) REFERENCES public.deals(id) ON DELETE CASCADE;


--
-- Name: deals deals_contact_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deals
    ADD CONSTRAINT deals_contact_id_fkey FOREIGN KEY (contact_id) REFERENCES public.contacts(id) ON DELETE RESTRICT;


--
-- Name: deals deals_inquiry_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deals
    ADD CONSTRAINT deals_inquiry_id_fkey FOREIGN KEY (inquiry_id) REFERENCES public.inquiries(id) ON DELETE SET NULL;


--
-- Name: deals deals_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deals
    ADD CONSTRAINT deals_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE SET NULL;


--
-- Name: faq_items faq_items_category_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.faq_items
    ADD CONSTRAINT faq_items_category_fkey FOREIGN KEY (category) REFERENCES public.faq_categories(slug) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: inquiries fk_inquiries_contact; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inquiries
    ADD CONSTRAINT fk_inquiries_contact FOREIGN KEY (contact_id) REFERENCES public.contacts(id) ON DELETE SET NULL;


--
-- Name: services fk_services_category; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.services
    ADD CONSTRAINT fk_services_category FOREIGN KEY (category) REFERENCES public.service_categories(slug) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: formula_components formula_components_formula_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.formula_components
    ADD CONSTRAINT formula_components_formula_id_fkey FOREIGN KEY (formula_id) REFERENCES public.price_formulas(id) ON DELETE CASCADE;


--
-- Name: formula_components formula_components_preset_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.formula_components
    ADD CONSTRAINT formula_components_preset_id_fkey FOREIGN KEY (preset_id) REFERENCES public.price_presets(id) ON DELETE SET NULL;


--
-- Name: inquiries inquiries_contact_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inquiries
    ADD CONSTRAINT inquiries_contact_id_fkey FOREIGN KEY (contact_id) REFERENCES public.contacts(id) ON DELETE SET NULL;


--
-- Name: order_messages order_messages_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_messages
    ADD CONSTRAINT order_messages_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE CASCADE;


--
-- Name: order_messages order_messages_sender_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

-- DISABLED-FK: ALTER TABLE ONLY public.order_messages
-- DISABLED-FK:     ADD CONSTRAINT order_messages_sender_id_fkey FOREIGN KEY (sender_id) REFERENCES auth.users(id) ON DELETE SET NULL;


--
-- Name: order_status_history order_status_history_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

-- DISABLED-FK: ALTER TABLE ONLY public.order_status_history
-- DISABLED-FK:     ADD CONSTRAINT order_status_history_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;


--
-- Name: order_status_history order_status_history_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_status_history
    ADD CONSTRAINT order_status_history_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE CASCADE;


--
-- Name: orders orders_inquiry_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_inquiry_id_fkey FOREIGN KEY (inquiry_id) REFERENCES public.inquiries(id) ON DELETE SET NULL;


--
-- Name: orders orders_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE SET NULL;


--
-- Name: orders orders_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

-- DISABLED-FK: ALTER TABLE ONLY public.orders
-- DISABLED-FK:     ADD CONSTRAINT orders_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE SET NULL;


--
-- Name: product_materials product_materials_material_slug_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_materials
    ADD CONSTRAINT product_materials_material_slug_fkey FOREIGN KEY (material_slug) REFERENCES public.materials(slug) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: product_materials product_materials_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_materials
    ADD CONSTRAINT product_materials_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: product_styles product_styles_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_styles
    ADD CONSTRAINT product_styles_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: product_styles product_styles_style_slug_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_styles
    ADD CONSTRAINT product_styles_style_slug_fkey FOREIGN KEY (style_slug) REFERENCES public.styles(slug) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: products products_category_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_category_fkey FOREIGN KEY (category) REFERENCES public.product_categories(slug) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: products products_formula_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_formula_id_fkey FOREIGN KEY (formula_id) REFERENCES public.price_formulas(id) ON DELETE SET NULL;


--
-- Name: saved_configurations saved_configurations_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

-- DISABLED-FK: ALTER TABLE ONLY public.saved_configurations
-- DISABLED-FK:     ADD CONSTRAINT saved_configurations_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: services services_category_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.services
    ADD CONSTRAINT services_category_fkey FOREIGN KEY (category) REFERENCES public.service_categories(slug) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: support_chats support_chats_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_chats
    ADD CONSTRAINT support_chats_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE SET NULL;


--
-- Name: support_chats support_chats_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

-- DISABLED-FK: ALTER TABLE ONLY public.support_chats
-- DISABLED-FK:     ADD CONSTRAINT support_chats_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: support_messages support_messages_chat_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_messages
    ADD CONSTRAINT support_messages_chat_id_fkey FOREIGN KEY (chat_id) REFERENCES public.support_chats(id) ON DELETE CASCADE;


--
-- Name: support_messages support_messages_sender_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

-- DISABLED-FK: ALTER TABLE ONLY public.support_messages
-- DISABLED-FK:     ADD CONSTRAINT support_messages_sender_id_fkey FOREIGN KEY (sender_id) REFERENCES auth.users(id) ON DELETE SET NULL;


--
-- Name: testimonials testimonials_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.testimonials
    ADD CONSTRAINT testimonials_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE SET NULL;


--
-- Name: user_profiles user_profiles_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

-- DISABLED-FK: ALTER TABLE ONLY public.user_profiles
-- DISABLED-FK:     ADD CONSTRAINT user_profiles_id_fkey FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: wishlist_items wishlist_items_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wishlist_items
    ADD CONSTRAINT wishlist_items_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: wishlist_items wishlist_items_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

-- DISABLED-FK: ALTER TABLE ONLY public.wishlist_items
-- DISABLED-FK:     ADD CONSTRAINT wishlist_items_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: contacts Admin full access on contacts; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Admin full access on contacts" ON public.contacts TO authenticated USING (true) WITH CHECK (true);


--
-- Name: deal_messages Admin full access on deal_messages; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Admin full access on deal_messages" ON public.deal_messages TO authenticated USING (true) WITH CHECK (true);


--
-- Name: deal_stage_history Admin full access on deal_stage_history; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Admin full access on deal_stage_history" ON public.deal_stage_history TO authenticated USING (true) WITH CHECK (true);


--
-- Name: deals Admin full access on deals; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Admin full access on deals" ON public.deals TO authenticated USING (true) WITH CHECK (true);


--
-- Name: materials Admin write materials; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Admin write materials" ON public.materials TO authenticated USING (true) WITH CHECK (true);


--
-- Name: product_materials Admin write product_materials; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Admin write product_materials" ON public.product_materials TO authenticated USING (true) WITH CHECK (true);


--
-- Name: product_styles Admin write product_styles; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Admin write product_styles" ON public.product_styles TO authenticated USING (true) WITH CHECK (true);


--
-- Name: styles Admin write styles; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Admin write styles" ON public.styles TO authenticated USING (true) WITH CHECK (true);


--
-- Name: blog_categories Public read active blog cats; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Public read active blog cats" ON public.blog_categories FOR SELECT USING ((is_active = true));


--
-- Name: faq_categories Public read active faq cats; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Public read active faq cats" ON public.faq_categories FOR SELECT USING ((is_active = true));


--
-- Name: product_categories Public read active product cats; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Public read active product cats" ON public.product_categories FOR SELECT USING ((is_active = true));


--
-- Name: service_categories Public read active service cats; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Public read active service cats" ON public.service_categories FOR SELECT USING ((is_active = true));


--
-- Name: materials Public read materials; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Public read materials" ON public.materials FOR SELECT USING (true);


--
-- Name: product_materials Public read product_materials; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Public read product_materials" ON public.product_materials FOR SELECT USING (true);


--
-- Name: product_styles Public read product_styles; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Public read product_styles" ON public.product_styles FOR SELECT USING (true);


--
-- Name: certificates Public read published certificates; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Public read published certificates" ON public.certificates FOR SELECT USING ((is_published = true));


--
-- Name: faq_items Public read published faq; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Public read published faq" ON public.faq_items FOR SELECT USING ((is_published = true));


--
-- Name: styles Public read styles; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Public read styles" ON public.styles FOR SELECT USING (true);


--
-- Name: team_members Public read visible team; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Public read visible team" ON public.team_members FOR SELECT USING ((is_visible = true));


--
-- Name: certificates Service role full access certificates; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Service role full access certificates" ON public.certificates USING (true) WITH CHECK (true);


--
-- Name: faq_items Service role full access faq; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Service role full access faq" ON public.faq_items USING (true) WITH CHECK (true);


--
-- Name: newsletter_subscribers Service role full access newsletter; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Service role full access newsletter" ON public.newsletter_subscribers USING (true) WITH CHECK (true);


--
-- Name: blog_categories Service role full blog cats; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Service role full blog cats" ON public.blog_categories USING (true) WITH CHECK (true);


--
-- Name: faq_categories Service role full faq cats; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Service role full faq cats" ON public.faq_categories USING (true) WITH CHECK (true);


--
-- Name: product_categories Service role full product cats; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Service role full product cats" ON public.product_categories USING (true) WITH CHECK (true);


--
-- Name: rate_limit_events Service role full rate limit events; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Service role full rate limit events" ON public.rate_limit_events USING (true) WITH CHECK (true);


--
-- Name: service_categories Service role full service cats; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Service role full service cats" ON public.service_categories USING (true) WITH CHECK (true);


--
-- Name: team_members Service role full team; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Service role full team" ON public.team_members USING (true) WITH CHECK (true);


--
-- Name: wishlist_items Users manage own wishlist; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users manage own wishlist" ON public.wishlist_items USING ((auth.uid() = user_id)) WITH CHECK ((auth.uid() = user_id));


--
-- Name: audit_log; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.audit_log ENABLE ROW LEVEL SECURITY;

--
-- Name: blog_categories; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.blog_categories ENABLE ROW LEVEL SECURITY;

--
-- Name: blog_posts; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.blog_posts ENABLE ROW LEVEL SECURITY;

--
-- Name: blog_posts blog_posts_admin_all; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY blog_posts_admin_all ON public.blog_posts TO service_role USING (true) WITH CHECK (true);


--
-- Name: blog_posts blog_posts_authenticated_read_all; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY blog_posts_authenticated_read_all ON public.blog_posts FOR SELECT TO authenticated USING (true);


--
-- Name: blog_posts blog_posts_owner_write; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY blog_posts_owner_write ON public.blog_posts TO authenticated USING (true) WITH CHECK (true);


--
-- Name: blog_posts blog_posts_public_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY blog_posts_public_read ON public.blog_posts FOR SELECT TO authenticated, anon USING ((is_published = true));


--
-- Name: blog_posts blog_public_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY blog_public_read ON public.blog_posts FOR SELECT USING ((is_published = true));


--
-- Name: blog_posts blog_service_role; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY blog_service_role ON public.blog_posts USING ((auth.role() = 'service_role'::text)) WITH CHECK ((auth.role() = 'service_role'::text));


--
-- Name: certificates; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.certificates ENABLE ROW LEVEL SECURITY;

--
-- Name: client_invitations; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.client_invitations ENABLE ROW LEVEL SECURITY;

--
-- Name: client_invitations client_invitations_service_role; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY client_invitations_service_role ON public.client_invitations USING ((auth.role() = 'service_role'::text)) WITH CHECK ((auth.role() = 'service_role'::text));


--
-- Name: company_info; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.company_info ENABLE ROW LEVEL SECURITY;

--
-- Name: company_info company_info_public_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY company_info_public_read ON public.company_info FOR SELECT USING (true);


--
-- Name: company_info company_info_service_role; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY company_info_service_role ON public.company_info USING ((auth.role() = 'service_role'::text)) WITH CHECK ((auth.role() = 'service_role'::text));


--
-- Name: contacts; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.contacts ENABLE ROW LEVEL SECURITY;

--
-- Name: deal_messages; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.deal_messages ENABLE ROW LEVEL SECURITY;

--
-- Name: deal_stage_history; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.deal_stage_history ENABLE ROW LEVEL SECURITY;

--
-- Name: deals; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.deals ENABLE ROW LEVEL SECURITY;

--
-- Name: faq_categories; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.faq_categories ENABLE ROW LEVEL SECURITY;

--
-- Name: faq_items; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.faq_items ENABLE ROW LEVEL SECURITY;

--
-- Name: formula_components; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.formula_components ENABLE ROW LEVEL SECURITY;

--
-- Name: inquiries; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.inquiries ENABLE ROW LEVEL SECURITY;

--
-- Name: inquiries inquiries_owner_delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY inquiries_owner_delete ON public.inquiries FOR DELETE USING ((auth.role() = 'authenticated'::text));


--
-- Name: inquiries inquiries_owner_read_update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY inquiries_owner_read_update ON public.inquiries FOR SELECT USING ((auth.role() = 'authenticated'::text));


--
-- Name: inquiries inquiries_owner_update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY inquiries_owner_update ON public.inquiries FOR UPDATE USING ((auth.role() = 'authenticated'::text)) WITH CHECK ((auth.role() = 'authenticated'::text));


--
-- Name: inquiries inquiries_public_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY inquiries_public_insert ON public.inquiries FOR INSERT WITH CHECK (true);


--
-- Name: materials; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.materials ENABLE ROW LEVEL SECURITY;

--
-- Name: newsletter_subscribers; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.newsletter_subscribers ENABLE ROW LEVEL SECURITY;

--
-- Name: order_messages; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.order_messages ENABLE ROW LEVEL SECURITY;

--
-- Name: order_messages order_messages_client_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY order_messages_client_insert ON public.order_messages FOR INSERT WITH CHECK (((sender_type = 'client'::public.order_message_sender_type) AND (sender_id = auth.uid()) AND (EXISTS ( SELECT 1
   FROM public.orders
  WHERE ((orders.id = order_messages.order_id) AND (orders.user_id = auth.uid()) AND (orders.status <> 'archived'::public.order_status))))));


--
-- Name: order_messages order_messages_client_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY order_messages_client_read ON public.order_messages FOR SELECT USING ((EXISTS ( SELECT 1
   FROM public.orders
  WHERE ((orders.id = order_messages.order_id) AND (orders.user_id = auth.uid()) AND (orders.status <> 'archived'::public.order_status)))));


--
-- Name: order_status_history; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.order_status_history ENABLE ROW LEVEL SECURITY;

--
-- Name: order_status_history order_status_history_client_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY order_status_history_client_read ON public.order_status_history FOR SELECT USING (((is_visible_to_client = true) AND (EXISTS ( SELECT 1
   FROM public.orders
  WHERE ((orders.id = order_status_history.order_id) AND (orders.user_id = auth.uid()) AND (orders.status <> 'archived'::public.order_status))))));


--
-- Name: orders; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;

--
-- Name: orders orders_client_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY orders_client_read ON public.orders FOR SELECT USING (((auth.uid() = user_id) AND (status <> 'archived'::public.order_status)));


--
-- Name: orders orders_client_update_self; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY orders_client_update_self ON public.orders FOR UPDATE USING ((auth.uid() = user_id)) WITH CHECK ((auth.uid() = user_id));


--
-- Name: price_formulas; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.price_formulas ENABLE ROW LEVEL SECURITY;

--
-- Name: price_presets; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.price_presets ENABLE ROW LEVEL SECURITY;

--
-- Name: product_categories; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.product_categories ENABLE ROW LEVEL SECURITY;

--
-- Name: product_materials; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.product_materials ENABLE ROW LEVEL SECURITY;

--
-- Name: product_styles; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.product_styles ENABLE ROW LEVEL SECURITY;

--
-- Name: products; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;

--
-- Name: products products_authenticated_read_all; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY products_authenticated_read_all ON public.products FOR SELECT TO authenticated USING (true);


--
-- Name: products products_public_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY products_public_read ON public.products FOR SELECT TO authenticated, anon USING ((status = 'active'::public.product_status));


--
-- Name: products products_service_role_write; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY products_service_role_write ON public.products USING ((auth.role() = 'service_role'::text)) WITH CHECK ((auth.role() = 'service_role'::text));


--
-- Name: rate_limit_events; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.rate_limit_events ENABLE ROW LEVEL SECURITY;

--
-- Name: saved_configurations; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.saved_configurations ENABLE ROW LEVEL SECURITY;

--
-- Name: service_categories; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.service_categories ENABLE ROW LEVEL SECURITY;

--
-- Name: services; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.services ENABLE ROW LEVEL SECURITY;

--
-- Name: services services_owner_write; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY services_owner_write ON public.services USING ((auth.role() = 'authenticated'::text)) WITH CHECK ((auth.role() = 'authenticated'::text));


--
-- Name: services services_public_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY services_public_read ON public.services FOR SELECT USING (true);


--
-- Name: services services_service_role; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY services_service_role ON public.services USING ((auth.role() = 'service_role'::text)) WITH CHECK ((auth.role() = 'service_role'::text));


--
-- Name: site_settings; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.site_settings ENABLE ROW LEVEL SECURITY;

--
-- Name: site_settings site_settings_owner_all; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY site_settings_owner_all ON public.site_settings USING ((auth.role() = 'authenticated'::text)) WITH CHECK ((auth.role() = 'authenticated'::text));


--
-- Name: styles; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.styles ENABLE ROW LEVEL SECURITY;

--
-- Name: support_chats; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.support_chats ENABLE ROW LEVEL SECURITY;

--
-- Name: support_chats support_chats_owner_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY support_chats_owner_insert ON public.support_chats FOR INSERT TO authenticated WITH CHECK ((auth.uid() = user_id));


--
-- Name: support_chats support_chats_owner_select; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY support_chats_owner_select ON public.support_chats FOR SELECT TO authenticated USING ((auth.uid() = user_id));


--
-- Name: support_chats support_chats_owner_update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY support_chats_owner_update ON public.support_chats FOR UPDATE TO authenticated USING ((auth.uid() = user_id));


--
-- Name: support_chats support_chats_service_role; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY support_chats_service_role ON public.support_chats USING ((auth.role() = 'service_role'::text)) WITH CHECK ((auth.role() = 'service_role'::text));


--
-- Name: support_messages; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.support_messages ENABLE ROW LEVEL SECURITY;

--
-- Name: support_messages support_messages_owner_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY support_messages_owner_insert ON public.support_messages FOR INSERT TO authenticated WITH CHECK (((sender_type = 'client'::public.support_message_sender) AND (sender_id = auth.uid()) AND (EXISTS ( SELECT 1
   FROM public.support_chats
  WHERE ((support_chats.id = support_messages.chat_id) AND (support_chats.user_id = auth.uid()))))));


--
-- Name: support_messages support_messages_owner_select; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY support_messages_owner_select ON public.support_messages FOR SELECT TO authenticated USING ((EXISTS ( SELECT 1
   FROM public.support_chats
  WHERE ((support_chats.id = support_messages.chat_id) AND (support_chats.user_id = auth.uid())))));


--
-- Name: support_messages support_messages_service_role; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY support_messages_service_role ON public.support_messages USING ((auth.role() = 'service_role'::text)) WITH CHECK ((auth.role() = 'service_role'::text));


--
-- Name: team_members; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.team_members ENABLE ROW LEVEL SECURITY;

--
-- Name: testimonials; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.testimonials ENABLE ROW LEVEL SECURITY;

--
-- Name: testimonials testimonials_owner_write; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY testimonials_owner_write ON public.testimonials USING ((auth.role() = 'authenticated'::text)) WITH CHECK ((auth.role() = 'authenticated'::text));


--
-- Name: testimonials testimonials_public_read_visible; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY testimonials_public_read_visible ON public.testimonials FOR SELECT USING (((is_visible = true) OR (auth.role() = 'authenticated'::text)));


--
-- Name: user_profiles; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.user_profiles ENABLE ROW LEVEL SECURITY;

--
-- Name: wishlist_items; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.wishlist_items ENABLE ROW LEVEL SECURITY;

--
-- PostgreSQL database dump complete
--

\unrestrict 8FSZ6kOs6Eip6bDpdJR3kFolF0qz1Dr8hvHz1iRPonmMNUSWUJKvFcCnCGDcfP6


-- ============================================================
--  Admin user seed (added by anonymize-dump.py)
-- ============================================================
INSERT INTO auth.users (id, email)
VALUES ('00000000-0000-0000-0000-00000000a001', 'admin@svitlytsya.local')
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.user_profiles (id, display_name, account_types)
VALUES ('00000000-0000-0000-0000-00000000a001', 'Admin', ARRAY['admin'])
ON CONFLICT (id) DO UPDATE
SET display_name = EXCLUDED.display_name,
    account_types = EXCLUDED.account_types;
