class OrdersController < ApplicationController

  # 注文確認画面を表示する処理
  def confirm
    # カート情報を取得
    cart = current_cart

    # カートが空なら商品一覧へ戻る
    if cart.empty?
      redirect_to products_path
      return
    end

    # カート内の商品を取得
    @cart_items = Product.where(id: cart.keys)

    # 合計金額を計算
    @total_price = calculate_total_price(@cart_items, cart)

    # 確認画面を表示した時点の商品情報を保存
    session[:confirmed_cart] = {}

    @cart_items.each do |product|
      session[:confirmed_cart][product.id.to_s] = {
        quantity: cart[product.id.to_s],
        price: product.price
      }
    end

  end



  # 注文を確定する処理
  def create
    #カート情報を取得
    cart = current_cart

    #カートが空なら商品一覧へ戻る
    if cart.empty?
      redirect_to products_path
      return
    end

    #注文金額を初期化
    total_price = 0

    #カート内の商品を取得
    products = Product.where(id: cart.keys)

    # 注文確認画面で保存した商品情報を取得
    confirmed_cart = session[:confirmed_cart] || {}

    # カートの商品と確認済み商品の数・IDを比較
    if cart.keys.sort != confirmed_cart.keys.sort ||
       cart.length != products.length

       redirect_to cart_path, alert: "カートの内容が変更されています。もう一度確認してください。"
       return
    end

    # 商品ごとの数量と価格を比較
    products.each do |product|
      product_id = product.id.to_s
      confirmed_item = confirmed_cart[product_id]

      # 数量または価格が変更されていないか確認
      if confirmed_item.nil? ||
        confirmed_item["quantity"].to_i != cart[product_id] ||
        confirmed_item["price"].to_i != product.price

        redirect_to cart_path, alert: "商品情報が変更されています。もう一度確認してください。"
        return
      end
    end

    # 注文金額を計算
    total_price = calculate_total_price(products,cart)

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

    # 注文確認用のデータも削除
    session.delete(:confirmed_cart)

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

  private

  #カート情報を取得する共通処理
  def current_cart
    session[:cart] || {}
  end

  # 合計金額を計算する共通処理
  def calculate_total_price(products, cart)
    total_price = 0

    products.each do |product|
      quantity = cart[product.id.to_s]
      total_price += product.price * quantity
    end

    return total_price
  end


end
