# Lean 4 で請求額の後方互換性を検証する

架空の SaaS を使った個人の実験です。旧版（V1）のすべての入力について、移行後も請求額が一致するかを Lean 4 で検証します。

| 実験 | 変更 | 結果 |
| --- | --- | --- |
| [V2](Experiments/Regression.lean) | Free を追加し、有料プランの計算を共通化 | 正常版は互換。割引の順序を変えると代表例 4 件は通るが境界例 7 件中 5 件で不一致 |
| [V3](Experiments/Grandfathering.lean) | 既存契約は旧料金、新規契約は新料金にする | 旧料金への移行は互換。新料金へ誤って移すと 86 が 109 になる例がある |
| [V3 の差額割引](Experiments/Compensation.lean) | 新料金への移行時に値上げ分を割引に加える | 全入力で請求額は一致するが料金表が変わる。移行後に利用量を更新すると 88 と 89 に分かれる例がある |
| [V3 の利用量更新](Experiments/UsageChange.lean) | 移行後に利用量だけを任意の値に更新 | 旧料金を引き継ぐ移行では常に V1 と一致。誤移行と差額割引には反例がある |
| [V3 の契約情報と利用実績](Experiments/ContractPreservation.lean) | 請求額が 0 円の契約に限って利用量を消す | 移行直後も利用量の更新後も全入力で同額だが、移行時に 3 件が 0 件になる例がある |
| [V3 の同月中の追加利用](Experiments/Addition.lean) | 同月中の加算と翌月の上書きを比較 | 1 件多く記録して 1 件分を割り引くと、加算では常に同額だが上書きで差が出る。今回のモデルでは両方の操作で常に同額になることと契約情報と利用量の保存が同値 |

## 再現

Git と elan を用意し、elan が提供する `lean` と `lake` が PATH から使えるようにする。Ubuntu 24.04 では `sudo apt-get update` と `sudo apt-get install -y git elan` で準備できる。その他の環境では elan のインストール手順を参照する。初回は Lean と公開依存の取得にネット接続が必要。[elan のインストール手順](https://github.com/leanprover/elan)

新規チェックアウトのルートで実行する。

```sh
elan toolchain install "$(cat lean-toolchain)"
./scripts/reproduce-all.sh
```

個別に実行する場合は、次のコマンドから選ぶ。

```sh
./scripts/reproduce.sh
./scripts/reproduce-grandfathering.sh
./scripts/reproduce-compensation.sh
./scripts/reproduce-usage-change.sh
./scripts/reproduce-contract-preservation.sh
./scripts/reproduce-addition.sh
```

Lean 4.19.0 は `lean-toolchain`、Plausible のコミットは `lakefile.toml` と `lake-manifest.json` で固定している。初回ビルドで Lake がマニフェストに従って依存を取得し、`.lake` に成果物を生成する。上の手順は既存の `.lake` や `lake update` を必要としない。

上から順に V1 と V2（実験 A〜F）、V3 の移行、差額割引、利用量更新後の互換性、契約情報と利用実績の保存、同月中の追加利用を検査します。各スクリプトは単独で実行でき、成功時は末尾に `checks matched the expected outcomes.` と表示します。
最初のスクリプトでは、変更前の証明が失敗することも検査するため、途中で `negative/StaleProof.lean` のエラーを表示します。
[GitHub Actions](.github/workflows/reproduce.yml) では Ubuntu 24.04 のジョブを実験ごとに分けています。

## コードと資料

| ファイル | 内容 |
| --- | --- |
| [Billing/V1.lean](Billing/V1.lean)、[Billing/Cases.lean](Billing/Cases.lean) | V1 の実装、事後条件、証明、固定期待値。V2 着手前のコミットは `68d6b5d7ee7ed480fae81c969dc001b14f41c9fb` |
| [Billing/V2.lean](Billing/V2.lean)、[Billing/Checks.lean](Billing/Checks.lean) | 正常版と修正後の共通実装、V1 入力の写像、互換性、テスト |
| [Experiments/Regression.lean](Experiments/Regression.lean)、[Experiments/Search.lean](Experiments/Search.lean) | 回帰の注入、反例、Plausible の生成条件 |
| [Experiments/Refactor.lean](Experiments/Refactor.lean)、[negative/StaleProof.lean](negative/StaleProof.lean) | 振る舞いを保つリファクタリングと再利用に失敗する旧証明 |
| [Billing/V3.lean](Billing/V3.lean)、[Experiments/Grandfathering.lean](Experiments/Grandfathering.lean) | 旧・新料金の契約、意図的な移行ミス、反証、固定期待値、公理監査 |
| [V3 の再現スクリプト](scripts/reproduce-grandfathering.sh)、[A〜F の再実行と追加実験のログ](logs/grandfathering.txt) | V3 単独の再現コマンドと、クリーンな作業ディレクトリでの全実行出力 |
| [実験設計](docs/experiment-design.md)、[結果](docs/results.md)、[実行ログ](logs/reproduction.txt) | 事前の仮説、テストと定理の対応、実測 |
| [検証の範囲](docs/limitations.md) | モデルの前提と検証対象外の処理 |

公理監査では [対象定理の一覧](scripts/audited-declarations.txt) と各実験の出力を照合し、定理名の重複や想定外の公理への依存を検出します。
