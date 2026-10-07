# Lokal CONSUL Democracy-tilpasning.
# Sætter dansk valuta på nye deltagerbudgetter og tvinger Rails/I18n til
# at bruge dansk kroneformat efter alle øvrige oversættelser er indlæst.

module ConsulDanishCurrency
  DEFAULT_SYMBOL = "kr.".freeze
  DEFAULT_CODE = "DKK".freeze

  TRANSLATIONS = {
    number: {
      currency: {
        format: {
          unit: "kr.",
          format: "%n %u",
          negative_format: "-%n %u",
          separator: ",",
          delimiter: ".",
          precision: 0,
          significant: false,
          strip_insignificant_zeros: true
        }
      }
    }
  }.freeze

  def self.apply_i18n!
    # CONSULs egne locale-filer kan ellers overskrive den lokale YAML-fil.
    # Indlæs først alle oversættelser og læg derefter DKK-formatet ovenpå.
    I18n.eager_load!
    I18n.backend.store_translations(:da, TRANSLATIONS)
  end

  module BudgetDefaults
    extend ActiveSupport::Concern

    included do
      after_initialize :set_danish_budget_currency, if: :new_record?
    end

    private

    def set_danish_budget_currency
      return unless respond_to?(:currency_symbol=)

      column_default = self.class.column_defaults["currency_symbol"]

      if currency_symbol.blank? || currency_symbol == column_default
        self.currency_symbol = ConsulDanishCurrency::DEFAULT_SYMBOL
      end

      if respond_to?(:currency_code=)
        current_code = respond_to?(:currency_code) ? currency_code : nil
        code_default = self.class.column_defaults["currency_code"]

        if current_code.blank? || current_code == code_default
          self.currency_code = ConsulDanishCurrency::DEFAULT_CODE
        end
      end
    end
  end
end

Rails.application.config.after_initialize do
  ConsulDanishCurrency.apply_i18n!
end

Rails.application.config.to_prepare do
  unless Budget < ConsulDanishCurrency::BudgetDefaults
    Budget.include(ConsulDanishCurrency::BudgetDefaults)
  end
end
