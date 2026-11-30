# LeanNeuro

**A Lean 4 library for formalized neuroscience.**

神経科学の数理モデルと定理を，機械検証できる形で蓄積する研究ライブラリです．モデルの前提と観測の意味を明示し，神経細胞の状態遷移から，将来の全脳エミュレーションで必要になる機能的再現・近似誤差・状態復元の条件へつなげます．

初期版 **v0.1.0** は，動作する離散ニューロンモデル，その数学的性質，モデル間の比較定理，実行例，自動検証を含みます．証明の保証は定義した数理モデルの範囲です．実際の脳への適合性や，主観的意識・人格の保存は別途検討する研究課題です．

## 創設趣旨・長期ビジョン

神経科学におけるMathlibに相当する形式化ライブラリを構築し，数学・物理学・生物学・情報科学を横断する理論研究を支えることが長期目標です．発足背景，研究対象の全体像，マインドアップロードに関する理論課題の分解，研究者とAIによる共同研究構想，既存ライブラリとの連携方針は [VISION.md](VISION.md) を参照してください．

## 実装した内容

| 領域 | 定義と証明 | 主なファイル |
| --- | --- | --- |
| 入力付き離散力学系 | 入力列の実行，観測列，不変条件，観測的識別不能性 | [Discrete.lean](LeanNeuro/Dynamics/Discrete.lean) |
| 受動的な漏れモデル | 閉区間の保存，同じ入力に対する差分と有限ステップの誤差公式 | [Leaky.lean](LeanNeuro/Neurons/Leaky.lean) |
| 離散LIF型ニューロン | 閾値判定，発火，リセット，更新後の閾値条件，発火列 | [LIF.lean](LeanNeuro/Neurons/LIF.lean) |
| 共通インターフェース | ニューロンと一般の力学系の実行・観測が一致すること | [System.lean](LeanNeuro/Neurons/System.lean) |
| 正確なエミュレーション | 遷移と観測を保存する状態写像から，全入力列の観測一致を導出 | [Exact.lean](LeanNeuro/Emulation/Exact.lean) |
| 近似エミュレーション | 1ステップの誤差条件から，有限時間の状態・出力誤差上限を導出 | [Approximate.lean](LeanNeuro/Emulation/Approximate.lean) |
| 状態の復元可能性 | 観測写像の単射性と厳密な復元，観測の衝突による復元不可能性 | [Identifiability.lean](LeanNeuro/Observation/Identifiability.lean) |

[定理案内](docs/THEOREMS.ja.md)に，各定理の意味，前提，利用先をまとめています．[研究ロードマップ](docs/ROADMAP.ja.md)には，次に形式化する数学的課題と完了条件があります．

## 開発環境

- Lean：`leanprover/lean4:v4.33.1`
- Mathlib：`v4.33.1`，コミット `0df444a360eaa60ab8c11dca51a86af692955474`
- 依存関係：`lake-manifest.json` で固定
- 公開状態：公開（Public）の研究開発リポジトリ
- ライセンス：[Apache-2.0](LICENSE)（独自コード・文書・設定）

