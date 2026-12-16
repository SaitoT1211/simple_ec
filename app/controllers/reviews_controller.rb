class ReviewsController < ApplicationController

  # URLからレビュー対象の商品を取得
  before_action :set_product

  # 購入履歴を確認
  before_action :require_purchase, only: [:create]

  # レビューを投稿する
  def create
    #ログイン中のユーザーを投稿者にする
    @review = current_user.reviews.build(review_params)

    # レビュー対象の商品を設定
    @review.product = @product

    if @review.save
      redirect_to product_path(@product)
    else
      redirect_to product_path(@product), alert: @review.errors.full_messages.join("")
    end
  end

  
  # レビュー編集画面を表示する
  def edit
    # 自分が投稿したレビューだけ取得する
    @review = @product.reviews.find_by!(
      id: params[:id],
      user_id: current_user.id
    )
  end

  # 編集したレビューを保存する
  def update
    # 自分が投稿したレビューだけ取得する
    @review = @product.reviews.find_by!(
      id: params[:id],
      user_id: current_user.id
    )

    if @review.update(review_params)
      redirect_to product_path(@product)
    else
      render :edit, status: :unprocessable_entity
    end
  end


  # 自分が投稿したレビューを削除する
  def destroy
    # 自分の商品レビューだけを取得する
    @review = @product.reviews.find_by!(
      id: params[:id],
      user_id: current_user.id
    )

    # レビューを削除
    @review.destroy

    # 商品詳細画面へ戻る
    redirect_to product_path(@product), notice: "レビューを削除しました"
  end

  private

  #商品を購入したことがあるか確認する
  def require_purchase
    purchased = current_user.orders
                            .joins(:order_items)
                            .where(order_items: { product_id: @product.id })
                            .exists?

  #購入履歴がなければ商品ページへ戻す
    unless purchased
      redirect_to product_path(@product),
                  alert: "購入した商品のみレビューできます"
    end
  end

  # URLから商品を取得する
  def set_product
    @product = Product.find(params[:product_id])
  end

  # 受け取るレビュー情報を制限する
  # user_idやproduct_idは画面から受け取らない
  def review_params
    params.require(:review).permit(:rating, :comment)
  end

end
