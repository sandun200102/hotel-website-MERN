-- Run in Supabase SQL Editor. All tables have RLS enabled; server uses service role key.
create extension if not exists pgcrypto;
create table if not exists public.rooms (id uuid primary key default gen_random_uuid(),name text not null,description text default '',price numeric(12,2) not null default 0,capacity integer not null default 2,image_url text default '',features text[] default '{}',created_at timestamptz default now());
create table if not exists public.media (id uuid primary key default gen_random_uuid(),title text not null,type text not null check(type in ('image','video')),url text not null,created_at timestamptz default now());
create table if not exists public.settings (key text primary key,value text not null default '');
create table if not exists public.bookings (id uuid primary key default gen_random_uuid(),guest_name text not null,email text not null,phone text not null,room_id uuid references public.rooms(id) on delete set null,check_in date not null,check_out date not null,guests integer not null check(guests between 1 and 20),notes text default '',status text not null default 'pending' check(status in ('pending','confirmed','cancelled')),created_at timestamptz default now(),constraint valid_dates check(check_out>check_in));
alter table public.rooms enable row level security;alter table public.media enable row level security;alter table public.settings enable row level security;alter table public.bookings enable row level security;
insert into public.rooms(name,description,price,capacity,image_url,features) select 'Heritage Suite','Elegant colonial-inspired interiors with modern comfort.',32000,2,'https://images.unsplash.com/photo-1611892440504-42a792e24d32?w=900&q=85',array['King bed','Wi-Fi','Breakfast'] where not exists(select 1 from public.rooms);
insert into public.rooms(name,description,price,capacity,image_url,features) select 'Garden Residence','Peaceful garden-facing accommodation.',24500,3,'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=900&q=85',array['Garden view','Wi-Fi'] where not exists(select 1 from public.rooms where name='Garden Residence');
insert into public.rooms(name,description,price,capacity,image_url,features) select 'Colonial Deluxe','Classic charm and generous living space.',28500,2,'https://images.unsplash.com/photo-1566665797739-1674de7a421a?w=900&q=85',array['Air conditioning','Wi-Fi'] where not exists(select 1 from public.rooms where name='Colonial Deluxe');
insert into public.settings(key,value) values('hotel_name','Ceylon Heritage'),('hero_title','Where Heritage Meets Tranquility'),('hero_subtitle','Experience the warmth of Sri Lankan hospitality and timeless elegance.'),('hero_image','https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?w=1800&q=85'),('hero_video','') on conflict(key) do nothing;
insert into storage.buckets(id,name,public) values('hotel-media','hotel-media',true) on conflict(id) do nothing;

-- Google review excerpts are admin-curated; no automatic Google API sync.
create table if not exists public.reviews (
 id uuid primary key default gen_random_uuid(),
 author text not null,
 rating integer not null check (rating between 1 and 5),
 comment text not null,
 review_url text default '',
 published_at date,
 created_at timestamptz default now()
);
alter table public.reviews enable row level security;
