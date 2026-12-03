require "json"
require "net/http"
require "uri"

load Rails.root.join(
  "app",
  "controllers",
  "users",
  "registrations_controller.rb"
)

class Users::RegistrationsController
  def new
    redirect_to new_user_session_path
  end

  def create
    redirect_to new_user_session_path
  end

  def success
    return redirect_to authenticated_return_url if user_signed_in?

    if params[:user].present?
      complete_nemlogin_registration
    else
      handle_nemlogin_callback
    end
  end

  private

    def handle_nemlogin_callback
      token = params[:token].to_s
      mnemo = params[:mnemo].to_s

      unless valid_mnemo?(mnemo)
        Rails.logger.warn("NemLogin callback received invalid mnemo")
        return redirect_to root_path, alert: "NemLogin-login kunne ikke valideres."
      end

      result = get_pid_and_name(token, mnemo)

      unless result
        return redirect_to root_path,
                           alert: I18n.t("devise.failure.timeout")
      end

      pid, name, cpr = result

      if pid.blank?
        return redirect_to root_path,
                           alert: I18n.t("devise.failure.timeout")
      end

      residence_verified =
        serviceplatformen_residence_verified?(cpr)

      return if performed?

      user = find_nemlogin_user(pid)

      if user
        attach_nemlogin_identity(user, pid)

        updates = {
          updated_at: Time.current
        }

        updates[:fullname] = name if name.present?
        if residence_verified && user.residence_verified_at.nil?
          updates[:residence_verified_at] = Time.current
        end

        updates[:verified_at] =
          user.verified_at || Time.current

        user.update_columns(updates)

        finalize_nemlogin_sign_in(user)
      else
        @registration_state = nemlogin_encryptor.encrypt_and_sign(
          {
            pid: pid,
            name: name,
            residence_verified: residence_verified
          }.to_json,
          expires_in: 30.minutes,
          purpose: "nemlogin-registration"
        )

        @user = build_nemlogin_user(
          pid: pid,
          name: name,
          terms_of_service: nil,
          residence_verified: residence_verified
        )

        render :success
      end
    end

    def complete_nemlogin_registration
      permitted = params.require(:user).permit(
        :registration_state,
        :terms_of_service,
        :consent_and_information
      )

      @registration_state = permitted[:registration_state].to_s

      begin
        decrypted = nemlogin_encryptor.decrypt_and_verify(
          @registration_state,
          purpose: "nemlogin-registration"
        )

        state = JSON.parse(decrypted).symbolize_keys
      rescue ActiveSupport::MessageEncryptor::InvalidMessage,
             JSON::ParserError
        return redirect_to new_user_session_path,
                           alert: "NemLogin-registreringen er udløbet. Log ind igen."
      end

      pid = state[:pid].to_s
      name = state[:name].to_s

      residence_verified =
        ActiveModel::Type::Boolean.new.cast(
          state[:residence_verified]
        )

      if Rails.application.config.x.serviceplatformen.enforce_residence &&
         !residence_verified
        return redirect_to new_user_session_path,
                           alert: "Bopæl kunne ikke verificeres. Log ind igen."
      end

      existing_user = find_nemlogin_user(pid)

      if existing_user
        attach_nemlogin_identity(existing_user, pid)

        updates = {
          updated_at: Time.current
        }

        updates[:fullname] = name if name.present?

        if residence_verified &&
           existing_user.residence_verified_at.nil?
          updates[:residence_verified_at] = Time.current
        end

        existing_user.update_columns(updates)

        return finalize_nemlogin_sign_in(existing_user)
      end

      @user = build_nemlogin_user(
        pid: pid,
        name: name,
        terms_of_service: permitted[:terms_of_service],
        residence_verified: residence_verified
      )

      valid = @user.valid?

      unless ActiveModel::Type::Boolean.new.cast(
        permitted[:consent_and_information]
      )
        @user.errors.add(
          :base,
          "Du skal give samtykke til behandling af personoplysninger."
        )
        valid = false
      end

      unless valid
        return render :success, status: :unprocessable_entity
      end

      @user.save!
      attach_nemlogin_identity(@user, pid)

      finalize_nemlogin_sign_in(@user)
    end

    def build_nemlogin_user(
      pid:,
      name:,
      terms_of_service:,
      residence_verified:
    )
      password = Devise.friendly_token.first(32)

      User.new(
        username: pid,
        fullname: name,
        email: "#{pid}@nemlogin",
        password: password,
        password_confirmation: password,
        terms_of_service: terms_of_service,
        confirmed_at: Time.current,
        newsletter: false,
        email_digest: false,
        email_on_direct_message: false,
        email_on_comment: false,
        email_on_comment_reply: false,
        residence_verified_at: (
          Time.current if residence_verified
        ),
        verified_at: Time.current
      )
    end

    def serviceplatformen_residence_verified?(cpr)
      config =
        Rails.application.config.x.serviceplatformen

      return false unless config.enabled

      if cpr.blank?
        Rails.logger.error(
          "NemLogin LoginService did not return CPR for residence verification"
        )

        if config.enforce_residence
          redirect_to root_path,
                      alert: "Din bopæl kunne ikke verificeres. Prøv igen senere."
        end

        return false
      end

      result =
        Serviceplatformen::CprLookup.new(cpr).call

      unless result.success
        Rails.logger.error(
          "Serviceplatformen residence verification failed: #{result.error}"
        )

        if config.enforce_residence
          redirect_to root_path,
                      alert: "Din bopæl kunne ikke verificeres. Prøv igen senere."
        end

        return false
      end

      if result.residence_allowed
        Rails.logger.info(
          "Serviceplatformen residence verification succeeded"
        )

        return true
      end

      Rails.logger.warn(
        "Serviceplatformen residence verification completed: residence not allowed"
      )

      if config.enforce_residence
        redirect_to root_path,
                    alert: "Din bopæl opfylder ikke kravene for adgang."
      end

      false
    end

    def find_nemlogin_user(pid)
      identity = Identity.find_by(
        provider: "nemlogin",
        uid: pid
      )

      identity&.user || User.find_by(username: pid)
    end

    def attach_nemlogin_identity(user, pid)
      identity = Identity.find_or_initialize_by(
        provider: "nemlogin",
        uid: pid
      )

      identity.user ||= user
      identity.save!
    end

    def finalize_nemlogin_sign_in(user)
      sign_in(:user, user)

      destination =
        if technical_nemlogin_email?(user.email)
          account_path
        else
          authenticated_return_url
        end

      redirect_to destination,
                  notice: I18n.t("devise.sessions.signed_in")
    end

    def technical_nemlogin_email?(email)
      email.to_s.end_with?("@nemlogin")
    end

    def authenticated_return_url
      session[stored_location_key_for(:user)] || root_path
    end

    def nemlogin_destroy_session_url(callback)
      uri = URI(Rails.application.config.x.nemlogin.logout_uri)
      uri.query = {
        RelayState: callback
      }.to_query
      uri.to_s
    end

    def valid_mnemo?(mnemo)
      configured = Rails.application.config.x.nemlogin.mnemo.to_s

      return false if mnemo.blank? || configured.blank?

      ActiveSupport::SecurityUtils.secure_compare(
        mnemo,
        configured
      )
    end

    def get_pid_and_name(token, mnemo)
      return nil if token.blank?

      config = Rails.application.config.x.nemlogin

      client = Net::HTTP.new(config.rest_host, 443)
      client.use_ssl = true
      client.open_timeout = 10
      client.read_timeout = 15

      request = Net::HTTP::Post.new(
        config.login_service_path
      )

      request.set_form_data(
        "token" => token,
        "mnemo" => mnemo
      )

      response = client.request(request)

      unless response.is_a?(Net::HTTPSuccess)
        Rails.logger.error(
          "NemLogin LoginService returned HTTP #{response.code}"
        )
        return nil
      end

      json = JSON.parse(response.body)

      return nil unless json["ok"]

      [
        json["pid"],
        json["name"],
        json["cpr"]
      ]
    rescue StandardError => e
      Rails.logger.error(
        "NemLogin LoginService error: #{e.class}: #{e.message}"
      )
      nil
    end

    def nemlogin_encryptor
      key = ActiveSupport::KeyGenerator
        .new(Rails.application.secret_key_base)
        .generate_key("nemlogin-registration", 32)

      ActiveSupport::MessageEncryptor.new(key)
    end
end
