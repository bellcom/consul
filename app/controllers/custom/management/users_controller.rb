load Rails.root.join("app", "controllers", "management", "users_controller.rb")

class Management::UsersController
  alias_method :bellcom_original_new, :new
  alias_method :bellcom_original_create, :create

  def new
    return bellcom_original_new if params.key?(:user)

    @user = User.new
    render "management/users/new_alternative"
  end

  def create
    return bellcom_original_create unless params[:alternative].present?

    @user = User.new(alternative_user_params)

    if @user.email.blank?
      user_without_email
    else
      user_with_email
    end

    @user.terms_of_service = "1"
    @user.residence_verified_at = Time.current
    @user.verified_at = Time.current

    if @user.create_as_administrator == "1"
      @user.administrator = Administrator.new
    end

    if @user.save
      render :show
    else
      render "management/users/new_alternative"
    end
  end

  private

    def alternative_user_params
      params.require(:user).permit(
        :username,
        :email,
        :password,
        :create_as_administrator
      )
    end
end
