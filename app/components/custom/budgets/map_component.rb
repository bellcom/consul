# frozen_string_literal: true

load Rails.root.join("app", "components", "budgets", "map_component.rb")

class Budgets::MapComponent < ApplicationComponent
  private

    def map_location
      MapLocation.new(
        latitude: budget.map_latitude,
        longitude: budget.map_longitude,
        zoom: budget.map_zoom
      )
    end
end
