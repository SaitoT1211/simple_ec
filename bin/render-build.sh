#!/usr/bin/env bash

#エラーが発生したら処理を停止する
set -o errexit

# 必要なGemをインストールする
bundle install

# CSSなどのアセットを準備する
bin/rails assets:precompile

# 古いアセットを整理する
bin/rails assets:clean

# データベースのテーブルを作成・更新する
bin/rails db:migrate