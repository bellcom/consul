load Rails.root.join(
  "app",
  "controllers",
  "account_controller.rb"
)

class AccountController
  alias_method :consul_update_without_email_customization, :update

  def update
    @account.skip_reconfirmation!
    consul_update_without_email_customization
  end

  private

    alias_method :consul_allowed_params, :allowed_params
    alias_method :consul_account_params, :account_params

    def allowed_params
      (consul_allowed_params - [:username]) | [:email]
    end

    def account_params
      permitted = consul_account_params

      if @account.email.to_s.end_with?("@nemlogin") &&
         permitted[:email].blank?
        permitted.delete(:email)
      end

      permitted
    end
end
