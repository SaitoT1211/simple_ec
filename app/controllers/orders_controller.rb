class OrdersController < ApplicationController

  # 注文を確定する処理
  def create
    #カート情報を取得
    cart = session[:cart] || {}

    #カートが空なら商品一覧へ戻る
    if cart.empty?
      redirect_to products_path
      return
    end

    #注文金額を初期化
    total_price = 0

    #カート内の商品を取得
    products = Product.where(id: cart.keys)

    # 注文金額を計算
    products.each do |product|
      # 商品価格 × 数量
      total_price += product.price * cart[product.id.to_s]
    end

    # 注文情報を作成し、ログイン中のユーザーを紐づける
    order = Order.create!(
      total_price: total_price,
      user: current_user
    )

    # 注文商品を保存
    products.each do |product|
      order.order_items.create!(
        product: product,
        quantity: cart[product.id.to_s],
        price: product.price
      )
    end


    #カートを空にする
    session[:cart] = {}

    #注文完了画面へ移動
    redirect_to order_path(order)
  end

  # 注文履歴一覧を表示する処理
  def index
    # ログイン中のユーザーの注文だけを新しい順に取得
    @orders = current_user.orders.order(created_at: :desc)
  end

  #注文詳細を表示する処理
  def show
    # URLから注文IDを取得して注文情報を検索
    @order = current_user.orders.find(params[:id])
  end
end
