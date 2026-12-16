class Review < ApplicationRecord

  #レビューしたユーザー
  belongs_to :user

  #レビュー対象の商品
  belongs_to :product

  #星評価は必須で、1~5の整数だけ許可
  validates :rating,
            presence: true,
            numericality: {
              only_integer: true,
              greater_than_or_equal_to: 1,
              less_than_or_equal_to: 5
            }
  
  #コメントは必須
  validates :comment, presence: true

  # 同じユーザーが同じ商品にレビューできるのは1回だけ
  validates :user_id, uniqueness: { scope: :product_id }
end

