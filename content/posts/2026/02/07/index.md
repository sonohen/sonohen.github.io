---
title: "GitHub Pagesに独自ドメインを設定する方法｜ムームーDNSの設定例とDNSチェックの対処法"
date: 2026-02-07T00:00:00+0900
lastmod: 2026-12-29
author: "sonohen"
categories: ["Blog"]
tags: ["GitHub", "Hugo"]
description: 'Hugoで公開したGitHub Pagesに独自ドメインを設定する。A・CNAMEレコードの設定例、公開方法によるCNAMEファイルの扱い、DNSチェックに失敗したときのdigの使い方を紹介する。'
---

## GitHub Pagesに向けるDNSレコードの設定例

このブログでは、ムームードメインで取得した `sonohen.net` と、`www.sonohen.net` の両方からアクセスできるようにした。ムームーDNSで設定するレコードは次の5件だ。実際に登録する前に、GitHub側で公開先のドメインを保存しておく。

| サブドメイン | 種別  | 内容              |
| ------------ | ----- | ----------------- |
| -            | A     | 185.199.108.153   |
| -            | A     | 185.199.109.153   |
| -            | A     | 185.199.110.153   |
| -            | A     | 185.199.111.153   |
| www          | CNAME | sonohen.github.io |


表の「-」はドメイン直下（Apex）を表す。ムームーDNSではサブドメイン欄を空欄にする。`www` だけを使う場合は最後の行だけでよい。転送先は自分の `ユーザー名.github.io` または `組織名.github.io` に置き換える。リポジトリ名や `https://` は付けない。

## GitHub側で独自ドメインを登録する

1. 第三者によるドメインの使用を防ぐため、先にアカウントの **Settings → Pages → Add a domain** でドメインの所有権を確認しておくとよい。指定されたTXTレコードを登録して認証し、認証後も残しておく。
2. リポジトリの **Settings → Pages → Custom domain** にメインで使うホスト名を1つ入力し、**Save** を押す。たとえば `sonohen.net` を保存し、表の両方のホストを設定すると、`www.sonohen.net` から `sonohen.net` にリダイレクトされる。
3. ドメインのネームサーバーがムームーDNSを指していることを確認し、冒頭のレコードを登録する。別のDNSサービスを使っている場合はそちらで設定する。

TXTレコードは所有権の確認に使う。PagesのDNSチェックでは、公開先のホスト名がGitHub Pagesを指しているかを確認する。

### GitHub Actionsとブランチ公開でのCNAMEファイルの違い

DNSのCNAMEレコードと、リポジトリに置く `CNAME` ファイルは別物だ。[GitHubの公式手順](https://docs.github.com/ja/pages/configuring-a-custom-domain-for-your-github-pages-site/managing-a-custom-domain-for-your-github-pages-site)によると、**Settings → Pages → Build and deployment → Source** の選択で扱いが変わる。

| Source | CNAMEファイルの扱い |
| --- | --- |
| GitHub Actions | カスタムワークフローでデプロイする場合は不要。既存のファイルも無視される |
| Deploy from a branch | Custom domainを保存すると、GitHubが公開元に `CNAME` をコミットする。以後の更新でも維持する |

Hugoの生成物で公開用ブランチを上書きする場合は、プロジェクトの `static/CNAME` に保存したホスト名だけを1行で書いておく。これでビルドのたびに `public/CNAME` が生成される。以前はこのブログでもファイルを追加して再ビルドしたが、Actionsで公開する場合、`/CNAME` にHTTPでアクセスできることはDNSチェックの条件に含まれない。

## DNSチェックが通らないときの確認方法

```sh
dig +short sonohen.net NS
dig +short sonohen.net A
dig +short sonohen.net AAAA
dig +short www.sonohen.net CNAME
```

- **NSが想定と違う**場合は、表示されたネームサーバーを管理するサービスでレコードを編集する。
- **Aの結果が表の4件と違う**場合は、以前のサーバーを指すレコードが残っていないか確認する。順序は問わない。IPv6を設定していなければAAAAの結果は空でよい。設定している場合は公式手順のIPv6アドレスと照合する。
- **wwwの結果が `sonohen.github.io.` にならない**場合は、登録先と転送先を確認する。同じ `www` にAやAAAAが残っているとCNAMEと競合する。
- **設定は正しいのに古い値が返る**場合は、NSで確認したサーバーを指定して `dig @ネームサーバー名 sonohen.net A` を実行する。ここで新しい値が返れば、キャッシュの有効期限が切れるのを待ってPagesの画面で再確認する。反映には最大24時間かかることがある。

### ムームーDNSでドメイン認証が通らなかった原因

ムームーDNSでTXTレコードを作成する際、ホスト名に`_github-pages-challenge-sonohen.sonohen.net`と入力していた。しかし、ムームーDNSでは`.sonohen.net`が自動的に付与されるため、実際に作成されたホスト名は`_github-pages-challenge-sonohen.sonohen.net.sonohen.net`になっていた。

ホスト名を`_github-pages-challenge-sonohen`に修正することで解決した。

```sh
dig +short _github-pages-challenge-sonohen.sonohen.net TXT
```

GitHubが指定した値が返ったら、認証画面で **Verify** を押す。

## HTTPS通信の強制

DNSチェックが通り、証明書が発行されたら、リポジトリの **Settings → Pages → Enforce HTTPS** を有効にする。最後に、ドメイン直下と `www` の両方で、保存したホスト名のHTTPSページに移動することを確認する。
