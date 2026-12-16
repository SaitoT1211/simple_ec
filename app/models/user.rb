class User < ApplicationRecord

  #パスワードを安全に管理する
  has_secure_password

  #1人のユーザーが複数のログインセッションを持てる
  has_many :sessions, dependent: :destroy

  # 1人のユーザーが複数の注文を持てる
  has_many :orders, dependent: :nullify

  #1人のユーザーが複数のレビューを持てる
  has_many :reviews, dependent: :destroy

  # メールアドレスの前後の空白を削除し、小文字に統一する
  normalizes :email_address, with: ->(e) { e.strip.downcase }

end
