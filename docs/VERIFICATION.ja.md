# 初期版の検証記録

検証日：2026年11月30日（日本時間）．

## 対象

- Lean：`leanprover/lean4:v4.33.1`
- Mathlib：`0df444a360eaa60ab8c11dca51a86af692955474`（v4.33.1）
- プロジェクトモジュール：集約モジュールを含め13
- ソースに明示した名前付き定理：ライブラリ61件，検証例17件，合計78件
- ライブラリ61件には，`Examples/Basic.lean` の実行例に関する5件の証明を含みます

## 実行した検証

macOS arm64の開発環境で，次の検証が成功しました．依存パッケージ9件についても，チェックアウトのコミットがロックファイルに一致し，追跡対象ファイルに変更がないことを確認しています．

| コマンド | 結果 |
| --- | --- |
| `lake build LeanNeuro LeanNeuroTests leanneuro_demo` | 成功，警告・エラーなし |
| `python3 -m unittest discover -s scripts -p 'test_*.py'` | 4件成功 |
| `python3 scripts/check_proofs.py --report build/proof-audit.json` | ソース規約・集約インポート・ビルド・公理監査が成功 |
| `lake env leanchecker LeanNeuro LeanNeuroTests` | 対象プロジェクトモジュールの再検査が成功，終了コード0 |
| `lake exe leanneuro_demo` | 成功，下記の出力を確認 |

公理監査の実出力：

```text
LEANNEURO_AUDIT_OK declarations=274 theorems=154
```

274は読み込まれたプロジェクトの宣言数で，154は生成された補助定理等を含む監査対象の定理数です．ソースに明示した78件と混同しないでください．許容する公理は `propext`，`Classical.choice`，`Quot.sound` のみで，この許容集合以外への推移的な依存は検出されませんでした．

## 検証機構の検証

通常のコンパイルが成功しても証明の受入条件を満たさない例を，一時ファイルとして作り，監査で拒否することを確認します．製品ライブラリにこれらの不正な証明は含めません．

- 別名前空間の独自公理を，補助定理を経由して利用する例
- 警告の扱いを局所的に緩めてコンパイルできる未完証明
- native評価が生成する追加公理に依存する例

専用の `scripts/test_axiom_audit.py` は，例がまず通常コンパイルに成功することを確認し，その後，対象の公理依存を示す具体的なエラーで監査が失敗することを要求します．構文エラーやタイムアウトを「拒否成功」とは扱いません．

## 実行例の結果

```text
step | drive | pre-reset voltage | spike | post-reset voltage
1 | 1 | 1/2 | false | 1/2
2 | 1 | 3/4 | true | 0
3 | 1 | 1/2 | false | 1/2
4 | 1 | 3/4 | true | 0
spike_trace = [false, true, false, true]
generated_spike_count = 2
system_trace = [false, false, true, false, true]
final_voltage = 0
```

有理数演算を用いた，正規化された離散モデルの結果です．対応する値はLeanの定理としても検証しています．

## 再現と追跡

`build/proof-audit.json` は検証を実行するたびに生成します．検査日時，Gitのリビジョンと未コミット変更の有無，対象ソース・設定・検証スクリプトのSHA-256，監査した定理名を記録します．途中または失敗した検証が，過去の成功レポートを残して成功に見えることを防ぎます．

GitHub上の結果は，[Actionsの実行履歴](https://github.com/yasufumi-nakata/LeanNeuro/actions)の対象コミットに対応付けて確認してください．CIはUbuntu 24.04で，ビルド，プロジェクト証明の再検査，公理監査，意図的な不正証明の拒否確認，実行例を実施します．CIの成否は実行履歴を正本とし，この文書の存在だけで未実行のコミットを検証済みとは扱いません．

### CIのディスク容量対策

文書追加コミット `6fc0c7a653d662ea29a08c37e9c7204bbe77a892` の[CI実行](https://github.com/yasufumi-nakata/LeanNeuro/actions/runs/46321919869)は，実行環境の `No space left on device` で停止しました．ジョブの診断情報から容量不足は確認できましたが，詳細ログを取得できないため，停止した内部処理までは特定していません．

CIでは `.lake` 全体のGitHubキャッシュ保存・復元を無効にし，`scripts/fetch_mathlib_cache.py` で必要なMathlibモジュールと推移的な依存先だけを取得します．ライブラリ，検証例，実行プログラムの全対象と，`leanchecker`・公理監査・拒否テストの検証範囲は維持します．取得，ビルド，再検査を別ステップに分け，ディスク使用量も記録します．

## 保証の範囲

この検証は，指定した数理モデルと前提から定理が導かれることを対象とします．モデルと実際の脳の一致，実測データへの適合，脳状態の取得可能性，学習可能性，意識や人格の保存を検証したものではありません．また，公理監査スクリプトは，悪意あるコンパイラ拡張を安全に実行するためのサンドボックスではありません．
