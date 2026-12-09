class RegistrationsController < ApplicationController
  #ログインしていない人もアクセスできるようにする
  allow_unauthenticated_access
  
  #ユーザー登録画面を表示
  def new
  end

  #ユーザーを登録する
  def create
    #入力内容からユーザを作成
    @user = User.new(user_params)

    # ユーザーをデータベースに保存d
    if @user.save
      #登録したユーザーをログイン状態にする
      start_new_session_for(@user)

      # 商品一覧画面へ移動
      redirect_to root_path, notice: "会員登録が完了しました"

    else

      #登録に失敗した場合、登録画面を再表示
      render :new, status: :unprocessable_entity
    end
    
  end

  private
  # 保存を許可する入力項目
  def user_params
    params.require(:user).permit(
      :name,
      :email_address,
      :password,
      :password_confirmation
    )
  end

end
