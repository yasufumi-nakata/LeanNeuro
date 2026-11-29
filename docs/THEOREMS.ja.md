# 定理案内

この文書は，目的から主要な定理を探すための案内です．正確な量化，型，仮定は各Lean宣言を参照してください．以下は実装された数理モデル内の結果です．

## 1．入力を受ける神経モデルを定義する

ファイル：[Dynamics/Discrete.lean](../LeanNeuro/Dynamics/Discrete.lean)

名前空間：`LeanNeuro.Dynamics.DiscreteSystem`

`DiscreteSystem State Input Output` は，状態遷移 `step` と観測 `observe` を持ちます．`run` は入力列を順に適用します．`trace` は初期観測も含むため，長さは入力数＋1です．

| 定理・定義 | 内容 | 利用先 |
| --- | --- | --- |
| `run_append` | 入力列を分割して実行しても結果は同じです | 長時間実行の分割，段階ごとの証明 |
| `trace_length` / `trace_head` | 観測数と初期観測を確定します | 時刻のずれの防止 |
| `run_invariant` | 初期状態が性質を満たし，各入力の1ステップ更新が保存すれば，任意の有限入力列後も成立します | 電位範囲や状態制約の保存 |
| `Indistinguishable` | すべての有限共通入力列について，観測列が一致する関係です | モデル内での識別可能性 |
| `indistinguishable_refl` / `symm` / `trans` | 上の関係の同値関係としての基礎です | 状態の観測的な分類 |

## 2．受動的な膜電位の性質を使う

ファイル：[Neurons/Leaky.lean](../LeanNeuro/Neurons/Leaky.lean)

名前空間：`LeanNeuro.Neurons.Leaky`

更新式は次のとおりです．

\[
v_{t+1}=a v_t+(1-a)d_t,\qquad 0\leq a\leq1
\]

`d_t` は電位と同じ尺度の駆動値です．単位を持つ電流をそのまま代入するモデルではありません．同じ定義を有理数と実数で利用できます．

| 定理 | 前提と結論 |
| --- | --- |
| `step_self` | 電位と駆動値が同じなら，その値を維持します |
| `step_bounds` | 電位と駆動値が同じ閉区間内なら，更新後もその区間内です |
| `run_bounds` | 初期電位とすべての駆動値が同じ閉区間内なら，有限回の更新後も区間内です |
| `abs_step_sub_step_le` | 同じ入力に対し，1ステップの受動更新は電位間の距離を拡大しません |
| `run_sub_run` / `abs_run_sub_run` | 同じ入力列の下で，初期差分は入力数をnとして厳密にaのn乗倍になります |

`a = 1` は許容しており，この場合に誤差の減衰はありません．これらの定理は，閾値判定とリセットを含まない受動更新についての結果です．

## 3．離散的な発火とリセットを扱う

ファイル：[Neurons/LIF.lean](../LeanNeuro/Neurons/LIF.lean)

名前空間：`LeanNeuro.Neurons.LIF`

各入力で受動更新を行い，更新値が閾値以上なら発火イベントを返して電位をリセットします．パラメータは `reset < threshold` を要求します．

| 定理 | 内容 |
| --- | --- |
| `fires_iff` / `not_fires_iff` | 発火フラグが，リセット前の閾値判定と一致します |
| `step_of_threshold_le` / `step_eq_reset_of_fires` | 閾値以上，または発火した場合の更新後電位はリセット値です |
| `step_of_lt_threshold` | 閾値未満なら受動更新値を維持します |
| `step_lt_threshold` | 各更新後は，入力値の大きさにかかわらず電位が閾値未満です |
| `le_run` | 初期値・各入力・リセット値の下限制約から，実行後の下限を保存します |
| `run_lt_threshold` / `run_cons_lt_threshold` | 有限入力列にわたる閾値条件です |
| `spikeTrace_length` | 発火列には，入力ごとに1つのイベントがあります |

[System.lean](../LeanNeuro/Neurons/System.lean) の `toSystem` は，電位と直前の発火イベントを状態とする一般の力学系を構成します．`toSystem_run_voltage` と `toSystem_trace` は，その実行結果が専用の `run` と `spikeTrace` に一致することを証明しています．

