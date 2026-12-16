class ProductsController < ApplicationController

  #ログイン前でも商品一覧と商品詳細は閲覧可能
  allow_unauthenticated_access only: [:index, :show]

  # 商品の登録・編集・削除は管理者だけに許可
  before_action :require_admin, except: [:index, :show]

  # 商品情報を取得する処理を共通化
  before_action :set_product, only: [:show, :edit, :update, :destroy]

  #商品一覧を表示する処理
  def index
    #検索キーワードを取得
    keyword = params[:keyword]

    # カテゴリーを取得
    category = params[:category]

    # 商品を新しい登録順に取得
    @products = Product.order(created_at: :desc)


    # 商品名で検索
    if keyword.present?
      @products = @products.where("name LIKE ?", "%#{keyword}%")
    end

    # カテゴリーで絞り込み
    if category.present?
      @products = @products.where(category: category)
    end
  end
  

  # 商品詳細を表示する処理
  def show
    # 商品に投稿されたレビューを新しい順に取得
    @reviews = @product.reviews.includes(:user).order(created_at: :desc)

    #商品の平均評価を取得
    @average_rating = @product.reviews.average(:rating)

    #ログイン中のユーザーが購入済化を確認
    if authenticated?
      purchased = current_user.orders
                              .joins(:order_items)
                              .where(order_items: { product_id: @product.id })
                              .exists?
    
      #購入済みで、まだレビューしていない場合だけ投稿可能
      @can_review = purchased && !@product.reviews.exists?(user_id: current_user.id)
    else
      @can_review = false
    end
  end

  # 商品編集画面を表示する処理
  def edit
  end

  # 商品を更新する処理
  def update
    # 入力内容で商品を更新
    if @product.update(product_params)
      # 更新成功なら商品詳細画面へ移動
      redirect_to product_path(@product)
    else
      # 更新失敗なら編集画面を再表示
      render :edit,status: :unprocessable_entity
    end
  end      

  # 商品を削除する処理
  def destroy
    # 商品をデータベースから削除
    @product.destroy

    #商品一覧画面へ移動
    redirect_to products_path
  end


  #商品登録画面を表示する処理
  def new
    @product = Product.new
  end

  #商品をデータベースに登録する処理
  def create
    #入力された内容を使って商品を作成
    @product = Product.new(product_params)

    #商品の保存に成功した場合
    if @product.save
      #商品一覧画面へ移動
      redirect_to products_path
    else
      #保存に失敗した場合は登録画面を再表示
      render :new, status: :unprocessable_entity
    end
  end

  #ここから下は共通処理 外部から直接呼び出せない - private は、その下にあるメソッドに適用される
  private

  # 管理者かどうかを確認する
  def require_admin
    unless current_user&.admin?
      redirect_to products_path,alert: "管理者権限が必要です"
    end
  end


  # 商品情報を取得する共通処理
  def set_product
    @product = Product.find(params[:id])
  end

  #保存を許可する入力項目を指定
  def product_params
    params.require(:product).permit(:name, :price, :description, :image, :category)
  end

end
