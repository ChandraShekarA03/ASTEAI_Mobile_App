-- ASTEAI Supabase setup
-- Run this in the Supabase SQL editor.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  role text not null default 'buyer' check (role in ('buyer', 'expert', 'admin')),
  account_status text not null default 'pendingApproval' check (account_status in ('pendingApproval', 'active', 'suspended', 'banned', 'deleted')),
  is_verified boolean not null default false,
  language_code text not null default 'en',
  currency_code text not null default 'USD',
  last_route text not null default '/',
  onboarding_completed boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists profiles_set_updated_at on public.profiles;
create trigger profiles_set_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  user_role text := coalesce(new.raw_user_meta_data->>'role', 'buyer');
  user_status text := coalesce(new.raw_user_meta_data->>'account_status', 'pendingApproval');
  user_verified boolean := coalesce((new.raw_user_meta_data->>'is_verified')::boolean, false);
  user_language text := coalesce(new.raw_user_meta_data->>'language_code', 'en');
  user_currency text := coalesce(new.raw_user_meta_data->>'currency_code', 'USD');
  user_last_route text := coalesce(new.raw_user_meta_data->>'last_route', '/');
  user_onboarding boolean := coalesce((new.raw_user_meta_data->>'onboarding_completed')::boolean, false);
begin
  insert into public.profiles (
    id,
    role,
    account_status,
    is_verified,
    language_code,
    currency_code,
    last_route,
    onboarding_completed
  ) values (
    new.id,
    user_role,
    user_status,
    user_verified,
    user_language,
    user_currency,
    user_last_route,
    user_onboarding
  )
  on conflict (id) do update set
    role = excluded.role,
    account_status = excluded.account_status,
    is_verified = excluded.is_verified,
    language_code = excluded.language_code,
    currency_code = excluded.currency_code,
    last_route = excluded.last_route,
    onboarding_completed = excluded.onboarding_completed,
    updated_at = now();

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

create policy "Profiles are readable by owner"
  on public.profiles
  for select
  using (auth.uid() = id or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  ));

create policy "Profiles are updatable by owner"
  on public.profiles
  for update
  using (auth.uid() = id or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  ))
  with check (auth.uid() = id or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  ));

create policy "Profiles are insertable by auth trigger"
  on public.profiles
  for insert
  with check (auth.uid() = id or auth.role() = 'service_role');

create table if not exists public.buyer_projects (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  summary text not null default '',
  status text not null default 'draft' check (status in ('draft', 'open', 'active', 'paused', 'cancelled', 'completed')),
  budget_min numeric(12,2) not null default 0,
  budget_max numeric(12,2) not null default 0,
  proposal_count integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.buyer_projects enable row level security;

drop trigger if exists buyer_projects_set_updated_at on public.buyer_projects;
create trigger buyer_projects_set_updated_at
before update on public.buyer_projects
for each row execute function public.set_updated_at();

create policy "Buyer projects are readable by owner"
  on public.buyer_projects
  for select
  using (auth.uid() = owner_id or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  ));

create policy "Buyer projects are insertable by owner"
  on public.buyer_projects
  for insert
  with check (auth.uid() = owner_id or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  ));

create policy "Buyer projects are updatable by owner"
  on public.buyer_projects
  for update
  using (auth.uid() = owner_id or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  ))
  with check (auth.uid() = owner_id or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  ));

create policy "Buyer projects are deletable by owner"
  on public.buyer_projects
  for delete
  using (auth.uid() = owner_id or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  ));

create table if not exists public.buyer_proposals (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  project_id uuid not null references public.buyer_projects(id) on delete cascade,
  expert_id uuid not null references auth.users(id) on delete cascade,
  expert_name text not null default '',
  proposed_rate text not null default '0',
  estimated_days text not null default '0',
  summary text not null default '',
  status text not null default 'pending' check (status in ('pending', 'accepted', 'rejected', 'withdrawn')),
  attachment_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.buyer_proposals enable row level security;

drop trigger if exists buyer_proposals_set_updated_at on public.buyer_proposals;
create trigger buyer_proposals_set_updated_at
before update on public.buyer_proposals
for each row execute function public.set_updated_at();

create policy "Buyer proposals are readable by owner"
  on public.buyer_proposals
  for select
  using (auth.uid() = owner_id or auth.uid() = expert_id or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  ));

create policy "Buyer proposals are insertable by buyer expert or admin"
  on public.buyer_proposals
  for insert
  with check (auth.uid() = owner_id or auth.uid() = expert_id or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  ));

create policy "Buyer proposals are updatable by owner or expert"
  on public.buyer_proposals
  for update
  using (auth.uid() = owner_id or auth.uid() = expert_id or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  ))
  with check (auth.uid() = owner_id or auth.uid() = expert_id or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  ));

