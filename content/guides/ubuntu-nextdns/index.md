---
title: UbuntuでNextDNSを使う｜DNS設定とトラブルシューティング
description: UbuntuでNextDNSが動いているのに使われない場合と、サスペンド復帰後に応答しない場合を、resolvectlやdigの結果から切り分けます。
layout: guide
topic: ubuntu-nextdns
toc: false
---

UbuntuでNextDNSを使っていて、サービスは起動しているのに、どうにも名前解決がうまくいかないことが2度ありました。最初は問い合わせが別のDNSサーバに向いていて、次はNextDNSに直接問い合わせても応答がありませんでした。

セットアップしたばかりの方は1本目から、普段は使えていてサスペンドから復帰したときだけ困っている方は2本目から読んでみてください。

## どのDNSサーバに問い合わせているか

[NextDNSの接続チェック](https://test.nextdns.io/)で `status` が `unconfigured` だったとき、気になったのは `/etc/resolv.conf` に書かれていた `127.0.0.53` です。これは手元のsystemd-resolvedの待受先で、ここを見ても、その先の問い合わせ先までは分かりません。

そこで `resolvectl status` を実行します。私の場合、GlobalのDNSサーバはNextDNSが待ち受ける `127.0.0.1` でしたが、Wi-Fiの欄にはルータの `192.168.10.1` などが並んでいました。

1本目では、`nmcli` で接続プロファイルのIPv4とIPv6の自動DNS設定を無視するようにし、`resolvectl` でWi-Fiの問い合わせ先とルーティングドメインを指定しました。接続名とインタフェース名は環境によって異なります。再接続後も同じ設定が使われているか、改めて確認してください。

## 復帰後はNextDNSに直接問い合わせてみる

NextDNSが `127.0.0.1:53` で待ち受けている場合は、次の2つを比べます。

```shell
dig @127.0.0.1 example.org +time=3 +tries=1
getent hosts example.org
```

上はNextDNSへの直接の問い合わせ、下はOSを通した通常の名前解決です。直接問い合わせてもタイムアウトする場合は、Wi-Fiの接続先を調べるだけでは原因を絞り込めません。

私の環境では、NextDNSを手動で再起動したあとに応答が戻りました。2本目ではNetworkManagerの接続イベントをきっかけに再起動する設定まで紹介しています。応答が止まる原因と、自動再起動で実際に復旧するかは未確認です。
