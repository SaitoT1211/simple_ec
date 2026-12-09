class CartController < ApplicationController
  
  # ログイン前でもカート機能を利用可能にする
  allow_unauthenticated_access

  # カート画面を表示する処理
  def index 

    #カート情報を取得（まだなければ空にする）
    cart = current_cart

    # カート内の商品を取得
    @cart_items = Product.where(id: cart.keys)

    # 共通メソッドで合計金額を計算
    @total_price = calculate_total_price(@cart_items,cart)

  end



  #カートに商品を追加する処理
  def add
    #共通メソッドからカート情報を取得
    cart = current_cart

    #追加する商品のIDを取得
    product_id = params[:id].to_s

    #すでにカートにある場合は数量を増やす
    cart[product_id] = cart.fetch(product_id,0) + 1

    # カート情報を保存
    session[:cart] = cart

    # 商品一覧画面へ戻る
    redirect_to products_path
  end

  # カートから商品を削除する処理
  def remove
    # カート情報を取得
    cart = current_cart

    # 指定された商品IDを取得
    product_id = params[:id].to_s

    # カートから商品を削除
    cart.delete(product_id)

    # カート情報を保存
    session[:cart] = cart

    # カート画面へ戻る
    redirect_to cart_path
  end


  def update
    #カート情報を取得
    cart = current_cart

    #変更する商品のIDを取得
    product_id = params[:id].to_s

    #入力された数量を取得
    quantity = params[:quantity].to_i

    #数量が１以上の場合だけ変更する
    if quantity >= 1 && cart.key?(product_id)
      cart[product_id] = quantity
    end

    #カート情報を保存
    session[:cart] = cart

    #カート画面へ戻る
    redirect_to cart_path
  end

  private

  #カート情報を取得する共通処理
  def current_cart
    session[:cart] ||= {}
  end

  #カートの合計金額を計算する共通処理
  def calculate_total_price(products, cart)
    total_price = 0

    products.each do |product|
      quantity = cart[product.id.to_s]
      total_price += product.price * quantity
    end

    return total_price
  end
  


end
