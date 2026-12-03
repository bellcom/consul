require "uri"

load Rails.root.join(
  "app",
  "controllers",
  "users",
  "sessions_controller.rb"
)

class Users::SessionsController
  alias_method :consul_new_without_nemlogin, :new
  alias_method :consul_create_without_nemlogin, :create

  def new
    if authenticated_return_url.start_with?("/admin")
      session[:nemlogin_is_admin] = true
      consul_new_without_nemlogin
    else
      session.delete(:nemlogin_is_admin)
      redirect_to nemlogin_url, allow_other_host: true
    end
  end

  def create
    if session[:nemlogin_is_admin]
      consul_create_without_nemlogin
    else
      redirect_to new_user_session_path
    end
  end

  private

    def authenticated_return_url
      session[stored_location_key_for(:user)] || root_path
    end

    def nemlogin_url
      config = Rails.application.config.x.nemlogin

      uri = URI(config.login_uri)
      uri.query = {
        mnemo: config.mnemo,
        forward: users_sign_up_success_url
      }.to_query

      uri.to_s
    end
end
