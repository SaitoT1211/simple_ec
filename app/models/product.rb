class Product < ApplicationRecord

  #商品画像を１枚登録できるようにする
  has_one_attached :image

  #1つの商品に複数の注文商品を紐づける
  has_many :order_items

  #1つの商品に複数のレビューを紐づける
  has_many :reviews, dependent: :destroy

  # 商品名は必須
  validates :name, presence: { message: "を入力してください" }

  #価格は必須で、0以上の背数
  validates :price, 
            presence: { message: "を入力してください" },
            numericality: { 
              only_integer: true, 
              greater_than_or_equal_to: 0,
              message: "は0以上の金額を入力してください",
              allow_blank: true
            }

  # カテゴリーは必須
  validates :category, presence: { message: "を選択してください" }
  
end

# - Model：データに関する設定・処理
# - Controller：処理の流れ
# - View：画面の表示