# SBC6802

Single board computer with MC6802.

Altair 680 BASIC (MITS, 1976) を動かすためのボードです。
モニタは Altair 680B PROM Monitor を ACIA $FC10/$FC11 用に
パッチしたもの、BASIC は紙テープ版 680BASIC.S に
SBC6802 用 I/O パッチを当てたものです。

メモリマップ:

- RAM: $0000-$FBFF, $FD00-$FDFF
- I/O: $FC00-$FCFF (ACIA $FC10/$FC11)
- ROM: $FE00-$FFFF (モニタ $FF00-$FFFF)

## ディレクトリ構成

- `prom_mon/` — モニタ。パッチとビルドスクリプト
- `680basic/` — BASIC。I/Oパッチとマージスクリプト

BASIC 本体 (680BASIC.S) とモニタ原典 (prom_mon.txt) は
MITS の著作物なので、このリポジトリには含まれていません。
スクリプトがダウンロードします。

## モニタのビルド

```
cd prom_mon
./build_prom_mon.sh          # prom_mon.hex ($FF00-$FFFF)
./build_prom_mon.sh 27c256   # prom_mon_27c256.hex ($7F00-$7FFF) も生成
```

prom_mon.txt のダウンロード、prom_mon.patch の適用
(ACIA $FC10/$FC11、NOTERM判定の無効化)、libasm での
アセンブル、Intel HEX 変換までを行います。

必要なツール: curl または wget、patch、libasm (asm)、
srec_cat または objcopy (27c256 オフセット版は srec_cat 必須)。

原典:
- https://www.swtpc.com/mholley/altair/altair_basic.html
- https://www.swtpc.com/files/mholley/altair/prom_mon.txt

## BASIC のロードファイル作成

```
cd 680basic
./merge_basic.sh             # basic_merged.s19 を生成
```

680BASIC.S のダウンロード、basic_patch.s19 とのマージ
(エコー停止/開始レコードの付加、CRLF化) を行います。

basic_patch.s19 は basic_patch.asm を libasm で
アセンブルしたものです。ACIA $FC10/$FC11 用で、
BS ($08) を BASIC の取り消し文字 `_` に変換し、
小文字を大文字化し、出力の MSB を落とします。

原典:
- https://mirror.xordust.com/www.retrotechnology.com/restore/altair680.html
- http://www.retrotechnology.com/restore/680BASIC.S

## 使い方

1. prom_mon.hex を ROM に焼く (27C256 の場合は
   prom_mon_27c256.hex を $7F00 に焼く)。
2. 電源を入れるとモニタのプロンプト `.` が出る。
3. `L` コマンドで basic_merged.s19 を送信する
   (行間ディレイ 20ms 程度)。
4. `J 0000` で BASIC が起動する。

```
MEMORY SIZE? 16384
TERMINAL WIDTH? 80
WANT SIN-COS-TAN-ATN? Y
```

## ライセンス

GPL-3.0-or-later。ただし BASIC 本体とモニタ原典は
MITS の著作物であり、このライセンスの対象外です。
