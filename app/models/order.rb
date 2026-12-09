class Order < ApplicationRecord

  #注文したユーザーを紐づける
  #既存の注文にはユーザーIDがないため、空も許可する
  belongs_to :user, optional: true


  # 1つの注文に複数の商品を紐づける
  has_many :order_items, dependent: :destroy

end
