# References and related projects

確認日：2026-11-30．以下はモデルの意味，証明の検証，既存実装の位置付けを確認するための一次資料です．文献やリポジトリの存在を確認したことと，その全内容を検証したことは区別します．

## 神経モデル

### Neuronal Dynamics

Wulfram Gerstner, Werner M. Kistler, Richard Naud, Liam Paninski. *Neuronal Dynamics: From Single Neurons to Networks and Models of Cognition*. Cambridge University Press, 2014.

- [著者側のオンライン版](https://neuronaldynamics.epfl.ch/online/index.html)
- [1.3 Integrate-And-Fire Models](https://neuronaldynamics.epfl.ch/online/Ch1.S3.html)
- [1.4 Limitations of the Leaky Integrate-and-Fire Model](https://neuronaldynamics.epfl.ch/online/Ch1.S4.html)

膜電位の受動的な時間発展と，閾値・リセットによる発火の扱いを分ける際の出典です．初期版の離散モデルについては，その更新規則を別途明示します．教科書の連続モデルとの一致や近似誤差を，参照だけで保証するものではありません．

### 観測を追加すると解消する曖昧さ

Prinz，Bucher，Marder は，甲殻類の幽門回路を模した計算モデルで，異なるパラメータの組合せが類似した活動リズムを生じることを示しました．[Prinz et al., Nature Neuroscience (2004)](https://doi.org/10.1038/nn1352)

`Observation.exists_exactDecoder_pair_iff` は，状態から得る二つの測定を明示した本ライブラリの定理です．第一の測定で一致する全ペアを第二の測定で識別できるとき，非空の状態集合に対して正確な復元写像が存在します．ここでの一致は厳密な等号です．原著で比較した生物学的リズムの類似性を等号に置き換えて実証したとは解釈できません．二ビットの検証例で，異なるセンサーの追加と同じセンサーの重複を比較できます．

## LeanとMathlib

- [Lean Language Reference: Validating a Lean Proof](https://lean-lang.org/doc/reference/latest/ValidatingProofs/)
- [Lean Language Reference: Axioms](https://lean-lang.org/doc/reference/latest/Axioms)
- [Lean Community: Lean projects](https://leanprover-community.github.io/install/project.html)
- [Mathlib repository](https://github.com/leanprover-community/mathlib4)
- [Mathlib pinned revision](https://github.com/leanprover-community/mathlib4/tree/0df444a360eaa60ab8c11dca51a86af692955474)

Lean公式文書は，定理の受理と公理依存の確認を説明しています．LeanNeuroでは，証明の推移的な依存も監査し，未完証明や独自公理を受け入れません．`latest` の文書は更新されるため，APIの実装時にはリポジトリで固定した版のソースも確認します．

将来の連続時間モデルに関係するMathlib文書：

- [Mathlib.Analysis.ODE.ExistUnique](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/ODE/ExistUnique.html)
- [Mathlib.Analysis.ODE.PicardLindelof](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/ODE/PicardLindelof.html)

公開向けの積分曲線の存在定理は `ExistUnique` に案内されています．内部の補助定義を安定した公開APIとみなさず，採用する版で確認します．初期版で連続時間ODEの形式化を完了したという意味ではありません．

## 関連する形式化プロジェクト

| プロジェクト | 一次資料から確認できる対象 | LeanNeuroとの関係 |
| --- | --- | --- |
| [Physlib](https://github.com/leanprover-community/physlib) | 物理学の定義，定理，計算のLean形式化 | 分野ごとの構成と，科学的な説明を伴うライブラリ設計の参考 |
| [SciLean](https://github.com/lecopivo/SciLean) | Leanによる科学計算，微分方程式，最適化など | 将来の計算実装の比較対象．READMEは開発初期の概念実証と説明 |
| [HopfieldNet](https://github.com/mkaratarakis/HopfieldNet) | Hopfieldネットワーク，Hebb学習，Boltzmannマシン等 | 将来のネットワーク・学習の形式化に関する先行実装 |
| [FEP_Formal](https://github.com/ActiveInferenceInstitute/fep_formal) | 自由エネルギー原理，能動推論等のトピックとLean定理を結び付けるカタログ | 仮定，意味，実行した検証記録を分ける研究インターフェースの参考 |

これらのREADMEを確認していますが，全定理のコンパイルや監査を本プロジェクトで実施したわけではありません．特にFEP_Formalでは，カタログ生成とネイティブのLean検証が別の操作として説明されています．トピック数をそのまま検証済み定理数とみなしません．

初期版は，これらのリポジトリを自動的に依存先へ追加するものではありません．コードを再利用するときは，ライセンス，実際の対象命題，Lean / Mathlibの版，公理依存を確認します．

## 出典の追加方法

定義や命題を文献から取り入れる場合は，著者，題名，公開先，節や式番号，原文との相違を記録します．未読の論文や，検索結果だけで内容を確認できていない資料を，その定理の根拠として扱いません．
