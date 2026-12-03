load Rails.root.join(
  "app",
  "controllers",
  "users",
  "omniauth_callbacks_controller.rb"
)

class Users::OmniauthCallbacksController
  alias_method :consul_save_user_without_saml_roles, :save_user

  def saml
    auth = request.env["omniauth.auth"]
    raw  = auth.extra.raw_info

    email      = saml_attribute(raw, "EmailAddress")
    user_id    = saml_attribute(raw, "UserID")
    first_name = saml_attribute(raw, "FirstName")
    last_name  = saml_attribute(raw, "LastName")

    auth.info[:email]      ||= email
    auth.info[:name]       ||= user_id
    auth.info[:first_name] ||= first_name
    auth.info[:last_name]  ||= last_name

    # Mailadressen kommer fra den betroede SAML IdP.
    auth.info[:email_verified] = true if email.present?

    # Rolle-attribut.
    # Under SSOCircle-test bruger vi UserID som en simuleret gruppe.
    role_attribute = Rails.application.secrets.saml_group_attribute.to_s

    @saml_role_values =
      if role_attribute.present?
        Array(raw[role_attribute]).flatten.compact.map(&:to_s)
      else
        []
      end

    sign_in_with :saml_login, :saml
  end

  private

    def save_user
      saved = consul_save_user_without_saml_roles

      apply_saml_roles(@user) if saved

      saved
    end

    def apply_saml_roles(user)
      return unless user && @saml_role_values

      administrator_group =
        Rails.application.secrets.sso_administrator_group.to_s

      moderator_group =
        Rails.application.secrets.sso_moderator_group.to_s

      if administrator_group.present? &&
         @saml_role_values.include?(administrator_group)

        Administrator.find_or_create_by!(user: user)
      end

      if moderator_group.present? &&
         @saml_role_values.include?(moderator_group)

        Moderator.find_or_create_by!(user: user)
      end
    end

    def saml_attribute(raw, name)
      value = raw[name]
      value = value.first if value.is_a?(Array)
      value
    end
end
