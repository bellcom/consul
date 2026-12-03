# frozen_string_literal: true

Rails.application.config.x.serviceplatformen.tap do |config|
  boolean = ActiveModel::Type::Boolean.new

  config.enabled =
    boolean.cast(
      ENV.fetch("SERVICEPLATFORMEN_ENABLED", "false")
    )

  config.enforce_residence =
    boolean.cast(
      ENV.fetch("SERVICEPLATFORMEN_ENFORCE_RESIDENCE", "false")
    )

  config.host =
    ENV["SERVICEPLATFORMEN_HOST"]

  config.cert_path =
    ENV["SERVICEPLATFORMEN_CERT_PATH"]

  config.key_path =
    ENV["SERVICEPLATFORMEN_KEY_PATH"]

  config.accounting_info =
    ENV["SERVICEPLATFORMEN_ACCOUNTING_INFO"]

  config.service_agreement_uuid =
    ENV["SERVICEPLATFORMEN_SERVICE_AGREEMENT_UUID"]

  config.user_system_uuid =
    ENV["SERVICEPLATFORMEN_USER_SYSTEM_UUID"]

  config.user_uuid =
    ENV["SERVICEPLATFORMEN_USER_UUID"]

  config.service_uuid =
    ENV["SERVICEPLATFORMEN_SERVICE_UUID"]

  config.allowed_municipalities =
    ENV.fetch(
      "SERVICEPLATFORMEN_ALLOWED_MUNICIPALITIES",
      ""
    ).split(",").map(&:strip).reject(&:blank?)
end
