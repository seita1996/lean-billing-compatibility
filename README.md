# Lean 4 で請求額の後方互換性を検証する

架空の SaaS に Free プランを追加する。既存の Basic／Pro について、V1 のプラン・利用量・割引を V2 に移したときの最終請求額を比較する。利用量と割引は上限なしの自然数。

正常版は全 V1 入力について請求額が等しいことを Lean で証明できた。割引を基本料金だけに先に適用する回帰を注入すると、Free が常に無料、割引ゼロ時に小計と一致、割引を増やしても請求額が増えない、という三つの性質は成立した。代表例 4 件も通過したが、境界例 7 件中 5 件で差が出た。Plausible は標準のサイズ設定で反例を生成できず、サイズを広げるか境界に寄せると検出した。回帰版の互換性が偽であることも Lean で検査した。

追加実験の V3 は新規契約のみ値上げし、既存の Basic／Pro には旧料金を適用する。旧顧客を誤って新料金に移すと、同じ請求関数が全入力で V3 の料金計算仕様を満たしていても、ある既存顧客の請求額が 86 → 109 に変わる。正常な移行には全 V1 入力での互換性を証明し、誤移行は旧料金の固定テスト 11 件すべてでも検出した。

## 再現

Git と elan を用意し、elan が提供する `lean` と `lake` が PATH から使えるようにする。Ubuntu 24.04 では `sudo apt-get update` と `sudo apt-get install -y git elan` で準備できる。その他の環境では elan のインストール手順を参照する。初回は Lean と公開依存の取得にネット接続が必要。[elan のインストール手順](https://github.com/leanprover/elan)

新規チェックアウトのルートで実行する。

```sh
elan toolchain install "$(cat lean-toolchain)"
./scripts/reproduce.sh
./scripts/reproduce-grandfathering.sh
```

Lean 4.19.0 は `lean-toolchain`、Plausible のコミットは `lakefile.toml` と `lake-manifest.json` で固定している。初回ビルドで Lake がマニフェストに従って依存を取得し、`.lake` に成果物を生成する。上の手順は既存の `.lake` や `lake update` を必要としない。

最初のスクリプトは実験 A〜F、二つ目は V3 の追加実験を実行する。それぞれ公理の許可リストを検査し、全チェックに成功すると `checks matched the expected outcomes.` で終わるメッセージを表示する。V3 のスクリプトは単独でも実行でき、誤移行が既存の固定期待値 11 件すべてと不一致になることを検査する。GitHub Actions では Ubuntu 24.04 の個別ジョブで、各スクリプトをビルド成果物や依存キャッシュのないチェックアウトから実行する。[再現ワークフロー](.github/workflows/reproduce.yml)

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
