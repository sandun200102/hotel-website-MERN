-- Run in Supabase SQL Editor. All tables have RLS enabled; server uses service role key.
create extension if not exists pgcrypto;
create table if not exists public.rooms (id uuid primary key default gen_random_uuid(),name text not null,description text default '',price numeric(12,2) not null default 0,capacity integer not null default 2,image_url text default '',features text[] default '{}',created_at timestamptz default now());
create table if not exists public.media (id uuid primary key default gen_random_uuid(),title text not null,type text not null check(type in ('image','video')),url text not null,created_at timestamptz default now());
create table if not exists public.settings (key text primary key,value text not null default '');
create table if not exists public.bookings (id uuid primary key default gen_random_uuid(),guest_name text not null,email text not null,phone text not null,room_id uuid references public.rooms(id) on delete set null,check_in date not null,check_out date not null,guests integer not null check(guests between 1 and 20),notes text default '',status text not null default 'pending' check(status in ('pending','confirmed','cancelled')),created_at timestamptz default now(),constraint valid_dates check(check_out>check_in));
alter table public.rooms enable row level security;alter table public.media enable row level security;alter table public.settings enable row level security;alter table public.bookings enable row level security;
insert into public.rooms(name,description,price,capacity,image_url,features) select 'Heritage Suite','Elegant colonial-inspired interiors with modern comfort.',32000,2,'https://hotelsinsrilanka.lk/images/10/MqEbkqzTJGbWdFgpMWdl.jpg',array['King bed','Wi-Fi','Breakfast'] where not exists(select 1 from public.rooms);
insert into public.rooms(name,description,price,capacity,image_url,features) select 'Garden Residence','Peaceful garden-facing accommodation.',24500,3,'https://x.cdrst.com/foto/hotel-sf/128a0d57/granderesp/foto-hotel-128a02ad.jpg',array['Garden view','Wi-Fi'] where not exists(select 1 from public.rooms where name='Garden Residence');
insert into public.rooms(name,description,price,capacity,image_url,features) select 'Colonial Deluxe','Classic charm and generous living space.',28500,2,'https://cf.bstatic.com/xdata/images/hotel/max1024x768/575310064.jpg?k=c1ed9f5f781992a3ab923a8c0ae60da7fcf852a4a02a5c3901b42b726e7a8778&o=',array['Air conditioning','Wi-Fi'] where not exists(select 1 from public.rooms where name='Colonial Deluxe');
insert into public.settings(key,value) values('hotel_name','Queenswood Cottage'),('hero_title','Welcome to Queenswood Cottage'),('hero_subtitle','Experience the warmth of Sri Lankan hospitality and timeless elegance.'),('hero_image','https://queenswoodcottage.com/img/assets/117997196.jpg'),('hero_video','') on conflict(key) do nothing;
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
