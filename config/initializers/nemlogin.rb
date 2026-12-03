Rails.application.config.x.nemlogin.login_uri =
  ENV.fetch("NEMLOGIN_LOGIN_URI")

Rails.application.config.x.nemlogin.logout_uri =
  ENV.fetch("NEMLOGIN_LOGOUT_URI")

Rails.application.config.x.nemlogin.rest_host =
  ENV.fetch("NEMLOGIN_REST_HOST")

Rails.application.config.x.nemlogin.login_service_path =
  ENV.fetch("NEMLOGIN_LOGIN_SERVICE_PATH")

Rails.application.config.x.nemlogin.mnemo =
  ENV.fetch("NEMLOGIN_MNEMO")
