#!/usr/bin/env bash

#エラーが発生したら処理を停止する
set -o errexit

# 必要なGemをインストールする
bundle install

# CSSなどのアセットを準備する
bin/rails assets:precompile

# 古いアセットを整理する
bin/rails assets:clean

# 本番データベースのマイグレーションを実行する
RAILS_ENV=production bin/rails db:migrate --trace

# 指定したメールアドレスのユーザーを管理者にする
RAILS_ENV=production bin/rails runner 'User.find_by!(email_address: ENV.fetch("ADMIN_EMAIL")).update!(admin: true)'