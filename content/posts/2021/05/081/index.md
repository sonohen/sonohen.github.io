---
title: "Rcloneの使い方｜OneDrive・SharePointの初期設定とcopy・sync・mountの違い"
date: 2021-05-05T21:56:43Z
lastmod: 2026-12-29
description: 'LinuxにRcloneをインストールし、OneDriveやSharePointのドキュメントライブラリに接続する手順を紹介する。ファイルの一覧表示、ダウンロード、同期前の削除確認、読み取り専用マウントまでを扱う。'
categories:
  - Linux
tags:
  - Rclone
---

Rcloneは、クラウドストレージのファイルをコマンドラインから操作できるツールだ。OneDriveから手元にファイルをダウンロードするなら、まずは `copy` を使う。保存先にしかないファイルをどう扱うかで、コマンドを選ぶと分かりやすい。

| コマンド | 用途 | 保存先への影響 |
| --- | --- | --- |
| `copy` | 必要なファイルをコピーする | 同名のファイルは更新されることがある。保存先だけにあるファイルは残る |
| `sync` | コピー先をコピー元と同じ内容にそろえる | **コピー先だけにあるファイルは削除される** |
| `mount` | クラウド上のファイルをローカルのディレクトリとして開く | 必要に応じて読み込む。書き込みを許すとクラウド側にも変更が反映される |

## LinuxにRcloneをインストールする

UbuntuやDebianでは次のようにインストールできる。`fuse3` はマウントする場合に使う。

```sh
sudo apt update
sudo apt install rclone fuse3
rclone version
```

配布パッケージのバージョンはOSによって異なる。最新版や他のOS向けの手順は[公式インストールガイド](https://rclone.org/install/)を参照。

この記事では、Linux上のRclone v1.76.1でローカルディレクトリをリモートとして登録し、一覧表示、コピー、同期、読み取り専用マウントを確認した。Microsoftアカウントでの認証とSharePointへの実接続は今回の再検証に含めていない。

## rclone configでOneDriveに接続する

Rcloneでは、接続先に名前を付けたものを「リモート」と呼ぶ。ここではブラウザが使えるPCで、`onedrive` という名前のリモートを作る。

```sh
rclone config
```

1. `n`（New remote）を選び、名前に `onedrive` と入力する。
2. `Storage` には `onedrive` と入力する。選択肢の番号はバージョンによって変わる。
3. 通常は `client_id` と `client_secret` を空欄のままEnterで進める。Microsoft Cloud Globalならリージョンは `global` を選ぶ。詳細設定は `n` とする。
4. ブラウザでの認証に `y` を選び、Microsoftアカウントでログインする。要求されるアクセス権を確認して許可する。
5. 接続の種類で **OneDrive Personal or Business** を選ぶ。対象のドライブとURLを確認して承認し、設定を保存して `q` で終了する。

```sh
rclone listremotes
rclone lsd onedrive:
```

最初のコマンドで登録名が、次のコマンドで直下のディレクトリが分かる。`onedrive:` の末尾のコロンを忘れるとローカルパスとして扱われる。設定ファイルには認証トークンが含まれるので、内容をそのまま公開しない。

## SharePoint Onlineのドキュメントライブラリに接続する

SharePointも[OneDriveバックエンド](https://rclone.org/onedrive/)を使う。たとえば、`https://contoso.sharepoint.com/sites/project` の「Documents」を使う場合は次のように設定する。

1. `rclone config` で別のリモートを作り、名前を `sharepoint`、`Storage` を `onedrive` とする。対象サイトにアクセスできる職場または学校のアカウントで認証する。
2. 接続の種類で **Sharepoint site name or URL** を選び、上記のようなサイトのURLを入力する。ファイルの共有リンクや `Forms/AllItems.aspx` まで含むURLは使わない。
3. 一覧から目的のドキュメントライブラリ（この例ではDocuments）を選び、表示されたURLを確認して保存する。

```sh
rclone lsf sharepoint:
```

`sharepoint:` がすでにDocumentsの直下を指す。たとえばその中の「議事録」を取得するなら `rclone copy -P "sharepoint:議事録" ./minutes` でよい。

サイト名しか分からない場合は **Search for a Sharepoint site** で検索できる。候補に出なければ、同じアカウントでブラウザからライブラリを開けるか確認し、サイトURLを直接指定してみる。組織のポリシーでアプリの承認が必要な場合は管理者に相談する。

## OneDriveのファイルを確認してダウンロードする

```sh
rclone ls onedrive:Documents
rclone copy -P onedrive:Documents ./mirror
```

`ls` はサブディレクトリも含めてファイルを表示する。`copy` の引数はコピー元、コピー先の順で、`-P` は進捗表示だ。`Documents/demo.txt` は `./mirror/demo.txt` に保存される。フォルダ名は実際の一覧に合わせて変更する。

## syncで削除されるファイルを事前に確認する

```sh
rclone sync --dry-run onedrive:Documents ./mirror
```

たとえば `./mirror` にだけ `old.txt` があると、試行時には `old.txt: Skipped delete as --dry-run is set` と表示される。実行すると削除されるという意味だ。同期専用のディレクトリを用意し、削除や上書きの対象を確認してから実行する。

```sh
rclone sync onedrive:Documents ./mirror
```

## mountで読み取り専用にする

```sh
mkdir -p ./mnt
rclone mount --read-only onedrive: ./mnt
```

空のディレクトリを指定する。実行中は別の端末やファイルマネージャーから `./mnt` の中を参照できる。使い終わったら開いたファイルを閉じ、実行した端末でCtrl+Cを押す。Linuxで別の端末から解除する場合は、同じ作業ディレクトリで `fusermount3 -u ./mnt` を実行する。
