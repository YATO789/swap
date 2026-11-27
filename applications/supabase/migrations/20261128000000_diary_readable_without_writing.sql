-- 自分がその日の日記を書いていなくても、同じ日記帳のほかの人の日記の本文を読めるようにする。
-- リアクションも、書いていなくても付けられるようにする。

drop policy "自分も書いた日の日記の本文を読める" on public.diary_contents;
-- diaries の select ポリシーも効くので、参加していない日記帳（入る前に書かれた日記を含む）の本文は読めない。
create policy "見える日記の本文を読める" on public.diary_contents
for select to authenticated
using (exists (select 1 from public.diaries d where d.id = diary_id));

-- リアクションを付けられるのは、見えるほかの人の日記だけ。自分の日記には付けない。
drop policy "読めるほかの人の日記にリアクションを付けられる" on public.diary_reactions;
create policy "見えるほかの人の日記にリアクションを付けられる" on public.diary_reactions
for insert to authenticated
with check (
  user_id = (select auth.uid())
  and exists (
    select 1 from public.diaries d
    where d.id = diary_id
      and d.author_id <> (select auth.uid())
  )
);

drop policy "自分のリアクションを付け替えられる" on public.diary_reactions;
create policy "自分のリアクションを付け替えられる" on public.diary_reactions
for update to authenticated
using (user_id = (select auth.uid()))
with check (
  user_id = (select auth.uid())
  and exists (
    select 1 from public.diaries d
    where d.id = diary_id
      and d.author_id <> (select auth.uid())
  )
);

-- もう使わない。
drop function public.wrote_diary_on(uuid, date);
