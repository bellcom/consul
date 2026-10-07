# Lokal CONSUL Democracy-tilpasning.
#
# Gør dansk krone til valutaformat for alle aktiverede sprog.
# Oversættelsen genanvendes også efter I18n.reload!.

module ConsulDanishCurrencyI18n
  FORMAT = {
    unit: "kr.",
    format: "%n %u",
    negative_format: "-%n %u",
    separator: ",",
    delimiter: ".",
    precision: 0,
    significant: false,
    strip_insignificant_zeros: true
  }.freeze

  module ReloadHook
    def reload!
      result = super
      ConsulDanishCurrencyI18n.apply!
      result
    end
  end

  def self.apply!
    I18n.eager_load!

    locales = I18n.available_locales.map(&:to_sym)
    locales << :da

    locales.uniq.each do |locale|
      I18n.backend.store_translations(
        locale,
        number: {
          currency: {
            format: FORMAT.dup
          }
        }
      )
    end
  end
end

unless I18n.singleton_class < ConsulDanishCurrencyI18n::ReloadHook
  I18n.singleton_class.prepend(
    ConsulDanishCurrencyI18n::ReloadHook
  )
end

Rails.application.config.after_initialize do
  ConsulDanishCurrencyI18n.apply!
end

Rails.application.reloader.to_prepare do
  ConsulDanishCurrencyI18n.apply!
end
