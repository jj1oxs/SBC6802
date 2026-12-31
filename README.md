# SBC6802

Single board computer with MC6802.

Altair 680 BASIC (MITS, 1976) を動かすためのボードです。
モニタは Altair 680B PROM Monitor を ACIA $FC10/$FC11 用に
パッチしたもの、BASIC は紙テープ版 680BASIC.S に
SBC6802 用 I/O パッチを当てたものです。

## メモリマップ

| アドレス | 内容 |
|---|---|
| $0000-$00FF | RAM (MC6802 内蔵RAM $0000-$007F を含む) |
| $0100-$FBFF | RAM |
| $FC00-$FCFF | I/O ページ (電脳伝説 鈴木さんの 8080SBC バス互換) |
| $FC10-$FC1F | オンボード ACIA (コントロール/ステータス $FC10、データ $FC11) |
| $FCF0-$FCFF | SDIF (予定) |
| $FD00-$FDFF | RAM |
| $FE00-$FEFF | ROM |
| $FF00-$FFFF | ROM (PROM_MON モニタ) |

アドレスデコードは GAL (ATF16V8D) が行います。
ROM $FE00-$FFFF、I/O $FC00-$FCFF、それ以外は RAM です。
I/O ページ $FC00-$FCFF は、電脳伝説 鈴木さんの
8080SBC バス互換です。$FC10-$FC1F はオンボードの
ACIA に使われています。

## ディレクトリ構成

- `prom_mon/` — モニタ。パッチとビルドスクリプト
- `680basic/` — BASIC。I/Oパッチとマージスクリプト
- `MC6802-CLKRST/` — PIC16F18313 クロック/リセット生成のソース一式
- `PIC16F18313.hex` — PIC16F18313 用書き込み済み hex
- `SBC6802-GAL/` — GAL ソースと JEDEC
- `partslist.pdf` — パーツリスト

BASIC 本体 (680BASIC.S) とモニタ原典 (prom_mon.txt) は
MITS の著作物なので、このリポジトリには含まれていません。
スクリプトがダウンロードします。

## PIC16F18313 の書き込み

クロックとリセットは PIC16F18313 が生成します。
`PIC16F18313.hex` を PICkit 等で書き込んでください。
ソース一式は `MC6802-CLKRST/` にあります
(MPLAB X プロジェクト、main.c)。

本ボードは 68B02、68B50 用になっています。
6802、6850 を使う場合は、PIC16F18313 のコードを変更して、
クロックを 2MHz としてください。

## GAL の書き込み

アドレスデコードは ATF16V8D (GAL16V8) です。
`SBC6802-GAL/MC6802_dec.jed` を GAL ライタで書き込んでください。
ソースは `SBC6802-GAL/MC6802_dec.pld` です。

## モニタのビルド

```
cd prom_mon
./build_prom_mon.sh          # prom_mon.hex ($FF00-$FFFF)
./build_prom_mon.sh 27c256   # prom_mon_27c256.hex ($7F00-$7FFF) も生成
```

prom_mon.txt のダウンロード、prom_mon.patch の適用
(ACIA $FC10/$FC11、NOTERM判定の無効化)、libasm での
アセンブル、Intel HEX 変換までを行います。
生成した prom_mon.hex を ROM モニタとして ROM に焼いてください
(27C256 の場合は prom_mon_27c256.hex を $7F00 に焼いてください)。

必要なツールは、curl または wget、patch、libasm (asm)、
srec_cat または objcopy です (27c256 オフセット版は srec_cat が必須です)。

原典は以下です。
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

原典は以下です。
- https://mirror.xordust.com/www.retrotechnology.com/restore/altair680.html
- http://www.retrotechnology.com/restore/680BASIC.S

## 使い方

1. prom_mon.hex を ROM に焼いてください (27C256 の場合は
   prom_mon_27c256.hex を $7F00 に焼いてください)。
2. シリアル端末を 9600bps、8N1 で接続してください。
   秋月電子の AE-CH340E (USBシリアル変換モジュール) を
   基板に直接半田付けできます。
3. 電源を入れると、モニタのコマンドプロンプト `.` が出ます。
4. `L` コマンドで basic_merged.s19 を送信してください
   (行間ディレイは 20ms 程度です)。
5. `J 0000` で BASIC が起動します。

```
MEMORY SIZE? 16384
TERMINAL WIDTH? 80
WANT SIN-COS-TAN-ATN? Y
```

MEMORY SIZE には 16384 と答えてください。
I/O パッチが $A016 に置かれているため、大きな値を
指定すると、BASIC の作業領域がパッチを上書きする
おそれがあります。

## ライセンス

ライセンスは GPL-3.0-or-later です。ただし BASIC 本体とモニタ原典は
MITS の著作物であり、このライセンスの対象外です。
