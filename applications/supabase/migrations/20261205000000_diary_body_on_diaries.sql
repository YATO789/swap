-- 日記の本文を diary_contents から diaries に移す（1段目）。
--
-- 本文を diary_contents に分けていたのは、ロック中に本文だけを伏せるためだった。
-- 20261128000000 で「日記が見えれば本文も読める」にしたので、分けておく理由がなくなった。
-- diaries の select ポリシー（参加している日記帳の日記を読める）は、今の diary_contents の
-- select ポリシー（見える日記の本文を読める）と同じ範囲なので、本文を読める人は変わらない。
--
-- 1.8.0 以前のアプリは diary_contents(body) で本文を読むので、まだ diary_contents は消さない。
-- 本文は diaries.body を正とし、save_diary で diary_contents.body にも同じ値を書いておく。
-- diaries.body を読むアプリを必須にして古いアプリがいなくなったら、diary_contents を消す（2段目）。

alter table public.diaries add column body text;

update public.diaries d
set body = c.body
from public.diary_contents c
where c.diary_id = d.id;

-- save_diary は日記と本文を必ず一緒に書くので、本文のない日記はないはず。
-- あればここで止まるので、中身を確かめてから当て直す。
alter table public.diaries
  alter column body set not null,
  add constraint diaries_body_check check (char_length(body) between 1 and 1000);

-- save_diary の on conflict で本文を書き換えるので、update を許す列に足す。
grant update (updated_at, title, photo_path, body) on public.diaries to authenticated;

-- 自分の日記を書く。もう書いていればタイトルと本文を書き換える（書いた時刻は変えない）。
-- 古いアプリのために、本文は diary_contents にも書く。
create or replace function public.save_diary(
  p_diary_book_id uuid,
  p_date date,
  p_title text,
  p_body text
)
returns uuid
language plpgsql security invoker set search_path = ''
as $$
declare
  v_id uuid;
begin
  insert into public.diaries (diary_book_id, date, title, body)
  values (p_diary_book_id, p_date, p_title, p_body)
  on conflict (author_id, diary_book_id, date)
  do update set title = excluded.title, body = excluded.body, updated_at = now()
  returning id into v_id;

  insert into public.diary_contents (diary_id, body)
  values (v_id, p_body)
  on conflict (diary_id) do update set body = excluded.body;
  return v_id;
end;
$$;
