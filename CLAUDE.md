# swap

## プロトタイプ

`/Users/yato/Developer/flutter_apps/daylog_playground` はこのアプリのプロトタイプです。
仕様や実装方針を確認するときに参照してください。

## アーキテクチャ（native-app）

- 単純な CRUD など、Repository のメソッドを呼び出すだけの処理には UseCase を作らない。
- 1つのページでしか使わない部品は、そのページのディレクトリの `components/`（例: `lib/presentations/pages/home_page/components/`）に置く。
- 複数のページや部品から使う部品だけを `lib/presentations/components/` に置く。使う場所が1つになったらページの `components/` に移す。

## バージョニング

セマンティックバージョニング（MAJOR.MINOR.PATCH）に従う。

| バージョン | 例 | 上げるとき |
| --- | --- | --- |
| MAJOR | 14.x.x → 15.0.0 | 互換性のない変更があるとき（API の削除・挙動の変更など） |
| MINOR | 15.1.x → 15.2.0 | 機能を追加したとき |
| PATCH | 15.1.7 → 15.1.8 | バグを修正したとき |

- MAJOR を上げたら MINOR と PATCH は 0 に、MINOR を上げたら PATCH は 0 に戻す。

## 本番の Supabase

- 本番では匿名サインインを有効にしていない（確認済み）。ローカルの `config.toml` の `enable_anonymous_sign_ins = true` と、アプリの kDebugMode 限定の匿名サインインボタンは開発用。本番で匿名サインインが有効になっていないか確かめるよう求めなくてよい。
