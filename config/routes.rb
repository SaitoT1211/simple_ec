Rails.application.routes.draw do
  # トップページ
  root "products#index"

  get "registrations/new"
  get "registrations/create"
  resource :session
  resources :passwords, param: :token
  # resources とは？ 商品に関するURLをまとめて設定するRailsの機能です。
  # 商品に関するURLをまとめて設定
  resources :products, only: [
    :index, 
    :new, 
    :create, 
    :show,
    :edit,
    :update,
    :destroy
  ]
  
  # 商品レビューに関するURL
  resources :products, only: [] do
    resources :reviews, only: [:create, :destroy, :edit, :update]
  end


  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.

  # Railsの正常稼働を確認するURL
  get "up" => "rails/health#show", as: :rails_health_check

  # カート画面を表示するURL
  get "cart", to: "cart#index", as: :cart

  # カートに商品を追加するURL
  post "cart/add/:id",to: "cart#add", as: :add_to_cart

  # カートから商品を削除するURL
  delete "cart/remove/:id", to: "cart#remove", as: :remove_from_cart

  # カート内の商品数量を変更するURL
  patch "cart/update/:id", to: "cart#update", as: :update_cart_item

  #注文を確定するURL
  post "orders" , to: "orders#create", as: :create_order

  # 注文確認画面
  get "orders/confirm", to: "orders#confirm", as: :confirm_order
  
  # 注文詳細画面を表示するURL
  get "orders/:id", to: "orders#show", as: :order

  # 注文履歴一覧を表示するURL
  get "orders",to: "orders#index", as: :orders 
  
  # ユーザー登録画面
  get "sign_up", to: "registrations#new"

  # ユーザー登録処理
  post "sign_up", to: "registrations#create"



  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
