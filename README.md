# Lean 4 で請求額の後方互換性を検証する

架空の SaaS に Free プランを追加する。既存の Basic／Pro について、V1 のプラン・利用量・割引を V2 に移したときの最終請求額を比較する。利用量と割引は上限なしの自然数。

正常版は全 V1 入力について請求額が等しいことを Lean で証明できた。割引を基本料金だけに先に適用する回帰を注入すると、Free が常に無料、割引ゼロ時に小計と一致、割引を増やしても請求額が増えない、という三つの性質は成立した。代表例 4 件も通過したが、境界例 7 件中 5 件で差が出た。Plausible は標準のサイズ設定で反例を生成できず、サイズを広げるか境界に寄せると検出した。回帰版の互換性が偽であることも Lean で検査した。

## 再現

Git と [elan](https://github.com/leanprover/elan) を用意してリポジトリのルートで実行する。初回は Lean と公開依存の取得にネット接続が必要。

```sh
elan toolchain install leanprover/lean4:v4.19.0
lake update
./scripts/reproduce.sh
```

Lean は `lean-toolchain`、Plausible は `lakefile.toml` と `lake-manifest.json` で固定済み。通常の実装・仕様・テストを確認するだけなら `lake build`。再現スクリプトでは回帰、Plausible、追加リファクタリング、公理の監査、旧証明の意図的な失敗も確認する。最後に `All experiment checks matched the expected outcomes.` が表示されれば全実験チェックを通過した。

## コードと資料

| ファイル | 内容 |
| --- | --- |
| [Billing/V1.lean](Billing/V1.lean)、[Billing/Cases.lean](Billing/Cases.lean) | V1 の実装、事後条件、証明、固定期待値。V2 着手前のコミットは `68d6b5d7ee7ed480fae81c969dc001b14f41c9fb` |
| [Billing/V2.lean](Billing/V2.lean)、[Billing/Checks.lean](Billing/Checks.lean) | 正常版と修正後の共通実装、V1 入力の写像、互換性、テスト |
| [Experiments/Regression.lean](Experiments/Regression.lean)、[Experiments/Search.lean](Experiments/Search.lean) | 回帰の注入、反例、Plausible の生成条件 |
| [Experiments/Refactor.lean](Experiments/Refactor.lean)、[negative/StaleProof.lean](negative/StaleProof.lean) | 振る舞いを保つリファクタリングと再利用に失敗する旧証明 |
| [実験設計](docs/experiment-design.md)、[結果](docs/results.md)、[実行ログ](logs/reproduction.txt) | 事前の仮説、テストと定理の対応、実測 |
| [検証の範囲](docs/limitations.md) | モデルの前提と検証対象外の処理 |
