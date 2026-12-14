# frozen_string_literal: true

class Admin::Budgets::FormComponent < ApplicationComponent; end

load Rails.root.join("app", "components", "admin", "budgets", "form_component.rb")

class Admin::Budgets::FormComponent
  def currency_symbol_select_options
    Budget::CUSTOM_CURRENCY_SYMBOLS.map { |cs| [cs, cs] }
  end

  private

    def budget_map_data
      {
        map: "",
        map_center_latitude: budget.map_latitude,
        map_center_longitude: budget.map_longitude,
        map_zoom: budget.map_zoom,
        map_tiles_provider: Rails.application.secrets.map_tiles_provider,
        map_tiles_provider_attribution: Rails.application.secrets.map_tiles_provider_attribution,
        marker_editable: true,
        marker_latitude: budget.map_latitude,
        marker_longitude: budget.map_longitude,
        latitude_input_selector: "#budget_map_latitude",
        longitude_input_selector: "#budget_map_longitude",
        zoom_input_selector: "#budget_map_zoom"
      }
    end
end