[Neuronsの検証例](../LeanNeuroTests/Neurons.lean)には，リセットにより近い状態間の距離が拡大する `reset_can_increase_distance` があります．全ニューロン更新の大域的な縮小性は仮定できません．

## 4．別の表現による機能的再現を保証する

ファイル：[Emulation/Exact.lean](../LeanNeuro/Emulation/Exact.lean)

名前空間：`LeanNeuro.Emulation.ExactEmulation`

`ExactEmulation source target` を構成するには，状態写像 `encode` と，次の2条件を証明します．

1. `encode` は，共通の各入力に対する状態遷移と可換です．
2. 符号化した状態でのターゲット観測は，ソース観測と一致します．

`run_encode` は任意の有限入力列後の状態関係を，`trace_encode` はすべての観測サンプルの一致を保証します．`comp` により複数段階の表現変換を合成できます．

状態写像は単射でなくても構いません．[Foundationsの検証例](../LeanNeuroTests/Foundations.lean)では，観測と動力学に影響しない隠れたビットを落としても，観測列が保存されます．これは機能的観測の一致と，内部状態の完全な復元が異なる条件であることを示します．

## 5．近似エミュレーションの誤差を評価する

ファイル：[Emulation/Approximate.lean](../LeanNeuro/Emulation/Approximate.lean)

名前空間：`LeanNeuro.Emulation` / `ApproximateEmulation`

距離を持つターゲット状態空間で，符号化したソースとの1ステップの誤差が `L * 現在の誤差 + ε` 以下になることを，対象モデルについて別途証明します．`L` と `ε` は非負です．

`state_error_bound` は，任意の有限共通入力列について，最終状態の誤差が次の再帰的予算以下になることを示します．

\[
B_0=e_0,\qquad B_{n+1}=L B_n+\varepsilon
\]

- `errorBudget_one`：`L = 1` の場合，`B_n = e_0 + n ε` です．
- `errorBudget_zero_local`：`ε = 0` の場合，`B_n = L^n e_0` です．
- `state_error_bound_one`：正確な初期化と `L = 1` の下で，状態誤差は `n ε` 以下です．
- `output_error_bound`：ターゲット観測のLipschitz条件と，符号化状態での観測一致を追加すると，最終出力の誤差を評価できます．

これは任意の脳モデルやLIFモデルが1ステップ条件を満たすという定理ではありません．[Approximateの検証例](../LeanNeuroTests/Approximate.lean)は，単位ドリフトを持つ数理系で前提と結論を確認しています．

## 6．観測から復元できる範囲を区別する

ファイル：[Observation/Identifiability.lean](../LeanNeuro/Observation/Identifiability.lean)

名前空間：`LeanNeuro.Observation`

| 定理 | 内容と限界 |
| --- | --- |
| `injective_of_exactDecoder` | すべての状態を観測から厳密に復元できるなら，観測写像は単射です |
| `no_exactDecoder_of_collision` | 異なる状態が同じ観測を返せば，その観測から全状態を厳密に復元する関数はありません |
| `exists_exactDecoder_iff_injective` | 非空な状態空間では，厳密な復元関数の存在と単射性が同値です．存在証明は古典的で，実装・効率・学習可能性の保証は含みません |
| `no_history_decoder_of_indistinguishable` | 異なる状態がすべての有限共通入力列で観測的に識別不能なら，固定した有限入力実験の観測履歴から全初期状態を厳密に復元する関数はありません |

最後の定理を，適応的入力介入や追加の観測装置まで含む不可能性へ一般化しないでください．EEGや実脳に適用するには，何が状態・入力・観測に相当するかを定義し，定理の前提が成立することを別途示す必要があります．

## 検証結果の読み方

ソースに明示された名前付き定理と，コンパイラが生成する補助定理は件数を分けます．`python3 scripts/check_proofs.py --report build/proof-audit.json` は，実際の検査日時，ソースのハッシュ，読み込んだ宣言の公理依存を記録します．未実装の命題は，[ロードマップ](ROADMAP.ja.md)にのみ記載します．
