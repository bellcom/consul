load Rails.root.join(
  "app",
  "components",
  "devise",
  "omniauth_form_component.rb"
)

class Devise::OmniauthFormComponent
  private

    def oauth_logins
      [
        (:twitter if feature?(:twitter_login)),
        (:facebook if feature?(:facebook_login)),
        (:google_oauth2 if feature?(:google_login)),
        (:wordpress_oauth2 if feature?(:wordpress_login)),
        (:saml if feature?(:saml_login) && saml_login_button_enabled?),
        (:oidc if feature?(:oidc_login))
      ].compact
    end

    def saml_login_button_enabled?
      ActiveModel::Type::Boolean.new.cast(
        ENV.fetch("SAML_LOGIN_BUTTON_ENABLED", "true")
      )
    end
end