create table if not exists public.conversations (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  participant_id uuid not null references auth.users(id) on delete cascade,
  participant_name text not null default '',
  last_message text not null default '',
  last_message_time timestamptz not null default now(),
  unread_count integer not null default 0,
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.conversations enable row level security;

drop trigger if exists conversations_set_updated_at on public.conversations;
create trigger conversations_set_updated_at
before update on public.conversations
for each row execute function public.set_updated_at();

create policy "Conversations are readable by owner"
  on public.conversations
  for select
  using (auth.uid() = user_id or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  ));

create policy "Conversations are insertable by owner"
  on public.conversations
  for insert
  with check (auth.uid() = user_id or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  ));

create policy "Conversations are updatable by owner"
  on public.conversations
  for update
  using (auth.uid() = user_id or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  ))
  with check (auth.uid() = user_id or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  ));

create table if not exists public.wallet_balance (
  user_id uuid primary key references auth.users(id) on delete cascade,
  escrow_balance numeric(12,2) not null default 0,
  available_balance numeric(12,2) not null default 0,
  total_earned numeric(12,2) not null default 0,
  currency text not null default 'USD',
  updated_at timestamptz not null default now()
);

alter table public.wallet_balance enable row level security;

drop trigger if exists wallet_balance_set_updated_at on public.wallet_balance;
create trigger wallet_balance_set_updated_at
before update on public.wallet_balance
for each row execute function public.set_updated_at();

create policy "Wallet balance is readable by owner"
  on public.wallet_balance
  for select
  using (auth.uid() = user_id or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  ));

create policy "Wallet balance is writable by owner"
  on public.wallet_balance
  for all
  using (auth.uid() = user_id or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  ))
  with check (auth.uid() = user_id or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  ));

create table if not exists public.wallet_transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  type text not null check (type in ('income', 'expense', 'escrow_hold', 'escrow_release')),
  amount numeric(12,2) not null,
  description text not null default '',
  contract_id text,
  created_at timestamptz not null default now()
);

alter table public.wallet_transactions enable row level security;

create policy "Wallet transactions are readable by owner"
  on public.wallet_transactions
  for select
  using (auth.uid() = user_id or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  ));

create policy "Wallet transactions are insertable by owner"
  on public.wallet_transactions
  for insert
  with check (auth.uid() = user_id or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  ));

create table if not exists public.project_opportunities (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  summary text not null default '',
  budget_min numeric(12,2) not null default 0,
  budget_max numeric(12,2) not null default 0,
  duration text not null default 'Not specified',
  skills_tags text[] not null default '{}',
  proposal_count integer not null default 0,
  is_urgent boolean not null default false,
  buyer_verified boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.project_opportunities enable row level security;

drop trigger if exists project_opportunities_set_updated_at on public.project_opportunities;
create trigger project_opportunities_set_updated_at
before update on public.project_opportunities
for each row execute function public.set_updated_at();

create policy "Project opportunities are readable by authenticated users"
  on public.project_opportunities
  for select
  using (auth.uid() is not null);

create policy "Project opportunities are writable by admin"
  on public.project_opportunities
  for all
  using (exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  ))
  with check (exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  ));

create table if not exists public.expert_services (
  id uuid primary key default gen_random_uuid(),
  expert_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  description text not null default '',
  base_price numeric(12,2) not null default 0,
  duration text not null default 'Not specified',
  deliverables text[] not null default '{}',
  rating numeric(3,2) not null default 0,
  review_count integer not null default 0,
  total_orders integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.expert_services enable row level security;

drop trigger if exists expert_services_set_updated_at on public.expert_services;
create trigger expert_services_set_updated_at
before update on public.expert_services
for each row execute function public.set_updated_at();

create policy "Expert services are readable by authenticated users"
  on public.expert_services
  for select
  using (auth.uid() is not null);

create policy "Expert services are writable by owner or admin"
  on public.expert_services
  for all
  using (auth.uid() = expert_id or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  ))
  with check (auth.uid() = expert_id or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  ));

create table if not exists public.expert_earnings_profiles (
  expert_id uuid primary key references auth.users(id) on delete cascade,
  total_earned numeric(12,2) not null default 0,
  total_paid_out numeric(12,2) not null default 0,
  pending_payout numeric(12,2) not null default 0,
  this_month_earnings numeric(12,2) not null default 0,
  total_proposals_sent integer not null default 0,
  total_contracts_completed integer not null default 0,
  rating numeric(3,2) not null default 0,
  rank text not null default 'Unranked',
  response_time text not null default 'Unknown',
  updated_at timestamptz not null default now()
);

alter table public.expert_earnings_profiles enable row level security;

drop trigger if exists expert_earnings_profiles_set_updated_at on public.expert_earnings_profiles;
create trigger expert_earnings_profiles_set_updated_at
before update on public.expert_earnings_profiles
for each row execute function public.set_updated_at();

create policy "Expert earnings are readable by owner"
  on public.expert_earnings_profiles
  for select
  using (auth.uid() = expert_id or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  ));

create policy "Expert earnings are writable by owner or admin"
  on public.expert_earnings_profiles
  for all
  using (auth.uid() = expert_id or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  ))
  with check (auth.uid() = expert_id or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  ));
