create table reviews (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users on delete cascade,
  book_id int not null check (book_id between 0 and 11),
  name text not null,
  stars int not null check (stars between 1 and 5),
  text text not null check (char_length(text) between 1 and 2000),
  created_at timestamptz not null default now()
);
create table orders (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users on delete cascade,
  data jsonb not null,
  created_at timestamptz not null default now()
);
create table user_state (
  user_id uuid primary key references auth.users on delete cascade,
  data jsonb not null
);
alter table reviews enable row level security;
alter table orders enable row level security;
alter table user_state enable row level security;
create policy "read reviews" on reviews for select using (true);
create policy "add own review" on reviews for insert to authenticated with check (auth.uid() = user_id);
create policy "read own orders" on orders for select to authenticated using (auth.uid() = user_id);
create policy "add own order" on orders for insert to authenticated with check (auth.uid() = user_id);
create policy "own state" on user_state for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
grant select on reviews to anon, authenticated;
grant insert on reviews to authenticated;
grant select, insert on orders to authenticated;
grant select, insert, update on user_state to authenticated;
