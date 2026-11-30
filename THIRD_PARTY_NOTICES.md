# Third-party licenses and notices

確認日：2026年11月30日．対象は [lake-manifest.json](lake-manifest.json) で固定した依存関係と [lean-toolchain](lean-toolchain) の Lean 4.33.1 です．

## 適用範囲

特に別記のない LeanNeuro 独自のコード・文書・設定には，[LICENSE](LICENSE) の Apache License 2.0 を適用します．第三者が作成したコードや資材は，元のライセンスと著作権・帰属表示に従います．この一覧によって，それらを LeanNeuro の著作物として扱ったり，元のライセンスを置き換えたりするものではありません．

本リポジトリの Git 管理対象には，外部依存のプログラムソース，ビルド済みライブラリ，Lean ツールチェーンを同梱していません．依存の指定と，以下のライセンス情報・表示を収録しています．コードをコピー・改変して取り込む場合は，対象ファイルの出典と元の表示を保持し，改変箇所を明記してください．

## 固定した依存関係

| パッケージ | 固定リビジョン | 上流の LICENSE |
| --- | --- | --- |
| mathlib | [0df444a360ea](https://github.com/leanprover-community/mathlib4/tree/0df444a360eaa60ab8c11dca51a86af692955474) | [Apache-2.0](https://github.com/leanprover-community/mathlib4/blob/0df444a360eaa60ab8c11dca51a86af692955474/LICENSE) |
| plausible | [b7eb3304aeae](https://github.com/leanprover-community/plausible/tree/b7eb3304aeae834b12dda98993a37f6a41f6f0bb) | [Apache-2.0](https://github.com/leanprover-community/plausible/blob/b7eb3304aeae834b12dda98993a37f6a41f6f0bb/LICENSE) |
| LeanSearchClient | [5f4d51b81cbd](https://github.com/leanprover-community/LeanSearchClient/tree/5f4d51b81cbd3f6b32b156bfad9056621a040404) | [Apache-2.0](https://github.com/leanprover-community/LeanSearchClient/blob/5f4d51b81cbd3f6b32b156bfad9056621a040404/LICENSE) |
| importGraph | [16f02aa76428](https://github.com/leanprover-community/import-graph/tree/16f02aa7642864af59f1ff0e384a015994db9118) | [Apache-2.0](https://github.com/leanprover-community/import-graph/blob/16f02aa7642864af59f1ff0e384a015994db9118/LICENSE) |
| proofwidgets | [4be2e3d5087e](https://github.com/leanprover-community/ProofWidgets4/tree/4be2e3d5087eeb272cf5a8853b8f9dd025ef5957) | [Apache-2.0](https://github.com/leanprover-community/ProofWidgets4/blob/4be2e3d5087eeb272cf5a8853b8f9dd025ef5957/LICENSE) |
| aesop | [3448c0bcc5ce](https://github.com/leanprover-community/aesop/tree/3448c0bcc5ce01b2d1546e483ec3620e32df3d0e) | [Apache-2.0](https://github.com/leanprover-community/aesop/blob/3448c0bcc5ce01b2d1546e483ec3620e32df3d0e/LICENSE) |
| Qq | [92c15be17b7c](https://github.com/leanprover-community/quote4/tree/92c15be17b7caf78c2ad767ec40f89052d908d81) | [Apache-2.0](https://github.com/leanprover-community/quote4/blob/92c15be17b7caf78c2ad767ec40f89052d908d81/LICENSE) |
| batteries | [4488d40d070b](https://github.com/leanprover-community/batteries/tree/4488d40d070b9700d4d5a6aa342f0d40c31b2a2d) | [Apache-2.0](https://github.com/leanprover-community/batteries/blob/4488d40d070b9700d4d5a6aa342f0d40c31b2a2d/LICENSE) |
| Cli | [6130a47896ce](https://github.com/leanprover/lean4-cli/tree/6130a47896ce867c6a4a55373441e59e565bad0f) | [MIT](https://github.com/leanprover/lean4-cli/blob/6130a47896ce867c6a4a55373441e59e565bad0f/LICENSE) |

この表は各パッケージのトップレベル LICENSE を示します．内部の第三者資材に別の条件がある場合は，その条件も保持します．Apache-2.0 の標準本文は本リポジトリの [LICENSE](LICENSE) に収録しています．上流のソースを再配布する場合には，そのファイルにある著作権・帰属表示も保持し，改変したファイルには変更した旨を表示します．上流の配布物に NOTICE がある場合は，関連する帰属表示を引き継ぎます．

## Lean ツールチェーン

Lean 4.33.1 本体は [Apache-2.0](https://github.com/leanprover/lean4/blob/v4.33.1/LICENSE) です．Lean のバイナリ配布物に含まれる第三者ソフトウェアについては，上流の [LICENSES](https://github.com/leanprover/lean4/blob/v4.33.1/LICENSES) を参照してください．LLVM，GNU MP 等にはそれぞれのライセンス・例外・提供条件があります．

Lean 本体，ランタイム，依存ライブラリ，実行ファイル，生成 HTML，コンテナ等を配布する場合は，実際に含まれる構成要素に応じたライセンス本文・表示・ソース提供等の条件を確認し，本書と配布物の表示を更新してください．

## MIT の許諾・著作権表示

以下は固定依存に含まれる MIT の表示を原文のまま収録したものです．該当するコードや資材を同梱・再配布する場合は，対応する著作権表示と許諾文を維持してください．ImportGraph の HTML 用資材を生成物に埋め込む場合も対象となります．

### lean4-cli

[Upstream license](https://github.com/leanprover/lean4-cli/blob/6130a47896ce867c6a4a55373441e59e565bad0f/LICENSE)

```text
MIT License

Copyright (c) 2021 mhuisi

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

### ImportGraph HTML template

[Upstream license](https://github.com/leanprover-community/import-graph/blob/16f02aa7642864af59f1ff0e384a015994db9118/html-template/LICENSE_source)

```text
MIT License

Copyright (c) 2021 Eric Wieser

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

### Graphology

[Upstream license](https://github.com/leanprover-community/import-graph/blob/16f02aa7642864af59f1ff0e384a015994db9118/html-template/vendor/graphology-LICENSE)

```text
The MIT License (MIT)

Copyright (c) 2016-2021 Guillaume Plique (Yomguithereal)

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in
all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
THE SOFTWARE.
```

### Sigma.js

[Upstream license](https://github.com/leanprover-community/import-graph/blob/16f02aa7642864af59f1ff0e384a015994db9118/html-template/vendor/sigma-LICENSE)

```text
Copyright (C) 2013-2024, Alexis Jacomy, Guillaume Plique, Benoît Simard https://www.sigmajs.org

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"),
to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense,
and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS
IN THE SOFTWARE.
```
