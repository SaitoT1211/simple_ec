class OrderItem < ApplicationRecord
  # 注文商品は1つの注文に属する
  belongs_to :order

  # 注文商品は1つの商品に属する
  belongs_to :product
end
