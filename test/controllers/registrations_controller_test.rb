require "test_helper"

class RegistrationsControllerTest < ActionDispatch::IntegrationTest
  test "should get new" do
    get registrations_new_url
    assert_response :success
  end

  test "should create user" do
    post sign_up_path, params:{
      user: {
        name: "テストユーザー",
        email_address: "test@example.com",
        password: "password123",
        password_confirmation: "password123"
      }
    }

    assert_response :redirect
  end
end