[Leanの公式導入手順](https://lean-lang.org/install/)に沿ってElanを導入し，リポジトリを取得してください．

```bash
git clone https://github.com/yasufumi-nakata/LeanNeuro.git
cd LeanNeuro
python3 scripts/fetch_mathlib_cache.py
lake build
lake exe leanneuro_demo
```

`scripts/fetch_mathlib_cache.py` は，プロジェクトが使用するMathlibのモジュールとその依存先のビルド済みキャッシュを取得します．全Mathlibの取得と比べて必要なディスク容量を抑えます．`lake update` による依存更新は通常のセットアップには不要です．VS Codeでは公式の `leanprover.lean4` 拡張機能を利用できます．

## 最初の実行例

有理数を用いて丸め誤差なく計算します．漏れ係数 `1/2`，閾値 `3/4`，リセット `0`，初期電位 `0` に対し，入力 `[1, 1, 1, 1]` を与えます．

| ステップ | 入力 | リセット前の電位 | 発火 | 更新後の電位 |
| --- | --- | --- | --- | --- |
| 1 | 1 | 1/2 | false | 1/2 |
| 2 | 1 | 3/4 | true | 0 |
| 3 | 1 | 1/2 | false | 1/2 |
| 4 | 1 | 3/4 | true | 0 |

発火列は `[false, true, false, true]` です．閾値と等しい場合にも発火します．この結果は[実行例の定理](LeanNeuro/Examples/Basic.lean)としても証明しています．一般の系の観測列は初期状態も含むため，初期イベントを `false` とした場合は `[false, false, true, false, true]` になります．

```lean
import LeanNeuro

open LeanNeuro

#eval Neurons.LIF.spikeTrace Examples.rationalLIF 0 Examples.sampleInputs

-- Any model satisfying the stated one-step invariant preserves it for all finite inputs.
#check Dynamics.DiscreteSystem.run_invariant
#check Emulation.ExactEmulation.trace_encode
#check Emulation.ApproximateEmulation.state_error_bound
#check Observation.no_exactDecoder_of_collision
```

## モデルの前提

受動更新は `a * v + (1 - a) * drive`，`0 ≤ a ≤ 1` です．`drive` は電位と同じ尺度の駆動値です．実行例は正規化した数値を使い，実測した細胞パラメータではありません．同じ定義を `ℚ` と `ℝ` に適用できます．

離散LIFは受動更新後に閾値を判定してリセットします．不応期，適応，活動電位波形，連続時間の発火時刻を含みません．受動モデルの誤差縮小は，閾値とリセットを含む全体には無条件に適用できません．[検証例](LeanNeuroTests/Neurons.lean)には，リセットによって近い状態が遠ざかる反例もあります．

正確なエミュレーションが保存するのは，指定された観測です．状態写像は単射とは限りません．復元写像の存在に関する定理も，その写像の計算可能性，学習可能性，実データからの推定精度を保証しません．モデルの選び方，単位，観測条件の詳細は[形式化ガイド](docs/FORMALIZATION_GUIDE.ja.md)をご覧ください．

## 検証

```bash
lake build LeanNeuroTests
python3 -m unittest discover -s scripts -p 'test_*.py'
python3 scripts/check_proofs.py --report build/proof-audit.json
python3 scripts/test_axiom_audit.py --include-native
lake env leanchecker LeanNeuro LeanNeuroTests
lake exe leanneuro_demo
```

`check_proofs.py` は，未完証明などのソース検査，すべてのプロジェクトモジュールが監査ルートから読み込まれること，ビルド，推移的な公理依存を検査します．許容する公理はLeanの標準的な `propext`，`Classical.choice`，`Quot.sound` に限定します．CIではコンパイル済み証明を `leanchecker` でも再確認します．証明が意図した科学的命題を表すかどうかは，形式化ガイドに沿うレビューが必要です．

[GitHub Actions](https://github.com/yasufumi-nakata/LeanNeuro/actions)で，push・pull request時に同じ検証を行います．実測した検証結果は[検証記録](docs/VERIFICATION.ja.md)に記載します．

## 文書と貢献

- [定理案内](docs/THEOREMS.ja.md)
- [研究ロードマップ](docs/ROADMAP.ja.md)
- [形式化ガイド](docs/FORMALIZATION_GUIDE.ja.md)
- [出典・先行研究](docs/REFERENCES.md)
- [貢献手順](CONTRIBUTING.md)

人による証明とAIによる証明提案を，同じ検証基準で扱います．計画中の定理は文書に置き，実装済みライブラリには証明の穴や独自公理を持ち込みません．

## English overview

LeanNeuro formalizes explicit neuroscience models and model-relative guarantees in Lean 4.
The first version provides input-driven discrete systems, generic leaky and discrete
integrate-and-fire neurons, exact and approximate emulation, and reconstruction limits.
The executable uses the same rational definitions as the checked examples. Formal
correctness does not establish empirical adequacy or preservation of consciousness.

## ライセンス

Copyright © 2026 Yasufumi Nakata.

特記のない本リポジトリ独自のコード・文書・設定は，[Apache License 2.0](LICENSE)で提供します．第三者のコード・資材や依存パッケージには，それぞれの元のライセンスが適用されます．[第三者ライセンス・帰属表示](THIRD_PARTY_NOTICES.md)を参照してください．
